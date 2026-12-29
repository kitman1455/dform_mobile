import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_row.dart';

/// 开关字段（Switch）：行尾开关，保存值为 bool。
class DMSwitchField extends StatelessWidget {
  const DMSwitchField({super.key, required this.formItem});

  final FormItem formItem;

  static bool? _parseSaved(dynamic saved) {
    if (saved == null) {
      return null;
    }
    return saved == true || saved == 'true' || saved == 1;
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<bool>(
      formItem: formItem,
      config: DFormFieldConfig<bool>(parseTransform: _parseSaved),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final colors = theme.colors;
        return DMRow(
          title: formItem.titleWithoutColon,
          required: formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          onTap: binding.editable
              ? () => binding.didChange(!(binding.value ?? false))
              : null,
          trailing: Switch(
            value: binding.value ?? false,
            onChanged: binding.editable ? binding.didChange : null,
            activeTrackColor: colors.brand,
            inactiveTrackColor: colors.divider,
            inactiveThumbColor: colors.surface,
            trackOutlineColor:
                const WidgetStatePropertyAll(Colors.transparent),
          ),
          child: const SizedBox.shrink(),
        );
      },
    );
  }
}
