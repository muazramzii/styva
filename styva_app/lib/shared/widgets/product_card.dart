import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../models/product_model.dart';
import 'product_image.dart';

/// Grid tile used wherever products are listed: image first, then brand,
/// name (two lines max) and price.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  /// Height of the text under the image (brand, two-line name, price and the
  /// gaps between them) for the user's text size. Each line is scaled on its
  /// own, so it stays right with non-linear font scaling.
  static double textBlockHeight(TextScaler scaler) {
    const gaps = AppSpacing.sm + 2 + AppSpacing.xs;
    return gaps +
        scaler.scale(12) * 1.4 +
        2 * scaler.scale(16) * 1.5 +
        scaler.scale(16) * 1.4 +
        2;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label:
          '${product.brand.name} ${product.name}, ${formatMoney(product.price)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductImage(
              url: product.image,
              label: product.brand.name,
              borderRadius: AppRadius.sm,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              product.brand.name,
              style: AppTypography.brand,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              product.name,
              style: textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            // One line always: shrinks on very narrow tiles / huge text rather than wrapping.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatMoney(product.price),
                style: AppTypography.price,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
