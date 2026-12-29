import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../popups/dm_sheet.dart';
import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';
import '../widgets/dm_check.dart';
import '../widgets/dm_empty.dart';
import '../widgets/dm_row.dart';
import '../widgets/dm_search_field.dart';

/// 穿梭选择字段（Transfer）：移动端改为「待选 / 已选」Tab 两段式弹层。
///
/// 避免双列在窄屏挤压：单屏两个分段切换，勾选即搬运。
/// 值语义与多选一致（默认 List<dynamic>，[joinSavedValue] 为 true 时逗号串）。
class DMTransferField extends StatelessWidget {
  const DMTransferField({
    super.key,
    required this.formItem,
    this.joinSavedValue = false,
  });

  final FormItem formItem;

  ///是否以逗号拼接字符串保存（对齐 2.x）
  final bool joinSavedValue;

  List<dynamic>? _splitSaved(dynamic saved) {
    if (saved == null) {
      return null;
    }
    if (saved is List) {
      return saved;
    }
    if (saved is String && saved.isNotEmpty) {
      return saved.split(',');
    }
    return null;
  }

  Future<void> _pick(BuildContext context,
      DFormFieldBinding<List<dynamic>> binding) async {
    final options =
        await formItem.optionsLoader() ?? const <RadioItem>[];
    if (options.isEmpty || !context.mounted) {
      return;
    }
    final initial = binding.value ?? const [];
    final preselect = options
        .where((o) => initial.any((v) => '${o.value}' == '$v'))
        .toList();
    final result = await showDMTransferPicker(
      context,
      title: formItem.titleWithoutColon,
      items: options,
      selected: preselect,
    );
    if (result != null) {
      binding.didChange([for (final item in result) item.value]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<List<dynamic>>(
      formItem: formItem,
      config: DFormFieldConfig<List<dynamic>>(
        saveTransform: (values) => joinSavedValue
            ? (values == null || values.isEmpty
                ? null
                : values.map((e) => '$e').join(','))
            : values,
        parseTransform: _splitSaved,
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final title = formItem.titleWithoutColon;
        final values = binding.value;
        final hasValue = values != null && values.isNotEmpty;
        final labels = [
          if (hasValue)
            for (final v in values)
              formItem.options
                  ?.firstWhere((o) => '${o.value}' == '$v',
                      orElse: () => RadioItem(label: '$v', value: v))
                  .label ??
                  '$v',
        ];
        return DMRow(
          title: title,
          required: formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          readOnly: !binding.editable,
          onTap: binding.editable ? () => _pick(context, binding) : null,
          trailing: binding.editable
              ? const DMRowArrow()
              : const SizedBox.shrink(),
          child: Text(
            hasValue ? labels.join('、') : theme.strings.pleaseSelect(title),
            style: hasValue ? theme.bodyStyle : theme.hintStyle,
          ),
        );
      },
    );
  }
}

/// 「待选 / 已选」两段式穿梭弹层：确定回传全量已选列表。
Future<List<RadioItem>?> showDMTransferPicker(
  BuildContext context, {
  required String title,
  required List<RadioItem> items,
  required List<RadioItem> selected,
  bool searchable = true,
}) {
  return showDMSheet<List<RadioItem>>(
    context,
    title: title,
    heightFactor: 0.7,
    child: _TransferSheet(items: items, initialSelected: selected),
  );
}

class _TransferSheet extends StatefulWidget {
  const _TransferSheet({required this.items, required this.initialSelected});

  final List<RadioItem> items;
  final List<RadioItem> initialSelected;

  @override
  State<_TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends State<_TransferSheet> {
  late final Set<dynamic> _chosen =
      widget.initialSelected.map((e) => e.value).toSet();
  int _tab = 0;
  String _keyword = '';

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final all = widget.items;
    final chosenItems = all.where((o) => _chosen.contains(o.value)).toList();
    final pending = all.where((o) => !_chosen.contains(o.value)).toList();
    final list = _tab == 0 ? pending : chosenItems;
    final filtered = _keyword.isEmpty
        ? list
        : list.where((o) => '${o.label}'.contains(_keyword)).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: SizedBox(
            height: 34,
            child: Row(
              children: [
                Expanded(
                  child: _SegmentButton(
                    label: '待选（${pending.length}）',
                    active: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SegmentButton(
                    label: '已选（${chosenItems.length}）',
                    active: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.items.length > 8)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
            child: DMSearchField(
              hint: '搜索',
              onChanged: (k) => setState(() => _keyword = k),
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? const DMEmpty(message: '暂无数据')
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final item = filtered[i];
                    final picked = _chosen.contains(item.value);
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() {
                        picked
                            ? _chosen.remove(item.value)
                            : _chosen.add(item.value);
                      }),
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: colors.divider),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.label}',
                                style: theme.bodyStyle.copyWith(
                                  color: picked ? colors.brand : colors.text,
                                  fontWeight:
                                      picked ? FontWeight.w600 : null,
                                ),
                              ),
                            ),
                            DMCheckMark(selected: picked),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        Container(height: 1, color: colors.divider),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Row(
            children: [
              Expanded(
                child: Text('已选 ${_chosen.length} 项',
                    style: theme.captionStyle),
              ),
              DMButton(
                label: theme.strings.confirm,
                minWidth: 96,
                expand: false,
                onPressed: () => Navigator.of(context).pop(
                  all.where((o) => _chosen.contains(o.value)).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? colors.brandWeak : colors.surfaceAlt,
          borderRadius: BorderRadius.circular(theme.radiusControl),
        ),
        child: Text(
          label,
          style: theme.bodyStyle.copyWith(
            fontSize: 13,
            color: active ? colors.brand : colors.textSub,
            fontWeight: active ? FontWeight.w600 : null,
          ),
        ),
      ),
    );
  }
}
