import 'package:dform_core/dform_core.dart';
import 'package:dform_mobile/dform_mobile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 日期/时间字段用例（M2）。
///
/// 值语义断言全部对齐 dform_core：
/// * DatePicker 保存 yyyy-MM-dd（format 只影响展示）；
/// * 日期范围保存 `[yyyy-MM-dd HH:mm:ss, ...]`；
/// * 年月保存/展示 yyyy-MM；时间保存 HH:mm。

Widget _app(DFormController controller, Widget child) {
  return DMTheme(
    data: DMThemeData.light,
    child: MaterialApp(
      home: Scaffold(
        backgroundColor: DMThemeData.light.colors.bg,
        body: DForm(
          controller: controller,
          builder: (items, customComponent) => child,
        ),
      ),
    ),
  );
}

/// 手机尺寸视口，保证日历 / 滚轮完整可见可点。
void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  tearDown(() {
    DMToast.dismiss();
  });

  testWidgets('DMDateField：初值回显、选日保存 core 格式、format 只影响展示',
      (tester) async {
    _usePhoneViewport(tester);
    final item = FormItem(
      component: 'DatePicker',
      name: 'auditDate',
      title: '审计日期',
      componentProps: const {'format': 'yyyy/MM/dd'},
      defaultValue: '2026-11-05',
    );
    final controller = DFormController();
    await tester.pumpWidget(_app(controller, DMDateField(formItem: item)));
    await tester.pumpAndSettle();

    // 初值：展示按 format，保存保持 core 格式
    expect(find.text('2026/11/05'), findsOneWidget);
    expect(controller.getValue('auditDate'), '2026-11-05');

    // 打开日历（初值月 2026-11），点 10 日再确定
    await tester.tap(find.text('2026/11/05'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10'));
    await tester.pump();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect(controller.value['auditDate'], '2026-11-10');
    expect(find.text('2026/11/10'), findsOneWidget);
  });

  testWidgets('DMDateRangeField：双段选保存两个日期（core 语义：完整时间格式）',
      (tester) async {
    _usePhoneViewport(tester);
    final item = FormItem(
      component: 'DatePicker',
      name: 'auditRange',
      title: '审计区间',
      componentProps: const {'type': 'daterange'},
      defaultValue: ['2026-11-05 09:30:00', '2026-11-08 18:00:00'],
    );
    final controller = DFormController();
    await tester.pumpWidget(_app(controller, DMDateRangeField(formItem: item)));
    await tester.pumpAndSettle();

    // 初值展示：默认格式 yyyy-MM-dd + rangeSeparator
    final initialText = find.text('2026-11-05至2026-11-08');
    expect(initialText, findsOneWidget);

    await tester.tap(initialText);
    await tester.pumpAndSettle();

    // 快捷区间 chips 存在
    expect(find.text('近 7 天'), findsOneWidget);
    expect(find.text('本月'), findsOneWidget);
    expect(find.text('上月'), findsOneWidget);

    // 先点开始（20）再点结束（26），底部出现「开始 X 至 Y」
    await tester.tap(find.text('20'));
    await tester.pump();
    await tester.tap(find.text('26').last);
    await tester.pump();
    expect(find.text('开始 2026-11-20 至 2026-11-26'), findsOneWidget);

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    // 保存格式与 core 的 DFormDateRangeField 一致：yyyy-MM-dd HH:mm:ss
    expect(controller.value['auditRange'],
        ['2026-11-20 00:00:00', '2026-11-26 00:00:00']);
  });

  testWidgets('DMMonthYearField：滚轮选 2026-03，展示与保存均为 yyyy-MM',
      (tester) async {
    _usePhoneViewport(tester);
    final item = FormItem(
      component: 'DatePicker',
      name: 'month',
      title: '费用月份',
      type: 'month',
      defaultValue: '2026-11',
    );
    final controller = DFormController();
    await tester.pumpWidget(
      _app(controller, DMMonthYearField(formItem: item)),
    );
    await tester.pumpAndSettle();

    expect(find.text('2026-11'), findsOneWidget);
    await tester.tap(find.text('2026-11'));
    await tester.pumpAndSettle();

    // 月列（第二个滚轮）从 11 月滚到 3 月：下标 10 → 2，每格 38px
    await tester.drag(
      find.byType(CupertinoPicker).last,
      const Offset(0, 38 * 8),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect(controller.value['month'], '2026-03');
    expect(find.text('2026-03'), findsOneWidget);
  });

  testWidgets('DMTimeField：默认值回显滚轮，确定后保存 HH:mm', (tester) async {
    _usePhoneViewport(tester);
    final item = FormItem(
      component: 'TimePicker',
      name: 'startTime',
      title: '开始时间',
      defaultValue: '09:41',
    );
    final controller = DFormController();
    await tester.pumpWidget(_app(controller, DMTimeField(formItem: item)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('09:41'));
    await tester.pumpAndSettle();

    // 滚轮初始回显 09:41
    expect(find.text('09'), findsWidgets);
    expect(find.text('41'), findsWidgets);

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(controller.value['startTime'], '09:41');
  });

  testWidgets('DMTimeField：step=15 时初始分钟向下取整到倍数', (tester) async {
    _usePhoneViewport(tester);
    final item = FormItem(
      component: 'TimePicker',
      name: 'stepTime',
      title: '提醒时间',
      componentProps: const {'step': 15},
      defaultValue: '09:41',
    );
    final controller = DFormController();
    await tester.pumpWidget(_app(controller, DMTimeField(formItem: item)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('09:41'));
    await tester.pumpAndSettle();

    // 41 分向下取整到 30
    expect(find.text('30'), findsWidgets);
    expect(find.text('41'), findsNothing);

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(controller.value['stepTime'], '09:30');
  });

  testWidgets('DMTimeRangeField：两段滚轮依次确认，保存 [HH:mm, HH:mm]',
      (tester) async {
    _usePhoneViewport(tester);
    final item = FormItem(
      component: 'TimePicker',
      name: 'serviceTime',
      title: '服务时间',
      componentProps: const {'type': 'timerange'},
      defaultValue: ['09:00', '18:00'],
    );
    final controller = DFormController();
    await tester.pumpWidget(_app(controller, DMTimeRangeField(formItem: item)));
    await tester.pumpAndSettle();

    expect(find.text('09:00至18:00'), findsOneWidget);
    await tester.tap(find.text('09:00至18:00'));
    await tester.pumpAndSettle();

    // 第一段：开始时间（回显 09:00），直接确认
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    // 第二段：结束时间（回显 18:00），直接确认
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect(
      controller.value['serviceTime'],
      ['09:00', '18:00'],
    );
  });
}
