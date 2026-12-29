import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';

/// 底部弹层容器：遮罩 + 顶部圆角面板 + 抓手 + 标题栏 + 关闭。
///
/// 只负责「容器」，列表与底部按钮由调用方填充；
/// 确认/取消语义、返回值通过 `Navigator.pop(ctx, result)` 传回。
/// 键盘弹起时整体随 viewInsets 上移，避免遮挡输入行。
Future<T?> showDMSheet<T>(
  BuildContext context, {
  required String title,
  Widget? trailing,
  double? height,
  double heightFactor = 0.65,
  bool dismissOnMaskTap = true,
  required Widget child,
}) {
  final theme = DMThemeData.of(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissOnMaskTap,
    barrierLabel: title,
    barrierColor: theme.colors.mask,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, _, __) => _DMSheetPanel(
      title: title,
      trailing: trailing,
      height: height,
      heightFactor: heightFactor,
      child: child,
    ),
    transitionBuilder: (ctx, animation, _, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      ),
      child: child,
    ),
  );
}

class _DMSheetPanel extends StatelessWidget {
  const _DMSheetPanel({
    required this.title,
    this.trailing,
    this.height,
    this.heightFactor,
    required this.child,
  });

  final String title;
  final Widget? trailing;
  final double? height;
  final double? heightFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final screenH = MediaQuery.sizeOf(context).height;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final sheetH = (height ?? screenH * (heightFactor ?? 0.65))
        .clamp(160.0, screenH)
        .toDouble();

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(theme.radiusSheet),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            constraints: BoxConstraints(maxHeight: sheetH),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.titleStyle,
                          ),
                        ),
                      ),
                      if (trailing != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: trailing!,
                        ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: colors.textWeak,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 1, color: colors.divider),
                Flexible(
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
