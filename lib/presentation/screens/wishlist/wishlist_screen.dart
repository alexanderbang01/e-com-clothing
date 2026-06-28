import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/common/product_card.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(wishlistProvider);
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Items'),
        centerTitle: true,
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Clear wishlist?'),
                    content: const Text('This will remove all saved items.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          for (final p in items) {
                            ref.read(wishlistProvider.notifier).toggle(p);
                          }
                        },
                        child: Text(
                          'Clear',
                          style: TextStyle(color: colors.error),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: Text(
                'Clear',
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? _EmptyWishlist()
          : GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.52,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.base,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) => ProductCard(
                product: items[i],
                onTap: () => context.push('/product/${items[i].id}'),
              ),
            ),
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border_rounded,
              size: 56,
              color: context.colors.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.base),
            Text('No saved items yet', style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tap the heart on any product to save it here.',
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton(
              onPressed: () => context.go('/main'),
              child: const Text('Start browsing'),
            ),
          ],
        ),
      ),
    );
  }
}
