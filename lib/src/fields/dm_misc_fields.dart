import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../popups/dm_fullscreen_editor.dart';
import '../theme/dm_theme.dart';
import '../widgets/dm_row.dart';

/// 滑块字段（Slider）：拖动过程仅在本地驱动滑块，
/// 松手 onChangeEnd 才落值，尾部固定宽度显示当前值。
class DMSliderField extends StatefulWidget {
  const DMSliderField({super.key, required this.formItem});

  final FormItem formItem;

  @override
  State<DMSliderField> createState() => _DMSliderFieldState();
}

class _DMSliderFieldState extends State<DMSliderField> {
  ///拖动过程中的临时值；null 表示跟随绑定值
  double? _dragValue;

  ///读取 componentProps 数值（num / 数字串），失败回落默认值
  static double _readNum(Map? props, String key, double fallback) {
    final raw = props?[key];
    if (raw is num) {
      return raw.toDouble();
    }
    final parsed = double.tryParse('${raw ?? ''}');
    return parsed ?? fallback;
  }

  ///整数省略小数位，小数保留一位
  static String _formatValue(double value) {
    if (value == value.truncateToDouble()) {
      return value.truncate().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<double>(
      formItem: widget.formItem,
      config: DFormFieldConfig<double>(
        parseTransform: (saved) =>
            saved is num ? saved.toDouble() : double.tryParse('${saved ?? ''}'),
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final colors = theme.colors;
        final props = widget.formItem.componentProps;
        final min = _readNum(props, 'min', 0);
        final rawMax = _readNum(props, 'max', 100);
        final max = rawMax > min ? rawMax : min + 1;
        final step = _readNum(props, 'step', 1);
        final value = (_dragValue ?? binding.value ?? min).clamp(min, max);
        final divisions = step > 0 ? ((max - min) / step).round() : null;

        final trailing = SizedBox(
          width: 44,
          child: Text(
            _formatValue(value),
            textAlign: TextAlign.right,
            style: theme.bodyStyle,
          ),
        );

        if (!binding.editable) {
          return DMRow(
            title: widget.formItem.titleWithoutColon,
            errorText: binding.errorText,
            warningText: binding.warningText,
            readOnly: true,
            trailing: trailing,
            child: Text(
              binding.value == null ? '' : _formatValue(value),
              style: theme.bodyStyle.copyWith(color: colors.textSub),
            ),
          );
        }

        return DMRow(
          title: widget.formItem.titleWithoutColon,
          required: widget.formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          trailing: trailing,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: colors.brand,
              inactiveTrackColor: colors.surfaceAlt,
              thumbColor: colors.brand,
              overlayColor: colors.brandWeak,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: (v) => setState(() => _dragValue = v),
              onChangeEnd: (v) {
                setState(() => _dragValue = null);
                binding.didChange(v);
              },
            ),
          ),
        );
      },
    );
  }
}

/// 评分字段（Rate）：5 星可选，支持半星。
class DMRateField extends StatelessWidget {
  const DMRateField({super.key, required this.formItem});

  final FormItem formItem;

  ///整数省略小数位，小数保留一位
  static String _formatScore(double value) {
    if (value == value.truncateToDouble()) {
      return value.truncate().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<double>(
      formItem: formItem,
      config: DFormFieldConfig<double>(
        parseTransform: (saved) =>
            saved is num ? saved.toDouble() : double.tryParse('${saved ?? ''}'),
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final colors = theme.colors;
        final allowHalf = formItem.componentProps?['allowHalf'] == true;
        final value = (binding.value ?? 0).clamp(0.0, 5.0);

        Widget stars({bool editable = true}) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              for (var i = 1; i <= 5; i++)
                _buildStar(
                  theme: theme,
                  index: i,
                  value: value,
                  allowHalf: allowHalf && editable,
                  onChanged: editable ? binding.didChange : null,
                ),
            ],
          );
        }

        if (!binding.editable) {
          return DMRow(
            title: formItem.titleWithoutColon,
            errorText: binding.errorText,
            warningText: binding.warningText,
            readOnly: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                stars(editable: false),
                Text(
                  _formatScore(value),
                  style: theme.bodyStyle.copyWith(color: colors.textSub),
                ),
              ],
            ),
          );
        }

        return DMRow(
          title: formItem.titleWithoutColon,
          required: formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          child: stars(),
        );
      },
    );
  }

  ///单颗星：整星点按设值；半星模式按左/右半侧区分 0.5 步进。
  Widget _buildStar({
    required DMThemeData theme,
    required int index,
    required double value,
    required bool allowHalf,
    required ValueChanged<double>? onChanged,
  }) {
    final colors = theme.colors;
    final filled = value >= index;
    final half = !filled && value >= index - 0.5;

    final Widget icon;
    if (filled) {
      icon = Icon(Icons.star, size: 24, color: colors.warning);
    } else if (half) {
      icon = Icon(Icons.star_half, size: 24, color: colors.warning);
    } else {
      icon = Icon(Icons.star, size: 24, color: colors.placeholder);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: !allowHalf && onChanged != null
          ? () => onChanged(index.toDouble())
          : null,
      onTapDown: allowHalf && onChanged != null
          ? (details) => onChanged(
                details.localPosition.dx < 12
                    ? index - 0.5
                    : index.toDouble(),
              )
          : null,
      child: SizedBox(width: 24, height: 24, child: Center(child: icon)),
    );
  }
}

/// 纯展示文本字段（PreviewText / 无组件展示）：只读两行省略。
class DMPreviewTextField extends StatelessWidget {
  const DMPreviewTextField({super.key, required this.formItem});

  final FormItem formItem;

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<String>(
      formItem: formItem,
      config: DFormFieldConfig<String>(
        parseTransform: (saved) => saved == null ? null : '$saved',
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final text = binding.displayText;
        return DMRow(
          title: formItem.titleWithoutColon,
          errorText: binding.errorText,
          warningText: binding.warningText,
          readOnly: true,
          child: Text(
            text.isEmpty ? theme.strings.emptyPlaceholder : text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.bodyStyle.copyWith(color: theme.colors.textSub),
          ),
        );
      },
    );
  }
}

/// 行内编辑字段（Editable）：行内展示当前值，尾部「编辑」进入全屏编辑页。
class DMEditableField extends StatelessWidget {
  const DMEditableField({super.key, required this.formItem});

  final FormItem formItem;

  ///打开全屏编辑页，完成后回写绑定值
  Future<void> _openEditor(
    BuildContext context,
    DFormFieldBinding<String> binding,
    String title,
    int maxLength,
  ) async {
    final result = await showDMFullscreenEditor(
      context,
      title: title,
      initialText: binding.value ?? '',
      maxLength: maxLength,
    );
    if (result != null) {
      binding.didChange(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<String>(
      formItem: formItem,
      config: DFormFieldConfig<String>(
        parseTransform: (saved) => saved == null ? null : '$saved',
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final colors = theme.colors;
        final title = formItem.titleWithoutColon;
        final text = binding.value ?? '';

        if (!binding.editable) {
          return DMRow(
            title: title,
            required: formItem.require,
            errorText: binding.errorText,
            warningText: binding.warningText,
            readOnly: true,
            child: Text(
              text.isEmpty ? theme.strings.emptyPlaceholder : text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.bodyStyle.copyWith(color: colors.textSub),
            ),
          );
        }

        final rawMaxLength = formItem.componentProps?['maxLength'];
        final maxLength = rawMaxLength is num
            ? rawMaxLength.toInt()
            : int.tryParse('${rawMaxLength ?? ''}') ?? 200;

        return DMRow(
          title: title,
          required: formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          trailing: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openEditor(context, binding, title, maxLength),
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                '编辑',
                style: TextStyle(fontSize: 13, color: colors.brand),
              ),
            ),
          ),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.isEmpty ? theme.hintStyle : theme.bodyStyle,
          ),
        );
      },
    );
  }
}
