import 'package:flutter/widgets.dart';

/// 表单栅格：把 [children] 按 [crossAxisCount] 列等宽排布。
///
/// * [crossAxisCount] 为 1 时退化为纵向 [Column]；
/// * 大于 1 时按行切成 [Row] + [Expanded]，末行不足的格子用空 [SizedBox] 补齐，
///   保证上下行列宽对齐（两列短字段并排，如姓名 / 电话）。
/// * 移动端窄屏宽度有限，列数被强制收敛到 2：传 3 列及以上按 2 列渲染
///   （见 [effectiveCrossAxisCount]），避免每格过窄导致文案竖排、
///   输入框不可用。确需三列以上（平板 / 横屏）用 [forceCrossAxisCount] 放开。
///
/// [spacing] 同时用于列间距与行间距。
class DMFormGrid extends StatelessWidget {
  const DMFormGrid({
    super.key,
    required this.children,
    this.crossAxisCount = 1,
    this.spacing = 8,
    this.forceCrossAxisCount = false,
  });

  final List<Widget> children;

  ///期望每行列数；>2 且未开启 [forceCrossAxisCount] 时按 2 列渲染
  final int crossAxisCount;

  ///列间距与行间距
  final double spacing;

  ///是否放开「最多 2 列」的保护（一般不建议，除非平板 / 横屏）
  final bool forceCrossAxisCount;

  ///实际渲染列数：>2 强制收敛到 2
  int get effectiveCrossAxisCount {
    final wanted = crossAxisCount < 1 ? 1 : crossAxisCount;
    if (wanted > 2 && !forceCrossAxisCount) {
      return 2;
    }
    return wanted;
  }

  @override
  Widget build(BuildContext context) {
    final count = effectiveCrossAxisCount;
    if (count == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      );
    }

    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += count) {
      final cells = <Widget>[];
      for (var col = 0; col < count; col++) {
        if (col > 0) {
          cells.add(SizedBox(width: spacing));
        }
        final index = start + col;
        // 不足的格子补空占位，保持每行等分列宽
        cells.add(
          Expanded(
            child: index < children.length
                ? children[index]
                : const SizedBox(width: double.infinity),
          ),
        );
      }
      if (rows.isNotEmpty) {
        rows.add(SizedBox(height: spacing));
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: cells,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }
}
