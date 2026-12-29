import 'dart:convert';

import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../popups/dm_cascade_picker.dart';
import '../popups/dm_multi_picker.dart';
import '../popups/dm_single_picker.dart';
import '../popups/dm_tree_picker.dart';
import '../theme/dm_theme.dart';
import '../widgets/dm_check.dart';
import '../widgets/dm_feedback.dart';
import '../widgets/dm_row.dart';

/// 单选字段（Select）。
///
/// 绑定值为 [RadioItem]，保存值为选项 value；
/// 解析宽松匹配（value 相等或字符串相等），未命中保留原值避免数据丢失。
class DMSingleSelectField extends StatelessWidget {
  const DMSingleSelectField({super.key, required this.formItem});

  final FormItem formItem;

  RadioItem? _parseSaved(dynamic saved) {
    if (saved == null || (saved is String && saved.isEmpty)) {
      return null;
    }
    for (final option in formItem.options ?? const <RadioItem>[]) {
      if (_matchValue(option.value, saved)) {
        return option;
      }
    }
    // 选项集中无匹配时保留原值，避免数据丢失
    return RadioItem(label: '$saved', value: saved);
  }

  ///打开单选弹层：点选即回写绑定值。
  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<RadioItem> binding,
  ) async {
    final options = await formItem.optionsLoader();
    if (options == null || options.isEmpty || !context.mounted) {
      return;
    }
    final picked = await showDMSinglePicker(
      context,
      title: formItem.titleWithoutColon,
      items: options,
      selected: binding.value,
    );
    if (picked != null) {
      binding.didChange(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _selectRow<RadioItem>(
      formItem: formItem,
      config: DFormFieldConfig<RadioItem>(
        saveTransform: (item) => item?.value,
        parseTransform: _parseSaved,
        displayTransform: (item) => item?.label ?? '',
      ),
      onPick: _pick,
    );
  }
}

/// 多选字段（Select multiple / Checkbox.Group）。
///
/// [joinSavedValue] 为 true 时保存为逗号拼接字符串（2.x Select 多选协议），
/// 默认保存 List<dynamic>（Checkbox.Group 协议）；
/// 数量上限读取 `x-component-props` 的 `multiple-limit` / `limitCount`。
class DMMultiSelectField extends StatelessWidget {
  const DMMultiSelectField({
    super.key,
    required this.formItem,
    this.joinSavedValue = false,
  });

  final FormItem formItem;

  ///是否以逗号拼接字符串保存（2.x Select 多选协议）
  final bool joinSavedValue;

  ///打开多选弹层：确定后回写叶子集合（空集合按清空处理）。
  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<List<RadioItem>> binding,
  ) async {
    final options = await formItem.optionsLoader();
    if (options == null || options.isEmpty || !context.mounted) {
      return;
    }
    final picked = await showDMMultiPicker(
      context,
      title: formItem.titleWithoutColon,
      items: options,
      selected: binding.value ?? const <RadioItem>[],
      limit: _selectLimit(formItem),
    );
    if (picked != null) {
      binding.didChange(picked.isEmpty ? null : picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _selectRow<List<RadioItem>>(
      formItem: formItem,
      config: DFormFieldConfig<List<RadioItem>>(
        saveTransform: (items) => _multiSave(items, joinSavedValue),
        parseTransform: (saved) => _multiParseSaved(formItem, saved),
        displayTransform: _multiDisplay,
      ),
      onPick: _pick,
    );
  }
}

/// 单选组字段（Radio.Group）：选项数 ≤5 行内纵向列表，>5 退化为单选弹层。
class DMRadioGroupField extends StatelessWidget {
  const DMRadioGroupField({super.key, required this.formItem});

  final FormItem formItem;

  ///行内展示的选项数上限
  static const int _inlineMax = 5;

  @override
  Widget build(BuildContext context) {
    final options = formItem.options ?? const <RadioItem>[];
    if (options.length > _inlineMax) {
      // 选项过多时退化为单选弹层（复用其打开逻辑）
      return DMSingleSelectField(formItem: formItem);
    }
    return DFormFieldHost<RadioItem>(
      formItem: formItem,
      config: DFormFieldConfig<RadioItem>(
        saveTransform: (item) => item?.value,
        parseTransform: (saved) => _singleParseSaved(formItem, saved),
        displayTransform: (item) => item?.label ?? '',
      ),
      builder: (context, binding) {
        return DMRow(
          title: formItem.titleWithoutColon,
          required: formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          readOnly: !binding.editable,
          vertical: true,
          showDivider: false,
          child: _DMOptionChips(
            options: options,
            editable: binding.editable,
            isSelected: (o) => _matchItem(binding.value, o),
            onPick: binding.editable ? binding.didChange : null,
          ),
        );
      },
    );
  }
}

/// 复选组字段（Checkbox.Group）：选项数 ≤6 行内列表，>6 打开多选弹层。
class DMCheckboxGroupField extends StatelessWidget {
  const DMCheckboxGroupField({
    super.key,
    required this.formItem,
    this.joinSavedValue = false,
  });

  final FormItem formItem;

  ///是否以逗号拼接字符串保存（对齐 [DMMultiSelectField]）
  final bool joinSavedValue;

  ///行内展示的选项数上限
  static const int _inlineMax = 6;

  @override
  Widget build(BuildContext context) {
    final options = formItem.options ?? const <RadioItem>[];
    if (options.length > _inlineMax) {
      return DMMultiSelectField(
        formItem: formItem,
        joinSavedValue: joinSavedValue,
      );
    }
    return DFormFieldHost<List<RadioItem>>(
      formItem: formItem,
      config: DFormFieldConfig<List<RadioItem>>(
        saveTransform: (items) => _multiSave(items, joinSavedValue),
        parseTransform: (saved) => _multiParseSaved(formItem, saved),
        displayTransform: _multiDisplay,
      ),
      builder: (context, binding) {
        final selected = binding.value ?? const <RadioItem>[];
        return DMRow(
          title: formItem.titleWithoutColon,
          required: formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          readOnly: !binding.editable,
          vertical: true,
          showDivider: false,
          child: _DMOptionChips(
            options: options,
            editable: binding.editable,
            isSelected: (o) => _matchItemToList(selected, o),
            onPick: binding.editable
                ? (o) => _toggleInlineList(
                      context,
                      formItem: formItem,
                      selected: selected,
                      item: o,
                      onApply: (next) =>
                          binding.didChange(next.isEmpty ? null : next),
                    )
                : null,
            markBuilder: (sel) => DMCheckMark(selected: sel),
          ),
        );
      },
    );
  }
}

/// 级联选择字段（Cascader）：选项为 [RadioItem] 树。
///
/// 绑定值为最终选中节点（级路径最后一项），保存值为 value；
/// 展示为路径 label 以 ' / ' 拼接；解析按 value 深度优先宽松匹配。
/// `changeOnSelect` 为 true 时任意级可选。
class DMCascaderField extends StatelessWidget {
  const DMCascaderField({super.key, required this.formItem});

  final FormItem formItem;

  bool get _changeOnSelect =>
      formItem.componentProps?['changeOnSelect'] == true;

  RadioItem? _parseSaved(dynamic saved) {
    if (saved == null || (saved is String && saved.isEmpty)) {
      return null;
    }
    for (final root in formItem.options ?? const <RadioItem>[]) {
      final node = _findNodeUnder(root, saved);
      if (node != null) {
        return node;
      }
    }
    return RadioItem(label: '$saved', value: saved);
  }

  ///深度优先查找节点（含自身，宽松字符串匹配）。
  static RadioItem? _findNodeUnder(RadioItem node, dynamic value) {
    if (_matchValue(node.value, value)) {
      return node;
    }
    for (final child in node.children ?? const <RadioItem>[]) {
      final hit = _findNodeUnder(child, value);
      if (hit != null) {
        return hit;
      }
    }
    return null;
  }

  ///按 value 在树中查路径（深度优先），返回根到该节点的路径。
  static List<RadioItem> _pathOfValue(
    List<RadioItem> nodes,
    dynamic value,
  ) {
    for (final node in nodes) {
      if (_matchValue(node.value, value)) {
        return [node];
      }
      final sub = _pathOfValue(node.children ?? const <RadioItem>[], value);
      if (sub.isNotEmpty) {
        return [node, ...sub];
      }
    }
    return const <RadioItem>[];
  }

  String _display(RadioItem? item) {
    if (item == null) {
      return '';
    }
    final path = _pathOfValue(formItem.options ?? const <RadioItem>[], item.value);
    if (path.isEmpty) {
      // 树中未命中（保存值脱离选项集）时退化为单 label 展示
      return item.label ?? '';
    }
    return path.map((node) => node.label ?? '').join(' / ');
  }

  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<RadioItem> binding,
  ) async {
    final options = await formItem.optionsLoader();
    if (options == null || options.isEmpty || !context.mounted) {
      return;
    }
    // 弹层协议以单个根承载，字段侧把第一级选项挂到合成根下
    final root = RadioItem(label: '', value: null, children: options);
    final current = binding.value;
    final path = current == null
        ? const <RadioItem>[]
        : _pathOfValue(options, current.value);
    final result = await showDMCascadePicker(
      context,
      title: formItem.titleWithoutColon,
      root: root,
      path: path,
      changeOnSelect: _changeOnSelect,
    );
    if (result != null && result.isNotEmpty) {
      binding.didChange(result.last);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _selectRow<RadioItem>(
      formItem: formItem,
      config: DFormFieldConfig<RadioItem>(
        saveTransform: (item) => item?.value,
        parseTransform: _parseSaved,
        displayTransform: _display,
      ),
      onPick: _pick,
    );
  }
}

/// 树选择字段（TreeSelect）：选项为 [RadioItem] 树。
///
/// * 单选（默认）：值语义同单选，可选中任意节点；
/// * 多选（`multiple` / `checkable`）：值为叶子勾选集，父子联动、半选。
class DMTreeSelectField extends StatelessWidget {
  const DMTreeSelectField({super.key, required this.formItem});

  final FormItem formItem;

  bool get _multiple {
    final props = formItem.componentProps;
    return props?[ComponentProps.multiple] == true ||
        props?['checkable'] == true;
  }

  @override
  Widget build(BuildContext context) {
    if (_multiple) {
      return _buildMultiple();
    }
    return _buildSingle();
  }

  ///单选：任意节点可直接确认。
  Widget _buildSingle() {
    return _selectRow<RadioItem>(
      formItem: formItem,
      config: DFormFieldConfig<RadioItem>(
        saveTransform: (item) => item?.value,
        parseTransform: (saved) => _treeSingleParse(formItem, saved),
        displayTransform: (item) => item?.label ?? '',
      ),
      onPick: (context, binding) async {
        final options = await formItem.optionsLoader();
        if (options == null || options.isEmpty || !context.mounted) {
          return;
        }
        final picked = await showDMTreePicker<RadioItem>(
          context,
          title: formItem.titleWithoutColon,
          roots: options,
          selected: binding.value,
        );
        if (picked != null) {
          binding.didChange(picked);
        }
      },
    );
  }

  ///多选：值为叶子勾选集（父节点值解析为全部叶子，父子联动）。
  Widget _buildMultiple() {
    return _selectRow<List<RadioItem>>(
      formItem: formItem,
      config: DFormFieldConfig<List<RadioItem>>(
        saveTransform: (items) =>
            items?.map((it) => it.value).toList(),
        parseTransform: (saved) => _treeMultiParse(formItem, saved),
        displayTransform: _multiDisplay,
      ),
      onPick: (context, binding) async {
        final options = await formItem.optionsLoader();
        if (options == null || options.isEmpty || !context.mounted) {
          return;
        }
        final picked = await showDMTreePicker<List<RadioItem>>(
          context,
          title: formItem.titleWithoutColon,
          roots: options,
          selectedLeaves: binding.value,
          multiple: true,
          limit: _selectLimit(formItem),
        );
        if (picked != null) {
          binding.didChange(picked.isEmpty ? null : picked);
        }
      },
    );
  }
}

// ---------------- 弹层式选择行（单选 / 多选 / 级联公用骨架） ----------------

///弹打开型字段公用行：DMRow + 选中文案 + 箭头，[onPick] 由字段实现。
Widget _selectRow<T>({
  required FormItem formItem,
  required DFormFieldConfig<T> config,
  required Future<void> Function(BuildContext, DFormFieldBinding<T>) onPick,
}) {
  return DFormFieldHost<T>(
    formItem: formItem,
    config: config,
    builder: (context, binding) {
      final theme = DMThemeData.of(context);
      return DMRow(
        title: formItem.titleWithoutColon,
        required: formItem.require,
        errorText: binding.errorText,
        warningText: binding.warningText,
        readOnly: !binding.editable,
        onTap: binding.editable ? () => onPick(context, binding) : null,
        trailing: binding.editable ? const DMRowArrow() : null,
        child: _DMSelectText(
          text: binding.displayText,
          editable: binding.editable,
          hint: theme.strings.pleaseSelect(formItem.titleWithoutColon),
        ),
      );
    },
  );
}

// ---------------- 值解析与转换工具 ----------------

///宽松匹配：value 相等或 '$value' 字符串相等。
bool _matchValue(dynamic a, dynamic b) => a == b || '$a' == '$b';

bool _matchItem(RadioItem? selected, RadioItem item) =>
    selected != null && _matchValue(selected.value, item.value);

bool _matchItemToList(List<RadioItem> selected, RadioItem item) =>
    selected.any((it) => _matchValue(it.value, item.value));

///多选限额：`multiple-limit` / `limitCount`（正整数才生效）。
int? _selectLimit(FormItem formItem) {
  final props = formItem.componentProps;
  final limit = props?[ComponentProps.multipleLimit] ??
      props?[ComponentProps.limitCount];
  return limit is int && limit > 0 ? limit : null;
}

///单选解析：选项集宽松匹配，未命中保留原值。
RadioItem? _singleParseSaved(FormItem formItem, dynamic saved) {
  if (saved == null || (saved is String && saved.isEmpty)) {
    return null;
  }
  for (final option in formItem.options ?? const <RadioItem>[]) {
    if (_matchValue(option.value, saved)) {
      return option;
    }
  }
  return RadioItem(label: '$saved', value: saved);
}

dynamic _multiSave(List<RadioItem>? items, bool joinSavedValue) {
  final values = items?.map((it) => it.value).toList();
  if (values == null) {
    return null;
  }
  return joinSavedValue ? values.join(',') : values;
}

///兼容 JSON 数组串与逗号串两种历史写法。
List<dynamic>? _splitMultiSaved(dynamic saved) {
  if (saved == null) {
    return null;
  }
  if (saved is List) {
    return saved;
  }
  if (saved is String) {
    if (saved.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(saved);
      if (decoded is List) {
        return decoded;
      }
    } catch (_) {
      // 非 JSON，按逗号拆分
    }
    return saved
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return null;
}

List<RadioItem>? _multiParseSaved(FormItem formItem, dynamic saved) {
  final values = _splitMultiSaved(saved);
  if (values == null || values.isEmpty) {
    return null;
  }
  final options = formItem.options ?? const <RadioItem>[];
  final result = <RadioItem>[];
  for (final value in values) {
    RadioItem? match;
    for (final option in options) {
      if (_matchValue(option.value, value)) {
        match = option;
        break;
      }
    }
    result.add(match ?? RadioItem(label: '$value', value: value));
  }
  return result;
}

///树单选解析：树上深度优先宽松匹配，未命中保留原值。
RadioItem? _treeSingleParse(FormItem formItem, dynamic saved) {
  if (saved == null || (saved is String && saved.isEmpty)) {
    return null;
  }
  for (final root in formItem.options ?? const <RadioItem>[]) {
    final hit = _treeFindNode(root, saved);
    if (hit != null) {
      return hit;
    }
  }
  return RadioItem(label: '$saved', value: saved);
}

RadioItem? _treeFindNode(RadioItem node, dynamic value) {
  if (_matchValue(node.value, value)) {
    return node;
  }
  for (final child in node.children ?? const <RadioItem>[]) {
    final hit = _treeFindNode(child, value);
    if (hit != null) {
      return hit;
    }
  }
  return null;
}

List<RadioItem> _leavesOf(RadioItem node) {
  if (node.children?.isNotEmpty ?? false) {
    final out = <RadioItem>[];
    for (final child in node.children!) {
      out.addAll(_leavesOf(child));
    }
    return out;
  }
  return [node];
}

///树多选解析：值可匹配任意节点，父节点展开为其全部叶子（父子联动）。
List<RadioItem>? _treeMultiParse(FormItem formItem, dynamic saved) {
  final roots = formItem.options ?? const <RadioItem>[];
  final values = _splitMultiSaved(saved);
  if (values == null || values.isEmpty) {
    return null;
  }
  final result = <RadioItem>[];
  for (final value in values) {
    RadioItem? node;
    for (final root in roots) {
      node = _treeFindNode(root, value);
      if (node != null) {
        break;
      }
    }
    if (node == null) {
      result.add(RadioItem(label: '$value', value: value));
    } else {
      result.addAll(_leavesOf(node));
    }
  }
  return result;
}

///多选展示：label 顿号拼接。
String _multiDisplay(List<RadioItem>? items) =>
    items?.map((it) => it.label ?? '').join('、') ?? '';

// ---------------- 展示与行内交互工具 ----------------

///选择类字段内容件：空值显示占位（placeholder 色），只读降级为次要色。
class _DMSelectText extends StatelessWidget {
  const _DMSelectText({
    required this.text,
    required this.editable,
    required this.hint,
  });

  final String text;
  final bool editable;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    if (text.isEmpty) {
      return Text(
        editable ? hint : theme.strings.emptyPlaceholder,
        textAlign: TextAlign.end,
        style: theme.hintStyle,
      );
    }
    return Text(
      text,
      textAlign: TextAlign.end,
      style: theme.bodyStyle.copyWith(
        color: editable ? theme.colors.text : theme.colors.textSub,
      ),
    );
  }
}


///行内组选项平铺容器：Wrap + 选中态品牌浅底胶囊，点选即生效。
///
///替代早期逐行列表：选项短时（单选 ≤5 / 复选 ≤6）平铺更省纵向空间，
///标签自动换行，长文案截断省略。
class _DMOptionChips extends StatelessWidget {
  const _DMOptionChips({
    required this.options,
    required this.editable,
    required this.isSelected,
    required this.onPick,
    this.markBuilder,
  });

  final List<RadioItem> options;
  final bool editable;

  ///是否选中
  final bool Function(RadioItem option) isSelected;

  ///点选回调（单选=didChange，复选=切换后列表）
  final ValueChanged<RadioItem>? onPick;

  ///选中态左/右标记；null 时纯胶囊文字
  final Widget Function(bool selected)? markBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          () {
            final selected = isSelected(option);
            final foreground =
                selected ? colors.brand : (editable ? colors.text : colors.textSub);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPick == null ? null : () => onPick!(option),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                constraints: const BoxConstraints(maxWidth: 200),
                decoration: BoxDecoration(
                  color: selected ? colors.brandWeak : colors.surfaceAlt,
                  borderRadius: BorderRadius.circular(theme.radiusControl),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (markBuilder != null) ...[
                      markBuilder!(selected),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        option.label ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.bodyStyle.copyWith(
                          color: foreground,
                          fontWeight:
                              selected ? FontWeight.w600 : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }(),
      ],
    );
  }
}

///行内复选切换：再点移除；追加受上限约束（超出弹 Toast）。
void _toggleInlineList(
  BuildContext context, {
  required FormItem formItem,
  required List<RadioItem> selected,
  required RadioItem item,
  required ValueChanged<List<RadioItem>> onApply,
}) {
  if (_matchItemToList(selected, item)) {
    onApply([
      for (final it in selected)
        if (!_matchValue(it.value, item.value)) it,
    ]);
    return;
  }
  final limit = _selectLimit(formItem);
  if (limit != null && selected.length >= limit) {
    DMToast.show(
      context,
      DMThemeData.of(context).strings.exceedSelectLimit(limit),
    );
    return;
  }
  onApply([...selected, item]);
}
