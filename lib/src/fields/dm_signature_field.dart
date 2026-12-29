import 'dart:ui' as ui;

import 'package:dform_core/dform_core.dart';
import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;

import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';
import '../widgets/dm_row.dart';

/// 签名字段：行内入口 + 全屏手写页，保存 PNG 字节（Uint8List）。
class DMSignatureField extends StatelessWidget {
  const DMSignatureField({super.key, required this.formItem});

  final FormItem formItem;

  ///saved 兼容 Uint8List 与 List<int>
  static Uint8List? _parseBytes(dynamic saved) {
    if (saved is Uint8List) {
      return saved;
    }
    if (saved is List && saved is! String && saved.every((e) => e is int)) {
      return Uint8List.fromList(saved.cast<int>());
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<Uint8List>(
      formItem: formItem,
      config: DFormFieldConfig<Uint8List>(parseTransform: _parseBytes),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final value = binding.value;
        final editable = binding.editable;

        final Widget content;
        if (value != null && value.isNotEmpty) {
          content = ClipRRect(
            borderRadius: BorderRadius.circular(theme.radiusControl),
            child: Image.memory(value, height: 72, fit: BoxFit.contain),
          );
        } else {
          content = Text('点击签名', style: theme.hintStyle);
        }

        return DMRow(
          title: formItem.titleWithoutColon,
          required: formItem.require,
          errorText: binding.errorText,
          warningText: binding.warningText,
          readOnly: !editable,
          trailing: editable ? const DMRowArrow() : null,
          onTap: editable
              ? () async {
                  final bytes = await Navigator.of(context)
                      .push<Uint8List>(MaterialPageRoute<Uint8List>(
                    builder: (_) => const _DMSignaturePage(),
                  ));
                  if (bytes != null && bytes.isNotEmpty) {
                    binding.didChange(bytes);
                  }
                }
              : null,
          child: content,
        );
      },
    );
  }
}

/// 全屏签名页：画布 + 清除 / 确定。
class _DMSignaturePage extends StatefulWidget {
  const _DMSignaturePage();

  @override
  State<_DMSignaturePage> createState() => _DMSignaturePageState();
}

class _DMSignaturePageState extends State<_DMSignaturePage> {
  final GlobalKey _boundaryKey = GlobalKey();

  ///笔迹：每条一笔（Offset 序列），坐标系为画布本地坐标
  final List<List<Offset>> _strokes = [];

  void _onPanStart(DragStartDetails details) {
    setState(() => _strokes.add([details.localPosition]));
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_strokes.isEmpty) {
      return;
    }
    setState(() => _strokes.last.add(details.localPosition));
  }

  void _clear() {
    setState(() => _strokes.clear());
  }

  ///导出 PNG：RepaintBoundary.toImage 按画布逻辑像素出图（pixelRatio 1）。
  Future<void> _confirm() async {
    final navigator = Navigator.of(context);
    if (_strokes.isEmpty) {
      navigator.pop(null);
      return;
    }
    final boundary = _boundaryKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) {
      navigator.pop(null);
      return;
    }
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    navigator.pop(data?.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('签名', style: theme.titleStyle),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(theme.radiusControl),
                    child: Container(
                      width: double.infinity,
                      color: colors.surfaceAlt,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: _onPanStart,
                        onPanUpdate: _onPanUpdate,
                        child: CustomPaint(
                          painter: _StrokePainter(_strokes, colors.text),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            DMButtonBar(
              children: [
                DMButton(label: '清除', primary: false, onPressed: _clear),
                DMButton(label: '确定', onPressed: _confirm),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 笔迹绘制：3px 圆头线。
class _StrokePainter extends CustomPainter {
  const _StrokePainter(this.strokes, this.color);

  final List<List<Offset>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final dotPaint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final stroke in strokes) {
      if (stroke.isEmpty) {
        continue;
      }
      if (stroke.length == 1) {
        canvas.drawPoints(ui.PointMode.points, stroke, dotPaint);
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StrokePainter oldDelegate) =>
      oldDelegate.strokes != strokes || oldDelegate.color != color;
}
