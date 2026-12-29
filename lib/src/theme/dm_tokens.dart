import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// 移动端表单色彩 Token（light / dark 两套）。
///
/// 组件只读这里的语义色，不判断深浅；暗色下卡片靠表面提亮 + 描边分层，
/// 不使用阴影。所有硬编码色值只允许出现在本文件。
@immutable
class DMColorTokens {
  const DMColorTokens({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.divider,
    required this.text,
    required this.textSub,
    required this.textWeak,
    required this.placeholder,
    required this.brand,
    required this.brandWeak,
    required this.onBrand,
    required this.danger,
    required this.dangerWeak,
    required this.success,
    required this.warning,
    required this.mask,
  });

  ///页面底
  final Color bg;

  ///卡片 / 弹层底
  final Color surface;

  ///输入内底、搜索框、占位块
  final Color surfaceAlt;

  ///分割线；暗色下同时作为卡片描边
  final Color divider;

  ///主文本
  final Color text;

  ///次要文本、只读值
  final Color textSub;

  ///分组标题、计数
  final Color textWeak;

  ///占位文本、箭头图标
  final Color placeholder;

  ///品牌色
  final Color brand;

  ///品牌浅底（选中底、链接底）
  final Color brandWeak;

  ///品牌色上的前景色
  final Color onBrand;

  ///错误 / 危险操作
  final Color danger;

  ///错误浅底
  final Color dangerWeak;

  final Color success;
  final Color warning;

  ///弹层遮罩
  final Color mask;

  static const light = DMColorTokens(
    bg: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF7F8FA),
    divider: Color(0xFFEEF0F4),
    text: Color(0xFF17233D),
    textSub: Color(0xFF515A6E),
    textWeak: Color(0xFF86909C),
    placeholder: Color(0xFFC0C6CF),
    brand: Color(0xFF2E6AFC),
    brandWeak: Color(0xFFEEF2FE),
    onBrand: Color(0xFFFFFFFF),
    danger: Color(0xFFF53F3F),
    dangerWeak: Color(0xFFFFF1F0),
    success: Color(0xFF29CE76),
    warning: Color(0xFFFFBC21),
    mask: Color(0x73111827),
  );

  static const dark = DMColorTokens(
    bg: Color(0xFF0E1116),
    surface: Color(0xFF161A22),
    surfaceAlt: Color(0xFF1F2531),
    divider: Color(0xFF262D3A),
    text: Color(0xFFE8ECF4),
    textSub: Color(0xFFA3ADBF),
    textWeak: Color(0xFF7C889C),
    placeholder: Color(0xFF647086),
    brand: Color(0xFF5B8CFF),
    brandWeak: Color(0xFF1C2A4D),
    onBrand: Color(0xFF0E1116),
    danger: Color(0xFFFF6B6B),
    dangerWeak: Color(0xFF3A1F22),
    success: Color(0xFF3DD68C),
    warning: Color(0xFFFFC94D),
    mask: Color(0x9E000000),
  );

  static DMColorTokens lerp(DMColorTokens a, DMColorTokens b, double t) {
    return DMColorTokens(
      bg: Color.lerp(a.bg, b.bg, t)!,
      surface: Color.lerp(a.surface, b.surface, t)!,
      surfaceAlt: Color.lerp(a.surfaceAlt, b.surfaceAlt, t)!,
      divider: Color.lerp(a.divider, b.divider, t)!,
      text: Color.lerp(a.text, b.text, t)!,
      textSub: Color.lerp(a.textSub, b.textSub, t)!,
      textWeak: Color.lerp(a.textWeak, b.textWeak, t)!,
      placeholder: Color.lerp(a.placeholder, b.placeholder, t)!,
      brand: Color.lerp(a.brand, b.brand, t)!,
      brandWeak: Color.lerp(a.brandWeak, b.brandWeak, t)!,
      onBrand: Color.lerp(a.onBrand, b.onBrand, t)!,
      danger: Color.lerp(a.danger, b.danger, t)!,
      dangerWeak: Color.lerp(a.dangerWeak, b.dangerWeak, t)!,
      success: Color.lerp(a.success, b.success, t)!,
      warning: Color.lerp(a.warning, b.warning, t)!,
      mask: Color.lerp(a.mask, b.mask, t)!,
    );
  }
}
