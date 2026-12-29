import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_icons.dart';

/// 折叠面板分组定义：标题 + 展开内容 + 可选数字角标。
class DMFormCollapseItem {
  const DMFormCollapseItem({
    required this.title,
    required this.children,
    this.badgeCount,
  });

  ///分组标题
  final String title;

  ///展开后渲染的内容（字段组件）
  final List<Widget> children;

  ///头部数字角标（> 0 时显示红色数字角标）
  final int? badgeCount;
}

/// 折叠面板分组列表：每组 = 单张卡片（可点击的头 + 展开内容连通）。
///
/// * 头部与展开内容在同一张卡片里：展开时头部下方出现分割线、
///   内容直接接在头部之下，消除「标题一张卡、内容另一张卡」的割裂感；
/// * 头部：标题 + 可选红色数字角标 + 右向箭头（展开态旋转 90°，
///   [AnimatedRotation] 200ms）；展开态标题与箭头走品牌色强化关联；
/// * 点击头部切换展开 / 收起；展开动画用 [AnimatedSize] 200ms；
/// * [initiallyExpanded] 指定默认展开的组索引（越界索引忽略）；
/// * 组间 12px 留白；卡片圆角 / 暗色描边与 DMGroup 视觉一致。
class DMFormCollapse extends StatefulWidget {
  const DMFormCollapse({
    super.key,
    required this.groups,
    this.initiallyExpanded = const [0],
  });

  final List<DMFormCollapseItem> groups;

  ///默认展开的组索引集合
  final List<int> initiallyExpanded;

  @override
  State<DMFormCollapse> createState() => _DMFormCollapseState();
}

class _DMFormCollapseState extends State<DMFormCollapse> {
  late final Set<int> _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = <int>{
      for (final index in widget.initiallyExpanded)
        if (index >= 0 && index < widget.groups.length) index,
    };
  }

  void _toggle(int index) {
    setState(() {
      if (!_expanded.remove(index)) {
        _expanded.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.groups.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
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
                children: [
                  _buildHeader(theme, i),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: _expanded.contains(i)
                        ? _buildBody(theme, widget.groups[i])
                        : const SizedBox(width: double.infinity, height: 0),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  ///展开内容：顶部细分隔线 + 内容，与头部同卡连通。
  Widget _buildBody(DMThemeData theme, DMFormCollapseItem group) {
    final colors = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 1, color: colors.divider),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: group.children,
          ),
        ),
      ],
    );
  }

  ///组头：标题 + 数字角标 + 旋转箭头，整行可点；展开态走品牌色。
  Widget _buildHeader(DMThemeData theme, int index) {
    final colors = theme.colors;
    final group = widget.groups[index];
    final expanded = _expanded.contains(index);
    final badge = group.badgeCount;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _toggle(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                group.title,
                style: theme.labelStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  color: expanded ? colors.brand : colors.text,
                ),
              ),
            ),
            if (badge != null && badge > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: colors.dangerWeak,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badge',
                  style: theme.captionStyle.copyWith(
                    color: colors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            AnimatedRotation(
              turns: expanded ? 0.25 : 0,
              duration: const Duration(milliseconds: 200),
              child: DMChevronRight(
                color: expanded ? colors.brand : colors.placeholder,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
