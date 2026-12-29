import 'package:dform_core/dform_core.dart';
import 'package:dform_mobile/dform_mobile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _schema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "name": {"type": "string", "title": "报销人", "x-component": "Input", "x-index": 0},
      "secret": {"type": "string", "title": "密码", "x-component": "Input.Password", "x-index": 1},
      "amount": {"type": "string", "title": "报销金额", "x-component": "InputNumber", "x-index": 2},
      "remark": {"type": "string", "title": "备注", "x-component": "Input.TextArea", "x-index": 3},
      "agree": {"type": "boolean", "title": "已阅读", "x-component": "Switch", "x-index": 4},
      "dept": {"type": "string", "title": "部门", "x-component": "Input", "required": true, "x-index": 5}
    }
  }
}
''';

const _data = '{"name": "张伟", "amount": "1280", "agree": true}';

Widget _app(DFormController controller, {DMThemeData theme = DMThemeData.light}) {
  return DMTheme(
    data: theme,
    child: MaterialApp(
      home: Scaffold(
        backgroundColor: theme.colors.bg,
        body: DForm(
          jsonSchema: _schema,
          dataSchema: _data,
          mapperFactory: const DMMapperFactory(),
          controller: controller,
        ),
      ),
    ),
  );
}

void main() {
  tearDown(() {
    DMToast.dismiss();
    DFormFeedback.instance = null;
  });

  testWidgets('M0：五个基础字段渲染与取值', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    expect(find.text('报销人'), findsOneWidget);
    expect(find.text('密码'), findsOneWidget);
    expect(find.text('备注'), findsOneWidget);
    expect(find.text('已阅读'), findsOneWidget);

    // 初值回显
    expect(find.text('张伟'), findsOneWidget);
    expect(find.text('1280'), findsOneWidget);

    // 输入同步到 controller
    await tester.enterText(find.byType(TextField).first, '李娜');
    await tester.pump();
    expect(controller.value['name'], '李娜');

    // 开关切换（点开关本体）
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(controller.value['agree'], false);
  });

  testWidgets('M0：必填校验失败且不弹提示，错误文案在行内', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    final ok = await controller.submit(showMessage: false);
    await tester.pumpAndSettle();

    expect(ok, false);
    expect(find.text('部门不能为空'), findsOneWidget);
  });

  testWidgets('M0：暗色主题生效，表面色与文字色切换', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_app(controller, theme: DMThemeData.dark));
    await tester.pumpAndSettle();

    final ctx = tester.element(find.text('报销人'));
    final theme = DMThemeData.of(ctx);
    expect(theme.isDark, true);
    expect(theme.colors.surface, DMColorTokens.dark.surface);
    expect(theme.colors.text, DMColorTokens.dark.text);

    // 暗色下分组卡片有描边、底色为暗色表面
    await tester.pumpWidget(
      DMTheme(
        data: DMThemeData.dark,
        child: MaterialApp(
          home: Scaffold(
            body: DMGroup(
              title: '分组',
              children: const [DMRow(title: '行')],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(DMGroup),
        matching: find.byType(Container),
      ).first,
    );
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.color, DMColorTokens.dark.surface);
    expect(decoration.border, isNotNull);
  });

  testWidgets('M0：DMFeedback 安装后校验失败走 Toast', (tester) async {
    DMFeedback.install();
    expect(DFormFeedback.instance, isA<DMFeedback>());

    final controller = DFormController();
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    final ok = await controller.submit();
    await tester.pump();
    expect(ok, false);
    expect(find.text('请检查表单填写内容'), findsOneWidget);

    // 2s 后自动消失
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('请检查表单填写内容'), findsNothing);
  });
}
