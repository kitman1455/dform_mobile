import 'package:flutter/material.dart';

import '../theme/dm_theme.dart';

/// 单页签定义：标题 + 内容构建器。
class DMFormTabItem {
  const DMFormTabItem({required this.label, required this.builder});

  ///页签标题
  final String label;

  ///页签内容构建器
  final Widget Function(BuildContext context) builder;
}

/// 页签表单容器：顶部自绘可横向滚动的页签条 + 内容区。
///
/// * 页签条：水平 [SingleChildScrollView] + [Row]，页签多时可左右滚动；
/// * 选中项文字品牌色、下方 3px 品牌色短线；未选中为次要文字色；
/// * 内容区用 [IndexedStack] 保留各页签状态（切回来输入不丢）。
class DMFormTab extends StatefulWidget {
  const DMFormTab({super.key, required this.tabs});

  final List<DMFormTabItem> tabs;

  @override
  State<DMFormTab> createState() => _DMFormTabState();
}

class _DMFormTabState extends State<DMFormTab> {
  int _index = 0;

  @override
  void didUpdateWidget(DMFormTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tabs.isEmpty) {
      _index = 0;
    } else if (_index >= widget.tabs.length) {
      _index = widget.tabs.length - 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    if (tabs.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = DMThemeData.of(context);
    final colors = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.divider, width: 1)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++) _buildTab(theme, i),
              ],
            ),
          ),
        ),
        IndexedStack(
          index: _index,
          children: [
            for (final tab in tabs) Builder(builder: tab.builder),
          ],
        ),
      ],
    );
  }

  ///单个页签：文字 + 底部 3px 选中短线
  Widget _buildTab(DMThemeData theme, int index) {
    final colors = theme.colors;
    final selected = index == _index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _index = index),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? colors.brand : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Text(
            widget.tabs[index].label,
            style: TextStyle(
              fontSize: 14,
              height: 1.3,
              color: selected ? colors.brand : colors.textSub,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
