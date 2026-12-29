import 'package:flutter/material.dart';

import '../fields/dm_upload_field.dart';
import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';

/// 全屏图片预览：PageView 左右翻页、顶栏计数与关闭、可选删除入口。
///
/// 走 `showGeneralDialog`（非 opaque 路由）+ 透明遮罩，
/// 页面自身绘制深色蒙层，宿主表单仍隐约可见。
Future<void> showDMImagePreview(
  BuildContext context, {
  required List<DMUploadFile> files,
  required int initialIndex,
  VoidCallback? onDelete,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: '图片预览',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (ctx, _, __) => _DMPreviewPage(
      files: files,
      initialIndex: initialIndex,
      onDelete: onDelete,
    ),
    transitionBuilder: (ctx, animation, _, child) => FadeTransition(
      opacity: animation,
      child: child,
    ),
  );
}

class _DMPreviewPage extends StatefulWidget {
  const _DMPreviewPage({
    required this.files,
    required this.initialIndex,
    this.onDelete,
  });

  final List<DMUploadFile> files;
  final int initialIndex;
  final VoidCallback? onDelete;

  @override
  State<_DMPreviewPage> createState() => _DMPreviewPageState();
}

class _DMPreviewPageState extends State<_DMPreviewPage> {
  late final PageController _controller = PageController(
    initialPage: _index,
  );
  late int _index =
      widget.files.isEmpty ? 0 : widget.initialIndex.clamp(0, widget.files.length - 1);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    // 深色蒙层：浅色主题下 text 为深墨色，前景文字用 surface（白）
    final foreground = colors.surface;
    return Material(
      color: colors.text.withValues(alpha: 0.92),
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.files.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (ctx, index) => _buildPage(ctx, widget.files[index]),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '${_index + 1}/${widget.files.length}',
                        style: TextStyle(fontSize: 14, color: foreground),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, size: 22, color: foreground),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.onDelete != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24, left: 32, right: 32),
                  child: Center(
                    child: SizedBox(
                      width: 160,
                      child: DMButton(
                        label: '删除',
                        danger: true,
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onDelete?.call();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  ///单页内容：网络图 / 内存图 / 坏图占位
  Widget _buildPage(BuildContext context, DMUploadFile file) {
    final colors = DMThemeData.of(context).colors;
    final placeholder = Icon(
      Icons.broken_image,
      size: 48,
      color: colors.placeholder,
    );
    final url = file.url;
    if (url != null && url.isNotEmpty) {
      return Center(
        child: Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      );
    }
    final bytes = file.bytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Center(child: Image.memory(bytes, fit: BoxFit.contain));
    }
    return Center(child: placeholder);
  }
}
