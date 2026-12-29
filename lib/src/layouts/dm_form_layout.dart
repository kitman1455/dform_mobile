import 'package:dform_core/dform_core.dart';
import 'package:flutter/widgets.dart';

import '../widgets/dm_group.dart';

/// 表单分组布局：把字段列表按分组规则归并成 [DMGroup] 卡片。
///
/// 分组规则（按优先级）：
/// 1. 字段带 `x-component-props.group`（String）时按该值分组：
///    同组连续出现归并为一组，组名即 prop 值；连续段之间夹了其他组时另起一组
///    （不跨段合并）。未设置 group 的字段并入相邻的无名组；
/// 2. 没有字段带 group 且 [groupSize] > 0 时，每 [groupSize] 个字段一组（无标题）；
/// 3. 其余情况整体一组（无标题）。
///
/// hidden 字段不参与分组也不渲染。
///
/// 用法（配合 `DForm.builder`）：
/// ```dart
/// DForm(
///   builder: (items, _) => DMFormLayout(
///     items: items,
///     itemBuilder: (item) =>
///         const DMMapperFactory().mapperWidget(item) ?? const SizedBox.shrink(),
///   ),
/// )
/// ```
class DMFormLayout extends StatelessWidget {
  const DMFormLayout({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.groupSize = 0,
  });

  ///待分组字段（通常来自 `DForm.builder` 回调的 formItems）
  final List<FormItem> items;

  ///单项渲染器：把字段转成对应组件（如 `DMMapperFactory().mapperWidget(item)`）
  final Widget Function(FormItem item) itemBuilder;

  ///无 group prop 时的分组粒度；<= 0 表示全部归为一组
  final int groupSize;

  @override
  Widget build(BuildContext context) {
    final groups = _resolveGroups();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final group in groups)
          DMGroup(
            title: group.title,
            children: [
              for (final item in group.items) itemBuilder(item),
            ],
          ),
      ],
    );
  }

  ///按分组规则切出分组列表（hidden 字段已剔除，空列表不产出分组）
  List<_DMFormLayoutGroup> _resolveGroups() {
    final visible = <FormItem>[
      for (final item in items)
        if (!item.hidden) item,
    ];
    if (visible.isEmpty) {
      return const [];
    }

    final hasGroupProp = visible.any((item) => _groupOf(item) != null);
    if (hasGroupProp) {
      final groups = <_DMFormLayoutGroup>[];
      for (final item in visible) {
        final name = _groupOf(item);
        if (groups.isNotEmpty && groups.last.title == name) {
          groups.last.items.add(item);
        } else {
          groups.add(_DMFormLayoutGroup(title: name, items: [item]));
        }
      }
      return groups;
    }

    if (groupSize > 0) {
      final groups = <_DMFormLayoutGroup>[];
      for (var start = 0; start < visible.length; start += groupSize) {
        final end = start + groupSize < visible.length
            ? start + groupSize
            : visible.length;
        groups.add(
          _DMFormLayoutGroup(title: null, items: visible.sublist(start, end)),
        );
      }
      return groups;
    }

    return [_DMFormLayoutGroup(title: null, items: visible)];
  }

  ///取字段的 group 属性；非字符串或空白视为未设置
  static String? _groupOf(FormItem item) {
    final raw = item.componentProps?['group'];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw;
    }
    return null;
  }
}

/// 分组中间结构：组标题（可空）+ 组内字段。
class _DMFormLayoutGroup {
  _DMFormLayoutGroup({required this.title, required this.items});

  final String? title;
  final List<FormItem> items;
}
