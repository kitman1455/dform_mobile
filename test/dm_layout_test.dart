import 'package:dform_core/dform_core.dart';
import 'package:dform_mobile/dform_mobile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 分组布局用例：4 个 Input（3 个带 group prop，其中 1 个 hidden）+ 1 个补充信息字段
const _layoutSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "a1": {"type": "string", "title": "姓名", "x-component": "Input", "x-index": 0,
        "x-component-props": {"group": "基本信息"}},
      "a2": {"type": "string", "title": "手机号", "x-component": "Input", "x-index": 1,
        "x-component-props": {"group": "基本信息"}},
      "h1": {"type": "string", "title": "隐藏字段", "x-component": "Input", "x-index": 2,
        "x-display": "hidden", "x-component-props": {"group": "基本信息"}},
      "b1": {"type": "string", "title": "备注", "x-component": "Input", "x-index": 3,
        "x-component-props": {"group": "补充信息"}}
    }
  }
}
''';

/// 数组容器用例：type: array + items 模板（项内一个手机号 Input）
const _arraySchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "contacts": {
        "type": "array",
        "title": "紧急联系人",
        "x-index": 0,
        "items": {
          "type": "object",
          "properties": {
            "phone": {"type": "string", "title": "手机号", "x-component": "Input", "x-index": 0}
          }
        }
      }
    }
  }
}
''';

/// 子表单容器用例：type: object 子节点
const _objectSchema = '''
{
  "schema": {
    "type": "object",
    "properties": {
      "info": {
        "type": "object",
        "title": "基本信息",
        "x-index": 0,
        "properties": {
          "name": {"type": "string", "title": "姓名", "x-component": "Input", "x-index": 0}
        }
      }
    }
  }
}
''';

/// 主题 + MaterialApp 包装（对齐 dm_m0_test.dart 写法）
Widget _wrap(Widget child, {DMThemeData theme = DMThemeData.light}) {
  return DMTheme(
    data: theme,
    child: MaterialApp(
      home: Scaffold(
        backgroundColor: theme.colors.bg,
        body: child,
      ),
    ),
  );
}

void main() {
  tearDown(() {
    DMToast.dismiss();
    DFormFeedback.instance = null;
  });

  testWidgets('DMFormLayout：按 group prop 分组，hidden 字段跳过', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_wrap(DForm(
      jsonSchema: _layoutSchema,
      controller: controller,
      scrollable: false,
      builder: (items, _) => DMFormLayout(
        items: items,
        itemBuilder: (item) =>
            const DMMapperFactory().mapperWidget(item) ??
            const SizedBox.shrink(),
      ),
    )));
    await tester.pumpAndSettle();

    // 两个组标题
    expect(find.text('基本信息'), findsOneWidget);
    expect(find.text('补充信息'), findsOneWidget);
    expect(find.byType(DMGroup), findsNWidgets(2));

    // 字段渲染
    expect(find.text('姓名'), findsOneWidget);
    expect(find.text('手机号'), findsOneWidget);
    expect(find.text('备注'), findsOneWidget);

    // hidden 字段不渲染
    expect(find.text('隐藏字段'), findsNothing);
  });

  testWidgets('DMFormLayout：无 group prop 时按 groupSize 分块', (tester) async {
    final items = [
      FormItem(name: 'f1', title: '字段一', type: 'string'),
      FormItem(name: 'f2', title: '字段二', type: 'string'),
      FormItem(name: 'f3', title: '字段三', type: 'string'),
    ];
    await tester.pumpWidget(_wrap(SingleChildScrollView(
      child: DMFormLayout(
        items: items,
        groupSize: 2,
        itemBuilder: (item) => Text(item.title ?? ''),
      ),
    )));
    await tester.pump();

    // 3 个字段每 2 个一组 → 2 张卡（无组标题）
    expect(find.byType(DMGroup), findsNWidgets(2));
    expect(find.text('字段一'), findsOneWidget);
    expect(find.text('字段二'), findsOneWidget);
    expect(find.text('字段三'), findsOneWidget);
  });

  testWidgets('DMFormGrid：两列按行切分，不足补空', (tester) async {
    await tester.pumpWidget(_wrap(SingleChildScrollView(
      child: const DMFormGrid(
        crossAxisCount: 2,
        children: [
          Text('左一'),
          Text('右一'),
          Text('左二'),
        ],
      ),
    )));
    await tester.pump();

    expect(find.byType(Row), findsNWidgets(2));
    expect(find.text('左一'), findsOneWidget);
    expect(find.text('右一'), findsOneWidget);
    expect(find.text('左二'), findsOneWidget);
  });

  testWidgets('DMFormStep：下一步切步，onBeforeNext 返回 false 不前进', (tester) async {
    var blockFirst = true;
    var finishCount = 0;
    await tester.pumpWidget(_wrap(DMFormStep(
      steps: [
        DMFormStepItem(title: '第一步', builder: (_) => const Text('步骤一内容')),
        DMFormStepItem(title: '第二步', builder: (_) => const Text('步骤二内容')),
        DMFormStepItem(title: '第三步', builder: (_) => const Text('步骤三内容')),
      ],
      onBeforeNext: (step) async => step == 0 ? !blockFirst : true,
      onFinish: () => finishCount++,
    )));
    await tester.pump();

    IndexedStack stack() =>
        tester.widget<IndexedStack>(find.byType(IndexedStack));

    // 步骤条标题都在
    expect(find.text('第一步'), findsOneWidget);
    expect(find.text('第三步'), findsOneWidget);
    expect(stack().index, 0);
    expect(find.text('下一步'), findsOneWidget);
    // 第一步不显示上一步
    expect(find.text('上一步'), findsNothing);

    // onBeforeNext 返回 false：停在第一步
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(stack().index, 0);

    // 放行后前进到第二步
    blockFirst = false;
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(stack().index, 1);
    expect(find.text('上一步'), findsOneWidget);

    // 再进到第三步：按钮变「提交」
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(stack().index, 2);
    expect(find.text('提交'), findsOneWidget);

    // 点提交触发 onFinish
    await tester.tap(find.text('提交'));
    await tester.pumpAndSettle();
    expect(finishCount, 1);
  });

  testWidgets('DMFormTab：点击页签切换内容索引', (tester) async {
    await tester.pumpWidget(_wrap(DMFormTab(
      tabs: [
        DMFormTabItem(label: '基本信息', builder: (_) => const Text('页签一内容')),
        DMFormTabItem(label: '其他信息', builder: (_) => const Text('页签二内容')),
      ],
    )));
    await tester.pump();

    IndexedStack stack() =>
        tester.widget<IndexedStack>(find.byType(IndexedStack));

    expect(find.text('基本信息'), findsOneWidget);
    expect(find.text('其他信息'), findsOneWidget);
    expect(stack().index, 0);

    await tester.tap(find.text('其他信息'));
    await tester.pump();
    expect(stack().index, 1);

    await tester.tap(find.text('基本信息'));
    await tester.pump();
    expect(stack().index, 0);
  });

  testWidgets('DMFormCollapse：默认展开第一组，点击头部折叠', (tester) async {
    await tester.pumpWidget(_wrap(SingleChildScrollView(
      child: DMFormCollapse(
        groups: const [
          DMFormCollapseItem(
            title: '第一组',
            badgeCount: 3,
            children: [Text('第一组内容')],
          ),
          DMFormCollapseItem(
            title: '第二组',
            children: [Text('第二组内容')],
          ),
        ],
      ),
    )));
    await tester.pumpAndSettle();

    // 默认只展开第一组
    expect(find.text('第一组内容'), findsOneWidget);
    expect(find.text('第二组内容'), findsNothing);
    expect(find.text('3'), findsOneWidget);

    // 点头部收起第一组（AnimatedSize 需 pumpAndSettle）
    await tester.tap(find.text('第一组'));
    await tester.pumpAndSettle();
    expect(find.text('第一组内容'), findsNothing);

    // 点第二组展开
    await tester.tap(find.text('第二组'));
    await tester.pumpAndSettle();
    expect(find.text('第二组内容'), findsOneWidget);
  });

  testWidgets('DMFormDetail：只读描述列表，空值回退占位', (tester) async {
    await tester.pumpWidget(_wrap(const SingleChildScrollView(
      child: DMFormDetail(
        groupTitle: '报销信息',
        entries: [
          DMFormDetailEntry(label: '报销人', value: '张伟'),
          DMFormDetailEntry(label: '备注', value: ''),
        ],
      ),
    )));
    await tester.pump();

    expect(find.text('报销信息'), findsOneWidget);
    expect(find.text('报销人'), findsOneWidget);
    expect(find.text('张伟'), findsOneWidget);
    // 文案表 emptyPlaceholder 为空串时回退 '-'
    expect(find.text('-'), findsOneWidget);
  });

  testWidgets('DMObjectField：子表单容器包成 DMGroup，内层值回写外层', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_wrap(SingleChildScrollView(
      child: DForm(
        jsonSchema: _objectSchema,
        controller: controller,
        scrollable: false,
        builder: (items, _) => DMObjectField(formItem: items.first),
      ),
    )));
    await tester.pumpAndSettle();

    expect(find.byType(DMGroup), findsOneWidget);
    expect(find.text('基本信息'), findsOneWidget);
    expect(find.text('姓名'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '张三');
    await tester.pump();

    final info = controller.value['info'] as Map?;
    expect(info?['name'], '张三');
  });

  testWidgets('DMArrayCardsField：新增一项后 controller 值数组长度 +1', (tester) async {
    final controller = DFormController();
    final listController = DFormNestedListController();
    await tester.pumpWidget(_wrap(SingleChildScrollView(
      child: DForm(
        jsonSchema: _arraySchema,
        controller: controller,
        scrollable: false,
        builder: (items, _) => DMArrayCardsField(
          formItem: items.first,
          controller: listController,
        ),
      ),
    )));
    await tester.pumpAndSettle();

    expect(find.text('紧急联系人'), findsOneWidget);
    expect(find.text('第 1 项'), findsNothing);

    // 点 core 默认的新增按钮
    await tester.tap(find.text('新增'));
    await tester.pumpAndSettle();

    expect((controller.value['contacts'] as List).length, 1);
    expect(find.text('第 1 项'), findsOneWidget);
    expect(find.text('手机号'), findsOneWidget);
    expect(find.text('删除'), findsOneWidget);

    // 通过 core 的列表控制器再追加一项
    listController.append();
    await tester.pumpAndSettle();
    expect((controller.value['contacts'] as List).length, 2);
    expect(find.text('第 2 项'), findsOneWidget);
  });

  testWidgets('DMArrayItemsField：新增后渲染紧凑行', (tester) async {
    final controller = DFormController();
    await tester.pumpWidget(_wrap(SingleChildScrollView(
      child: DForm(
        jsonSchema: _arraySchema,
        controller: controller,
        scrollable: false,
        builder: (items, _) => DMArrayItemsField(formItem: items.first),
      ),
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('新增'));
    await tester.pumpAndSettle();

    expect((controller.value['contacts'] as List).length, 1);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('手机号'), findsOneWidget);
    expect(find.byType(DMClearIcon), findsOneWidget);
  });
}
