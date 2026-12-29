import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_feedback.dart' show showDMConfirm;

/// 全屏编辑页：长文本编辑场景（行内编辑字段的二级页）。
///
/// 返回值：点「完成」pop(文本)；返回 / 取消时若有未保存改动，
/// 先弹确认框，确认放弃才 pop(null)。
Future<String?> showDMFullscreenEditor(
  BuildContext context, {
  required String title,
  String? initialText,
  int maxLength = 200,
}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => _DMEditorPage(
        title: title,
        initialText: initialText ?? '',
        maxLength: maxLength,
      ),
    ),
  );
}

class _DMEditorPage extends StatefulWidget {
  const _DMEditorPage({
    required this.title,
    required this.initialText,
    required this.maxLength,
  });

  final String title;
  final String initialText;
  final int maxLength;

  @override
  State<_DMEditorPage> createState() => _DMEditorPageState();
}

class _DMEditorPageState extends State<_DMEditorPage> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ///有实际改动（非空且与初值不同）才需要二次确认
  bool get _dirty =>
      _controller.text.isNotEmpty && _controller.text != widget.initialText;

  ///关闭入口（系统返回 / 取消按钮共用）
  Future<void> _attemptClose() async {
    final navigator = Navigator.of(context);
    if (!_dirty) {
      navigator.pop(null);
      return;
    }
    // 先捕获 navigator，await 后不再使用 context
    final ok = await showDMConfirm(
      context,
      title: '放弃本次编辑？',
      message: '已输入的内容将不会保存',
    );
    if (ok) {
      navigator.pop(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        _attemptClose();
      },
      child: Scaffold(
        backgroundColor: colors.bg,
        appBar: AppBar(
          backgroundColor: colors.bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(widget.title, style: theme.titleStyle),
          leading: TextButton(
            onPressed: _attemptClose,
            child: Text(
              '取消',
              style: theme.labelStyle.copyWith(color: colors.textSub),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(_controller.text),
              child: Text(
                '完成',
                style: theme.labelStyle.copyWith(
                  color: colors.brand,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: theme.bodyStyle,
                  cursorColor: colors.brand,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(widget.maxLength),
                  ],
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    hintText: theme.strings.pleaseInput(widget.title),
                    hintStyle: theme.hintStyle,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_controller.text.length} / ${widget.maxLength}',
                style: theme.captionStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
