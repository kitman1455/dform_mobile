/// dform_mobile：移动端动态表单组件库（零第三方 UI 依赖）。
///
/// 引擎、值绑定与校验来自 dform_core；本库只提供移动端视觉层：
/// 主题 Token（light / dark）、字段组件（DM 前缀）、布局容器、
/// 弹层体系与反馈组件。
library dform_mobile;

// 主题
export 'src/theme/dm_theme.dart';
export 'src/theme/dm_tokens.dart';

// 基础件
export 'src/widgets/dm_button.dart';
export 'src/widgets/dm_check.dart';
export 'src/widgets/dm_empty.dart';
export 'src/widgets/dm_error_summary.dart';
export 'src/widgets/dm_feedback.dart';
export 'src/widgets/dm_group.dart';
export 'src/widgets/dm_icons.dart';
export 'src/widgets/dm_row.dart';
export 'src/widgets/dm_search_field.dart';

// 弹层
export 'src/popups/dm_action_sheet.dart';
export 'src/popups/dm_calendar_picker.dart';
export 'src/popups/dm_cascade_picker.dart';
export 'src/popups/dm_fullscreen_editor.dart';
export 'src/popups/dm_image_preview.dart';
export 'src/popups/dm_multi_picker.dart';
export 'src/popups/dm_sheet.dart';
export 'src/popups/dm_single_picker.dart';
export 'src/popups/dm_time_wheel.dart';
export 'src/popups/dm_tree_picker.dart';

// 字段
export 'src/fields/dm_array_fields.dart';
export 'src/fields/dm_date_fields.dart';
export 'src/fields/dm_input_fields.dart';
export 'src/fields/dm_list_select_field.dart';
export 'src/fields/dm_misc_fields.dart';
export 'src/fields/dm_object_field.dart';
export 'src/fields/dm_select_fields.dart';
export 'src/fields/dm_signature_field.dart';
export 'src/fields/dm_switch_field.dart';
export 'src/fields/dm_transfer_field.dart';
export 'src/fields/dm_upload_field.dart';

// 布局
export 'src/layouts/dm_form_collapse.dart';
export 'src/layouts/dm_form_detail.dart';
export 'src/layouts/dm_form_grid.dart';
export 'src/layouts/dm_form_layout.dart';
export 'src/layouts/dm_form_step.dart';
export 'src/layouts/dm_form_tab.dart';

// 适配
export 'src/adapters/dm_feedback_adapter.dart';
export 'src/adapters/dm_mapper_factory.dart';
