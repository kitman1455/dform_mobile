import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_icons.dart';
import '../widgets/dm_row.dart';

/// 单行文本字段（Input）。
class DMTextField extends StatelessWidget {
  const DMTextField({super.key, required this.formItem});

  final FormItem formItem;

  @override
  Widget build(BuildContext context) => _DMTextInputField(formItem: formItem);
}

/// 密码字段（Input.Password）：右侧「显示 / 隐藏」切换。
class DMPasswordField extends StatelessWidget {
  const DMPasswordField({super.key, required this.formItem});

  final FormItem formItem;

  @override
  Widget build(BuildContext context) => _DMTextInputField(
        formItem: formItem,
        obscure: true,
        keyboardType: TextInputType.visiblePassword,
      );
}

/// 多行文本字段（Input.TextArea / remark）：标题在上、内容在下。
class DMTextAreaField extends StatelessWidget {
  const DMTextAreaField({super.key, required this.formItem});

  final FormItem formItem;

  @override
  Widget build(BuildContext context) => _DMTextInputField(
        formItem: formItem,
        multiline: true,
        maxLines: 4,
      );
}

/// 数字字段（InputNumber / ElInputNumber）：数字键盘 + 数字校验。
class DMNumberField extends StatelessWidget {
  const DMNumberField({super.key, required this.formItem});

  final FormItem formItem;

  @override
  Widget build(BuildContext context) => _DMTextInputField(
        formItem: formItem,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
        ],
        validators: const [NumberValidator()],
      );
}

/// 文本类字段公共内核（私有组合件）。
class _DMTextInputField extends StatefulWidget {
  const _DMTextInputField({
    required this.formItem,
    this.keyboardType,
    this.inputFormatters,
    this.validators = const [],
    this.obscure = false,
    this.multiline = false,
    this.maxLines = 1,
  });

  final FormItem formItem;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final List<FormValidator<String>> validators;
  final bool obscure;
  final bool multiline;
  final int maxLines;

  @override
  State<_DMTextInputField> createState() => _DMTextInputFieldState();
}

class _DMTextInputFieldState extends State<_DMTextInputField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late bool _obscure = widget.obscure;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  ///外部改值时回写输入框；聚焦输入期间跳过，避免光标跳动。
  void _syncController(String? value) {
    final text = value ?? '';
    if (_controller.text != text && !_focusNode.hasFocus) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<String>(
      formItem: widget.formItem,
      config: DFormFieldConfig<String>(
        parseTransform: (saved) => saved == null ? null : '$saved',
        validators: widget.validators,
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final colors = theme.colors;
        final title = widget.formItem.titleWithoutColon;
        _syncController(binding.value);

        if (!binding.editable) {
          final text = binding.displayText;
          return DMRow(
            title: title,
            required: widget.formItem.require,
            vertical: widget.multiline,
            errorText: binding.errorText,
            warningText: binding.warningText,
            readOnly: true,
            child: Text(
              text.isEmpty ? theme.strings.emptyPlaceholder : text,
              style: theme.bodyStyle.copyWith(color: colors.textSub),
            ),
          );
        }

        final showClear = !widget.multiline &&
            _focusNode.hasFocus &&
            _controller.text.isNotEmpty;
        final showEye = widget.obscure;
        Widget? trailing;
        if (showEye) {
          trailing = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _obscure = !_obscure),
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                _obscure ? '显示' : '隐藏',
                style: TextStyle(fontSize: 13, color: colors.brand),
              ),
            ),
          );
        } else if (showClear) {
          trailing = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _controller.clear();
              binding.didChange('');
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: DMClearIcon(color: colors.placeholder, foreground: colors.surface),
            ),
          );
        }

        return DMRow(
          title: title,
          required: widget.formItem.require,
          vertical: widget.multiline,
          errorText: binding.errorText,
          warningText: binding.warningText,
          trailing: trailing,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            obscureText: _obscure,
            maxLines: widget.multiline ? widget.maxLines : 1,
            style: theme.bodyStyle,
            cursorColor: colors.brand,
            textAlign: widget.multiline ? TextAlign.start : TextAlign.end,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: theme.strings.pleaseInput(title),
              hintStyle: theme.hintStyle,
            ),
            onChanged: binding.didChange,
          ),
        );
      },
    );
  }
}
