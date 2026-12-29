import 'package:dform_core/dform_core.dart';
import 'package:dform_mobile/dform_mobile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _singleSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "city": {
        "type": "string",
        "title": "城市",
        "x-component": "Select",
        "x-index": 0,
        "enum": [
          {"label": "北京", "value": "bj"},
          {"label": "上海", "value": "sh"},
          {"label": "广州", "value": "gz"}
        ]
      }
    }
  }
}
''';

const _multiSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "city": {
        "type": "string",
        "title": "城市",
        "x-component": "Select",
        "x-component-props": {"multiple": true},
        "x-index": 0,
        "enum": [
          {"label": "北京", "value": "bj"},
          {"label": "上海", "value": "sh"},
          {"label": "广州", "value": "gz"},
          {"label": "深圳", "value": "sz"}
        ]
      }
    }
  }
}
''';

const _radioSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "city": {
        "type": "string",
        "title": "城市",
        "x-component": "Radio.Group",
        "x-index": 0,
        "enum": [
          {"label": "甲", "value": "1"},
          {"label": "乙", "value": "2"},
          {"label": "丙", "value": "3"}
        ]
      }
    }
  }
}
''';

const _cascadeSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "city": {
        "type": "string",
        "title": "城市",
        "x-component": "Cascader",
        "x-index": 0,
        "enum": [
          {
            "label": "浙江", "value": "zj",
            "children": [
              {
                "label": "杭州", "value": "hz",
                "children": [{"label": "西湖", "value": "xh"}]
              }
            ]
          },
          {
            "label": "广东", "value": "gd",
            "children": [{"label": "深圳", "value": "sz"}]
          }
        ]
      }
    }
  }
}
''';

const _treeSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "dept": {
        "type": "string",
        "title": "成员",
        "x-component": "TreeSelect",
        "x-component-props": {"multiple": true},
        "x-index": 0,
        "enum": [
          {
            "label": "总经办", "value": "1",
            "children": [
              {"label": "张三", "value": "11"},
              {"label": "李四", "value": "12"}
            ]
          },
          {
            "label": "研发部", "value": "2",
            "children": [{"label": "王五", "value": "21"}]
          }
        ]
      }
    }
  }
}
''';

Widget _app(
  DFormController controller,
  String schema,
  Widget Function(List<FormItem>) body,
) {
  return DMTheme(
    data: DMThemeData.light,
    child: MaterialApp(
      home: Scaffold(
        body: DForm(
          jsonSchema: schema,
          controller: controller,
          builder: (items, _) => body(items),
        ),
      ),
    ),
  );
}

void main() {
  tearDown(DMToast.dismiss);

  testWidgets('单选：弹层点选回写 value 与行内 label', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(
      _app(
        controller,
        _singleSchema,
        (items) => Column(
          children: [DMSingleSelectField(formItem: items.first)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('城市'), findsOneWidget);
    expect(find.text('请选择城市'), findsOneWidget);

    await tester.tap(find.text('请选择城市'));
    await tester.pumpAndSettle();
    // 弹层列表展开
    expect(find.text('上海'), findsOneWidget);

    await tester.tap(find.text('上海'));
    await tester.pumpAndSettle();
    expect(controller.value['city'], 'sh');
    // 行内回显 label
    expect(find.text('上海'), findsOneWidget);
  });

  testWidgets('多选：勾两项确定后保存为 List', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(
      _app(
        controller,
        _multiSchema,
        (items) => Column(
          children: [DMMultiSelectField(formItem: items.first)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('请选择城市'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('北京'));
    await tester.pump();
    await tester.tap(find.text('上海').first);
    await tester.pump();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    final saved = controller.value['city'];
    expect(saved, isA<List<dynamic>>());
    expect((saved as List).length, 2);
    expect(saved.contains('bj'), true);
    expect(saved.contains('sh'), true);
    expect(find.text('北京、上海'), findsOneWidget);
  });

  testWidgets('单选组：行内点第 2 项直接生效', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(
      _app(
        controller,
        _radioSchema,
        (items) => Column(
          children: [DMRadioGroupField(formItem: items.first)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('甲'), findsOneWidget);
    expect(find.text('乙'), findsOneWidget);

    await tester.tap(find.text('乙'));
    await tester.pumpAndSettle();
    expect(controller.value['city'], '2');
  });

  testWidgets('级联：三层选到叶子，展示路径拼接', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(
      _app(
        controller,
        _cascadeSchema,
        (items) => Column(
          children: [DMCascaderField(formItem: items.first)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('请选择城市'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('浙江'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('杭州'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('西湖'));
    await tester.pumpAndSettle();

    expect(controller.value['city'], 'xh');
    expect(find.text('浙江 / 杭州 / 西湖'), findsOneWidget);
  });

  testWidgets('树多选：父子联动三态并保存叶子集', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(
      _app(
        controller,
        _treeSchema,
        (items) => Column(
          children: [DMTreeSelectField(formItem: items.first)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('请选择成员'));
    await tester.pumpAndSettle();

    // 展开首个父节点
    await tester.tap(find.byIcon(Icons.chevron_right).first);
    await tester.pumpAndSettle();

    // 勾一个子节点：父半选、子全选
    await tester.tap(find.text('张三'));
    await tester.pumpAndSettle();
    final marks = find.byType(DMCheckMark);
    expect(marks, findsNWidgets(4));
    final parentMark = tester.widget<DMCheckMark>(marks.at(0));
    expect(parentMark.selected, false);
    expect(parentMark.half, true);
    final childMark = tester.widget<DMCheckMark>(marks.at(1));
    expect(childMark.selected, true);
    expect(childMark.half, false);

    // 勾父节点：子孙全选
    await tester.tap(find.text('总经办'));
    await tester.pumpAndSettle();
    final afterParent = tester.widget<DMCheckMark>(marks.at(0));
    expect(afterParent.selected, true);
    expect(afterParent.half, false);

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    final saved = controller.value['dept'];
    expect(saved, isA<List<dynamic>>());
    expect((saved as List).length, 2);
    expect(saved.contains('11'), true);
    expect(saved.contains('12'), true);
    expect(find.text('张三、李四'), findsOneWidget);
  });
}
