import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';

/// 单选圆形标记（自绘）：选中 = 品牌实心圆 + 表面色内点。
class DMRadioMark extends StatelessWidget {
  const DMRadioMark({super.key, required this.selected, this.size = 18});

  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = DMThemeData.of(context).colors;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadioMarkPainter(
          selected: selected,
          ring: colors.placeholder,
          fill: colors.brand,
          dot: colors.surface,
        ),
      ),
    );
  }
}

class _RadioMarkPainter extends CustomPainter {
  const _RadioMarkPainter({
    required this.selected,
    required this.ring,
    required this.fill,
    required this.dot,
  });

  final bool selected;
  final Color ring;
  final Color fill;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    if (selected) {
      canvas.drawCircle(center, radius, Paint()..color = fill);
      canvas.drawCircle(center, radius * 0.34, Paint()..color = dot);
    } else {
      canvas.drawCircle(
        center,
        radius - 1,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(_RadioMarkPainter oldDelegate) =>
      oldDelegate.selected != selected;
}

/// 复选方形标记（自绘）：全选 / 半选 / 未选三态。
class DMCheckMark extends StatelessWidget {
  const DMCheckMark({
    super.key,
    required this.selected,
    this.half = false,
    this.size = 18,
  });

  final bool selected;
  final bool half;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = DMThemeData.of(context).colors;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CheckMarkPainter(
          selected: selected,
          half: half,
          brand: colors.brand,
          border: colors.placeholder,
          mark: colors.onBrand,
          radius: size * 0.22,
        ),
      ),
    );
  }
}

class _CheckMarkPainter extends CustomPainter {
  const _CheckMarkPainter({
    required this.selected,
    required this.half,
    required this.brand,
    required this.border,
    required this.mark,
    required this.radius,
  });

  final bool selected;
  final bool half;
  final Color brand;
  final Color border;
  final Color mark;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    if (selected || half) {
      canvas.drawRRect(rrect, Paint()..color = brand);
      final stroke = Paint()
        ..color = mark
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.09
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (half) {
        canvas.drawLine(
          Offset(size.width * 0.28, size.height * 0.5),
          Offset(size.width * 0.72, size.height * 0.5),
          stroke,
        );
      } else {
        final path = Path()
          ..moveTo(size.width * 0.26, size.height * 0.52)
          ..lineTo(size.width * 0.44, size.height * 0.7)
          ..lineTo(size.width * 0.76, size.height * 0.32);
        canvas.drawPath(path, stroke);
      }
    } else {
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckMarkPainter oldDelegate) =>
      oldDelegate.selected != selected || oldDelegate.half != half;
}
