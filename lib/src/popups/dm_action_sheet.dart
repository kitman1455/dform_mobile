import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import 'dm_sheet.dart';

/// 操作项：一行一个动作，danger 表示危险操作红色。
class DMActionItem {
  const DMActionItem({
    required this.label,
    this.icon,
    this.danger = false,
    this.onTap,
  });

  ///动作文案
  final String label;

  ///动作图标（可空）
  final IconData? icon;

  ///危险操作：文案与图标走 danger 色
  final bool danger;

  ///点击回调；null 表示仅作说明展示（不可点、半透明）
  final VoidCallback? onTap;
}

/// 底部操作面板：列表动作 + 独立取消行。
///
/// 与确认弹窗不同，本弹层用于「从多个动作中挑一个」，
/// 选中即关闭弹层并执行 [DMActionItem.onTap]。
Future<T?> showDMActionSheet<T>(
  BuildContext context, {
  required String title,
  required List<DMActionItem> actions,
  String cancelText = '取消',
}) {
  return showDMSheet<T>(
    context,
    title: title,
    height: 130.0 + 50.0 * actions.length,
    child: _DMActionSheetBody(actions: actions, cancelText: cancelText),
  );
}

class _DMActionSheetBody extends StatelessWidget {
  const _DMActionSheetBody({required this.actions, required this.cancelText});

  final List<DMActionItem> actions;
  final String cancelText;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < actions.length; i++)
          _DMActionRow(
            item: actions[i],
            showDivider: i < actions.length - 1,
          ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.divider, width: 1)),
            ),
            alignment: Alignment.center,
            child: Text(
              cancelText,
              style: theme.labelStyle.copyWith(color: colors.textSub),
            ),
          ),
        ),
      ],
    );
  }
}

class _DMActionRow extends StatelessWidget {
  const _DMActionRow({required this.item, required this.showDivider});

  final DMActionItem item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final colorsForItem = item.danger ? colors.danger : colors.text;
    final enabled = item.onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled
            ? () {
                Navigator.of(context).pop();
                item.onTap?.call();
              }
            : null,
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: showDivider
              ? BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.divider, width: 1),
                  ),
                )
              : null,
          child: Row(
            children: [
              if (item.icon != null) ...[
                Icon(item.icon, size: 18, color: colorsForItem),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.labelStyle.copyWith(color: colorsForItem),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
