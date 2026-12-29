import 'package:flutter/widgets.dart';

import '../theme/dm_theme.dart';
import 'dm_icons.dart';

/// 字段行骨架：标题 / 必填标记 / 内容区 / 尾部 / 错误 / 分割线。
///
/// 替代 dform_core 的 DFormFieldScaffold：样式全部来自 [DMThemeData]；
/// 绑定逻辑仍由 dform_core 的 DFormFieldHost 负责。
class DMRow extends StatelessWidget {
  const DMRow({
    super.key,
    required this.title,
    this.required = false,
    this.child,
    this.trailing,
    this.errorText,
    this.warningText,
    this.vertical = false,
    this.showDivider = true,
    this.onTap,
    this.readOnly = false,
  });

  final String title;
  final bool required;
  final Widget? child;
  final Widget? trailing;
  final String? errorText;
  final String? warningText;

  ///true 时标题在上、内容在下（多行文本 / 上传用）
  final bool vertical;

  ///是否在行底显示分割线
  final bool showDivider;

  ///整行点击（选择类字段用）
  final VoidCallback? onTap;

  ///只读态：标题与内容降级为次要色
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;

    final label = Text.rich(
      TextSpan(
        children: [
          if (required)
            TextSpan(
              text: '* ',
              style: TextStyle(color: colors.danger, fontSize: 14),
            ),
          TextSpan(
            text: title,
            style: theme.labelStyle.copyWith(
              color: readOnly ? colors.textSub : colors.text,
            ),
          ),
        ],
      ),
    );

    final Widget core = vertical
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              label,
              const SizedBox(height: 8),
              child ?? const SizedBox.shrink(),
            ],
          )
        : Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: theme.labelWidth),
                child: label,
              ),
              SizedBox(width: theme.contentGap),
              Expanded(child: child ?? const SizedBox.shrink()),
              if (trailing != null) trailing!,
            ],
          );

    Widget result = Container(
      width: double.infinity,
      color: colors.surface,
      padding: vertical
          ? EdgeInsets.fromLTRB(theme.pageGutter, 12, theme.pageGutter, 12)
          : EdgeInsets.symmetric(horizontal: theme.pageGutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: vertical ? 0 : theme.rowHeight,
            ),
            child: Align(alignment: Alignment.centerLeft, child: core),
          ),
          if (errorText != null && errorText!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 8),
              child: Text(errorText!, style: theme.errorStyle),
            ),
          if ((errorText == null || errorText!.isEmpty) &&
              warningText != null &&
              warningText!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 8),
              child: Text(
                warningText!,
                style: theme.errorStyle.copyWith(color: colors.warning),
              ),
            ),
        ],
      ),
    );

    if (onTap != null) {
      result = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: result,
      );
    }

    if (!showDivider) {
      return result;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        result,
        Container(height: 1, color: colors.divider),
      ],
    );
  }
}

/// 选择类字段尾部的箭头（颜色取自主题占位色）。
class DMRowArrow extends StatelessWidget {
  const DMRowArrow({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: DMChevronRight(color: theme.colors.placeholder, size: 14),
    );
  }
}
