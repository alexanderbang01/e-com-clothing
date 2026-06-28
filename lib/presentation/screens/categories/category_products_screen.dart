import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/product.dart';
import '../../providers/product_provider.dart';
import '../../widgets/common/product_card.dart';
import '../../widgets/common/skeleton_card.dart';

class CategoryProductsScreen extends ConsumerWidget {
  final String categoryName;

  const CategoryProductsScreen({super.key, required this.categoryName});

  ProductCategory get _category {
    return ProductCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => ProductCategory.newIn,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = _category;
    final products = ref.watch(productsByCategoryProvider(category));

    return Scaffold(
      appBar: AppBar(
        title: Text(category.label),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: products.when(
        loading: () => GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.52,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.base,
          ),
          itemCount: 6,
          itemBuilder: (_, i) => const SkeletonCard(),
        ),
        error: (e, _) => Center(child: Text('Error loading products')),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 48, color: context.colors.onSurfaceVariant),
                  const SizedBox(height: AppSpacing.base),
                  Text(
                    'No products in this category yet.',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }
          return GridView.builder(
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
          );
        },
      ),
    );
  }
}
