import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';

/// 按钮：主按钮（品牌实底）/ 次按钮（品牌浅底）。
class DMButton extends StatelessWidget {
  const DMButton({
    super.key,
    required this.label,
    this.onPressed,
    this.primary = true,
    this.expand = true,
    this.danger = false,
    this.loading = false,
    this.minWidth,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final bool expand;
  final bool danger;
  final bool loading;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final enabled = onPressed != null && !loading;

    final Color bg;
    final Color fg;
    if (primary) {
      bg = danger ? colors.danger : colors.brand;
      fg = colors.onBrand;
    } else {
      bg = danger ? colors.dangerWeak : colors.brandWeak;
      fg = danger ? colors.danger : colors.brand;
    }

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onPressed : null,
        child: Container(
          height: theme.buttonHeight,
          constraints:
              minWidth != null ? BoxConstraints(minWidth: minWidth!) : null,
          width: expand ? double.infinity : null,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(theme.radiusControl),
          ),
          alignment: Alignment.center,
          child: loading
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              : Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
        ),
      ),
    );
  }
}

/// 底部固定操作栏（含安全区）。子按钮等宽铺满，固定宽度用 SizedBox 包一层。
class DMButtonBar extends StatelessWidget {
  const DMButtonBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.divider, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: children[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
