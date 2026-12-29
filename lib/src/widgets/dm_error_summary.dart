import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';

/// 错误汇总条：提交失败时在表单上方提示待修改项数量，点击整条或「定位」滚动到首个错误。
///
/// count 由调用方计算（通常为 `controller.errors.length`），
/// 无错误时不渲染任何占位。
class DMErrorSummary extends StatelessWidget {
  const DMErrorSummary({super.key, required this.count, this.onLocate});

  ///待修改项数量
  final int count;

  ///定位回调（滚动到错误项），null 时仅展示不可点
  final VoidCallback? onLocate;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const SizedBox.shrink();
    }
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onLocate,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.dangerWeak,
          borderRadius: BorderRadius.circular(theme.radiusControl),
          border: Border.all(color: colors.danger, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '有 $count 项需要修改',
                style: TextStyle(fontSize: 13, color: colors.danger),
              ),
            ),
            Text(
              '定位 ›',
              style: TextStyle(
                fontSize: 13,
                color: colors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
