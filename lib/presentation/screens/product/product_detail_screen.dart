import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/models/product.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/recently_viewed_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/common/star_rating.dart';
import 'widgets/review_tile.dart';
import 'widgets/variant_selector.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  String? _selectedSize;
  String? _selectedColor;
  int _quantity = 1;
  bool _addedToCart = false;
  final _scrollController = ScrollController();
  bool _showFloatingBar = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final product = ref.read(productProvider(widget.productId));
      if (product != null) {
        ref.read(recentlyViewedProvider.notifier).add(product);
        if (product.sizes.isNotEmpty) _selectedSize = product.sizes.first;
        if (product.colors.isNotEmpty) _selectedColor = product.colors.first;
        if (mounted) setState(() {});
      }
    });
  }

  void _onScroll() {
    final show = _scrollController.offset > 220;
    if (show != _showFloatingBar) {
      setState(() => _showFloatingBar = show);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _addToCart(Product product) {
    if (product.sizes.isNotEmpty && _selectedSize == null) {
      _showSnack('Please select a size');
      return;
    }
    HapticUtil.medium();
    ref.read(cartProvider.notifier).addItem(
          product,
          size: _selectedSize,
          color: _selectedColor,
          quantity: _quantity,
        );
    setState(() => _addedToCart = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _addedToCart = false);
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(AppSpacing.base),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productProvider(widget.productId));
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }
    return _buildContent(product);
  }

  Widget _buildContent(Product product) {
    final colors = context.colors;
    final isWished = ref.watch(isWishedProvider(product.id));
    final allImages = [product.imageUrl, ...product.additionalImages];

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Image gallery in SliverAppBar
              SliverAppBar(
                expandedHeight: MediaQuery.of(context).size.height * 0.52,
                pinned: true,
                backgroundColor: colors.surface,
                surfaceTintColor: Colors.transparent,
                leading: _CircleButton(
                  onTap: () => context.pop(),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
                actions: [
                  _CircleButton(
                    onTap: () {
                      HapticUtil.light();
                      ref.read(wishlistProvider.notifier).toggle(product);
                    },
                    child: Icon(
                      isWished ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: isWished ? AppColors.error : colors.onSurface,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _ImageGallery(images: allImages, productId: product.id),
                ),
              ),

              // Product info
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.brand.toUpperCase(),
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  product.name,
                                  style: context.textTheme.headlineMedium,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (product.isOnSale)
                                Text(
                                  product.originalPrice!.priceFormatted,
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              Text(
                                product.price.priceFormatted,
                                style: context.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // Rating row
                      if (product.reviewCount > 0)
                        GestureDetector(
                          onTap: () => _scrollController.animateTo(
                            _scrollController.position.maxScrollExtent,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOut,
                          ),
                          child: Row(
                            children: [
                              StarRating(rating: product.rating, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                product.rating.toStringAsFixed(1),
                                style: context.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${product.reviewCount} reviews)',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: AppSpacing.lg),
                      Divider(color: colors.outlineVariant),
                      const SizedBox(height: AppSpacing.lg),

                      // Color selector
                      if (product.colors.isNotEmpty) ...[
                        Row(
                          children: [
                            Text('Color', style: context.textTheme.titleSmall),
                            const SizedBox(width: 8),
                            Text(
                              _selectedColor ?? '',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        VariantSelector(
                          options: product.colors,
                          selected: _selectedColor,
                          onSelect: (c) => setState(() => _selectedColor = c),
                          isColor: false,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // Size selector
                      if (product.sizes.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Size', style: context.textTheme.titleSmall),
                            TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Size guide',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        VariantSelector(
                          options: product.sizes,
                          selected: _selectedSize,
                          onSelect: (s) => setState(() => _selectedSize = s),
                          isColor: false,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // Quantity
                      _QuantitySelector(
                        quantity: _quantity,
                        onChanged: (q) => setState(() => _quantity = q),
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // Stock / Shipping info
                      _StatusRow(product: product),

                      const SizedBox(height: AppSpacing.xl),

                      // Add to cart button
                      _AddToCartButton(
                        added: _addedToCart,
                        outOfStock: product.isOutOfStock,
                        onTap: () => _addToCart(product),
                      ),

                      const SizedBox(height: AppSpacing.xxl),
                      Divider(color: colors.outlineVariant),
                      const SizedBox(height: AppSpacing.xl),

                      // Description
                      Text('About this product', style: context.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        product.description,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),
                      Divider(color: colors.outlineVariant),
                      const SizedBox(height: AppSpacing.xl),

                      // Shipping info
                      _InfoRow(icon: Icons.local_shipping_outlined, text: product.shippingEstimate),
                      const SizedBox(height: AppSpacing.md),
                      const _InfoRow(icon: Icons.refresh_rounded, text: 'Free returns within 30 days'),
                      const SizedBox(height: AppSpacing.md),
                      const _InfoRow(icon: Icons.verified_outlined, text: 'Authenticated and quality checked'),

                      if (product.reviews.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxl),
                        Divider(color: colors.outlineVariant),
                        const SizedBox(height: AppSpacing.xl),
                        _ReviewsSection(product: product),
                      ],

                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Floating add-to-cart bar
          if (_showFloatingBar)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _FloatingCartBar(
                product: product,
                added: _addedToCart,
                onTap: () => _addToCart(product),
              ).animate().slideY(begin: 1, end: 0, duration: 250.ms, curve: Curves.easeOut),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Image Gallery
// ---------------------------------------------------------------------------

class _ImageGallery extends StatefulWidget {
  final List<String> images;
  final String productId;

  const _ImageGallery({required this.images, required this.productId});

  @override
  State<_ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<_ImageGallery> {
  int _current = 0;
  final _ctrl = PageController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _ctrl,
          itemCount: widget.images.length,
          onPageChanged: (i) => setState(() => _current = i),
          itemBuilder: (_, i) => i == 0
              ? Hero(
                  tag: 'product-${widget.productId}',
                  child: CachedNetworkImage(
                    imageUrl: widget.images[i],
                    fit: BoxFit.cover,
                    placeholder: (_, i) =>
                        Container(color: context.colors.primaryContainer),
                  ),
                )
              : CachedNetworkImage(
                  imageUrl: widget.images[i],
                  fit: BoxFit.cover,
                  placeholder: (_, i) =>
                      Container(color: context.colors.primaryContainer),
                ),
        ),
        if (widget.images.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.images.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _current == i ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _current == i
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Circle button
// ---------------------------------------------------------------------------

class _CircleButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _CircleButton({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quantity Selector
// ---------------------------------------------------------------------------

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;

  const _QuantitySelector({required this.quantity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Text('Quantity', style: context.textTheme.titleSmall),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: colors.outline),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Row(
            children: [
              _QtyBtn(
                icon: Icons.remove_rounded,
                onTap: () {
                  if (quantity > 1) {
                    HapticUtil.selection();
                    onChanged(quantity - 1);
                  }
                },
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '$quantity',
                  style: context.textTheme.titleSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              _QtyBtn(
                icon: Icons.add_rounded,
                onTap: () {
                  if (quantity < 10) {
                    HapticUtil.selection();
                    onChanged(quantity + 1);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Icon(icon, size: 18, color: context.colors.onSurface),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status Row
// ---------------------------------------------------------------------------

class _StatusRow extends StatelessWidget {
  final Product product;

  const _StatusRow({required this.product});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (product.isOutOfStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            const Icon(Icons.cancel_outlined, size: 16, color: AppColors.error),
            const SizedBox(width: 8),
            Text(
              'Currently out of stock',
              style: context.textTheme.labelMedium?.copyWith(color: AppColors.error),
            ),
          ],
        ),
      );
    }

    if (product.isLowStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.warningLight,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.warning),
            const SizedBox(width: 8),
            Text(
              'Only ${product.stock} left in stock',
              style: context.textTheme.labelMedium?.copyWith(color: AppColors.warning),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.success),
        const SizedBox(width: 6),
        Text(
          'In stock',
          style: context.textTheme.labelMedium?.copyWith(color: AppColors.success),
        ),
        const SizedBox(width: 16),
        Icon(Icons.local_shipping_outlined, size: 16, color: colors.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          product.shippingEstimate,
          style: context.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Add to Cart Button
// ---------------------------------------------------------------------------

class _AddToCartButton extends StatefulWidget {
  final bool added;
  final bool outOfStock;
  final VoidCallback onTap;

  const _AddToCartButton({
    required this.added,
    required this.outOfStock,
    required this.onTap,
  });

  @override
  State<_AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<_AddToCartButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        if (!widget.outOfStock) widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 54,
          decoration: BoxDecoration(
            color: widget.outOfStock
                ? colors.outline
                : widget.added
                    ? AppColors.success
                    : colors.primary,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: widget.added
                  ? const Row(
                      key: ValueKey('added'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Added to cart',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      key: const ValueKey('add'),
                      widget.outOfStock ? 'Out of Stock' : 'Add to Cart',
                      style: TextStyle(
                        color: widget.outOfStock
                            ? colors.onSurfaceVariant
                            : (context.isDark ? colors.onPrimary : Colors.white),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Info Row
// ---------------------------------------------------------------------------

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.onSurfaceVariant),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            text,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Reviews section
// ---------------------------------------------------------------------------

class _ReviewsSection extends StatelessWidget {
  final Product product;

  const _ReviewsSection({required this.product});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Reviews', style: context.textTheme.headlineSmall),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  product.rating.toStringAsFixed(1),
                  style: context.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                StarRating(rating: product.rating, size: 13),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        Text(
          '${product.reviewCount} verified reviews',
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ...product.reviews.map(
          (r) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            child: ReviewTile(review: r),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Floating Cart Bar
// ---------------------------------------------------------------------------

class _FloatingCartBar extends StatelessWidget {
  final Product product;
  final bool added;
  final VoidCallback onTap;

  const _FloatingCartBar({
    required this.product,
    required this.added,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.outlineVariant),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.md,
        AppSpacing.pagePadding,
        MediaQuery.of(context).padding.bottom + AppSpacing.md,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(product.name, style: context.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                product.price.priceFormatted,
                style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _AddToCartButton(
              added: added,
              outOfStock: product.isOutOfStock,
              onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }
}
