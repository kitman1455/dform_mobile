import 'package:flutter/widgets.dart';

import '../theme/dm_theme.dart';

/// 分组卡片：组标题 + 圆角白卡（暗色为主题表面色 + 描边）。
class DMGroup extends StatelessWidget {
  const DMGroup({super.key, this.title, required this.children, this.margin});

  final String? title;
  final List<Widget> children;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Padding(
      padding: margin ?? const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
              child: Text(title!, style: theme.captionStyle),
            ),
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(theme.radiusCard),
              border: theme.isDark
                  ? Border.all(color: colors.divider, width: 1)
                  : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}
