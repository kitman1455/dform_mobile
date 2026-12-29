import 'package:dform_core/dform_core.dart';
import 'package:flutter/material.dart';

import 'dm_tokens.dart';

/// 移动端表单主题：色彩 Token + 尺寸 + 文案 + 派生文字样式。
///
/// 注册方式二选一：
/// ```dart
/// ThemeData(extensions: const [DMThemeData.light])
/// DMTheme(data: DMThemeData.dark, child: child)
/// ```
/// 都未提供时按系统亮度自动选择 light / dark。
@immutable
class DMThemeData extends ThemeExtension<DMThemeData> {
  const DMThemeData({
    this.brightness = Brightness.light,
    this.colors = DMColorTokens.light,
    this.strings = const DFormStrings(),
    this.rowHeight = 52,
    this.labelWidth = 80,
    this.contentGap = 10,
    this.pageGutter = 12,
    this.radiusCard = 12,
    this.radiusControl = 8,
    this.radiusSheet = 18,
    this.buttonHeight = 48,
  });

  final Brightness brightness;
  final DMColorTokens colors;
  final DFormStrings strings;

  ///字段行高
  final double rowHeight;

  ///标题最小宽度
  final double labelWidth;

  ///标题与内容间距
  final double contentGap;

  ///字段行左右内边距
  final double pageGutter;

  final double radiusCard;
  final double radiusControl;
  final double radiusSheet;
  final double buttonHeight;

  static const light = DMThemeData();
  static const dark = DMThemeData(
    brightness: Brightness.dark,
    colors: DMColorTokens.dark,
  );

  bool get isDark => brightness == Brightness.dark;

  TextStyle get titleStyle => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: colors.text,
        height: 1.35,
      );

  TextStyle get labelStyle => TextStyle(
        fontSize: 14,
        color: colors.text,
        height: 1.35,
      );

  TextStyle get bodyStyle => TextStyle(
        fontSize: 14,
        color: colors.text,
        height: 1.35,
      );

  TextStyle get hintStyle => TextStyle(
        fontSize: 14,
        color: colors.placeholder,
        height: 1.35,
      );

  TextStyle get captionStyle => TextStyle(
        fontSize: 11,
        color: colors.textWeak,
        height: 1.4,
      );

  TextStyle get errorStyle => TextStyle(
        fontSize: 11,
        color: colors.danger,
        height: 1.4,
      );

  ///取当前主题：DMTheme 作用域 > ThemeData.extensions > 系统亮度。
  static DMThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DMThemeScope>();
    if (scope != null) {
      return scope.data;
    }
    final ext = Theme.of(context).extension<DMThemeData>();
    if (ext != null) {
      return ext;
    }
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark
        ? dark
        : light;
  }

  @override
  DMThemeData copyWith({
    Brightness? brightness,
    DMColorTokens? colors,
    DFormStrings? strings,
    double? rowHeight,
    double? labelWidth,
    double? contentGap,
    double? pageGutter,
    double? radiusCard,
    double? radiusControl,
    double? radiusSheet,
    double? buttonHeight,
  }) {
    return DMThemeData(
      brightness: brightness ?? this.brightness,
      colors: colors ?? this.colors,
      strings: strings ?? this.strings,
      rowHeight: rowHeight ?? this.rowHeight,
      labelWidth: labelWidth ?? this.labelWidth,
      contentGap: contentGap ?? this.contentGap,
      pageGutter: pageGutter ?? this.pageGutter,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusControl: radiusControl ?? this.radiusControl,
      radiusSheet: radiusSheet ?? this.radiusSheet,
      buttonHeight: buttonHeight ?? this.buttonHeight,
    );
  }

  @override
  DMThemeData lerp(ThemeExtension<DMThemeData>? other, double t) {
    if (other is! DMThemeData) {
      return this;
    }
    return DMThemeData(
      brightness: t < 0.5 ? brightness : other.brightness,
      colors: DMColorTokens.lerp(colors, other.colors, t),
      strings: t < 0.5 ? strings : other.strings,
      rowHeight: rowHeight + (other.rowHeight - rowHeight) * t,
      labelWidth: labelWidth + (other.labelWidth - labelWidth) * t,
      contentGap: contentGap + (other.contentGap - contentGap) * t,
      pageGutter: pageGutter + (other.pageGutter - pageGutter) * t,
      radiusCard: radiusCard + (other.radiusCard - radiusCard) * t,
      radiusControl:
          radiusControl + (other.radiusControl - radiusControl) * t,
      radiusSheet: radiusSheet + (other.radiusSheet - radiusSheet) * t,
      buttonHeight: buttonHeight + (other.buttonHeight - buttonHeight) * t,
    );
  }
}

/// 主题作用域（不依赖 MaterialApp.theme 也可切换主题）。
class DMThemeScope extends InheritedWidget {
  const DMThemeScope({super.key, required this.data, required super.child});

  final DMThemeData data;

  @override
  bool updateShouldNotify(DMThemeScope oldWidget) => data != oldWidget.data;
}

/// 主题包装：`DMTheme(data: DMThemeData.dark, child: ...)`。
class DMTheme extends StatelessWidget {
  const DMTheme({super.key, required this.data, required this.child});

  final DMThemeData data;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DMThemeScope(data: data, child: child);
  }
}
