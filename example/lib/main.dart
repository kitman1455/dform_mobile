import 'dart:convert';

import 'package:dform_core/dform_core.dart';
import 'package:dform_mobile/dform_mobile.dart';
import 'package:flutter/material.dart';

/// dform_mobile 全组件画廊。
///
/// 首页为分区列表（基础组件 / 动态表单 / 自定义表单三大板块），
/// 点击跳转二级页面；底部 NavigationBar 在三大板块间切换，
/// 每个板块内仍是「列表 → 二级页」的第一版风格。
///
/// 顶栏随时切换 light / dark，所有组件实时跟随主题 Token。
void main() {
  DMFeedback.install();
  runApp(const DMGalleryApp());
}

/// 测试辅助：复位全局画廊状态（明暗开关）。
void dmGalleryTeardown() {
  dmGalleryDark.value = false;
}

/// 全局明暗开关（画廊用；业务应由宿主设置或系统亮度决定）。
final ValueNotifier<bool> dmGalleryDark = ValueNotifier<bool>(false);

class DMGalleryApp extends StatelessWidget {
  const DMGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: dmGalleryDark,
      builder: (context, dark, _) {
        final theme = dark ? DMThemeData.dark : DMThemeData.light;
        return DMTheme(
          data: theme,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(brightness: theme.brightness),
            home: const GalleryHomePage(),
          ),
        );
      },
    );
  }
}

/// 顶栏明暗切换。
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    return IconButton(
      tooltip: '切换明暗',
      onPressed: () => dmGalleryDark.value = !dmGalleryDark.value,
      icon: Icon(
        theme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        color: theme.colors.textSub,
      ),
    );
  }
}

/// 小节标题（画廊分层用）。
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
      child: Text(text, style: theme.captionStyle),
    );
  }
}

// ---------------------------------------------------------------------------
// 首页：底部 NavigationBar 三大板块，各板块内列表跳二级页
// ---------------------------------------------------------------------------
class GalleryHomePage extends StatefulWidget {
  const GalleryHomePage({super.key});

  @override
  State<GalleryHomePage> createState() => _GalleryHomePageState();
}

class _GalleryHomePageState extends State<GalleryHomePage> {
  int _board = 0;

  static const _boards = ['基础组件', '动态表单', '自定义表单'];

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Scaffold(
      backgroundColor: theme.colors.bg,
      appBar: AppBar(
        backgroundColor: theme.colors.bg,
        surfaceTintColor: theme.colors.bg,
        title: Text('dform_mobile 画廊', style: theme.titleStyle),
        actions: const [ThemeToggle()],
      ),
      body: IndexedStack(
        index: _board,
        children: const [
          BasicBoard(),
          SchemaBoard(),
          CustomBoard(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: colors.surface,
        indicatorColor: colors.brandWeak,
        surfaceTintColor: colors.surface,
        selectedIndex: _board,
        onDestinationSelected: (i) => setState(() => _board = i),
        destinations: [
          for (var i = 0; i < _boards.length; i++)
            NavigationDestination(
              icon: Icon(
                _boardIcon(i),
                color: colors.textSub,
              ),
              selectedIcon: Icon(
                _boardIcon(i),
                color: colors.brand,
              ),
              label: _boards[i],
            ),
        ],
      ),
    );
  }

  static IconData _boardIcon(int i) => switch (i) {
        0 => Icons.widgets_outlined,
        1 => Icons.description_outlined,
        _ => Icons.dashboard_customize_outlined,
      };
}

/// 二级页入口卡片：图标 + 标题 + 副标题 + 箭头，点击进二级页。
class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.page,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget page;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(theme.radiusCard),
          border:
              theme.isDark ? Border.all(color: colors.divider) : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: colors.brand),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.labelStyle),
                  const SizedBox(height: 2),
                  Text(subtitle, style: theme.captionStyle),
                ],
              ),
            ),
            DMChevronRight(color: colors.placeholder),
          ],
        ),
      ),
    );
  }
}

/// 分区列表通用骨架。
class BoardBody extends StatelessWidget {
  const BoardBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          children[i],
        ],
      ],
    );
  }
}

/// 二级页骨架：导航（含返回 + 明暗切换）+ 内容 + 可选底部栏。
class DemoPage extends StatelessWidget {
  const DemoPage({
    super.key,
    required this.title,
    required this.child,
    this.bottomBar,
  });

  final String title;
  final Widget child;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    return Scaffold(
      backgroundColor: theme.colors.bg,
      appBar: AppBar(
        backgroundColor: theme.colors.bg,
        surfaceTintColor: theme.colors.bg,
        title: Text(title, style: theme.titleStyle),
        actions: const [ThemeToggle()],
      ),
      body: child,
      bottomNavigationBar: bottomBar,
    );
  }
}

/// 独立字段展示：不走完整表单，仅渲染组件形态。
Widget _fieldHost(FormItem item) {
  return const DMMapperFactory().mapperWidget(item) ?? const SizedBox.shrink();
}

FormItem _fi(String name, String title, String component,
    [Map<String, dynamic>? props, List<Map<String, dynamic>>? options]) {
  return FormItem(
    name: name,
    title: title,
    component: component,
    componentProps: props,
    originalJsonMap: options == null ? null : {'enum': options},
  );
}

// ---------------------------------------------------------------------------
// 板块 1 · 基础组件（列表 → 各分类二级页）
// ---------------------------------------------------------------------------
class BasicBoard extends StatelessWidget {
  const BasicBoard({super.key});

  static const _plain = [
    {'label': '差旅交通', 'value': 'trip'},
    {'label': '住宿费', 'value': 'hotel'},
    {'label': '餐饮招待', 'value': 'meal'},
    {'label': '办公采购', 'value': 'office'},
  ];

  @override
  Widget build(BuildContext context) {
    return BoardBody(
      children: [
        EntryCard(
          title: '输入与文本',
          subtitle: 'Input / Password / InputNumber / Switch / TextArea / PreviewText / Editable',
          icon: Icons.edit_outlined,
          page: const InputDemoPage(),
        ),
        EntryCard(
          title: '选择体系',
          subtitle: '单多选平铺 / Radio / Checkbox / Cascader / TreeSelect / Transfer / SelectTable',
          icon: Icons.checklist_outlined,
          page: SelectDemoPage(plain: _plain),
        ),
        EntryCard(
          title: '日期时间',
          subtitle: 'Date / Range / Month / Time / TimeRange / DateTime',
          icon: Icons.event_outlined,
          page: const DateDemoPage(),
        ),
        EntryCard(
          title: '数值与附件',
          subtitle: 'Slider / Rate / Upload / Signature',
          icon: Icons.attach_file_outlined,
          page: const ValueDemoPage(),
        ),
        EntryCard(
          title: '弹层与反馈',
          subtitle: 'ActionSheet / 图片预览 / Toast / Confirm / Loading / 全屏编辑',
          icon: Icons.layers_outlined,
          page: const PopupDemoPage(),
        ),
        EntryCard(
          title: '校验与错误',
          subtitle: '必填校验 / 错误汇总 / 定位首个错误',
          icon: Icons.error_outline,
          page: const ErrorDemoPage(),
        ),
      ],
    );
  }
}

// ---- 输入与文本 ----
class InputDemoPage extends StatelessWidget {
  const InputDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: '输入与文本',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: DMGroup(
          title: '输入 / 文本 / 开关',
          children: [
            _fieldHost(_fi('t1', '单行文本', 'Input')),
            _fieldHost(_fi('t2', '密码', 'Input.Password')),
            _fieldHost(_fi('t3', '数字', 'InputNumber')),
            _fieldHost(_fi('t4', '开关', 'Switch')),
            _fieldHost(_fi('t5', '多行文本（垂直）', 'Input.TextArea')),
            _fieldHost(_fi('t6', '只读文本', 'PreviewText')),
            _fieldHost(_fi('t7', '行内编辑', 'Editable')),
          ],
        ),
      ),
    );
  }
}

// ---- 选择体系 ----
class SelectDemoPage extends StatelessWidget {
  const SelectDemoPage({super.key, required this.plain});

  final List<Map<String, dynamic>> plain;

  static const _tree = [
    {
      'label': '研发中心',
      'value': 'rd',
      'children': [
        {'label': '平台组', 'value': 'rd-p'},
        {'label': '数据组', 'value': 'rd-d'},
      ]
    },
    {
      'label': '市场部',
      'value': 'mkt',
      'children': [
        {'label': '品牌', 'value': 'mkt-b'},
      ]
    },
  ];

  static const _cascade = [
    {
      'label': '广东省',
      'value': 'gd',
      'children': [
        {
          'label': '广州市',
          'value': 'gz',
          'children': [
            {'label': '天河区', 'value': 'th'},
          ]
        },
        {
          'label': '深圳市',
          'value': 'sz',
          'children': [
            {'label': '南山区', 'value': 'ns'},
          ]
        },
      ]
    },
    {
      'label': '四川省',
      'value': 'sc',
      'children': [
        {
          'label': '成都市',
          'value': 'cd',
          'children': [
            {'label': '武侯区', 'value': 'wh'},
          ]
        },
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: '选择体系',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: Column(
          children: [
            DMGroup(
              title: '单选 / 复选（平铺 Flex 胶囊）',
              children: [
                _fieldHost(_fi('r1', '职级', 'Radio.Group', null, plain)),
                _fieldHost(_fi('c1', '通知渠道', 'Checkbox.Group', null, plain)),
              ],
            ),
            DMGroup(
              title: '弹层选择',
              children: [
                _fieldHost(_fi('s1', '单选', 'Select', null, plain)),
                _fieldHost(_fi('s2', '多选（上限 3）', 'Select',
                    {'multiple': true, 'multiple-limit': 3}, plain)),
                _fieldHost(_fi('s3', '级联', 'Cascader', null, _cascade)),
                _fieldHost(_fi('s4', '树选择', 'TreeSelect', null, _tree)),
                _fieldHost(_fi('s5', '穿梭', 'Transfer', null, plain)),
                _fieldHost(_fi('s6', '列表选择', 'SelectTable', null, plain)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---- 日期时间 ----
class DateDemoPage extends StatelessWidget {
  const DateDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: '日期时间',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: DMGroup(
          title: '日期 / 时间',
          children: [
            _fieldHost(_fi('d1', '日期', 'DatePicker')),
            _fieldHost(_fi('d2', '日期范围', 'DatePicker', {'type': 'daterange'})),
            _fieldHost(_fi('d3', '年月', 'DatePicker', {'type': 'month'})),
            _fieldHost(_fi('d4', '时间', 'TimePicker')),
            _fieldHost(_fi('d5', '时间范围', 'TimePicker.RangePicker')),
            _fieldHost(_fi('d6', '日期时间', 'DatePicker', {'type': 'datetime'})),
          ],
        ),
      ),
    );
  }
}

// ---- 数值与附件 ----
class ValueDemoPage extends StatelessWidget {
  const ValueDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: '数值与附件',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: DMGroup(
          title: '数值 / 附件 / 签名',
          children: [
            _fieldHost(_fi('v1', '滑块', 'Slider', {'min': 0, 'max': 10})),
            _fieldHost(_fi('v2', '评分（半星）', 'Rate', {'allowHalf': true})),
            DMUploadField(
              formItem: _fi('v3', '票据附件', 'Upload', {'maxCount': 6}),
              picker: (context) async {
                final n = DateTime.now().millisecondsSinceEpoch % 1000;
                return [
                  DMUploadFile(name: '票据-$n.jpg'),
                  DMUploadFile(name: '行程单-$n.pdf', sizeBytes: 284 * 1024),
                ];
              },
            ),
            DMSignatureField(formItem: _fi('v4', '本人签名', 'Signature')),
          ],
        ),
      ),
    );
  }
}

// ---- 弹层与反馈 ----
class PopupDemoPage extends StatelessWidget {
  const PopupDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final demos = <_DemoAction>[
      _DemoAction('动作面板 ActionSheet', () {
        showDMActionSheet(
          context,
          title: '添加附件',
          actions: [
            DMActionItem(
              label: '拍照',
              icon: Icons.photo_camera_outlined,
              onTap: () => DMToast.show(context, '已选择：拍照'),
            ),
            DMActionItem(
              label: '从相册选择',
              icon: Icons.photo_library_outlined,
              onTap: () => DMToast.show(context, '已选择：相册'),
            ),
            DMActionItem(
              label: '删除全部',
              icon: Icons.delete_outline,
              danger: true,
              onTap: () => DMToast.show(context, '已选择：删除'),
            ),
          ],
        );
      }),
      _DemoAction('图片预览', () {
        showDMImagePreview(
          context,
          files: const [
            DMUploadFile(name: '票据-1.jpg'),
            DMUploadFile(name: '票据-2.jpg'),
          ],
          initialIndex: 0,
        );
      }),
      _DemoAction('轻提示 Toast', () => DMToast.show(context, '轻提示：2 秒自动消失')),
      _DemoAction('确认框 Confirm', () async {
        final ok = await showDMConfirm(
          context,
          title: '放弃本次填写？',
          message: '已填写的内容将不会保存。',
          confirmText: '放弃',
          danger: true,
        );
        if (ok && context.mounted) {
          DMToast.show(context, '已确认放弃');
        }
      }),
      _DemoAction('加载遮罩 Loading', () async {
        final loading = DMLoading.show(context);
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        await loading;
      }),
      _DemoAction('全屏编辑', () async {
        final text = await showDMFullscreenEditor(
          context,
          title: '补充说明',
          initialText: '出差事由：客户现场支持。',
        );
        if (text != null && context.mounted) {
          DMToast.show(context, '已保存 ${text.length} 个字');
        }
      }),
    ];
    return DemoPage(
      title: '弹层与反馈',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          for (var i = 0; i < demos.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DMButton(
                label: demos[i].label,
                primary: i.isEven,
                onPressed: demos[i].onTap,
              ),
            ),
        ],
      ),
    );
  }
}

class _DemoAction {
  const _DemoAction(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

// ---- 校验与错误 ----
class ErrorDemoPage extends StatefulWidget {
  const ErrorDemoPage({super.key});

  @override
  State<ErrorDemoPage> createState() => _ErrorDemoPageState();
}

class _ErrorDemoPageState extends State<ErrorDemoPage> {
  final DFormController _controller = DFormController();
  int _errorCount = 0;

  static const _schema = '''
{
  "schema": {"type": "object", "properties": {
    "name": {"type": "string", "title": "报销人", "x-component": "Input", "required": true, "x-index": 0},
    "amount": {"type": "string", "title": "报销金额", "x-component": "InputNumber", "required": true, "x-index": 1},
    "dept": {"type": "string", "title": "部门", "x-component": "Input", "required": true, "x-index": 2}
  }}
}
''';

  Future<void> _validate() async {
    final ok = await _controller.submit(showMessage: false);
    if (!mounted) {
      return;
    }
    setState(() => _errorCount = _controller.errors.length);
    DMToast.show(context, ok ? '校验通过' : '有 $_errorCount 项需要修改');
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: '校验与错误',
      bottomBar: DMButtonBar(
        children: [
          DMButton(
            label: '清空错误',
            primary: false,
            onPressed: () {
              _controller.clearErrors();
              setState(() => _errorCount = 0);
            },
          ),
          DMButton(label: '提交校验', onPressed: _validate),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: DMErrorSummary(
              count: _errorCount,
              onLocate: () => _controller.validate(scrollToError: true),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: DForm(
                jsonSchema: _schema,
                controller: _controller,
                mapperFactory: const DMMapperFactory(),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 板块 2 · 动态表单（列表 → Schema 演示二级页）
// ---------------------------------------------------------------------------
class SchemaBoard extends StatelessWidget {
  const SchemaBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return BoardBody(
      children: const [
        EntryCard(
          title: '差旅报销单',
          subtitle: '一份 Schema 渲染：基础字段 + 数组 + 子表单 + 必填校验，提交回显 value',
          icon: Icons.flight_takeoff_outlined,
          page: _SchemaDemo(
            title: '差旅报销单 · 一份 Schema 渲染',
            schema: _TravelSchema.text,
            data: {
              'name': '张伟',
              'dept': '研发中心 · 平台组',
              'level': 'p6',
              'amount': '1280',
              'invoice': {'title': '星辰科技'},
            },
          ),
        ),
        EntryCard(
          title: '员工信息卡',
          subtitle: '平铺单选 / 多胶囊复选 / 日期日期范围混排的常见资料表单',
          icon: Icons.badge_outlined,
          page: _SchemaDemo(
            title: '员工信息卡 · Schema 渲染',
            schema: _ProfileSchema.text,
            data: {
              'name': '李娜',
              'gender': 'f',
              'skills': ['flutter', 'android'],
            },
          ),
        ),
      ],
    );
  }
}

class _TravelSchema {
  static const text = '''
{
  "schema": {"type": "object", "properties": {
    "name": {"type": "string", "title": "报销人", "x-component": "Input", "required": true, "x-index": 0},
    "dept": {"type": "string", "title": "所属部门", "x-component": "Input", "x-index": 1},
    "kind": {"type": "string", "title": "费用类型", "x-component": "Select", "required": true, "x-index": 2,
      "enum": [{"label": "差旅交通", "value": "trip"}, {"label": "住宿费", "value": "hotel"}, {"label": "餐饮招待", "value": "meal"}]},
    "level": {"type": "string", "title": "职级", "x-component": "Radio.Group", "x-index": 3,
      "enum": [{"label": "P5", "value": "p5"}, {"label": "P6", "value": "p6"}, {"label": "P7", "value": "p7"}]},
    "day": {"type": "string", "title": "发生日期", "x-component": "DatePicker", "x-index": 4},
    "amount": {"type": "string", "title": "报销金额", "x-component": "InputNumber", "required": true, "x-index": 5},
    "contacts": {
      "type": "array", "title": "同行人员", "x-index": 6,
      "items": {"type": "object", "properties": {
        "name": {"type": "string", "title": "姓名", "x-component": "Input", "x-index": 0},
        "phone": {"type": "string", "title": "手机号", "x-component": "Input", "x-index": 1}
      }}
    },
    "invoice": {
      "type": "object", "title": "开票信息", "x-index": 7,
      "properties": {
        "title": {"type": "string", "title": "发票抬头", "x-component": "Input", "x-index": 0},
        "taxNo": {"type": "string", "title": "税号", "x-component": "Input", "x-index": 1}
      }
    },
    "remark": {"type": "string", "title": "备注", "x-component": "Input.TextArea", "x-index": 8}
  }}
}
''';
}

class _ProfileSchema {
  static const text = '''
{
  "schema": {"type": "object", "properties": {
    "name": {"type": "string", "title": "姓名", "x-component": "Input", "required": true, "x-index": 0},
    "gender": {"type": "string", "title": "性别", "x-component": "Radio.Group", "x-index": 1,
      "enum": [{"label": "男", "value": "m"}, {"label": "女", "value": "f"}]},
    "skills": {"type": "array", "title": "技术栈", "x-component": "Checkbox.Group", "x-index": 2,
      "enum": [{"label": "Flutter", "value": "flutter"}, {"label": "Android", "value": "android"}, {"label": "iOS", "value": "ios"}, {"label": "前端", "value": "web"}]},
    "entry": {"type": "string", "title": "入职日期", "x-component": "DatePicker", "required": true, "x-index": 3},
    "probation": {"type": "array", "title": "试用期", "x-component": "DatePicker", "x-index": 4,
      "x-component-props": {"type": "daterange"}},
    "idcard": {"type": "string", "title": "证件号", "x-component": "Input", "required": true, "x-index": 5},
    "memo": {"type": "string", "title": "备注", "x-component": "Input.TextArea", "x-index": 6}
  }}
}
''';
}

class _SchemaDemo extends StatefulWidget {
  const _SchemaDemo({
    required this.title,
    required this.schema,
    this.data,
  });

  final String title;
  final String schema;
  final Map<String, dynamic>? data;

  @override
  State<_SchemaDemo> createState() => _SchemaDemoState();
}

class _SchemaDemoState extends State<_SchemaDemo> {
  final DFormController _controller = DFormController();
  String _result = '';

  Future<void> _submit() async {
    final ok = await _controller.submit(showMessage: false);
    if (!mounted) {
      return;
    }
    if (ok) {
      final encoder = const JsonEncoder.withIndent('  ');
      setState(() => _result = encoder.convert(_controller.value));
      if (context.mounted) {
        DMToast.show(context, '提交成功');
      }
    } else {
      setState(() => _result = '');
      if (context.mounted) {
        DMToast.show(context, '提交被拦截，请检查标红字段');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return DemoPage(
      title: widget.title,
      bottomBar: DMButtonBar(
        children: [
          DMButton(
            label: '重置',
            primary: false,
            onPressed: () {
              _controller.reset();
              setState(() => _result = '');
            },
          ),
          DMButton(label: '提交', onPressed: _submit),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DForm(
              jsonSchema: widget.schema,
              data: widget.data,
              controller: _controller,
              mapperFactory: const DMMapperFactory(),
              padding: EdgeInsets.zero,
            ),
            if (_result.isNotEmpty) ...[
              const SectionLabel('提交结果（controller.value）'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: BorderRadius.circular(theme.radiusControl),
                ),
                child: Text(
                  _result,
                  style: theme.bodyStyle.copyWith(
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 板块 3 · 自定义表单（列表 → builder 摆位二级页）
// ---------------------------------------------------------------------------
class CustomBoard extends StatelessWidget {
  const CustomBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return BoardBody(
      children: const [
        EntryCard(
          title: '两列栅格短字段',
          subtitle: 'DMFormGrid · 联系人 / 电话 / 工号 / 工位 并排（多列强制收敛 2）',
          icon: Icons.grid_view_outlined,
          page: GridDemoPage(),
        ),
        EntryCard(
          title: '折叠分组表单',
          subtitle: 'DMFormCollapse · 头卡连通 + 角标，开票信息 / 收款账户',
          icon: Icons.expand_more,
          page: CollapseDemoPage(),
        ),
        EntryCard(
          title: '分步表单',
          subtitle: 'DMFormStep · 身份信息 → 联系信息 → 补充说明，三步提交',
          icon: Icons.linear_scale_outlined,
          page: StepDemoPage(),
        ),
        EntryCard(
          title: '只读回显',
          subtitle: 'DMFormDetail · 上一单据详情列表',
          icon: Icons.visibility_outlined,
          page: DetailDemoPage(),
        ),
      ],
    );
  }
}

class GridDemoPage extends StatelessWidget {
  const GridDemoPage({super.key});

  static const _shortFieldsSchema = '''
{
  "schema": {"type": "object", "properties": {
    "contact": {"type": "string", "title": "联系人", "x-component": "Input", "x-index": 0},
    "phone": {"type": "string", "title": "电话", "x-component": "Input", "x-index": 1},
    "no": {"type": "string", "title": "工号", "x-component": "Input", "x-index": 2},
    "seat": {"type": "string", "title": "工位", "x-component": "Input", "x-index": 3}
  }}
}
''';

  @override
  Widget build(BuildContext context) {
    const factory = DMMapperFactory();
    return DemoPage(
      title: '两列栅格短字段',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: DForm(
          jsonSchema: _shortFieldsSchema,
          scrollable: false,
          builder: (items, _) => DMGroup(
            children: [
              DMFormGrid(
                crossAxisCount: 2,
                children: [
                  for (final item in items)
                    factory.mapperWidget(item) ?? const SizedBox.shrink(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CollapseDemoPage extends StatelessWidget {
  const CollapseDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    const factory = DMMapperFactory();
    return DemoPage(
      title: '折叠分组表单',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: DForm(
          jsonSchema: '''
{
  "schema": {"type": "object", "properties": {
    "a": {"type": "string", "title": "抬头", "x-component": "Input", "x-index": 0},
    "b": {"type": "string", "title": "税号", "x-component": "Input", "x-index": 1},
    "c": {"type": "string", "title": "开户行", "x-component": "Input", "x-index": 2},
    "d": {"type": "string", "title": "账号", "x-component": "Input", "x-index": 3}
  }}
}
''',
          scrollable: false,
          builder: (items, _) => DMFormCollapse(
            groups: [
              DMFormCollapseItem(
                title: '开票信息',
                children: [
                  for (final item in items.take(2))
                    factory.mapperWidget(item) ?? const SizedBox.shrink(),
                ],
              ),
              DMFormCollapseItem(
                title: '收款账户',
                badgeCount: 1,
                children: [
                  for (final item in items.skip(2))
                    factory.mapperWidget(item) ?? const SizedBox.shrink(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StepDemoPage extends StatelessWidget {
  const StepDemoPage({super.key});

  static const _formSchema = '''
{
  "schema": {"type": "object", "properties": {
    "f1": {"type": "string", "title": "姓名", "x-component": "Input", "required": true, "x-index": 0},
    "f2": {"type": "string", "title": "证件号", "x-component": "Input", "x-index": 1},
    "f3": {"type": "string", "title": "联系地址", "x-component": "Input", "x-index": 2},
    "f4": {"type": "string", "title": "紧急联系人", "x-component": "Input", "x-index": 3},
    "f5": {"type": "string", "title": "紧急联系人电话", "x-component": "Input", "x-index": 4},
    "f6": {"type": "string", "title": "备注", "x-component": "Input.TextArea", "x-index": 5}
  }}
}
''';

  @override
  Widget build(BuildContext context) {
    const factory = DMMapperFactory();
    return DemoPage(
      title: '分步表单',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: DForm(
          jsonSchema: _formSchema,
          scrollable: false,
          builder: (items, _) {
            Widget field(FormItem item) =>
                factory.mapperWidget(item) ?? const SizedBox.shrink();
            return DMFormStep(
              steps: [
                DMFormStepItem(
                  title: '身份信息',
                  builder: (_) =>
                      DMGroup(children: [field(items[0]), field(items[1])]),
                ),
                DMFormStepItem(
                  title: '联系信息',
                  builder: (_) =>
                      DMGroup(children: [field(items[2]), field(items[3])]),
                ),
                DMFormStepItem(
                  title: '补充说明',
                  builder: (_) =>
                      DMGroup(children: [field(items[4]), field(items[5])]),
                ),
              ],
              onFinish: () {
                if (context.mounted) {
                  DMToast.show(context, '分步填写完成');
                }
              },
            );
          },
        ),
      ),
    );
  }
}

class DetailDemoPage extends StatelessWidget {
  const DetailDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DemoPage(
      title: '只读回显',
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: DMFormDetail(
          groupTitle: '上一单据回显',
          entries: [
            DMFormDetailEntry(label: '单号', value: 'BX-2026-0041'),
            DMFormDetailEntry(label: '报销人', value: '张伟'),
            DMFormDetailEntry(label: '金额', value: '¥1,280.00'),
            DMFormDetailEntry(label: '状态', value: '已通过'),
            DMFormDetailEntry(label: '备注', value: ''),
          ],
        ),
      ),
    );
  }
}
