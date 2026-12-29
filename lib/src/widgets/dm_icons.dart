import 'package:flutter/material.dart';

/// 自绘图标：右向箭头（不依赖任何图标字体）。
class DMChevronRight extends StatelessWidget {
  const DMChevronRight({super.key, required this.color, this.size = 14});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ChevronPainter(color)),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * 0.34, size.height * 0.2)
      ..lineTo(size.width * 0.64, size.height * 0.5)
      ..lineTo(size.width * 0.34, size.height * 0.8);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => oldDelegate.color != color;
}

/// 自绘图标：清空（实心圆 + 交叉线）。
class DMClearIcon extends StatelessWidget {
  const DMClearIcon({
    super.key,
    required this.color,
    this.foreground = Colors.white,
    this.size = 16,
  });

  final Color color;

  ///交叉线颜色（通常为表面色）
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ClearPainter(color, foreground)),
    );
  }
}

class _ClearPainter extends CustomPainter {
  const _ClearPainter(this.color, this.foreground);

  final Color color;
  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center,
      size.width / 2,
      Paint()..color = color.withValues(alpha: 0.55),
    );
    final stroke = Paint()
      ..color = foreground
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round;
    final d = size.width * 0.22;
    canvas.drawLine(
      Offset(center.dx - d, center.dy - d),
      Offset(center.dx + d, center.dy + d),
      stroke,
    );
    canvas.drawLine(
      Offset(center.dx + d, center.dy - d),
      Offset(center.dx - d, center.dy + d),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_ClearPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.foreground != foreground;
}
