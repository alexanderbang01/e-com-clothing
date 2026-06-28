import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/order.dart';
import '../../providers/order_provider.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: orders.isEmpty
          ? _EmptyOrders()
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              itemCount: orders.length,
              separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, i) => _OrderCard(order: orders[i]),
            ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined, size: 56, color: context.colors.onSurfaceVariant),
            const SizedBox(height: AppSpacing.base),
            Text('No orders yet', style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Your orders will appear here once you place one.',
              style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => context.go('/main'),
              child: const Text('Start shopping'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;

  const _OrderCard({required this.order});

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.shipped:
        return const Color(0xFF1565C0);
      case OrderStatus.confirmed:
        return const Color(0xFF9C6600);
      case OrderStatus.processing:
        return const Color(0xFF5C5C5A);
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  Color _statusBg(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return AppColors.successLight;
      case OrderStatus.shipped:
        return const Color(0xFFE3F2FD);
      case OrderStatus.confirmed:
        return AppColors.warningLight;
      case OrderStatus.processing:
        return const Color(0xFFF0F0EE);
      case OrderStatus.cancelled:
        return AppColors.errorLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.id, style: textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('MMMM d, yyyy').format(order.placedAt),
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusBg(order.status),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    order.status.label,
                    style: textTheme.labelSmall?.copyWith(
                      color: _statusColor(order.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.outlineVariant),
          // Items
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              children: order.items.take(2).map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        item.product.imageUrl,
                        width: 44,
                        height: 54,
                        fit: BoxFit.cover,
                        errorBuilder: (_, e, s) => Container(
                          width: 44,
                          height: 54,
                          color: colors.primaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.product.name, style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('Qty: ${item.quantity}', style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    Text(item.totalPrice.toStringAsFixed(2), style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              )).toList(),
            ),
          ),
          if (order.items.length > 2)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md, bottom: AppSpacing.sm),
              child: Text(
                '+${order.items.length - 2} more item${order.items.length - 2 > 1 ? "s" : ""}',
                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          Divider(height: 1, color: colors.outlineVariant),
          // Footer
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: \$${order.total.toStringAsFixed(2)}',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (order.status == OrderStatus.shipped || order.status == OrderStatus.confirmed)
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Track', style: TextStyle(fontSize: 13)),
                  )
                else if (order.status == OrderStatus.delivered)
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Buy again', style: TextStyle(fontSize: 13)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
