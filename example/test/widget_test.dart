import 'package:dform_mobile/dform_mobile.dart';
import 'package:dform_mobile_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    dmGalleryTeardown();
  });

  testWidgets('画廊：底部导航在三大板块间切换', (tester) async {
    await tester.pumpWidget(const DMGalleryApp());
    await tester.pumpAndSettle();

    // 初始为基础组件板块
    expect(find.text('输入与文本'), findsOneWidget);
    expect(find.text('选择体系'), findsOneWidget);

    await tester.tap(find.text('动态表单').last);
    await tester.pumpAndSettle();
    expect(find.text('差旅报销单'), findsOneWidget);
    expect(find.text('员工信息卡'), findsOneWidget);

    await tester.tap(find.text('自定义表单').last);
    await tester.pumpAndSettle();
    expect(find.text('两列栅格短字段'), findsOneWidget);
    expect(find.text('分步表单'), findsOneWidget);
  });

  testWidgets('画廊：列表 → 二级页（第一版跳页风格）', (tester) async {
    await tester.pumpWidget(const DMGalleryApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('输入与文本'));
    await tester.pumpAndSettle();
    expect(find.text('输入 / 文本 / 开关'), findsOneWidget);
    expect(find.text('单行文本'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('输入与文本'), findsOneWidget);

    await tester.tap(find.text('校验与错误'));
    await tester.pumpAndSettle();
    expect(find.text('提交校验'), findsOneWidget);
    expect(find.text('清空错误'), findsOneWidget);
  });

  testWidgets('画廊：动态表单二级页可提交回显', (tester) async {
    await tester.pumpWidget(const DMGalleryApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('动态表单').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('差旅报销单'));
    await tester.pumpAndSettle();
    expect(find.text('差旅报销单 · 一份 Schema 渲染'), findsOneWidget);

    // 必填为空提交 → 拦截提示（提交按钮在底部固定栏，长表单不影响点按）
    await tester.tap(find.text('提交'));
    await tester.pump();
    expect(find.text('提交被拦截，请检查标红字段'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('画廊：明暗切换生效', (tester) async {
    await tester.pumpWidget(const DMGalleryApp());
    await tester.pumpAndSettle();

    expect(dmGalleryDark.value, false);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined).first);
    await tester.pumpAndSettle();
    expect(dmGalleryDark.value, true);
    expect(DMThemeData.of(tester.element(find.text('输入与文本'))).isDark, true);
  });
}
