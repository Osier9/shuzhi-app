import 'package:material_ui/material_ui.dart';

/// 全局颜色令牌。禁止在组件中硬编码色值。
abstract final class AppColors {
  static const Color bg = Color(0xFF07090F);
  static const Color bgDeep = Color(0xFF04060B);
  static const Color panel = Color.fromRGBO(17, 24, 39, 0.55);
  static const Color panelRaised = Color.fromRGBO(23, 32, 51, 0.82);
  static const Color inputFill = Color.fromRGBO(9, 14, 24, 0.86);
  static const Color line = Color.fromRGBO(96, 165, 250, 0.22);
  static const Color lineStrong = Color.fromRGBO(96, 165, 250, 0.45);
  static const Color ink = Color(0xFFE8F0FF);
  static const Color inkDim = Color(0xFF8EA3C4);
  static const Color inkFaint = Color(0xFF5B6C8A);
  static const Color blue = Color(0xFF3B82F6);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color green = Color(0xFF34D399);
  static const Color amber = Color(0xFFFBBF24);
  static const Color red = Color(0xFFEF4444);
  static const Color violet = Color(0xFFA78BFA);
  static const Color scrim = Color.fromRGBO(0, 0, 0, 0.66);
  static const Color glowBlue = Color.fromRGBO(59, 130, 246, 0.18);
  static const Color glowCyan = Color.fromRGBO(34, 211, 238, 0.10);

  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color bgGlow = Color(0xFF0E1830);
  static const Color gridLine = Color.fromRGBO(96, 165, 250, 0.055);
  static const Color cardGradientTop = Color.fromRGBO(23, 32, 51, 0.74);
  static const Color cardShadow = Color.fromRGBO(0, 0, 0, 0.26);
  static const Color modalShadow = Color.fromRGBO(0, 0, 0, 0.45);
  static const Color logoGradientStart = Color(0xFF1D4ED8);
  static const Color primaryGradientEnd = Color(0xFF2563EB);
  static const Color tabSelectedStart = Color.fromRGBO(59, 130, 246, 0.28);
  static const Color tabSelectedEnd = Color.fromRGBO(34, 211, 238, 0.14);
  static const Color dangerSoft = Color.fromRGBO(239, 68, 68, 0.12);
  static const Color track = Color.fromRGBO(142, 163, 196, 0.14);
}
