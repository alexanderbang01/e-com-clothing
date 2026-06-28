import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/models/cart_item.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Cart (${items.fold(0, (s, i) => s + i.quantity)})'),
        centerTitle: true,
      ),
      body: items.isEmpty
          ? _EmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.pagePadding),
                    itemCount: items.length,
                    separatorBuilder: (_, i) => const SizedBox(height: AppSpacing.base),
                    itemBuilder: (_, i) => _CartItemTile(item: items[i]),
                  ),
                ),
                _CartSummary(total: total),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state
// ---------------------------------------------------------------------------

class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 56,
              color: context.colors.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.base),
            Text('Your cart is empty', style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Add items to your cart and they will appear here.',
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => context.go('/main'),
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cart item tile
// ---------------------------------------------------------------------------

class _CartItemTile extends ConsumerWidget {
  final CartItem item;

  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final notifier = ref.read(cartProvider.notifier);

    return Dismissible(
      key: Key('${item.product.id}-${item.selectedSize}-${item.selectedColor}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        HapticUtil.medium();
        notifier.removeItem(
          item.product.id,
          size: item.selectedSize,
          color: item.selectedColor,
        );
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        decoration: BoxDecoration(
          color: colors.error,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: SizedBox(
              width: 88,
              height: 110,
              child: CachedNetworkImage(
                imageUrl: item.product.imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, i) => Container(color: colors.primaryContainer),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.brand.toUpperCase(),
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.product.name,
                            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticUtil.light();
                        notifier.removeItem(
                          item.product.id,
                          size: item.selectedSize,
                          color: item.selectedColor,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded, size: 18, color: colors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                // Variants
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    if (item.selectedSize != null)
                      _VariantChip(label: item.selectedSize!),
                    if (item.selectedColor != null)
                      _VariantChip(label: item.selectedColor!),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                // Price + qty
                Row(
                  children: [
                    Text(
                      item.totalPrice.priceFormatted,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    _InlineQty(
                      quantity: item.quantity,
                      onDecrement: () {
                        HapticUtil.selection();
                        notifier.updateQuantity(
                          item.product.id,
                          item.quantity - 1,
                          size: item.selectedSize,
                          color: item.selectedColor,
                        );
                      },
                      onIncrement: () {
                        HapticUtil.selection();
                        notifier.updateQuantity(
                          item.product.id,
                          item.quantity + 1,
                          size: item.selectedSize,
                          color: item.selectedColor,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VariantChip extends StatelessWidget {
  final String label;

  const _VariantChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: context.textTheme.labelSmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _InlineQty extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _InlineQty({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.outline),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrement,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Icon(Icons.remove_rounded, size: 14),
            ),
          ),
          Text('$quantity', style: context.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          GestureDetector(
            onTap: onIncrement,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Icon(Icons.add_rounded, size: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cart Summary
// ---------------------------------------------------------------------------

class _CartSummary extends StatelessWidget {
  final double total;

  const _CartSummary({required this.total});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final freeShipping = total >= 150;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.base,
        AppSpacing.pagePadding,
        MediaQuery.of(context).padding.bottom + AppSpacing.base,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: textTheme.bodyMedium),
              Text(total.priceFormatted, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Shipping', style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
              Text(
                freeShipping ? 'Free' : '\$9.90',
                style: textTheme.bodyMedium?.copyWith(
                  color: freeShipping ? AppColors.success : colors.onSurface,
                  fontWeight: freeShipping ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
          if (!freeShipping) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Add ${(150 - total).priceFormatted} more for free shipping',
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: textTheme.titleMedium),
              Text(
                (total + (freeShipping ? 0 : 9.90)).priceFormatted,
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: () => context.push('/checkout'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
            child: const Text('Proceed to Checkout'),
          ),
        ],
      ),
    );
  }
}

