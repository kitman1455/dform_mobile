import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';

/// 轻提示：顶部浮层，2s 自动消失，后到顶替先到。
///
/// 基于 OverlayEntry 自绘，不依赖任何第三方弹窗库。
class DMToast {
  DMToast._();

  static OverlayEntry? _entry;
  static Timer? _timer;

  static void show(BuildContext context, String message) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }
    _timer?.cancel();
    _entry?.remove();
    _entry = null;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) {
        final theme = DMThemeData.of(ctx);
        return Positioned(
          top: MediaQuery.paddingOf(ctx).top + 72,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colors.text.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colors.bg,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    overlay.insert(entry);
    _entry = entry;
    _timer = Timer(const Duration(seconds: 2), () {
      if (_entry == entry) {
        entry.remove();
        _entry = null;
      }
    });
  }

  ///移除当前提示（测试或页面销毁时调用）
  static void dismiss() {
    _timer?.cancel();
    _entry?.remove();
    _entry = null;
  }
}

/// 居中确认框：上下分栏按钮，危险操作主按钮红色。
Future<bool> showDMConfirm(
  BuildContext context, {
  required String title,
  String? message,
  String confirmText = '确定',
  String cancelText = '取消',
  bool danger = false,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: DMThemeData.of(context).colors.mask,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, __) {
      final theme = DMThemeData.of(ctx);
      final colors = theme.colors;
      return Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 280,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                  child: Column(
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.titleStyle,
                      ),
                      if (message != null && message.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: theme.bodyStyle.copyWith(
                            fontSize: 12.5,
                            color: colors.textSub,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(height: 1, color: colors.divider),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(ctx).pop(false),
                        child: SizedBox(
                          height: 46,
                          child: Center(
                            child: Text(
                              cancelText,
                              style: theme.labelStyle
                                  .copyWith(color: colors.textSub),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(width: 1, height: 46, color: colors.divider),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(ctx).pop(true),
                        child: SizedBox(
                          height: 46,
                          child: Center(
                            child: Text(
                              confirmText,
                              style: theme.labelStyle.copyWith(
                                color: danger ? colors.danger : colors.brand,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result == true;
}

/// 阻断式加载遮罩：提交、异步校验时使用。
class DMLoading {
  DMLoading._();

  static Future<void> show(BuildContext context) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'loading',
      barrierColor: DMThemeData.of(context).colors.mask,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (ctx, _, __) {
        final theme = DMThemeData.of(ctx);
        return Center(
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: theme.colors.surface,
              borderRadius: BorderRadius.circular(theme.radiusCard),
            ),
            alignment: Alignment.center,
            child: SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: theme.colors.brand,
              ),
            ),
          ),
        );
      },
    );
  }

  static void hide(BuildContext context) {
    Navigator.of(context, rootNavigator: true).maybePop();
  }
}
