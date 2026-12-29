import 'package:flutter/widgets.dart';

import '../theme/dm_theme.dart';
import '../widgets/dm_button.dart';

/// 分步表单的单步定义：标题 + 内容构建器。
class DMFormStepItem {
  const DMFormStepItem({required this.title, required this.builder});

  ///步骤标题（步骤条展示）
  final String title;

  ///步骤内容构建器（只在对应步骤首次可见时构建，之后由 IndexedStack 保状态）
  final Widget Function(BuildContext context) builder;
}

/// 分步表单容器：顶部步骤条 + 内容区 + 底部操作栏。
///
/// 步骤条自绘（不依赖任何步骤组件库）：
/// * 圆点：已完成 = 品牌色实心；当前 = 品牌色空心描边；未来 = 浅底实心；
/// * 标题：当前为正文色并加粗，其余为弱化色；
/// * 连接线：已完成段品牌色，未完成段分割线色；
/// * 步骤超过 4 个时折叠为「N/M 标题」文字（caption 样式），避免窄屏标题挤压。
///
/// 内容区用 [IndexedStack] 保留各步状态；底部 [DMButtonBar] 提供
/// 「上一步（ghost，第一步隐藏） / 下一步（最后一步变「提交」）」；
/// [onBeforeNext] 返回 false 时停在当前步（用于分步校验）。
///
/// 注意：内容区用 Expanded 撑满剩余高度，本组件需放在有界高度容器内
/// （如 Scaffold body 或 Column 的 Expanded）。
class DMFormStep extends StatefulWidget {
  const DMFormStep({
    super.key,
    required this.steps,
    this.initialStep = 0,
    this.onBeforeNext,
    this.onFinish,
    this.onStepChanged,
  });

  final List<DMFormStepItem> steps;

  ///初始步骤索引（越界时收敛到有效范围）
  final int initialStep;

  ///进入下一步前的异步拦截：返回 false 不前进，参数为当前步骤索引
  final Future<bool> Function(int step)? onBeforeNext;

  ///最后一步点击「提交」时回调
  final VoidCallback? onFinish;

  ///当前步骤变化回调（可选）
  final ValueChanged<int>? onStepChanged;

  @override
  State<DMFormStep> createState() => _DMFormStepState();
}

class _DMFormStepState extends State<DMFormStep> {
  late int _current;

  ///异步拦截进行中标记：避免连点重复触发 onBeforeNext / 重复前进
  bool _advancing = false;

  @override
  void initState() {
    super.initState();
    _current = _clamp(widget.initialStep);
  }

  @override
  void didUpdateWidget(DMFormStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.steps.length != oldWidget.steps.length) {
      _current = _clamp(_current);
    }
  }

  int _clamp(int index) {
    final last = widget.steps.length - 1;
    if (last < 0) {
      return 0;
    }
    return index.clamp(0, last);
  }

  void _goTo(int next) {
    if (next == _current) {
      return;
    }
    setState(() => _current = next);
    widget.onStepChanged?.call(next);
  }

  Future<void> _handlePrimary() async {
    if (_advancing) {
      return;
    }
    final isLast = _current >= widget.steps.length - 1;
    if (isLast) {
      widget.onFinish?.call();
      return;
    }
    final guard = widget.onBeforeNext;
    if (guard != null) {
      _advancing = true;
      var allowed = false;
      try {
        allowed = await guard(_current);
      } finally {
        _advancing = false;
      }
      if (!mounted || !allowed) {
        return;
      }
    }
    _goTo(_current + 1);
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    if (steps.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = DMThemeData.of(context);
    final isLast = _current >= steps.length - 1;
    return Column(
      children: [
        _buildStepBar(theme),
        Expanded(
          child: IndexedStack(
            index: _current,
            children: [
              for (final step in steps) Builder(builder: step.builder),
            ],
          ),
        ),
        DMButtonBar(
          children: [
            if (_current > 0)
              DMButton(
                label: '上一步',
                primary: false,
                onPressed: () => _goTo(_current - 1),
              ),
            DMButton(
              label: isLast ? '提交' : '下一步',
              onPressed: _handlePrimary,
            ),
          ],
        ),
      ],
    );
  }

  ///顶部步骤条：步骤 <= 4 时画圆点 + 标题 + 连接线，否则折叠为文字
  Widget _buildStepBar(DMThemeData theme) {
    final colors = theme.colors;
    final steps = widget.steps;
    final Widget content;
    if (steps.length > 4) {
      content = Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.pageGutter,
          vertical: 12,
        ),
        child: Text(
          '${_current + 1}/${steps.length} ${steps[_current].title}',
          style: theme.captionStyle,
        ),
      );
    } else {
      content = Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(child: _buildStepCell(theme, i, steps[i].title)),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.divider, width: 1)),
      ),
      child: content,
    );
  }

  ///单步：左右连接线 + 圆点 + 标题
  Widget _buildStepCell(DMThemeData theme, int index, String title) {
    final colors = theme.colors;
    final done = index < _current;
    final current = index == _current;
    final isFirst = index == 0;
    final isOwnLast = index == widget.steps.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              // 前一段连接线：到达本步即视为完成（上一项已完成）
              child: isFirst
                  ? const SizedBox(height: 2)
                  : Container(
                      height: 2,
                      color: index <= _current ? colors.brand : colors.divider,
                    ),
            ),
            _buildDot(theme, done: done, current: current),
            Expanded(
              // 后一段连接线：下一步已完成才点亮
              child: isOwnLast
                  ? const SizedBox(height: 2)
                  : Container(
                      height: 2,
                      color: index < _current ? colors.brand : colors.divider,
                    ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.3,
              color: current ? colors.text : colors.textWeak,
              fontWeight: current ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  ///圆点：完成 = 品牌实心；当前 = 品牌空心描边；未来 = 浅底实心
  Widget _buildDot(
    DMThemeData theme, {
    required bool done,
    required bool current,
  }) {
    final colors = theme.colors;
    final Color fill;
    final Color border;
    if (done) {
      fill = colors.brand;
      border = colors.brand;
    } else if (current) {
      fill = colors.surface;
      border = colors.brand;
    } else {
      fill = colors.surfaceAlt;
      border = colors.surfaceAlt;
    }
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 2),
      ),
    );
  }
}
