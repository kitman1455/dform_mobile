import 'package:dform_core/dform_core.dart';
import 'package:flutter/foundation.dart' show Uint8List, listEquals;
import 'package:flutter/material.dart';

import '../popups/dm_action_sheet.dart';
import '../popups/dm_image_preview.dart';
import '../theme/dm_theme.dart';
import '../widgets/dm_feedback.dart';
import '../widgets/dm_icons.dart';
import '../widgets/dm_row.dart';

/// 上传完成后的附件载荷：网络地址或本地字节。
@immutable
class DMUploadFile {
  const DMUploadFile({
    required this.name,
    this.url,
    this.bytes,
    this.sizeBytes,
  });

  ///附件名
  final String name;

  ///网络地址（已上传完成的场景）
  final String? url;

  ///本地字节（宿主刚选完、尚未上传的场景）
  final Uint8List? bytes;

  ///字节数
  final int? sizeBytes;

  ///注意：字段均可空，传 null 不代表清除，置空请整体重建对象。
  DMUploadFile copyWith({
    String? name,
    String? url,
    Uint8List? bytes,
    int? sizeBytes,
  }) {
    return DMUploadFile(
      name: name ?? this.name,
      url: url ?? this.url,
      bytes: bytes ?? this.bytes,
      sizeBytes: sizeBytes ?? this.sizeBytes,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is DMUploadFile &&
        other.name == name &&
        other.url == url &&
        other.sizeBytes == sizeBytes &&
        listEquals(other.bytes, bytes);
  }

  @override
  int get hashCode =>
      Object.hash(name, url, sizeBytes, Object.hashAll(bytes ?? const []));

  @override
  String toString() => 'DMUploadFile{name: $name, url: $url}';
}

/// 上传选择器：宿主注入真实的选图 / 选文件实现。
///
/// 本库不做任何平台调用（无 image_picker / file_picker 依赖），
/// 返回的 [DMUploadFile] 携带本地字节或临时地址即可。
typedef DMUploadPicker = Future<List<DMUploadFile>> Function(
    BuildContext context);

/// 上传字段（Upload）：label 行右侧计数 + 4 列缩略格（Wrap 布局）。
///
/// 删除走确认弹窗；添加格调用注入的 [picker]，
/// 未注入时以弹层与 Toast 提示。
class DMUploadField extends StatelessWidget {
  const DMUploadField({super.key, required this.formItem, this.picker});

  final FormItem formItem;

  ///宿主注入的上传选择器
  final DMUploadPicker? picker;

  ///runtimeExtras 注入键（与构造参数二选一，构造参数优先级更高）
  static const String _pickerKey = '_uploadPicker';

  DMUploadPicker? get _effectivePicker {
    final runtime = formItem.runtimeExtras[_pickerKey];
    if (runtime is DMUploadPicker) {
      return runtime;
    }
    return picker;
  }

  ///saved 兼容 List<DMUploadFile> 与 List<Map> 两种形态
  static List<DMUploadFile>? _parseSaved(dynamic saved) {
    if (saved is List) {
      return saved.map(_fromDynamic).whereType<DMUploadFile>().toList();
    }
    return null;
  }

  static DMUploadFile? _fromDynamic(dynamic raw) {
    if (raw is DMUploadFile) {
      return raw;
    }
    if (raw is Map) {
      final name = raw['name'];
      if (name == null) {
        return null;
      }
      final url = raw['url'];
      final size = raw['sizeBytes'] ?? raw['size'];
      return DMUploadFile(
        name: '$name',
        url: url is String && url.isNotEmpty ? url : null,
        sizeBytes: size is num ? size.toInt() : null,
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return DFormFieldHost<List<DMUploadFile>>(
      formItem: formItem,
      config: DFormFieldConfig<List<DMUploadFile>>(
        parseTransform: _parseSaved,
        saveTransform: (value) => value == null
            ? null
            : [
                for (final file in value)
                  <String, dynamic>{
                    'name': file.name,
                    if (file.url != null) 'url': file.url,
                    if (file.sizeBytes != null) 'sizeBytes': file.sizeBytes,
                  },
              ],
      ),
      builder: (context, binding) {
        final theme = DMThemeData.of(context);
        final files = binding.value ?? const <DMUploadFile>[];
        final rawMaxCount = formItem.componentProps?['maxCount'];
        final maxCount = rawMaxCount is num
            ? rawMaxCount.toInt()
            : int.tryParse('${rawMaxCount ?? ''}') ?? 9;
        final editable = binding.editable;

        return DMRow(
          title: formItem.titleWithoutColon,
          required: formItem.require,
          vertical: true,
          errorText: binding.errorText,
          warningText: binding.warningText,
          readOnly: !editable,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Spacer(),
                  Text(
                    '${files.length} / $maxCount',
                    style: theme.captionStyle,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < files.length; i++)
                    _buildCell(
                      context: context,
                      binding: binding,
                      files: files,
                      index: i,
                      editable: editable,
                    ),
                  if (editable && files.length < maxCount)
                    _buildAddCell(
                      context: context,
                      binding: binding,
                      files: files,
                      maxCount: maxCount,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  ///已有附件格：缩略图 + 右上删除角标，点击打开全屏预览。
  Widget _buildCell({
    required BuildContext context,
    required DFormFieldBinding<List<DMUploadFile>> binding,
    required List<DMUploadFile> files,
    required int index,
    required bool editable,
  }) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final file = files[index];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDMImagePreview(context, files: files, initialIndex: index),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 72,
            height: 72,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.surfaceAlt,
              borderRadius: BorderRadius.circular(theme.radiusControl),
            ),
            child: _buildThumb(context, file),
          ),
          if (editable)
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _confirmRemove(context, binding, files, index),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: Center(
                    child: DMClearIcon(
                      color: colors.text,
                      foreground: colors.surface,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  ///缩略内容：url 用网络图、bytes 用内存图、否则文件图标占位。
  Widget _buildThumb(BuildContext context, DMUploadFile file) {
    final colors = DMThemeData.of(context).colors;
    final url = file.url;
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.broken_image, size: 24, color: colors.placeholder),
      );
    }
    final bytes = file.bytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(bytes, width: 72, height: 72, fit: BoxFit.cover);
    }
    return Icon(Icons.insert_drive_file, size: 24, color: colors.textWeak);
  }

  ///虚线边框的添加格
  Widget _buildAddCell({
    required BuildContext context,
    required DFormFieldBinding<List<DMUploadFile>> binding,
    required List<DMUploadFile> files,
    required int maxCount,
  }) {
    final colors = DMThemeData.of(context).colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pick(context, binding, files, maxCount),
      child: CustomPaint(
        foregroundPainter: _DashBorderPainter(colors.divider),
        child: Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          child: Icon(Icons.add, size: 24, color: colors.textWeak),
        ),
      ),
    );
  }

  ///添加流程：未注入选择器时弹层说明并 Toast 提示。
  Future<void> _pick(
    BuildContext context,
    DFormFieldBinding<List<DMUploadFile>> binding,
    List<DMUploadFile> files,
    int maxCount,
  ) async {
    final theme = DMThemeData.of(context);
    final effectivePicker = _effectivePicker;
    if (effectivePicker == null) {
      DMToast.show(context, '宿主未注入上传实现');
      await showDMActionSheet<void>(
        context,
        title: '添加附件',
        actions: const [DMActionItem(label: '宿主未注入上传实现')],
      );
      return;
    }
    final picked = await effectivePicker(context);
    if (!context.mounted) {
      return;
    }
    if (picked.isEmpty) {
      return;
    }
    final remaining = maxCount - files.length;
    if (picked.length > remaining) {
      DMToast.show(context, theme.strings.exceedSelectLimit(maxCount));
    }
    final accepted = picked.take(remaining).toList();
    if (accepted.isEmpty) {
      return;
    }
    binding.didChange([...files, ...accepted]);
  }

  ///删除流程：确认弹窗通过后移除。
  Future<void> _confirmRemove(
    BuildContext context,
    DFormFieldBinding<List<DMUploadFile>> binding,
    List<DMUploadFile> files,
    int index,
  ) async {
    final theme = DMThemeData.of(context);
    final ok = await showDMConfirm(
      context,
      title: theme.strings.tipsTitle,
      message: '确定移除该附件？',
      confirmText: theme.strings.confirm,
      danger: true,
    );
    if (!ok) {
      return;
    }
    final next = [...files];
    next.removeAt(index);
    binding.didChange(next);
  }
}

/// 虚线描边（添加格边框）。
class _DashBorderPainter extends CustomPainter {
  const _DashBorderPainter(this.color);

  final Color color;

  void _drawDashLine(Canvas canvas, Paint paint, Offset a, Offset b) {
    final delta = b - a;
    final total = delta.distance;
    if (total == 0) {
      return;
    }
    var dist = 0.0;
    const dash = 4.0;
    const gap = 3.0;
    while (dist < total) {
      final next = (dist + dash).clamp(0.0, total);
      canvas.drawLine(
        a + delta * (dist / total),
        a + delta * (next / total),
        paint,
      );
      dist = next + gap;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const topLeft = Offset.zero;
    final topRight = Offset(size.width, 0);
    final bottomRight = Offset(size.width, size.height);
    final bottomLeft = Offset(0, size.height);
    _drawDashLine(canvas, paint, topLeft, topRight);
    _drawDashLine(canvas, paint, topRight, bottomRight);
    _drawDashLine(canvas, paint, bottomRight, bottomLeft);
    _drawDashLine(canvas, paint, bottomLeft, topLeft);
  }

  @override
  bool shouldRepaint(_DashBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
