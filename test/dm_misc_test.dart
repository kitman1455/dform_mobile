import 'package:dform_core/dform_core.dart';
import 'package:dform_mobile/src/fields/dm_misc_fields.dart';
import 'package:dform_mobile/src/fields/dm_upload_field.dart';
import 'package:dform_mobile/src/popups/dm_action_sheet.dart';
import 'package:dform_mobile/src/popups/dm_fullscreen_editor.dart';
import 'package:dform_mobile/src/theme/dm_theme.dart';
import 'package:dform_mobile/src/widgets/dm_button.dart';
import 'package:dform_mobile/src/widgets/dm_error_summary.dart';
import 'package:dform_mobile/src/widgets/dm_feedback.dart';
import 'package:dform_mobile/src/widgets/dm_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _sliderSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "score": {"type": "number", "title": "满意度", "x-component": "Slider",
        "x-component-props": {"min": 0, "max": 10, "step": 1}, "x-index": 0}
    }
  }
}
''';

const _rateSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "rate": {"type": "number", "title": "评级", "x-component": "Rate", "x-index": 0}
    }
  }
}
''';

const _uploadSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "files": {"type": "array", "title": "附件", "x-component": "Upload",
        "x-component-props": {"maxCount": 9}, "x-index": 0}
    }
  }
}
''';

const _uploadData =
    '{"files": [{"name": "a.png", "url": "https://example.com/a.png"},'
    ' {"name": "b.png", "url": "https://example.com/b.png"}]}';

///用 DForm.builder 直接摆放字段，绕开 mapper，字段仍挂在 scope 上可被 controller 读写。
Widget _hostApp(
  DFormController controller,
  String schema, {
  String? data,
  required Widget Function(List<FormItem> items) field,
}) {
  return DMTheme(
    data: DMThemeData.light,
    child: MaterialApp(
      home: Scaffold(
        backgroundColor: DMThemeData.light.colors.bg,
        body: DForm(
          jsonSchema: schema,
          dataSchema: data,
          controller: controller,
          builder: (items, _) => field(items),
        ),
      ),
    ),
  );
}

void main() {
  tearDown(() {
    DMToast.dismiss();
  });

  testWidgets('DMSliderField：初值回显，拖动结束后落值', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_hostApp(
      controller,
      _sliderSchema,
      data: '{"score": 3}',
      field: (items) => DMSliderField(formItem: items.first),
    ));
    await tester.pumpAndSettle();

    expect(controller.value['score'], 3);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    // 从滑块中心向右拖满 -> 最大值 10
    final width = tester.getSize(find.byType(Slider)).width;
    await tester.drag(
      find.byType(Slider),
      Offset(width / 2 + 40, 0),
    );
    await tester.pumpAndSettle();

    expect(controller.value['score'], 10);
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('DMRateField：点第 3 颗星值为 3', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_hostApp(
      controller,
      _rateSchema,
      field: (items) => DMRateField(formItem: items.first),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.star).at(2));
    await tester.pump();

    expect(controller.value['rate'], 3);
  });

  testWidgets('DMUploadField：初始化 / 追加 / 删除', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_hostApp(
      controller,
      _uploadSchema,
      data: _uploadData,
      field: (items) => DMUploadField(
        formItem: items.first,
        picker: (_) async =>
            const [DMUploadFile(name: 'c.png', url: 'https://example.com/c.png')],
      ),
    ));
    await tester.pumpAndSettle();

    // 初始 2 个 url 附件回显为 2 个缩略格
    expect(find.byType(Image), findsNWidgets(2));
    expect(find.text('2 / 9'), findsOneWidget);
    expect((controller.value['files'] as List).length, 2);
    expect(find.byIcon(Icons.insert_drive_file), findsNothing);

    // 注入 picker 返回 1 个新文件 -> 3 个
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsNWidgets(3));
    expect(find.text('3 / 9'), findsOneWidget);
    expect((controller.value['files'] as List).length, 3);

    // 角标删除 -> 确认 -> 2 个
    await tester.tap(find.byType(DMClearIcon).first);
    await tester.pumpAndSettle();
    expect(find.text('确定移除该附件？'), findsOneWidget);

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect((controller.value['files'] as List).length, 2);
    expect(find.byType(Image), findsNWidgets(2));
    expect(find.text('2 / 9'), findsOneWidget);
  });

  testWidgets('showDMActionSheet：danger 红色 / 执行动作 / 取消关闭', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      DMTheme(
        data: DMThemeData.light,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: DMButton(
                  label: '打开',
                  onPressed: () => showDMActionSheet<void>(
                    context,
                    title: '更多操作',
                    actions: [
                      DMActionItem(
                          label: '收藏', icon: Icons.favorite_outline,
                          onTap: () => tapped = true),
                      const DMActionItem(
                          label: '删除', icon: Icons.delete, danger: true),
                      const DMActionItem(label: '仅说明项，不可点'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 弹出层
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('更多操作'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);

    // danger 项走 danger 色；说明项整体存在
    final deleteStyle = tester.widget<Text>(find.text('删除')).style;
    expect(deleteStyle?.color, DMThemeData.light.colors.danger);

    // 点动作项：弹层关闭并执行回调
    await tester.tap(find.text('收藏'));
    await tester.pumpAndSettle();
    expect(find.text('更多操作'), findsNothing);
    expect(tapped, isTrue);

    // 再次打开后点「取消」关闭
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('更多操作'), findsNothing);
  });

  testWidgets('DMErrorSummary：count > 0 渲染，count = 0 不渲染', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DMErrorSummary(count: 2, onLocate: null)),
      ),
    );
    expect(find.text('有 2 项需要修改'), findsOneWidget);
    expect(find.text('定位 ›'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DMErrorSummary(count: 0, onLocate: null)),
      ),
    );
    expect(find.text('有 0 项需要修改'), findsNothing);
    expect(find.text('定位'), findsNothing);
  });

  testWidgets('DMFullscreenEditor：完成回传；改后取消需确认', (tester) async {
    String? result;
    Future<void> openEditor(BuildContext context) async {
      result = await showDMFullscreenEditor(
        context,
        title: '备注',
        initialText: 'hello',
        maxLength: 100,
      );
    }

    await tester.pumpWidget(
      DMTheme(
        data: DMThemeData.light,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: DMButton(label: '编辑', onPressed: () => openEditor(context)),
              ),
            ),
          ),
        ),
      ),
    );

    // 输入文本点「完成」回传新值
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '新的内容');
    await tester.pump();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(result, '新的内容');

    // 有改动后取消：先确认再退出，回传 null
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'hello world');
    await tester.pump();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();

    expect(find.text('放弃本次编辑？'), findsOneWidget);
    expect(find.text('已输入的内容将不会保存'), findsOneWidget);

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.text('备注'), findsNothing);
  });
}
