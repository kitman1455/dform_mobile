import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';
import '../widgets/dm_check.dart';
import '../widgets/dm_empty.dart';
import '../widgets/dm_feedback.dart';
import '../widgets/dm_search_field.dart';
import 'dm_sheet.dart';

/// 树选择弹层：缩进树 + 展开/收起 + 搜索过滤。
///
/// * 多选：复选模式，父子联动（勾父全选子孙；子孙部分勾选父半选），
///   值为叶子勾选集，底部含「已选 N/M」与确定按钮；
/// * 单选：点任意节点即返回该节点。
///
/// 搜索命中时只展示命中子树（命中祖先自动展开，命中文字高亮）。
Future<T?> showDMTreePicker<T>(
  BuildContext context, {
  required String title,
  required List<RadioItem> roots,
  RadioItem? selected,
  List<RadioItem>? selectedLeaves,
  bool multiple = false,
  int? limit,
}) {
  return showDMSheet<T>(
    context,
    title: title,
    child: _TreePickerBody<T>(
      roots: roots,
      selected: selected,
      selectedLeaves: selectedLeaves,
      multiple: multiple,
      limit: limit,
    ),
  );
}

/// 树节点视图：渲染深度、命中标记与子级是否可见（箭头旋转用）。
class _TreeViewNode {
  const _TreeViewNode(this.item, this.depth, this.hit, this.childrenShown);

  final RadioItem item;
  final int depth;

  ///label 是否命中搜索词（高亮用）
  final bool hit;

  ///子级是否正在展示（箭头旋转 90°）
  final bool childrenShown;
}

class _TreePickerBody<T> extends StatefulWidget {
  const _TreePickerBody({
    required this.roots,
    required this.selected,
    required this.selectedLeaves,
    required this.multiple,
    required this.limit,
  });

  final List<RadioItem> roots;
  final RadioItem? selected;
  final List<RadioItem>? selectedLeaves;
  final bool multiple;
  final int? limit;

  @override
  State<_TreePickerBody<T>> createState() => _TreePickerBodyState<T>();
}

class _TreePickerBodyState<T> extends State<_TreePickerBody<T>> {
  final Set<RadioItem> _expanded = {};
  final Set<RadioItem> _selectedLeaves = {};
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedLeaves.addAll(widget.selectedLeaves ?? const <RadioItem>[]);
  }

  bool get _multiple => widget.multiple;

  bool _hasChildren(RadioItem node) => node.children?.isNotEmpty ?? false;

  bool _isLeaf(RadioItem node) => !_hasChildren(node);

  ///节点下全部叶子（深度优先）。
  List<RadioItem> _leavesUnder(RadioItem node) {
    if (_isLeaf(node)) {
      return [node];
    }
    final out = <RadioItem>[];
    for (final child in node.children!) {
      out.addAll(_leavesUnder(child));
    }
    return out;
  }

  ///多选模式下节点的三态：全选 / 半选（子孙部分勾选）/ 未选。
  ({bool checked, bool half}) _checkState(RadioItem node) {
    if (_isLeaf(node)) {
      return (checked: _selectedLeaves.contains(node), half: false);
    }
    var total = 0;
    var hit = 0;
    for (final leaf in _leavesUnder(node)) {
      total++;
      if (_selectedLeaves.contains(leaf)) {
        hit++;
      }
    }
    return (checked: total > 0 && hit == total, half: hit > 0 && hit < total);
  }

  ///父子联动：勾父全选子孙，再点取消全部子孙；遵守数量上限。
  void _toggleNode(BuildContext context, RadioItem node) {
    final leaves = _leavesUnder(node);
    final allSelected =
        leaves.isNotEmpty && leaves.every((l) => _selectedLeaves.contains(l));
    if (!allSelected) {
      final limit = widget.limit;
      final pending =
          leaves.where((l) => !_selectedLeaves.contains(l)).length;
      if (limit != null && _selectedLeaves.length + pending > limit) {
        DMToast.show(
          context,
          DMThemeData.of(context).strings.exceedSelectLimit(limit),
        );
        return;
      }
    }
    setState(() {
      if (allSelected) {
        _selectedLeaves.removeAll(leaves);
      } else {
        _selectedLeaves.addAll(leaves);
      }
    });
  }

  void _toggleExpand(RadioItem node) {
    setState(() {
      if (_expanded.add(node)) {
        return;
      }
      _expanded.remove(node);
    });
  }

  ///当前可见节点列表：无搜索词时按展开态；有搜索词时只保留命中子树。
  List<_TreeViewNode> _buildViews() {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      final out = <_TreeViewNode>[];
      void walk(List<RadioItem> nodes, int depth) {
        for (final node in nodes) {
          final expanded = _expanded.contains(node);
          out.add(_TreeViewNode(node, depth, false, expanded));
          if (expanded && _hasChildren(node)) {
            walk(node.children!, depth + 1);
          }
        }
      }

      walk(widget.roots, 0);
      return out;
    }
    final out = <_TreeViewNode>[];
    bool labelHit(RadioItem node) =>
        (node.label ?? '').toLowerCase().contains(query);

    void expandAll(List<RadioItem> nodes, int depth) {
      for (final node in nodes) {
        out.add(
          _TreeViewNode(node, depth, labelHit(node), _hasChildren(node)),
        );
        expandAll(node.children ?? const <RadioItem>[], depth + 1);
      }
    }

    void filter(List<RadioItem> nodes, int depth) {
      for (final node in nodes) {
        if (labelHit(node)) {
          // 命中节点：整棵子树展示
          out.add(_TreeViewNode(node, depth, true, _hasChildren(node)));
          expandAll(node.children ?? const <RadioItem>[], depth + 1);
        } else {
          final before = out.length;
          filter(node.children ?? const <RadioItem>[], depth + 1);
          if (out.length > before) {
            // 未命中但子孙命中：作为祖先保留并展开
            out.insert(before, _TreeViewNode(node, depth, false, true));
          }
        }
      }
    }

    filter(widget.roots, 0);
    return out;
  }

  List<RadioItem> _orderedSelection() {
    final out = <RadioItem>[];
    void walk(List<RadioItem> nodes) {
      for (final node in nodes) {
        if (_isLeaf(node)) {
          if (_selectedLeaves.contains(node)) {
            out.add(node);
          }
        } else {
          walk(node.children!);
        }
      }
    }

    walk(widget.roots);
    return out;
  }

  void _onRowTap(BuildContext context, RadioItem node) {
    if (_multiple) {
      _toggleNode(context, node);
      return;
    }
    Navigator.of(context).pop(node as T);
  }

  @override
  Widget build(BuildContext context) {
    final views = _buildViews();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: DMSearchField(
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: views.isEmpty
              ? const DMEmpty(message: '暂无选项')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: views.length,
                  itemBuilder: (ctx, index) => _buildRow(ctx, views[index]),
                ),
        ),
        if (_multiple) _buildBottomBar(context),
      ],
    );
  }

  Widget _buildRow(BuildContext context, _TreeViewNode view) {
    final theme = DMThemeData.of(context);
    final node = view.item;
    final hasChildren = _hasChildren(node);
    final Widget mark;
    if (_multiple) {
      final state = _checkState(node);
      mark = DMCheckMark(selected: state.checked, half: state.half);
    } else {
      final value = widget.selected?.value;
      final hit =
          value != null && (value == node.value || '$value' == '${node.value}');
      mark = DMRadioMark(selected: hit);
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onRowTap(context, node),
      child: Container(
        height: theme.rowHeight * 0.85,
        padding: EdgeInsets.only(left: 16 + view.depth * 20.0, right: 16),
        child: Row(
          children: [
            mark,
            const SizedBox(width: 8),
            SizedBox(
              width: 18,
              child: hasChildren
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _query.trim().isEmpty
                          ? () => _toggleExpand(node)
                          : null,
                      child: AnimatedRotation(
                        turns: view.childrenShown ? 0.25 : 0,
                        duration: const Duration(milliseconds: 150),
                        child: Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: theme.colors.placeholder,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(width: 4),
            Expanded(child: _buildLabel(theme, node.label ?? '', view.hit)),
            if (hasChildren)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text('${node.children!.length}', style: theme.captionStyle),
              ),
          ],
        ),
      ),
    );
  }

  ///label 渲染：命中搜索词的片段以品牌色高亮。
  Widget _buildLabel(DMThemeData theme, String label, bool hitWhole) {
    final query = _query.trim();
    final index = hitWhole && query.isNotEmpty
        ? label.toLowerCase().indexOf(query.toLowerCase())
        : -1;
    if (index < 0) {
      return Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.bodyStyle,
      );
    }
    return Text.rich(
      TextSpan(
        style: theme.bodyStyle,
        children: [
          if (index > 0) TextSpan(text: label.substring(0, index)),
          TextSpan(
            text: label.substring(index, index + query.length),
            style: TextStyle(color: theme.colors.brand),
          ),
          TextSpan(text: label.substring(index + query.length)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  ///底部操作行（多选）：已选计数 + 确定按钮。
  Widget _buildBottomBar(BuildContext context) {
    final theme = DMThemeData.of(context);
    final limit = widget.limit;
    final count = _orderedSelection().length;
    final countText =
        limit != null ? '已选 $count/$limit' : '已选 $count';
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colors.divider, width: 1),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          Expanded(child: Text(countText, style: theme.captionStyle)),
          const SizedBox(width: 12),
          DMButton(
            label: theme.strings.confirm,
            expand: false,
            minWidth: 96,
            onPressed: () =>
                Navigator.of(context).pop(_orderedSelection() as T),
          ),
        ],
      ),
    );
  }
}
