import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';
import '../widgets/dm_check.dart';
import '../widgets/dm_empty.dart';
import '../widgets/dm_feedback.dart';
import '../widgets/dm_search_field.dart';
import 'dm_sheet.dart';

/// 多选弹层：chips 草稿 + 复选列表 + 底部计数/确定，可配全选。
///
/// 草稿集中于 [ValueNotifier]，标题右侧「全选/取消全选」与
/// 列表行共享同一数据源；超过上限时点选不生效并弹 Toast。
Future<List<RadioItem>?> showDMMultiPicker(
  BuildContext context, {
  required String title,
  required List<RadioItem> items,
  required List<RadioItem> selected,
  int? limit,
  bool searchable = true,
}) {
  final draft = ValueNotifier<List<RadioItem>>(List.of(selected));
  final canSelectAll =
      items.isNotEmpty && (limit == null || limit >= items.length);
  return showDMSheet<List<RadioItem>>(
    context,
    title: title,
    trailing: canSelectAll ? _SelectAllToggle(items: items, draft: draft) : null,
    child: _MultiPickerBody(
      items: items,
      draft: draft,
      limit: limit,
      searchable: searchable,
    ),
  );
}

/// 标题右侧「全选 / 取消全选」：有全选空间（无限额或限额覆盖全部）时显示。
class _SelectAllToggle extends StatelessWidget {
  const _SelectAllToggle({required this.items, required this.draft});

  final List<RadioItem> items;
  final ValueNotifier<List<RadioItem>> draft;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    return ListenableBuilder(
      listenable: draft,
      builder: (ctx, _) {
        final all = draft.value.length >= items.length && items.isNotEmpty;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => draft.value = all ? <RadioItem>[] : List.of(items),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              all ? '取消全选' : '全选',
              style: theme.labelStyle.copyWith(
                fontSize: 13,
                color: theme.colors.brand,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MultiPickerBody extends StatefulWidget {
  const _MultiPickerBody({
    required this.items,
    required this.draft,
    required this.limit,
    required this.searchable,
  });

  final List<RadioItem> items;
  final ValueNotifier<List<RadioItem>> draft;
  final int? limit;
  final bool searchable;

  @override
  State<_MultiPickerBody> createState() => _MultiPickerBodyState();
}

class _MultiPickerBodyState extends State<_MultiPickerBody> {
  String _query = '';

  bool _hitItem(List<RadioItem> draft, RadioItem item) {
    final value = item.value;
    return draft.any((it) => it.value == value || '${it.value}' == '$value');
  }

  ///草稿在弹层本地维护：已选再次点击移除，未选追加（遵守上限）。
  void _toggle(BuildContext context, RadioItem item) {
    final current = widget.draft.value;
    if (_hitItem(current, item)) {
      widget.draft.value = [
        for (final it in current)
          if (it.value != item.value && '${it.value}' != '${item.value}') it,
      ];
      return;
    }
    final limit = widget.limit;
    if (limit != null && current.length >= limit) {
      DMToast.show(
        context,
        DMThemeData.of(context).strings.exceedSelectLimit(limit),
      );
      return;
    }
    widget.draft.value = [...current, item];
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final showSearch = widget.searchable && widget.items.length > 8;
    return ListenableBuilder(
      listenable: widget.draft,
      builder: (context, _) {
        final draft = widget.draft.value;
        final query = _query;
        final visible = query.isEmpty
            ? widget.items
            : widget.items
                .where((it) => (it.label ?? '').contains(query))
                .toList(growable: false);
        return Column(
          children: [
            if (showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: DMSearchField(
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            if (draft.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 84),
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final it in draft) _buildChip(context, it),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: visible.isEmpty
                  ? const DMEmpty(message: '暂无选项')
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 8),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        color: theme.colors.divider,
                      ),
                      itemBuilder: (ctx, index) =>
                          _buildRow(ctx, draft, visible[index]),
                    ),
            ),
            _buildBottomBar(context, draft),
          ],
        );
      },
    );
  }

  ///已选项 chip：点击移除。
  Widget _buildChip(BuildContext context, RadioItem item) {
    final theme = DMThemeData.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _toggle(context, item),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 5, 8, 5),
        decoration: BoxDecoration(
          color: theme.colors.brandWeak,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.label ?? '',
              style: theme.bodyStyle.copyWith(
                fontSize: 12,
                color: theme.colors.brand,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.close, size: 13, color: theme.colors.brand),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    List<RadioItem> draft,
    RadioItem item,
  ) {
    final theme = DMThemeData.of(context);
    final hit = _hitItem(draft, item);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _toggle(context, item),
      child: Container(
        height: theme.rowHeight * 0.9,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                item.label ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.bodyStyle.copyWith(
                  color: hit ? theme.colors.brand : theme.colors.text,
                ),
              ),
            ),
            DMCheckMark(selected: hit),
          ],
        ),
      ),
    );
  }

  ///底部操作行：已选计数（caption）+ 确定按钮。
  Widget _buildBottomBar(BuildContext context, List<RadioItem> draft) {
    final theme = DMThemeData.of(context);
    final limit = widget.limit;
    final countText = limit != null
        ? '已选 ${draft.length}/$limit'
        : '已选 ${draft.length}';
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
            onPressed: () => Navigator.of(context).pop(List.of(draft)),
          ),
        ],
      ),
    );
  }
}
