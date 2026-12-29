import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../popups/dm_sheet.dart';
import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';
import '../widgets/dm_check.dart';
import '../widgets/dm_empty.dart';
import '../widgets/dm_row.dart';
import '../widgets/dm_search_field.dart';

/// 列表选择字段（SelectTable）：两行式列表单选/多选。
///
/// 移动端不做宽表，折成「主标题 + 副信息」两行列表；
/// 副信息取选项 children 首项 label（可选），无则隐藏。
/// multiple 读 `x-component-props.multiple`；多选保存 List，单选保存 value。
class DMListSelectField extends StatelessWidget {
  const DMListSelectField({super.key, required this.formItem});

  final FormItem formItem;

  bool get _multiple =>
      formItem.componentProps?[ComponentProps.multiple] == true;

  RadioItem? _parseSingle(dynamic saved) {
    if (saved == null || (saved is String && saved.isEmpty)) {
      return null;
    }
    for (final option in formItem.options ?? const <RadioItem>[]) {
      if (option.value == saved || '${option.value}' == '$saved') {
        return option;
      }
    }
    return RadioItem(label: '$saved', value: saved);
  }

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

  Future<void> _openSingle(
      BuildContext context, DFormFieldBinding<RadioItem> binding) async {
    final options = await formItem.optionsLoader() ?? const <RadioItem>[];
    if (options.isEmpty || !context.mounted) {
      return;
    }
    final picked = await showDMSheet<List<RadioItem>>(
      context,
      title: formItem.titleWithoutColon,
      heightFactor: 0.7,
      child: _ListSheet(
        items: options,
        multiple: false,
        selectedValues: [
          if (binding.value != null) '${binding.value!.value}',
        ],
      ),
    );
    if (picked != null && picked.isNotEmpty) {
      binding.didChange(picked.first);
    }
  }

  Future<void> _openMulti(BuildContext context,
      DFormFieldBinding<List<dynamic>> binding) async {
    final options = await formItem.optionsLoader() ?? const <RadioItem>[];
    if (options.isEmpty || !context.mounted) {
      return;
    }
    final picked = await showDMSheet<List<RadioItem>>(
      context,
      title: formItem.titleWithoutColon,
      heightFactor: 0.75,
      child: _ListSheet(
        items: options,
        multiple: true,
        selectedValues: [
          for (final v in binding.value ?? const []) '$v',
        ],
      ),
    );
    if (picked != null) {
      binding.didChange([for (final item in picked) item.value]);
    }
  }

  String _labels(List<dynamic> values) {
    return values
        .map((v) =>
            formItem.options
                ?.firstWhere((o) => '${o.value}' == '$v',
                    orElse: () => RadioItem(label: '$v', value: v))
                .label ??
            '$v')
        .join('、');
  }

  @override
  Widget build(BuildContext context) {
    if (_multiple) {
      return DFormFieldHost<List<dynamic>>(
        formItem: formItem,
        config: DFormFieldConfig<List<dynamic>>(parseTransform: _splitSaved),
        builder: (ctx, binding) {
          final theme = DMThemeData.of(ctx);
          final title = formItem.titleWithoutColon;
          final values = binding.value;
          final has = values != null && values.isNotEmpty;
          return DMRow(
            title: title,
            required: formItem.require,
            errorText: binding.errorText,
            warningText: binding.warningText,
            readOnly: !binding.editable,
            onTap: binding.editable ? () => _openMulti(ctx, binding) : null,
            trailing: binding.editable
                ? const DMRowArrow()
                : const SizedBox.shrink(),
            child: Text(
              has ? _labels(values) : theme.strings.pleaseSelect(title),
              style: has ? theme.bodyStyle : theme.hintStyle,
            ),
          );
        },
      );
    }
    return DFormFieldHost<RadioItem>(
      formItem: formItem,
      config: DFormFieldConfig<RadioItem>(
        saveTransform: (item) => item?.value,
        parseTransform: _parseSingle,
        displayTransform: (item) => item?.label ?? '',
      ),
      builder: (ctx, binding) {
        final theme = DMThemeData.of(ctx);
        final title = formItem.titleWithoutColon;
        final empty = binding.value == null;
        return DMRow(
          title: title,
          required: formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          readOnly: !binding.editable,
          onTap: binding.editable ? () => _openSingle(ctx, binding) : null,
          trailing:
              binding.editable ? const DMRowArrow() : const SizedBox.shrink(),
          child: Text(
            empty ? theme.strings.pleaseSelect(title) : binding.displayText,
            style: empty ? theme.hintStyle : theme.bodyStyle,
          ),
        );
      },
    );
  }
}

/// 两行式选项列表：主标题 + 副信息（children 首项 label）。
class _ListSheet extends StatefulWidget {
  const _ListSheet({
    required this.items,
    required this.multiple,
    required this.selectedValues,
  });

  final List<RadioItem> items;
  final bool multiple;
  final List<String> selectedValues;

  @override
  State<_ListSheet> createState() => _ListSheetState();
}

class _ListSheetState extends State<_ListSheet> {
  late final Set<String> _chosen = widget.selectedValues.toSet();
  String _keyword = '';

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final filtered = _keyword.isEmpty
        ? widget.items
        : widget.items.where((o) => '${o.label}'.contains(_keyword)).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: DMSearchField(
            hint: '搜索',
            onChanged: (k) => setState(() => _keyword = k),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const DMEmpty(message: '无匹配结果')
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final item = filtered[i];
                    final key = '${item.value}';
                    final picked = _chosen.contains(key);
                    final sub = (item.children?.isNotEmpty ?? false)
                        ? '${item.children!.first.label}'
                        : null;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (widget.multiple) {
                          setState(() {
                            picked ? _chosen.remove(key) : _chosen.add(key);
                          });
                        } else {
                          Navigator.of(context).pop([item]);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: colors.divider),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item.label}',
                                    style: theme.bodyStyle.copyWith(
                                      color: picked ? colors.brand : colors.text,
                                      fontWeight: picked
                                          ? FontWeight.w600
                                          : null,
                                    ),
                                  ),
                                  if (sub != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(sub, style: theme.captionStyle),
                                    ),
                                ],
                              ),
                            ),
                            if (widget.multiple)
                              DMCheckMark(selected: picked)
                            else if (picked)
                              Icon(Icons.check,
                                  size: 18, color: colors.brand),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (widget.multiple)
          Container(
            height: 1,
            color: colors.divider,
          ),
        if (widget.multiple)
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
                    widget.items
                        .where((o) => _chosen.contains('${o.value}'))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
