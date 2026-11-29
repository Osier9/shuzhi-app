import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// 全局字号与字重令牌。
abstract final class AppTypography {
  static const List<String> _fallback = <String>[
    'MiSans',
    'PingFang SC',
    'Microsoft YaHei',
    'sans-serif',
  ];

  static const TextStyle pageTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.3,
    letterSpacing: 0.2,
    fontFamilyFallback: _fallback,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
    height: 1.3,
    fontFamilyFallback: _fallback,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
    height: 1.45,
    fontFamilyFallback: _fallback,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.inkDim,
    height: 1.4,
    fontFamilyFallback: _fallback,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppColors.inkFaint,
    height: 1.35,
    fontFamilyFallback: _fallback,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.inkDim,
    height: 1.3,
    fontFamilyFallback: _fallback,
  );

  static const TextStyle metric = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.1,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    fontFamilyFallback: _fallback,
  );

  static const TextStyle metricSmall = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.1,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    fontFamilyFallback: _fallback,
  );

  static const TextStyle numeric = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    fontFamilyFallback: _fallback,
  );
}
