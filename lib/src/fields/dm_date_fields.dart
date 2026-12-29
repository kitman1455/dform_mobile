import 'package:dform_core/dform_core.dart';
import 'package:dform_core/src/internal/date_formats.dart'; // ignore: implementation_imports
import 'package:flutter/material.dart';

import '../popups/dm_calendar_picker.dart';
import '../popups/dm_time_wheel.dart';
import '../theme/dm_theme.dart';
import '../widgets/dm_feedback.dart';
import '../widgets/dm_row.dart';

/// 日期/时间/日期时间字段（DatePicker / TimePicker / YiTimeDate 共用）。
///
/// 值语义与 dform_core 的 DFormDateTimeField 完全一致：
/// * 模式由组件类型与 `x-component-props.type` 决定
///   （date / datetime / year / month / time 等别名照抄 core 的 DatePickerType）；
/// * 保存值为格式化字符串（yyyy-MM-dd / HH:mm / yyyy-MM-dd HH:mm:ss）；
/// * `format` 为展示格式，为空时按保存格式原样展示。
/// UI 差异仅在弹层：date/month/year 走 DMCalendarPicker，time 走 DMTimeWheel。
class DMDateField extends StatelessWidget {
  const DMDateField({super.key, required this.formItem});

  final FormItem formItem;

  ///展示格式（2.x `x-component-props.format`），为空时按保存格式展示
  String? get _format =>
      formItem.componentProps?[ComponentProps.format] as String?;

  ///解析选择模式（照抄 DFormDateTimeField 的语义）
  String get _mode {
    if (formItem.component == ComponentType.timePicker) {
      return 'time';
    }
    if (formItem.component == ComponentType.yiTimeDate) {
      return DatePickerType.datetime;
    }
    final type = formItem.componentProps?[ComponentProps.type];
    if (type is String && type.isNotEmpty) {
      return type;
    }
    return DatePickerType.date;
  }

  ///分钟步长（`x-component-props.step`），默认 1
  int get _step {
    final raw = formItem.componentProps?['step'];
    if (raw is num && raw > 0) {
      return raw.toInt();
    }
    return 1;
  }

  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<String> binding,
  ) async {
    final title = formItem.titleWithoutColon;
    final mode = _mode;
    final initial = DateFormats.tryParse(binding.value);

    if (mode == 'time') {
      final picked = await showDMTimeWheel(
        context,
        title: title,
        initial: DateFormats.tryParseTime(binding.value),
        step: _step,
      );
      if (picked != null) {
        binding.didChange(DateFormats.time(picked));
      }
      return;
    }

    final isYear = mode == DatePickerType.year;
    final isMonth = mode == DatePickerType.month;
    final date = await showDMCalendarPicker(
      context,
      title: title,
      initial: initial,
      mode: isYear ? 'year' : (isMonth ? 'month' : 'date'),
    );
    if (date == null) {
      return;
    }
    switch (mode) {
      case DatePickerType.year:
        binding.didChange(DateFormats.year(date));
      case DatePickerType.month:
        binding.didChange(DateFormats.month(date));
      case DatePickerType.datetime:
        if (!context.mounted) {
          return;
        }
        final time = await showDMTimeWheel(
          context,
          title: title,
          initial: initial != null
              ? TimeOfDay.fromDateTime(initial)
              : TimeOfDay.now(),
          step: _step,
        );
        if (time == null) {
          return;
        }
        final combined = DateTime(
            date.year, date.month, date.day, time.hour, time.minute);
        binding.didChange(DateFormats.dateTime(combined));
      default:
        binding.didChange(DateFormats.date(date));
    }
  }

  ///展示文本：有 format 时按 format 重新格式化，否则保持保存值原样。
  String _display(String? saved) {
    if (saved == null || saved.isEmpty) {
      return '';
    }
    final pattern = _format;
    if (pattern == null || pattern.isEmpty) {
      return saved;
    }
    if (_mode == 'time') {
      final time = DateFormats.tryParseTime(saved);
      if (time == null) {
        return saved;
      }
      return DateFormats.format(
        DateTime(2000, 1, 1, time.hour, time.minute),
        pattern,
      );
    }
    final date = DateFormats.tryParse(saved);
    if (date == null) {
      return saved;
    }
    return DateFormats.format(date, pattern);
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<String>(
      formItem: formItem,
      config: DFormFieldConfig<String>(
        parseTransform: (saved) => saved == null ? null : '$saved',
        displayTransform: _display,
      ),
      builder: (context, binding) => _dateSelectRow(
        context,
        formItem: formItem,
        binding: binding,
        onPick: (ctx) => _pick(ctx, binding),
      ),
    );
  }
}

/// 日期范围字段（`x-component-props.type` 为
/// dateRange / dateTimeRange）。
///
/// 值语义与 dform_core 的 DFormDateRangeField 完全一致：
/// * 保存值 `[开始, 结束]`，格式 yyyy-MM-dd HH:mm:ss；
/// * 解析失败 / 结束早于开始时整体视为空；
/// * 展示取 `format`（默认 yyyy-MM-dd，dateTimeRange 为完整时间）+ rangeSeparator；
/// * dateTimeRange 在区间选定后追加选择开始/结束时刻。
class DMDateRangeField extends StatelessWidget {
  const DMDateRangeField({super.key, required this.formItem});

  final FormItem formItem;

  ///是否日期时刻范围（区间选定后追加选择开始/结束时刻）
  bool get _withTime =>
      formItem.componentProps?[ComponentProps.type] ==
      DatePickerType.dateTimeRange;

  static DateTimeRange? _parse(dynamic saved) {
    if (saved is! List || saved.length < 2) {
      return null;
    }
    final start = DateFormats.tryParse('${saved[0]}');
    final end = DateFormats.tryParse('${saved[1]}');
    if (start == null || end == null || end.isBefore(start)) {
      return null;
    }
    return DateTimeRange(start: start, end: end);
  }

  ///展示文本：format + rangeSeparator（照抄 core 的展示格式策略）
  String _display(DateTimeRange? value, DFormStrings strings) {
    if (value == null) {
      return '';
    }
    final format =
        formItem.componentProps?[ComponentProps.format] as String? ??
            (_withTime ? 'yyyy-MM-dd HH:mm:ss' : 'yyyy-MM-dd');
    return '${DateFormats.format(value.start, format)}'
        '${strings.rangeSeparator}'
        '${DateFormats.format(value.end, format)}';
  }

  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<DateTimeRange> binding,
  ) async {
    final title = formItem.titleWithoutColon;
    final current = binding.value;
    final range = await showDMDateRangePicker(
      context,
      title: title,
      initial: current == null ? null : [current.start, current.end],
    );
    if (range == null) {
      return;
    }
    var start = DateTime(range[0].year, range[0].month, range[0].day);
    var end = DateTime(range[1].year, range[1].month, range[1].day);
    if (!_withTime) {
      binding.didChange(DateTimeRange(start: start, end: end));
      return;
    }
    if (!context.mounted) {
      return;
    }
    final startTime = await showDMTimeWheel(
      context,
      title: title,
      initial: TimeOfDay.fromDateTime(current?.start ?? start),
    );
    if (startTime == null || !context.mounted) {
      return;
    }
    final endTime = await showDMTimeWheel(
      context,
      title: title,
      initial: TimeOfDay.fromDateTime(current?.end ?? end),
    );
    if (endTime == null) {
      return;
    }
    start = DateTime(
        start.year, start.month, start.day, startTime.hour, startTime.minute);
    end = DateTime(end.year, end.month, end.day, endTime.hour, endTime.minute);
    binding.didChange(DateTimeRange(start: start, end: end));
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<DateTimeRange>(
      formItem: formItem,
      config: DFormFieldConfig<DateTimeRange>(
        saveTransform: (value) => value == null
            ? null
            : [DateFormats.dateTime(value.start), DateFormats.dateTime(value.end)],
        parseTransform: _parse,
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final text = _display(binding.value, theme.strings);
        return _selectRow(
          context,
          formItem: formItem,
          text: text,
          editable: binding.editable,
          errorText: binding.errorText,
          warningText: binding.warningText,
          onTap: () => _pick(context, binding),
        );
      },
    );
  }
}

/// 时间字段（TimePicker）：DMTimeWheel 弹层，保存值 HH:mm。
///
/// 步长读 `x-component-props.step`（默认 1）；
/// 展示语义与 core 的 time 模式一致：无 format 按保存值原样，
/// 有 format 时按 `HH:mm` 解析后重新格式化。
class DMTimeField extends StatelessWidget {
  const DMTimeField({super.key, required this.formItem});

  final FormItem formItem;

  ///分钟步长（`x-component-props.step`），默认 1
  int get _step {
    final raw = formItem.componentProps?['step'];
    if (raw is num && raw > 0) {
      return raw.toInt();
    }
    return 1;
  }

  String? get _format =>
      formItem.componentProps?[ComponentProps.format] as String?;

  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<String> binding,
  ) async {
    final picked = await showDMTimeWheel(
      context,
      title: formItem.titleWithoutColon,
      initial: DateFormats.tryParseTime(binding.value),
      step: _step,
    );
    if (picked != null) {
      binding.didChange(DateFormats.time(picked));
    }
  }

  ///展示文本：与 core 的 time 模式一致
  String _display(String? saved) {
    if (saved == null || saved.isEmpty) {
      return '';
    }
    final pattern = _format;
    if (pattern == null || pattern.isEmpty) {
      return saved;
    }
    final time = DateFormats.tryParseTime(saved);
    if (time == null) {
      return saved;
    }
    return DateFormats.format(
      DateTime(2000, 1, 1, time.hour, time.minute),
      pattern,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<String>(
      formItem: formItem,
      config: DFormFieldConfig<String>(
        parseTransform: (saved) => saved == null ? null : '$saved',
        displayTransform: _display,
      ),
      builder: (context, binding) => _dateSelectRow(
        context,
        formItem: formItem,
        binding: binding,
        onPick: (ctx) => _pick(ctx, binding),
      ),
    );
  }
}

/// 时间范围字段：两次 DMTimeWheel（先开始后结束），
/// 保存值 `[HH:mm, HH:mm]`。
///
/// 结束时间必须严格晚于开始时间：冲突时 DMToast 提示并重开结束滚轮，
/// 不确认本次选择；解析时同样要求严格晚于，否则视为空值。
class DMTimeRangeField extends StatelessWidget {
  const DMTimeRangeField({super.key, required this.formItem});

  final FormItem formItem;

  ///分钟步长（`x-component-props.step`），默认 1
  int get _step {
    final raw = formItem.componentProps?['step'];
    if (raw is num && raw > 0) {
      return raw.toInt();
    }
    return 1;
  }

  static int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  static _DMTimeRangePair? _parse(dynamic saved) {
    if (saved is! List || saved.length < 2) {
      return null;
    }
    final start = DateFormats.tryParseTime('${saved[0]}');
    final end = DateFormats.tryParseTime('${saved[1]}');
    if (start == null || end == null || _minutes(end) <= _minutes(start)) {
      return null;
    }
    return _DMTimeRangePair(start, end);
  }

  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<_DMTimeRangePair> binding,
  ) async {
    final title = formItem.titleWithoutColon;
    final value = binding.value;
    final start = await showDMTimeWheel(
      context,
      title: '开始$title',
      initial: value?.start,
      step: _step,
    );
    if (start == null || !context.mounted) {
      return;
    }
    // 结束轮：不满足「严格晚于」时提示并重开，直至有效或取消
    while (true) {
      if (!context.mounted) {
        return;
      }
      final end = await showDMTimeWheel(
        context,
        title: '结束$title',
        initial: value?.end ?? start,
        step: _step,
      );
      if (end == null) {
        return;
      }
      if (_minutes(end) > _minutes(start)) {
        binding.didChange(_DMTimeRangePair(start, end));
        return;
      }
      if (!context.mounted) {
        return;
      }
      DMToast.show(context, '结束时间必须晚于开始时间');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<_DMTimeRangePair>(
      formItem: formItem,
      config: DFormFieldConfig<_DMTimeRangePair>(
        saveTransform: (value) => value == null
            ? null
            : [DateFormats.time(value.start), DateFormats.time(value.end)],
        parseTransform: _parse,
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final value = binding.value;
        final text = value == null
            ? ''
            : '${DateFormats.time(value.start)}'
                '${theme.strings.rangeSeparator}'
                '${DateFormats.time(value.end)}';
        return _selectRow(
          context,
          formItem: formItem,
          text: text,
          editable: binding.editable,
          errorText: binding.errorText,
          warningText: binding.warningText,
          onTap: () => _pick(context, binding),
        );
      },
    );
  }
}

/// 年月字段：年月双列滚轮（年 ±5 / 月 1-12）。
///
/// 值为 `DateTime(年, 月, 1)`，保存与展示均为 `yyyy-MM`。
class DMMonthYearField extends StatelessWidget {
  const DMMonthYearField({super.key, required this.formItem});

  final FormItem formItem;

  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<DateTime> binding,
  ) async {
    final picked = await showDMMonthWheel(
      context,
      title: formItem.titleWithoutColon,
      initial: binding.value,
    );
    if (picked != null) {
      binding.didChange(picked);
    }
  }

  ///宽松解析年月值：优先 yyyy-MM-dd 整串，再退回 yyyy-MM 拆解
  ///（DateTime.tryParse 不接受 'yyyy-MM'，需手工拆）。
  static DateTime? _parseMonthValue(dynamic saved) {
    if (saved == null) {
      return null;
    }
    final text = '$saved';
    final direct = DateFormats.tryParse(text);
    if (direct != null) {
      return DateTime(direct.year, direct.month, 1);
    }
    final parts = text.split('-');
    if (parts.length < 2) {
      return null;
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year != null && month != null && month >= 1 && month <= 12) {
      return DateTime(year, month, 1);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<DateTime>(
      formItem: formItem,
      config: DFormFieldConfig<DateTime>(
        parseTransform: _parseMonthValue,
        saveTransform: (value) =>
            value == null ? null : DateFormats.month(value),
        displayTransform: (value) =>
            value == null ? '' : DateFormats.month(value),
      ),
      builder: (context, binding) => _dateSelectRow(
        context,
        formItem: formItem,
        binding: binding,
        onPick: (ctx) => _pick(ctx, binding),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 公共行渲染
// ---------------------------------------------------------------------------

/// 选择类字段通用行：占位文案 / 只读降级 / 尾部箭头 / 整行点击弹层。
Widget _dateSelectRow(
  BuildContext context, {
  required FormItem formItem,
  required DFormFieldBinding<dynamic> binding,
  required Future<void> Function(BuildContext context) onPick,
}) {
  final text = binding.displayText;
  return _selectRow(
    context,
    formItem: formItem,
    text: text,
    editable: binding.editable,
    errorText: binding.errorText,
    warningText: binding.warningText,
    onTap: () => onPick(context),
  );
}

Widget _selectRow(
  BuildContext context, {
  required FormItem formItem,
  required String text,
  required bool editable,
  required String? errorText,
  required String? warningText,
  required VoidCallback onTap,
}) {
  final theme = DMThemeData.of(context);
  final strings = theme.strings;
  final title = formItem.titleWithoutColon;
  if (!editable) {
    return DMRow(
      title: title,
      required: formItem.require,
      errorText: errorText,
      warningText: warningText,
      readOnly: true,
      child: Text(
        text.isEmpty ? strings.emptyPlaceholder : text,
        style: theme.bodyStyle.copyWith(color: theme.colors.textSub),
      ),
    );
  }
  return DMRow(
    title: title,
    required: formItem.require,
    errorText: errorText,
    warningText: warningText,
    onTap: onTap,
    trailing: const DMRowArrow(),
    child: Text(
      text.isEmpty ? strings.pleaseSelect(title) : text,
      textAlign: TextAlign.end,
      style: text.isEmpty ? theme.hintStyle : theme.bodyStyle,
    ),
  );
}

/// 时间范围字段内部值类型（不改外部协议，仅承载两个 TimeOfDay）。
class _DMTimeRangePair {
  const _DMTimeRangePair(this.start, this.end);

  final TimeOfDay start;
  final TimeOfDay end;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _DMTimeRangePair &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode => Object.hash(start, end);
}
