import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_check.dart';
import '../widgets/dm_empty.dart';
import '../widgets/dm_search_field.dart';
import 'dm_sheet.dart';

/// 单选弹层：搜索过滤 + 选项列表，点选即返回所选项。
///
/// 选项数 > 8 且允许搜索时才显示搜索框；
/// 选项为空（或搜索无结果）时显示空态。
Future<RadioItem?> showDMSinglePicker(
  BuildContext context, {
  required String title,
  required List<RadioItem> items,
  RadioItem? selected,
  bool searchable = true,
}) {
  return showDMSheet<RadioItem>(
    context,
    title: title,
    child: _SinglePickerBody(
      items: items,
      selected: selected,
      searchable: searchable,
    ),
  );
}

class _SinglePickerBody extends StatefulWidget {
  const _SinglePickerBody({
    required this.items,
    required this.selected,
    required this.searchable,
  });

  final List<RadioItem> items;
  final RadioItem? selected;
  final bool searchable;

  @override
  State<_SinglePickerBody> createState() => _SinglePickerBodyState();
}

class _SinglePickerBodyState extends State<_SinglePickerBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final showSearch = widget.searchable && widget.items.length > 8;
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
                  itemBuilder: (ctx, index) => _buildRow(ctx, visible[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, RadioItem item) {
    final theme = DMThemeData.of(context);
    final hit = _hitItem(widget.selected, item);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(item),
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
            DMRadioMark(selected: hit),
          ],
        ),
      ),
    );
  }
}

///宽松匹配：value 相等或 '$value' 字符串相等。
bool _hitItem(RadioItem? selected, RadioItem item) {
  final value = selected?.value;
  if (value == null) {
    return false;
  }
  return value == item.value || '$value' == '${item.value}';
}
