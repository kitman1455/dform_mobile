import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_empty.dart';
import 'dm_sheet.dart';

/// 级联选择弹层：面包屑回退 + 逐级下钻。
///
/// 点叶子返回完整路径；`changeOnSelect` 为 true 时点任意
/// 有子级的节点也直接确认（此时行尾箭头仍可继续下钻）。
/// 返回值为根下第一级至末级的完整路径 [List<RadioItem>]。
Future<List<RadioItem>?> showDMCascadePicker(
  BuildContext context, {
  required String title,
  required RadioItem root,
  List<RadioItem>? path,
  required bool changeOnSelect,
}) {
  return showDMSheet<List<RadioItem>>(
    context,
    title: title,
    child: _CascadePickerBody(
      root: root,
      initialPath: path ?? const <RadioItem>[],
      changeOnSelect: changeOnSelect,
    ),
  );
}

class _CascadePickerBody extends StatefulWidget {
  const _CascadePickerBody({
    required this.root,
    required this.initialPath,
    required this.changeOnSelect,
  });

  final RadioItem root;

  ///已选完整路径（面包屑回显与当前级高亮用）
  final List<RadioItem> initialPath;

  final bool changeOnSelect;

  @override
  State<_CascadePickerBody> createState() => _CascadePickerBodyState();
}

class _CascadePickerBodyState extends State<_CascadePickerBody> {
  ///已下钻路径（不含根）；空 = 显示第一级
  late List<RadioItem> _path;

  ///初始完整路径（用于当前级中高亮已选节点）
  late final List<RadioItem> _fullPath;

  @override
  void initState() {
    super.initState();
    _fullPath = List.of(widget.initialPath);
    if (_fullPath.isEmpty) {
      _path = <RadioItem>[];
    } else {
      final last = _fullPath.last;
      final leafAtEnd = last.children?.isEmpty ?? true;
      // 末级为叶子时回退一级，直接展示包含它的一级列表
      _path = leafAtEnd
          ? _fullPath.sublist(0, _fullPath.length - 1)
          : List.of(_fullPath);
    }
  }

  ///当前级列表 = 已下钻末级的子级（未下钻时为根的第一级）
  List<RadioItem> get _currentLevel => _path.isEmpty
      ? (widget.root.children ?? const <RadioItem>[])
      : (_path.last.children ?? const <RadioItem>[]);

  void _truncate(int index) => setState(() => _path = _path.sublist(0, index));

  void _enter(RadioItem node) => setState(() => _path = [..._path, node]);

  void _confirm(RadioItem node) =>
      Navigator.of(context).pop([..._path, node]);

  void _onNodeTap(RadioItem node) {
    final hasChildren = node.children?.isNotEmpty ?? false;
    if (!hasChildren || widget.changeOnSelect) {
      // 叶子，或 changeOnSelect 下任意有子级的节点也直接确认
      _confirm(node);
      return;
    }
    _enter(node);
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final level = _currentLevel;
    return Column(
      children: [
        _buildBreadcrumb(context),
        Container(height: 1, color: theme.colors.divider),
        Expanded(
          child: level.isEmpty
              ? const DMEmpty(message: '暂无选项')
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: level.length,
                  separatorBuilder: (_, __) => Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: theme.colors.divider,
                  ),
                  itemBuilder: (ctx, index) => _buildRow(ctx, level[index]),
                ),
        ),
      ],
    );
  }

  ///顶部面包屑：「全部 / 已选各级」，点击回退到该级。
  Widget _buildBreadcrumb(BuildContext context) {
    final theme = DMThemeData.of(context);
    final crumbs = <Widget>[
      _buildCrumb(context, '全部', _path.isEmpty, () => _truncate(0)),
    ];
    for (var i = 0; i < _path.length; i++) {
      crumbs.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Icon(
            Icons.chevron_right,
            size: 12,
            color: theme.colors.placeholder,
          ),
        ),
      );
      crumbs.add(
        _buildCrumb(
          context,
          _path[i].label ?? '',
          i == _path.length - 1,
          () => _truncate(i),
        ),
      );
    }
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: crumbs,
      ),
    );
  }

  Widget _buildCrumb(
    BuildContext context,
    String label,
    bool current,
    VoidCallback onTap,
  ) {
    final theme = DMThemeData.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Text(
          label,
          style: theme.bodyStyle.copyWith(
            fontSize: 13,
            color: current ? theme.colors.brand : theme.colors.textSub,
          ),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, RadioItem node) {
    final theme = DMThemeData.of(context);
    final hasChildren = node.children?.isNotEmpty ?? false;
    // 当前级深度对应的初始已选节点（高亮回显）
    final depth = _path.length;
    final hit = depth < _fullPath.length &&
        _matchValue(_fullPath[depth].value, node.value);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onNodeTap(node),
      child: Container(
        height: theme.rowHeight * 0.9,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                node.label ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.bodyStyle.copyWith(
                  color: hit ? theme.colors.brand : theme.colors.text,
                ),
              ),
            ),
            if (hasChildren)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _enter(node),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: theme.colors.placeholder,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

///宽松匹配：value 相等或 '$value' 字符串相等。
bool _matchValue(dynamic a, dynamic b) => a == b || '$a' == '$b';
