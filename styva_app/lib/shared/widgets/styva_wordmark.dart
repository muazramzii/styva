import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// The STYVA logo: the "S" mark followed by the name in the display face.
///
/// Every screen goes through this widget, so the logo is changed here only.
class StyvaWordmark extends StatelessWidget {
  const StyvaWordmark({
    super.key,
    this.size = 22,
    this.color = AppColors.charcoal,
  });

  /// Light wordmark for dark backgrounds (e.g. the splash screen).
  const StyvaWordmark.light({super.key, this.size = 22})
    : color = AppColors.background;

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'STYVA',
      header: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/brand/styva_mark.png',
            height: size * 1.25,
            color: color, // one black mark, tinted for dark backgrounds
            filterQuality: FilterQuality.medium,
          ),
          SizedBox(width: size * 0.35),
          Text(
            'STYVA',
            textScaler: TextScaler.noScaling, // a logo keeps its proportions
            maxLines: 1,
            style: TextStyle(
              fontFamily: AppTypography.display,
              fontSize: size,
              height: 1,
              letterSpacing: size * 0.04,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
