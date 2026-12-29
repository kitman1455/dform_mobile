import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';

/// 弹层内搜索框：圆角胶囊 + 前置搜索图标 + 一键清空。
class DMSearchField extends StatefulWidget {
  const DMSearchField({
    super.key,
    required this.onChanged,
    this.hint = '搜索',
    this.enabled = true,
  });

  final ValueChanged<String> onChanged;
  final String hint;
  final bool enabled;

  @override
  State<DMSearchField> createState() => _DMSearchFieldState();
}

class _DMSearchFieldState extends State<DMSearchField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Icon(Icons.search, size: 16, color: colors.placeholder),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              style: theme.bodyStyle.copyWith(fontSize: 13),
              cursorColor: colors.brand,
              decoration: InputDecoration(
                isDense: true,
                isCollapsed: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: theme.hintStyle.copyWith(fontSize: 12),
              ),
              onChanged: widget.onChanged,
            ),
          ),
          if (_controller.text.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _controller.clear();
                widget.onChanged('');
                setState(() {});
              },
              child: Icon(Icons.cancel, size: 15, color: colors.placeholder),
            ),
        ],
      ),
    );
  }
}
