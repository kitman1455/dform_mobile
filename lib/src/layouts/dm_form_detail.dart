import 'package:flutter/widgets.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_group.dart';

/// 只读描述项：左标签 + 右值。
class DMFormDetailEntry {
  const DMFormDetailEntry({required this.label, required this.value});

  ///左侧标签
  final String label;

  ///右侧展示值（空串时走空值占位）
  final String value;
}

/// 只读详情列表：放进 [DMGroup] 卡片，逐行展示「标签 : 值」。
///
/// * 左侧标签：固定宽 96、次要文字色 13px；
/// * 右侧值：右对齐、正文样式；空值回退到文案表 `emptyPlaceholder`，
///   该文案为空串时显示 '-'；
/// * 行间用主题分割线色隔开，首行前 / 末行后不画；
/// * [valueBuilder] 可自定义值的渲染（如标签、富文本），
///   入参为已回退占位的展示文本，返回 null 时走默认文本。
class DMFormDetail extends StatelessWidget {
  const DMFormDetail({
    super.key,
    required this.entries,
    this.groupTitle,
    this.valueBuilder,
  });

  final List<DMFormDetailEntry> entries;

  ///分组标题（可空，传给 [DMGroup]）
  final String? groupTitle;

  ///自定义值渲染器（可选，默认不传走文本）
  final Widget Function(String value)? valueBuilder;

  ///左侧标签固定宽度
  static const double _labelWidth = 96;

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    final empty = theme.strings.emptyPlaceholder;
    final placeholder = empty.isNotEmpty ? empty : '-';
    return DMGroup(
      title: groupTitle,
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) Container(height: 1, color: colors.divider),
          _buildRow(theme, entries[i], placeholder),
        ],
      ],
    );
  }

  ///单行：固定宽标签 + 间距 + 右对齐值
  Widget _buildRow(
    DMThemeData theme,
    DMFormDetailEntry entry,
    String placeholder,
  ) {
    final colors = theme.colors;
    final text = entry.value.isEmpty ? placeholder : entry.value;
    final custom = valueBuilder?.call(text);
    final Widget value = custom != null
        ? Align(alignment: Alignment.centerRight, child: custom)
        : Text(text, textAlign: TextAlign.right, style: theme.bodyStyle);
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: EdgeInsets.symmetric(
        horizontal: theme.pageGutter,
        vertical: 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: _labelWidth,
            child: Text(
              entry.label,
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                color: colors.textSub,
              ),
            ),
          ),
          SizedBox(width: theme.contentGap),
          Expanded(child: value),
        ],
      ),
    );
  }
}
