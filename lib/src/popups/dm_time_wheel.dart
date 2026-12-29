import 'package:dform_core/src/internal/date_formats.dart'; // ignore: implementation_imports
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';
import 'dm_sheet.dart';

/// 时/分双列滚轮时间选择弹层（DMTimeField / 日期时刻 / 时间范围等共用）。
///
/// * 时列 0-23，分列按 [step] 过滤（如 step=15 时只有 0/15/30/45）；
/// * [step] 大于 1 时初始分钟向下取整到 step 的倍数；
/// * 底部确定按钮返回 [TimeOfDay]，取消 / 关闭返回 null。
Future<TimeOfDay?> showDMTimeWheel(
  BuildContext context, {
  required String title,
  TimeOfDay? initial,
  int step = 1,
}) {
  final safeStep = step < 1 ? 1 : step;
  return showDMSheet<TimeOfDay>(
    context,
    title: title,
    height: 330,
    child: _DMTimeWheelPanel(initial: initial, step: safeStep),
  );
}

/// 滚轮面板：两列 CupertinoPicker + 确定按钮。
class _DMTimeWheelPanel extends StatefulWidget {
  const _DMTimeWheelPanel({required this.initial, required this.step});

  final TimeOfDay? initial;

  ///分钟粒度（>1 时分钟列按倍数过滤）
  final int step;

  @override
  State<_DMTimeWheelPanel> createState() => _DMTimeWheelPanelState();
}

class _DMTimeWheelPanelState extends State<_DMTimeWheelPanel> {
  static const double _itemExtent = 38;
  static const double _wheelHeight = 180;

  late final List<int> _minutes =
      List<int>.generate((60 / widget.step).ceil(), (i) => i * widget.step)
          .where((m) => m < 60)
          .toList();
  late final FixedExtentScrollController _hourCtrl;
  late final FixedExtentScrollController _minuteCtrl;
  late int _hour;
  late int _minute;

  @override
  void initState() {
    super.initState();
    final init = widget.initial ?? TimeOfDay.now();
    _hour = init.hour.clamp(0, 23);
    // step>1 时初始分钟向下取整到 step 的倍数
    var floor = (init.minute ~/ widget.step) * widget.step;
    if (!_minutes.contains(floor)) {
      floor = _minutes.last;
    }
    _minute = floor;
    _hourCtrl = FixedExtentScrollController(initialItem: _hour);
    _minuteCtrl = FixedExtentScrollController(
      initialItem: _minutes.indexOf(_minute),
    );
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    _minuteCtrl.dispose();
    super.dispose();
  }

  Widget _wheel(
    DMThemeData theme,
    List<int> values,
    int selected,
    FixedExtentScrollController controller,
    ValueChanged<int> onChanged,
  ) {
    final colors = theme.colors;
    return CupertinoPicker(
      scrollController: controller,
      itemExtent: _itemExtent,
      looping: values.length > 1,
      selectionOverlay: const SizedBox.shrink(),
      onSelectedItemChanged: (index) => onChanged(values[index]),
      children: [
        for (final value in values)
          Center(
            child: Text(
              DateFormats.two(value),
              style: TextStyle(
                fontSize: value == selected ? 18 : 16,
                fontWeight: value == selected ? FontWeight.w600 : null,
                color: value == selected ? colors.text : colors.textWeak,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final hours = List<int>.generate(24, (i) => i);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _wheelHeight,
            child: Stack(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _wheel(theme, hours, _hour, _hourCtrl,
                          (value) => setState(() => _hour = value)),
                    ),
                    Expanded(
                      child: _wheel(theme, _minutes, _minute, _minuteCtrl,
                          (value) => setState(() => _minute = value)),
                    ),
                  ],
                ),
                //选中行上下分隔线（替代默认高亮蒙层）
                Positioned(
                  left: 8,
                  right: 8,
                  top: (_wheelHeight - _itemExtent) / 2 - 1,
                  child:
                      Container(height: 0.5, color: colors.divider),
                ),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: (_wheelHeight - _itemExtent) / 2 - 1,
                  child:
                      Container(height: 0.5, color: colors.divider),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DMButton(
            label: '确定',
            onPressed: () =>
                Navigator.of(context).pop(TimeOfDay(hour: _hour, minute: _minute)),
          ),
        ],
      ),
    );
  }
}
