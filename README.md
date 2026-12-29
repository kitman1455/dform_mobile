# dform_mobile

[English](./README_EN.md) | 简体中文

移动端动态表单组件库——基于 [dform_core](https://github.com/kitman1455/dform_core) 引擎，对标 [Formily](https://github.com/alibaba/formily) 组件体系做的移动端风格适配。**零第三方 UI 依赖**：弹层、图标、日历、滚轮、栅格全部由 Flutter 原语自绘，只依赖 `flutter` 与 `dform_core`。

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](./LICENSE)

## 特性

- 🧩 **组件对标 Formily**：22 个字段组件 + 10 个布局容器 + 16 个弹层场景，覆盖表单移动端化的完整链路
- 🎨 **双主题 Token**：light / dark 同构语义色板（组件内零硬编码色值，换肤不改代码），暗色以表面提亮 + 描边替代阴影
- 📐 **企业蓝 · 分组单元格**：分组白卡 + 左标题右内容 + 52 行高，信息密度匹配企业长表单
- 🧷 **弹层草稿解耦**：多选、范围、子表单在弹层内编辑草稿，点确定才一次性回填绑定，取消不脏数据
- 🔌 **协议即插即用**：`DMMapperFactory` 接管全部 Formily 协议组件名（含 `Select` 多选、`DatePicker` 范围等变体），未识别类型级联回退
- 🧪 **引擎复用**：值绑定、校验、联动、路径系统全部来自 dform_core，本库只做「看得见」的部分，协议行为与核心库一致

## 快速开始

```yaml
dependencies:
  dform_mobile:
    git:
      url: https://github.com/kitman1455/dform_mobile.git
```

```dart
import 'package:dform_core/dform_core.dart';
import 'package:dform_mobile/dform_mobile.dart';

void main() {
  DMFeedback.install(); // 提交失败提示接 Toast（可选）
  runApp(const MyApp());
}

// 一份 Schema + 一个映射工厂 = 完整移动端表单
final controller = DFormController();

DMTheme(
  data: DMThemeData.light, // 或 dark，不传则跟随系统亮度
  child: DForm(
    jsonSchema: schema,
    controller: controller,
    mapperFactory: const DMMapperFactory(),
  ),
);

final ok = await controller.submit(); // 失败自动行内标红 + 汇总条
```

## 组件一览

| 分类 | 组件 |
|---|---|
| 输入 | `DMTextField` / `DMPasswordField` / `DMTextAreaField` / `DMNumberField` / `DMSwitchField` / `DMPreviewTextField` / `DMEditableField` |
| 选择 | `DMSingleSelectField` / `DMMultiSelectField` / `DMRadioGroupField`（平铺胶囊）/ `DMCheckboxGroupField`（平铺胶囊）/ `DMCascaderField` / `DMTreeSelectField`（三态半选）/ `DMTransferField` / `DMListSelectField` |
| 日期 | `DMDateField` / `DMDateRangeField` / `DMTimeField` / `DMTimeRangeField` / `DMMonthYearField` |
| 数值附件 | `DMSliderField` / `DMRateField`（半星）/ `DMUploadField`（picker 注入）/ `DMSignatureField` |
| 布局 | `DMFormLayout` / `DMFormGrid`（窄屏强制 ≤2 列）/ `DMFormStep` / `DMFormTab` / `DMFormCollapse`（头卡连通）/ `DMFormDetail` |
| 数组子表单 | `DMArrayCardsField` / `DMArrayItemsField` / `DMObjectField`（复用 core 聚合引擎） |
| 弹层反馈 | `showDMSheet` / 单多选/级联/树/日历/时间滚轮选择器 / `showDMActionSheet` / `showDMImagePreview` / `showDMFullscreenEditor` / `DMToast` / `showDMConfirm` / `DMLoading` / `DMErrorSummary` |

## 画廊示例

完整示例见 [`example/`](./example)，覆盖全部组件与三种表单组织方式：

```bash
cd example && flutter run
```

- **基础组件**：输入 / 选择 / 日期 / 数值附件 / 弹层反馈 / 校验，六类二级页
- **动态表单**：一份 Schema 渲染完整表单，提交后页底回显 `controller.value`
- **自定义表单**：`DForm(builder:)` 手工摆位演示 Grid / Collapse / Step / Detail 拼装

## 主题定制

```dart
DMThemeData(
  brightness: Brightness.dark,
  colors: DMColorTokens.dark,          // 或自定义色彩 Token
  rowHeight: 52,                       // 行高 / 圆角 / 按钮高度均可调
  strings: DFormStrings(confirm: 'OK'), // 文案表整体替换，可做国际化
)
```

色彩硬编码只允许出现在 `dm_tokens.dart`；组件全部消费语义 Token，CI 可用 grep 校验。

## 环境与测试

| 项 | 值 |
|---|---|
| Flutter | >= 3.35.0（基线 3.35.7 / Dart 3.9） |
| 测试 | 31 个 widget 用例 + 画廊 4 用例（`flutter test`） |
| 静态分析 | `flutter analyze` 零告警 |
| 依赖 | `flutter` + `dform_core`，无其他 |

## 相关仓库

| 仓库 | 角色 |
|---|---|
| [dform_core](https://github.com/kitman1455/dform_core) | 引擎核心库：Schema 解析 / 绑定 / 校验 / 联动（Gitee 同步仓库 [→](https://gitee.com/kitman/dform_core)） |
| 本仓库 Gitee 镜像 | [gitee.com/kitman/dform_mobile](https://gitee.com/kitman/dform_mobile) |

## License

[Apache-2.0](./LICENSE) © 2026 kitman
