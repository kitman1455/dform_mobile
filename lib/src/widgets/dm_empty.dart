import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';

/// 空态 / 无结果 / 加载中占位。
class DMEmpty extends StatelessWidget {
  const DMEmpty({
    super.key,
    this.message = '暂无数据',
    this.loading = false,
  });

  final String message;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: loading
                  ? CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: colors.brand,
                    )
                  : Icon(
                      Icons.inbox_outlined,
                      size: 26,
                      color: colors.placeholder,
                    ),
            ),
            const SizedBox(height: 8),
            Text(message, style: theme.captionStyle),
          ],
        ),
      ),
    );
  }
}
