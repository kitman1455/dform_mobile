import 'package:dform_core/src/internal/date_formats.dart'; // ignore: implementation_imports
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';
import '../widgets/dm_icons.dart';
import 'dm_sheet.dart';

/// 单日历弹层：date=单月日历（周一表头），month=12 个月格，year=年份区间格。
///
/// * 顶部「‹ 2026 年 12 月 ›」逐月切换；date 模式点标题弹二级年月滚轮；
/// * 非当月日期淡显可点，点击后切换到该月并选中；
/// * 底部：今天（次按钮）+ 确定（主按钮）。
Future<DateTime?> showDMCalendarPicker(
  BuildContext context, {
  required String title,
  DateTime? initial,
  String mode = 'date',
}) {
  return showDMSheet<DateTime>(
    context,
    title: title,
    height: 540,
    child: _DMCalendarPanel(mode: mode, initial: initial),
  );
}

/// 日期范围弹层：单月日历双段选 + 快捷区间 chips。
///
/// * 第一次点=开始，第二次点=结束，再点重开新一段；
/// * 起止品牌实心、中间浅底（brandWeak）；
/// * 快捷区间：近 7 天 / 本月 / 上月；
/// * 返回 `[开始, 结束]`（均为零点日期），取消返回 null。
Future<List<DateTime>?> showDMDateRangePicker(
  BuildContext context, {
  required String title,
  List<DateTime>? initial,
}) {
  return showDMSheet<List<DateTime>>(
    context,
    title: title,
    height: 560,
    child: _DMRangePanel(initial: initial),
  );
}

/// 年月双列滚轮弹层（日历二级选择与 DMMonthYearField 复用）。
///
/// 年列停在初始年 ±5 范围，跨大区间由日历的 ‹ › 逐月/逐年切换兜底；
/// 返回值归一化为 `DateTime(年, 月, 1)`。
Future<DateTime?> showDMMonthWheel(
  BuildContext context, {
  required String title,
  DateTime? initial,
}) {
  return showDMSheet<DateTime>(
    context,
    title: title,
    height: 330,
    child: _DMMonthWheelPanel(initial: initial),
  );
}

/// 日期取整到天。
DateTime _dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

// ---------------------------------------------------------------------------
// 单日历面板
// ---------------------------------------------------------------------------

class _DMCalendarPanel extends StatefulWidget {
  const _DMCalendarPanel({required this.mode, required this.initial});

  ///date | month | year
  final String mode;

  final DateTime? initial;

  @override
  State<_DMCalendarPanel> createState() => _DMCalendarPanelState();
}

class _DMCalendarPanelState extends State<_DMCalendarPanel> {
  late final String _mode = widget.mode == 'month' || widget.mode == 'year'
      ? widget.mode
      : 'date';

  ///视图锚点（显示月的一号）；year 模式下年份区间由锚点年 ±6 推出
  late DateTime _viewMonth;

  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final anchor = widget.initial ?? DateTime.now();
    _viewMonth = DateTime(anchor.year, anchor.month, 1);
    if (widget.initial != null) {
      _selected = switch (_mode) {
        'month' => DateTime(anchor.year, anchor.month, 1),
        'year' => DateTime(anchor.year, 1, 1),
        _ => _dayOnly(anchor),
      };
    }
  }

  void _shiftView(int months) {
    setState(() {
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + months, 1);
    });
  }

  ///二级弹层：showDMSheet + 年月双列滚轮（取舍：比长按 ‹ › 跳年更易发现）
  Future<void> _pickViewMonth() async {
    final picked = await showDMMonthWheel(
      context,
      title: '选择年月',
      initial: _viewMonth,
    );
    if (picked != null) {
      setState(() {
        _viewMonth = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  void _goToday() {
    final now = DateTime.now();
    setState(() {
      _viewMonth = DateTime(now.year, now.month, 1);
      _selected = switch (_mode) {
        'month' => DateTime(now.year, now.month, 1),
        'year' => DateTime(now.year, 1, 1),
        _ => _dayOnly(now),
      };
    });
  }

  String get _headerTitle {
    if (_mode == 'month') {
      return '${_viewMonth.year} 年';
    }
    if (_mode == 'year') {
      // 12 格年份区间：锚点年 -6 ~ +5
      return '${_viewMonth.year - 6} - ${_viewMonth.year + 5} 年';
    }
    return '${_viewMonth.year} 年 ${_viewMonth.month} 月';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DMCalendarHeader(
            title: _headerTitle,
            onTitleTap: _mode == 'date' ? _pickViewMonth : null,
            onPrev: () => _shiftView(_mode == 'date' ? -1 : -12),
            onNext: () => _shiftView(_mode == 'date' ? 1 : 12),
          ),
          Flexible(child: _buildBody()),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: DMButton(label: '今天', primary: false, onPressed: _goToday),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DMButton(
                  label: '确定',
                  onPressed: _selected == null
                      ? null
                      : () => Navigator.of(context).pop(_selected),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_mode) {
      case 'month':
        return _buildMonthGrid();
      case 'year':
        return _buildYearGrid();
      default:
        return SingleChildScrollView(
          child: _DMDayGridView(
            viewMonth: _viewMonth,
            selected: _selected,
            onTap: (date) => setState(() {
              _selected = _dayOnly(date);
              _viewMonth = DateTime(date.year, date.month, 1);
            }),
          ),
        );
    }
  }

  ///month 模式：12 个月格
  Widget _buildMonthGrid() {
    final years = List<int>.generate(12, (i) => i + 1);
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.4,
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final month in years)
          _selectableCell(
            label: '$month 月',
            selected: _selected != null &&
                _selected!.year == _viewMonth.year &&
                _selected!.month == month,
            onTap: () => setState(() {
              _selected = DateTime(_viewMonth.year, month, 1);
            }),
          ),
      ],
    );
  }

  ///year 模式：12 格年份区间（锚点年 -6 ~ +5）
  Widget _buildYearGrid() {
    final years = List<int>.generate(12, (i) => _viewMonth.year - 6 + i);
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.4,
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final year in years)
          _selectableCell(
            label: '$year 年',
            selected: _selected != null && _selected!.year == year,
            onTap: () => setState(() {
              _selected = DateTime(year, 1, 1);
            }),
          ),
      ],
    );
  }

  Widget _selectableCell({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: selected ? colors.brand : Colors.transparent,
          borderRadius: BorderRadius.circular(theme.radiusControl),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : null,
            color: selected ? colors.onBrand : colors.text,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 日期范围面板
// ---------------------------------------------------------------------------

class _DMRangePanel extends StatefulWidget {
  const _DMRangePanel({this.initial});

  final List<DateTime>? initial;

  @override
  State<_DMRangePanel> createState() => _DMRangePanelState();
}

class _DMRangePanelState extends State<_DMRangePanel> {
  late DateTime _viewMonth;
  DateTime? _start;
  DateTime? _end;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null &&
        initial.length >= 2 &&
        !_dayOnly(initial[1]).isBefore(_dayOnly(initial[0]))) {
      _start = _dayOnly(initial[0]);
      _end = _dayOnly(initial[1]);
      _viewMonth = DateTime(_start!.year, _start!.month, 1);
    } else {
      final now = DateTime.now();
      _viewMonth = DateTime(now.year, now.month, 1);
    }
  }

  ///双段选：无起点或已选完两端 → 重新开始；第二次点击早于起点 → 重选起点。
  void _onTapDay(DateTime date) {
    final day = _dayOnly(date);
    setState(() {
      _viewMonth = DateTime(day.year, day.month, 1);
      if (_start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  ///快捷区间（基于今天）：近 7 天=今天-6..今天；本月；上月。
  List<({String label, DateTime start, DateTime end})> get _quickRanges {
    final now = DateTime.now();
    return [
      (
        label: '近 7 天',
        start: _dayOnly(now.subtract(const Duration(days: 6))),
        end: _dayOnly(now),
      ),
      (
        label: '本月',
        start: DateTime(now.year, now.month, 1),
        end: DateTime(now.year, now.month + 1, 0),
      ),
      (
        label: '上月',
        start: DateTime(now.year, now.month - 1, 1),
        end: DateTime(now.year, now.month, 0),
      ),
    ];
  }

  Future<void> _pickViewMonth() async {
    final picked = await showDMMonthWheel(
      context,
      title: '选择年月',
      initial: _viewMonth,
    );
    if (picked != null) {
      setState(() {
        _viewMonth = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final strings = theme.strings;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final range in _quickRanges)
                  _quickChip(range.label, range.start, range.end),
              ],
            ),
          ),
          _DMCalendarHeader(
            title: '${_viewMonth.year} 年 ${_viewMonth.month} 月',
            onTitleTap: _pickViewMonth,
            onPrev: () => setState(() {
              _viewMonth =
                  DateTime(_viewMonth.year, _viewMonth.month - 1, 1);
            }),
            onNext: () => setState(() {
              _viewMonth =
                  DateTime(_viewMonth.year, _viewMonth.month + 1, 1);
            }),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: _DMDayGridView(
                viewMonth: _viewMonth,
                rangeStart: _start,
                rangeEnd: _end,
                onTap: _onTapDay,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  _start != null && _end != null
                      ? '开始 ${DateFormats.date(_start!)} '
                          '${strings.rangeSeparator} '
                          '${DateFormats.date(_end!)}'
                      : '请选择开始和结束日期',
                  style: _start != null && _end != null
                      ? theme.bodyStyle
                      : theme.hintStyle,
                ),
              ),
              DMButton(
                label: '清除',
                primary: false,
                expand: false,
                minWidth: 76,
                onPressed: () => setState(() {
                  _start = null;
                  _end = null;
                }),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 96,
                child: DMButton(
                  label: '确定',
                  onPressed: _start != null && _end != null
                      ? () => Navigator.of(
                          context,
                        ).pop(<DateTime>[_start!, _end!])
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickChip(String label, DateTime start, DateTime end) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final active =
        _start != null && _sameDay(_start!, start) && _sameDay(_end!, end);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() {
        _start = start;
        _end = end;
        _viewMonth = DateTime(start.year, start.month, 1);
      }),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? colors.brandWeak : colors.surfaceAlt,
          borderRadius: BorderRadius.circular(theme.radiusControl),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : null,
            color: active ? colors.brand : colors.textSub,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 日历公共部件：顶部切换条 / 周表头 + 日期格
// ---------------------------------------------------------------------------

/// 顶部「‹ 标题 ›」切换条，标题可点（date 模式弹二级年月）。
class _DMCalendarHeader extends StatelessWidget {
  const _DMCalendarHeader({
    required this.title,
    required this.onPrev,
    required this.onNext,
    this.onTitleTap,
  });

  final String title;
  final VoidCallback? onTitleTap;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    Widget content = Row(
      children: [
        _arrowButton(context, rotateTurns: true, onTap: onPrev),
        Expanded(
          child: Center(
            child: Text(title, style: theme.titleStyle),
          ),
        ),
        _arrowButton(context, rotateTurns: false, onTap: onNext),
      ],
    );
    if (onTitleTap != null) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTitleTap,
        child: content,
      );
    }
    return SizedBox(height: 44, child: content);
  }

  ///自绘箭头（DMChevronRight 旋转复用）：rotateTurns=true 为左箭头。
  Widget _arrowButton(
    BuildContext context, {
    required bool rotateTurns,
    required VoidCallback onTap,
  }) {
    final theme = DMThemeData.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 44,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: 22,
              height: 22,
              child: Center(
                child: RotatedBox(
                  quarterTurns: rotateTurns ? 2 : 0,
                  child: DMChevronRight(
                    color: theme.colors.textSub,
                    size: 14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 单月日期网格：周一表头（一~日）+ 6×7 日期格。
///
/// 网格起点用 `DateTime.weekday` 计算（周一=1），
/// 非当月日期淡显可点（由调用方切换月份）。
class _DMDayGridView extends StatelessWidget {
  const _DMDayGridView({
    required this.viewMonth,
    required this.onTap,
    this.selected,
    this.rangeStart,
    this.rangeEnd,
  });

  ///显示月（该月一号）
  final DateTime viewMonth;

  ///单选选中日（date 模式）
  final DateTime? selected;

  ///范围起止（range 模式，均为零点日期）
  final DateTime? rangeStart;
  final DateTime? rangeEnd;

  final ValueChanged<DateTime> onTap;

  ///周一表头顺序（与 DateTime.weekday 1..7 一致：1=周一）
  static const List<String> _weekLabels = ['一', '二', '三', '四', '五', '六', '日'];

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final first = DateTime(viewMonth.year, viewMonth.month, 1);
    final gridStart = first.subtract(Duration(days: first.weekday - 1));
    final today = DateTime.now();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              for (final label in _weekLabels)
                Expanded(
                  child: Center(child: Text(label, style: theme.captionStyle)),
                ),
            ],
          ),
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            for (var i = 0; i < 42; i++)
              Builder(
                builder: (context) {
                  final date = gridStart.add(Duration(days: i));
                  return _DMDayCell(
                    date: date,
                    inMonth: date.year == viewMonth.year &&
                        date.month == viewMonth.month,
                    isToday: _sameDay(date, today),
                    selected: selected != null && _sameDay(date, selected!),
                    isRangeStart:
                        rangeStart != null && _sameDay(date, rangeStart!),
                    isRangeEnd: rangeEnd != null && _sameDay(date, rangeEnd!),
                    inRange: rangeStart != null &&
                        rangeEnd != null &&
                        date.isAfter(rangeStart!) &&
                        date.isBefore(rangeEnd!),
                    onTap: () => onTap(date),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// 日期格：选中=品牌实心圆角块；双端外侧圆角、中间浅底；非当月淡显。
class _DMDayCell extends StatelessWidget {
  const _DMDayCell({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.selected,
    required this.isRangeStart,
    required this.isRangeEnd,
    required this.inRange,
    required this.onTap,
  });

  final DateTime date;
  final bool inMonth;
  final bool isToday;
  final bool selected;

  ///范围起点（第二次点击前的起点也按选中渲染）
  final bool isRangeStart;
  final bool isRangeEnd;
  final bool inRange;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final isStart = isRangeStart;
    final isEnd = isRangeEnd;
    final picked = selected || isStart || isEnd;
    final bothEnds = isStart && isEnd;

    Decoration? decoration;
    if (picked) {
      final BorderRadius radius;
      if (!bothEnds && isStart) {
        radius = BorderRadius.horizontal(
          left: Radius.circular(theme.radiusControl),
        );
      } else if (!bothEnds && isEnd) {
        radius = BorderRadius.horizontal(
          right: Radius.circular(theme.radiusControl),
        );
      } else {
        radius = BorderRadius.circular(theme.radiusControl);
      }
      decoration = BoxDecoration(color: colors.brand, borderRadius: radius);
    } else if (inRange) {
      decoration = BoxDecoration(color: colors.brandWeak);
    }

    final Color textColor;
    if (picked) {
      textColor = colors.onBrand;
    } else if (inMonth) {
      textColor = isToday ? colors.brand : colors.text;
    } else {
      //非当月淡显（可点，由调用方切换月份）
      textColor = colors.textWeak;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: decoration,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(fontSize: 14, color: textColor),
              ),
              if (isToday && !picked)
                Text(
                  '今天',
                  style: TextStyle(fontSize: 9, color: colors.brand),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 年月双列滚轮（与 dm_time_wheel.dart 各自持有滚轮实现，避免公共 API 扩面）
// ---------------------------------------------------------------------------

class _DMMonthWheelPanel extends StatefulWidget {
  const _DMMonthWheelPanel({this.initial});

  final DateTime? initial;

  @override
  State<_DMMonthWheelPanel> createState() => _DMMonthWheelPanelState();
}

class _DMMonthWheelPanelState extends State<_DMMonthWheelPanel> {
  static const double _itemExtent = 38;
  static const double _wheelHeight = 180;

  ///年份范围：初始年 ±5
  late final int _baseYear;
  late final List<int> _years = [
    for (var y = _baseYear - 5; y <= _baseYear + 5; y++) y,
  ];
  late final List<int> _months = List<int>.generate(12, (i) => i + 1);

  late final FixedExtentScrollController _yearCtrl;
  late final FixedExtentScrollController _monthCtrl;
  late int _yearIndex;
  late int _monthIndex;

  @override
  void initState() {
    super.initState();
    final anchor = widget.initial ?? DateTime.now();
    _baseYear = anchor.year;
    final anchorIndex = _years.indexOf(anchor.year);
    _yearIndex = (anchorIndex >= 0 ? anchorIndex : _years.length ~/ 2)
        .clamp(0, _years.length - 1);
    _monthIndex = (anchor.month - 1).clamp(0, 11);
    _yearCtrl = FixedExtentScrollController(initialItem: _yearIndex);
    _monthCtrl = FixedExtentScrollController(initialItem: _monthIndex);
  }

  @override
  void dispose() {
    _yearCtrl.dispose();
    _monthCtrl.dispose();
    super.dispose();
  }

  Widget _labelWheel(
    DMThemeData theme,
    List<String> items,
    int selectedIndex,
    FixedExtentScrollController controller,
    ValueChanged<int> onChanged,
  ) {
    final colors = theme.colors;
    return CupertinoPicker(
      scrollController: controller,
      itemExtent: _itemExtent,
      looping: items.length > 1,
      selectionOverlay: const SizedBox.shrink(),
      onSelectedItemChanged: onChanged,
      children: [
        for (var i = 0; i < items.length; i++)
          Center(
            child: Text(
              items[i],
              style: TextStyle(
                fontSize: i == selectedIndex ? 18 : 16,
                fontWeight: i == selectedIndex ? FontWeight.w600 : null,
                color: i == selectedIndex ? colors.text : colors.textWeak,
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
                      child: _labelWheel(
                        theme,
                        [for (final year in _years) '$year 年'],
                        _yearIndex,
                        _yearCtrl,
                        (index) => setState(() => _yearIndex = index),
                      ),
                    ),
                    Expanded(
                      child: _labelWheel(
                        theme,
                        [for (final month in _months) '$month 月'],
                        _monthIndex,
                        _monthCtrl,
                        (index) => setState(() => _monthIndex = index),
                      ),
                    ),
                  ],
                ),
                //选中行上下分隔线
                Positioned(
                  left: 8,
                  right: 8,
                  top: (_wheelHeight - _itemExtent) / 2 - 1,
                  child: Container(height: 0.5, color: colors.divider),
                ),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: (_wheelHeight - _itemExtent) / 2 - 1,
                  child: Container(height: 0.5, color: colors.divider),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DMButton(
            label: '确定',
            onPressed: () => Navigator.of(context).pop(
              DateTime(_years[_yearIndex], _months[_monthIndex], 1),
            ),
          ),
        ],
      ),
    );
  }
}
