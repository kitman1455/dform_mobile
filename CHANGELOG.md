## 0.1.0-dev.1

首个可运行版本：基于 `dform_core` 1.0.0-dev.7 契约的移动端组件层。

### 主题

* 新增 `DMColorTokens`：light / dark 同构语义色板，暗色以表面提亮 + 1px 描边替代阴影。
* 新增 `DMThemeData`（`ThemeExtension`）：行高、圆角、按钮高度、文案表均可整体替换；`DMTheme` 支持指定亮度或跟随系统。
* 色彩硬编码仅存在于 `lib/src/theme/dm_tokens.dart`，其余组件全部消费语义 Token，可用 grep 做 CI 校验。
* 定版风格「企业蓝 · 分组单元格」：主色 `#2E6AFC`、52 行高、分组白卡、左标题右内容。

### 字段组件

* 输入：`DMTextField` / `DMPasswordField` / `DMTextAreaField` / `DMNumberField` / `DMPreviewTextField` / `DMEditableField` / `DMSwitchField`
* 选择：`DMSingleSelectField` / `DMMultiSelectField` / `DMRadioGroupField` / `DMCheckboxGroupField` / `DMCascaderField` / `DMTreeSelectField`（三态半选）/ `DMTransferField` / `DMListSelectField`
* 日期：`DMDateField` / `DMDateRangeField` / `DMTimeField` / `DMTimeRangeField` / `DMMonthYearField`
* 数值与附件：`DMSliderField` / `DMRateField`（半星）/ `DMUploadField`（picker 注入）/ `DMSignatureField`
* 合计 24 个字段类 + 3 个数组 / 子表单容器。

### 布局容器

* `DMFormLayout` / `DMFormGrid`（窄屏自动钳制为 ≤2 列）/ `DMFormStep` / `DMFormTab` / `DMFormCollapse`（头部与内容同卡连通）/ `DMFormDetail`
* 数组与子表单：`DMArrayCardsField` / `DMArrayItemsField` / `DMObjectField`，复用 core 聚合引擎。

### 弹层与反馈

* `showDMSheet` / 单选、多选、级联、树、日历、时间滚轮五类选择器 / `showDMActionSheet` / `showDMImagePreview` / `showDMFullscreenEditor`
* `DMToast` / `showDMConfirm` / `DMLoading` / `DMErrorSummary`（提交失败行内标红 + 底部汇总条）
* 弹层草稿解耦：多选、范围、子表单在弹层内编辑草稿，确定才一次性回填，取消不脏数据。

### 引擎对接

* 新增 `DMMapperFactory`：接管 22 类协议组件名（含 `Select` 多选、`DatePicker` 范围等变体）与 object / array 容器语义，未识别类型级联回退 core 默认工厂。
* 新增 `DMFeedbackAdapter`：把 `DFormFeedback` 通道接到 `DMToast`，未安装时回退旧交互实现。
* 修正 core 两处协议缺口并在本库侧收敛：month 模式 `yyyy-MM` 初值解析、日期范围要求结束严格晚于开始。

### 示例

* `example/` 画廊：底部 NavigationBar 三板块（基础组件 / 动态表单 / 自定义表单）→ 入口卡片列表 → 二级演示页，共 12 个演示页，统一 `DemoPage` 骨架并支持明暗切换。

### 工程化

* 零第三方 UI 依赖：弹层、图标、日历、滚轮、栅格全部由 Flutter 原语自绘，仅依赖 `flutter` 与 `dform_core`。
* Android Gradle / Maven 直链替换为国内镜像，`./gradlew help` 验证通过。
* 测试：31 个 widget 用例 + 画廊 4 用例全部通过，`flutter analyze` 零告警。
