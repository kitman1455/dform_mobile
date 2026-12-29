import 'package:dform_core/dform_core.dart';
import 'package:flutter/widgets.dart';

import '../fields/dm_array_fields.dart';
import '../fields/dm_date_fields.dart';
import '../fields/dm_input_fields.dart';
import '../fields/dm_list_select_field.dart';
import '../fields/dm_misc_fields.dart';
import '../fields/dm_object_field.dart';
import '../fields/dm_select_fields.dart';
import '../fields/dm_signature_field.dart';
import '../fields/dm_switch_field.dart';
import '../fields/dm_transfer_field.dart';
import '../fields/dm_upload_field.dart';

/// dform_mobile 的组件映射工厂：协议组件名 → 移动端字段。
///
/// 未覆盖的组件类型返回 null（级联到 dform_core 默认工厂）；
/// object / array 容器节点（type 语义，无 component）也在这里接管，
/// 引擎在容器节点上会先询问本工厂（非破坏回退 core 嵌套字段）。
class DMMapperFactory extends MapperFactory {
  const DMMapperFactory();

  @override
  Widget? mapperWidget(FormItem formItem) {
    // 容器节点（type 语义分流，component 为空）
    if (formItem.component == null) {
      switch (formItem.type) {
        case 'object':
          return DMObjectField(formItem: formItem);
        case 'array':
          return DMArrayCardsField(formItem: formItem);
        default:
          return null;
      }
    }

    switch (formItem.component) {
      // ---------- 输入 ----------
      case ComponentType.input:
        return DMTextField(formItem: formItem);
      case 'Input.Password':
        return DMPasswordField(formItem: formItem);
      case ComponentType.textArea:
      case ComponentType.remark:
        return DMTextAreaField(formItem: formItem);
      case 'Editable':
        return DMEditableField(formItem: formItem);
      case 'PreviewText':
        return DMPreviewTextField(formItem: formItem);
      case ComponentType.inputNumber:
      case ComponentType.elInputNumber:
        return DMNumberField(formItem: formItem);

      // ---------- 选择 ----------
      case ComponentType.radioGroup:
        return DMRadioGroupField(formItem: formItem);
      case ComponentType.checkBoxGroup:
        return DMCheckboxGroupField(formItem: formItem);
      case ComponentType.select:
        final multiple =
            formItem.componentProps?[ComponentProps.multiple] == true;
        final limit =
            formItem.componentProps?[ComponentProps.multipleLimit] ??
                formItem.componentProps?[ComponentProps.limitCount];
        if (multiple && limit != 1) {
          return DMMultiSelectField(
            formItem: formItem,
            joinSavedValue: true,
          );
        }
        return DMSingleSelectField(formItem: formItem);
      case 'SelectTable':
        return DMListSelectField(formItem: formItem);
      case 'Cascader':
        return DMCascaderField(formItem: formItem);
      case 'TreeSelect':
        return DMTreeSelectField(formItem: formItem);
      case 'Transfer':
        return DMTransferField(formItem: formItem);

      // ---------- 日期时间 ----------
      case ComponentType.datePicker:
        final type = formItem.componentProps?[ComponentProps.type];
        if (type == DatePickerType.dateRange ||
            type == DatePickerType.dateTimeRange) {
          return DMDateRangeField(formItem: formItem);
        }
        return DMDateField(formItem: formItem);
      case 'DatePicker.MonthPicker':
      case 'MonthPicker':
        return DMMonthYearField(formItem: formItem);
      case 'TimePicker.RangePicker':
        return DMTimeRangeField(formItem: formItem);
      case ComponentType.timePicker:
      case ComponentType.yiTimeDate:
        return DMTimeField(formItem: formItem);

      // ---------- 开关 / 评分 / 滑块 ----------
      case ComponentType.switchType:
        return DMSwitchField(formItem: formItem);
      case 'Slider':
        return DMSliderField(formItem: formItem);
      case 'Rate':
        return DMRateField(formItem: formItem);

      // ---------- 附件 / 签名 ----------
      case 'Upload':
      case 'Upload.File':
        return DMUploadField(formItem: formItem);
      case 'Signature':
        return DMSignatureField(formItem: formItem);

      // ---------- 数组（显式组件名） ----------
      case 'ArrayCards':
      case 'ArrayTable':
        return DMArrayCardsField(formItem: formItem);
      case 'ArrayItems':
        return DMArrayItemsField(formItem: formItem);

      // ---------- 纯展示 ----------
      case ComponentType.content:
        return DMPreviewTextField(formItem: formItem);

      default:
        return null;
    }
  }
}
