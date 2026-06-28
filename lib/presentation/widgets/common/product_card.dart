import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/models/product.dart';
import '../../providers/wishlist_provider.dart';
import 'star_rating.dart';

class ProductCard extends ConsumerStatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final bool compact;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.compact = false,
  });

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartController;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _heartScale = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _toggleWishlist(bool current) {
    HapticUtil.light();
    ref.read(wishlistProvider.notifier).toggle(widget.product);
    if (!current) {
      _heartController.forward().then((_) => _heartController.reverse());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWished = ref.watch(isWishedProvider(widget.product.id));
    final colors = context.colors;
    final textTheme = context.textTheme;
    final p = widget.product;

    return GestureDetector(
      onTap: widget.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Hero(
                    tag: 'product-${p.id}',
                    child: CachedNetworkImage(
                      imageUrl: p.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, i) => Container(
                        color: colors.primaryContainer,
                      ),
                      errorWidget: (_, e, s) => Container(
                        color: colors.primaryContainer,
                        child: Icon(
                          Icons.image_outlined,
                          color: colors.onSurfaceVariant,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ),
                // Badge
                if (p.badgeLabel != null || p.isOnSale)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _Badge(
                      label: p.isOnSale ? '-${p.discountPercent.toInt()}%' : p.badgeLabel!,
                      isDiscount: p.isOnSale,
                    ),
                  ),
                // Wishlist button
                Positioned(
                  top: 6,
                  right: 6,
                  child: ScaleTransition(
                    scale: _heartScale,
                    child: GestureDetector(
                      onTap: () => _toggleWishlist(isWished),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          isWished ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: isWished ? const Color(0xFFC1121F) : const Color(0xFF666666),
                        ),
                      ),
                    ),
                  ),
                ),
                // Low stock
                if (p.isLowStock)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Only ${p.stock} left',
                        style: textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF9C6600),
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Brand
          Text(
            p.brand.toUpperCase(),
            style: textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          // Name
          Text(
            p.name,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
            maxLines: widget.compact ? 1 : 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Rating row (hide if compact)
          if (!widget.compact && p.reviewCount > 0) ...[
            Row(
              children: [
                StarRating(rating: p.rating, size: 11),
                const SizedBox(width: 4),
                Text(
                  '(${p.reviewCount})',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          // Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                p.price.priceFormatted,
                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (p.isOnSale) ...[
                const SizedBox(width: 6),
                Text(
                  p.originalPrice!.priceFormatted,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final bool isDiscount;

  const _Badge({required this.label, this.isDiscount = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isDiscount ? const Color(0xFFC1121F) : Colors.black,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
      ),
    );
  }
}
