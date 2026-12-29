import 'package:dform_core/dform_core.dart';
import 'package:flutter/widgets.dart';

import '../adapters/dm_mapper_factory.dart';
import '../theme/dm_theme.dart';
import '../widgets/dm_group.dart';
import '../widgets/dm_icons.dart';
import 'dm_object_field.dart';

/// 子字段模板 → 移动端字段组件列表（数组项 / 子表单容器共用）。
///
/// * 叶子字段交给 [DMMapperFactory] 映射为 DM 字段组件；
///   移动端尚未实现的组件类型（返回 null）直接跳过，不回落 core
///   自带组件（那些组件的样式不跟随 DM 主题）；
/// * object / array 容器节点递归交给 [DMObjectField] / [DMArrayCardsField]；
/// * hidden 字段不渲染。
List<Widget> buildDMChildFields(List<FormItem>? children) {
  final widgets = <Widget>[];
  if (children == null) {
    return widgets;
  }
  for (final child in children) {
    if (child.hidden) {
      continue;
    }
    final hasChildren = child.children != null && child.children!.isNotEmpty;
    if (hasChildren && child.component == null && child.type == 'object') {
      widgets.add(DMObjectField(formItem: child));
      continue;
    }
    if (hasChildren && child.component == null && child.type == 'array') {
      widgets.add(DMArrayCardsField(formItem: child));
      continue;
    }
    final widget = const DMMapperFactory().mapperWidget(child);
    if (widget != null) {
      widgets.add(widget);
    }
  }
  return widgets;
}

/// 数组卡片字段（`type: array` 容器）：每项一张卡片。
///
/// 值聚合与增删完全复用 core 的 [DFormNestedListField]，本组件只定制外观。
/// 取舍说明：
/// * **不传 `builder` 整体接管**：整体接管就得自己重写「新增」按钮、
///   移除确认弹窗、最少 / 最多项数保护、项增删后的值回写与重排，
///   容易与 core 的嵌套校验链路脱节；改为传 `childItemBuilder`
///   只接管单项外观，core 继续负责新增按钮、移除确认、上下限校验与值聚合。
/// * 删除按钮不自行删值，统一走 [DFormNestedListController.removeAt]，
///   复用 core 的移除确认与最小项数保护。
/// * core 的「新增」按钮保持默认样式（OutlinedButton），本版不做视觉复刻。
/// * 标题由本组件用 DM 主题的 caption 样式渲染（与 [DMGroup] 组标题一致）：
///   core 的 `_NestedFieldFrame` 标题样式走 core 的 DFormThemeData，
///   不读 DM 主题（暗色下颜色不对），因此传一份去掉 title 的 [FormItem]
///   副本给 core，避免重复标题与主题错位。
/// * 单项内的子字段用 [buildDMChildFields] 映射为移动端字段组件。
/// * 未传 [controller] 时内部自建一个，仅用于驱动删除按钮。
///
/// 注意：core 的新增按钮是 OutlinedButton，需要 Material 祖先（MaterialApp）。
class DMArrayCardsField extends StatefulWidget {
  const DMArrayCardsField({
    super.key,
    required this.formItem,
    this.controller,
    this.minLimitNum,
    this.maxLimitNum,
  });

  ///数组容器节点（`type: array`，children 为项字段模板）
  final FormItem formItem;

  ///增删控制器（可选；不传时组件内部自建，仅驱动删除按钮）
  final DFormNestedListController? controller;

  ///最少项数（透传 core，与必填状态取较大者）
  final int? minLimitNum;

  ///最多项数（透传 core，null 不限制）
  final int? maxLimitNum;

  @override
  State<DMArrayCardsField> createState() => _DMArrayCardsFieldState();
}

class _DMArrayCardsFieldState extends State<DMArrayCardsField> {
  DFormNestedListController? _innerController;

  DFormNestedListController get _controller =>
      widget.controller ?? (_innerController ??= DFormNestedListController());

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final title = widget.formItem.titleWithoutColon;
    final childItems = widget.formItem.children;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Text(title, style: theme.captionStyle),
          ),
        DFormNestedListField(
          formItem: dmFormItemWithoutTitle(widget.formItem),
          controller: _controller,
          minLimitNum: widget.minLimitNum,
          maxLimitNum: widget.maxLimitNum,
          childItemBuilder: (context, index, node) => _DMArrayCard(
            index: index,
            onRemove: () => _controller.removeAt(index),
            children: buildDMChildFields(childItems),
          ),
        ),
      ],
    );
  }
}

/// 数组项卡片外壳：[DMGroup] 无标题卡 + 序号行 + 删除文字按钮（danger 色）。
class _DMArrayCard extends StatelessWidget {
  const _DMArrayCard({
    required this.index,
    required this.onRemove,
    required this.children,
  });

  final int index;
  final VoidCallback onRemove;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    // 只读 / 禁用表单不显示删除按钮（取项内层作用域的可编辑状态）
    final editable = DFormScope.maybeOf(context)?.editable ?? true;
    return DMGroup(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(theme.pageGutter, 8, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: Text('第 ${index + 1} 项', style: theme.captionStyle),
              ),
              if (editable)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onRemove,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      '删除',
                      style: TextStyle(fontSize: 13, color: colors.danger),
                    ),
                  ),
                ),
            ],
          ),
        ),
        ...children,
      ],
    );
  }
}

/// 紧凑数组字段（多手机号等单值行场景）：一行一项、无卡片。
///
/// 同样复用 [DFormNestedListField]：值聚合、新增按钮、移除确认全部由
/// core 负责；`childItemBuilder` 只把每项渲染成「序号 + 子字段行 +
/// 行尾删除图标」的 DMRow 风格行。取舍与 [DMArrayCardsField] 一致
/// （见其注释），删除同样走 [DFormNestedListController.removeAt]。
class DMArrayItemsField extends StatefulWidget {
  const DMArrayItemsField({
    super.key,
    required this.formItem,
    this.controller,
    this.minLimitNum,
    this.maxLimitNum,
  });

  ///数组容器节点（`type: array`，children 为项字段模板）
  final FormItem formItem;

  ///增删控制器（可选；不传时组件内部自建，仅驱动删除按钮）
  final DFormNestedListController? controller;

  ///最少项数（透传 core）
  final int? minLimitNum;

  ///最多项数（透传 core）
  final int? maxLimitNum;

  @override
  State<DMArrayItemsField> createState() => _DMArrayItemsFieldState();
}

class _DMArrayItemsFieldState extends State<DMArrayItemsField> {
  DFormNestedListController? _innerController;

  DFormNestedListController get _controller =>
      widget.controller ?? (_innerController ??= DFormNestedListController());

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final title = widget.formItem.titleWithoutColon;
    final childItems = widget.formItem.children;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Text(title, style: theme.captionStyle),
          ),
        DFormNestedListField(
          formItem: dmFormItemWithoutTitle(widget.formItem),
          controller: _controller,
          minLimitNum: widget.minLimitNum,
          maxLimitNum: widget.maxLimitNum,
          childItemBuilder: (context, index, node) => _DMArrayItemRow(
            index: index,
            onRemove: () => _controller.removeAt(index),
            children: buildDMChildFields(childItems),
          ),
        ),
      ],
    );
  }
}

/// 紧凑数组的一行：序号 + 子字段行 + 行尾删除图标（DMRow 风格）。
///
/// 行底分割线由子字段自身的 DMRow 提供，这里不再叠加外框线。
class _DMArrayItemRow extends StatelessWidget {
  const _DMArrayItemRow({
    required this.index,
    required this.onRemove,
    required this.children,
  });

  final int index;
  final VoidCallback onRemove;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final editable = DFormScope.maybeOf(context)?.editable ?? true;
    return Container(
      color: colors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(left: theme.pageGutter, right: 2),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 14,
                height: 1.3,
                color: colors.textWeak,
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
          if (editable)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: theme.pageGutter,
                  vertical: 12,
                ),
                child: DMClearIcon(
                  color: colors.placeholder,
                  foreground: colors.surface,
                  size: 18,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
