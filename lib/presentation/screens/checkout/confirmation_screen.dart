import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/order.dart';
import 'package:intl/intl.dart';

class ConfirmationScreen extends StatelessWidget {
  final Order order;

  const ConfirmationScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final estimatedDelivery = order.placedAt.add(const Duration(days: 5));

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppSpacing.xxl),
              // Success icon
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.successLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.success,
                  size: 36,
                ),
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.5, 0.5),
                    duration: 500.ms,
                    curve: Curves.elasticOut,
                  )
                  .fadeIn(duration: 300.ms),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Order Confirmed',
                style: textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Thank you for your order! We\'ll send a confirmation to your email.',
                style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ).animate(delay: 300.ms).fadeIn(duration: 400.ms),
              const SizedBox(height: AppSpacing.xxl),

              // Order details card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(label: 'Order number', value: order.id),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(
                      label: 'Placed on',
                      value: DateFormat('MMMM d, yyyy').format(order.placedAt),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(
                      label: 'Estimated delivery',
                      value: DateFormat('MMMM d–${estimatedDelivery.add(const Duration(days: 2)).day}, yyyy').format(estimatedDelivery),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(label: 'Shipping to', value: order.shippingAddress),
                    Divider(color: colors.outline, height: AppSpacing.xxl),
                    _DetailRow(
                      label: 'Total charged',
                      value: order.total.priceFormatted,
                      valueStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ).animate(delay: 400.ms).fadeIn(duration: 400.ms),

              const SizedBox(height: AppSpacing.xl),

              // Items summary
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${order.itemCount} item${order.itemCount != 1 ? "s" : ""} in this order',
                  style: textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        child: Image.network(
                          item.product.imageUrl,
                          width: 52,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (_, e, s) => Container(
                            width: 52,
                            height: 64,
                            color: colors.primaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.product.name, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 2),
                            if (item.selectedSize != null)
                              Text('Size: ${item.selectedSize}', style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                            Text('Qty: ${item.quantity}', style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      Text(item.totalPrice.priceFormatted, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // CTA buttons
              ElevatedButton(
                onPressed: () => context.go('/main'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
                child: const Text('Continue Shopping'),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () => context.go('/profile/orders'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
                child: const Text('Track Order'),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final TextStyle? valueStyle;

  const _DetailRow({required this.label, required this.value, this.valueStyle});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: valueStyle ?? context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
