import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/product.dart';
import '../../../data/mock/mock_data.dart';
import '../../providers/product_provider.dart';
import '../../providers/nav_provider.dart';
import '../../providers/recently_viewed_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/common/product_card.dart';
import '../../widgets/common/skeleton_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(productsProvider);
          await Future.delayed(const Duration(milliseconds: 800));
        },
        color: context.colors.primary,
        backgroundColor: context.colors.surface,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            _HomeAppBar(),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.base)),
            const SliverToBoxAdapter(child: _EditorialBanner()),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            const SliverToBoxAdapter(child: _CategoryStrip()),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            const SliverToBoxAdapter(child: _SectionHeader(title: 'New Arrivals', actionLabel: 'See all', targetCategory: ProductCategory.newIn)),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
            const SliverToBoxAdapter(child: _NewArrivalsRow()),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            const SliverToBoxAdapter(child: _FeaturedDropBanner()),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            const SliverToBoxAdapter(child: _SectionHeader(title: 'Clothing', targetCategory: ProductCategory.clothing)),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
            const SliverToBoxAdapter(child: _TwoColumnGrid(category: ProductCategory.clothing, count: 4)),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            const SliverToBoxAdapter(child: _PromoStrip()),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            const SliverToBoxAdapter(child: _SectionHeader(title: 'Accessories', targetCategory: ProductCategory.accessories)),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
            const SliverToBoxAdapter(child: _NewArrivalsRow(category: ProductCategory.accessories)),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            const _RecentlyViewedSection(),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.massive)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// App Bar
// ---------------------------------------------------------------------------

class _HomeAppBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartItemCountProvider);
    final colors = context.colors;

    return SliverAppBar(
      floating: true,
      pinned: false,
      snap: true,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      title: Text(
        'AURA',
        style: TextStyle(
          color: colors.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 6,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.search_rounded, color: colors.onSurface, size: 24),
          onPressed: () => ref.read(navIndexProvider.notifier).state = 1,
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: Icon(Icons.shopping_bag_outlined, color: colors.onSurface, size: 24),
              onPressed: () => ref.read(navIndexProvider.notifier).state = 3,
            ),
            if (cartCount > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: colors.error,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Editorial Banner
// ---------------------------------------------------------------------------

class _EditorialBanner extends StatelessWidget {
  const _EditorialBanner();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      child: GestureDetector(
        onTap: () => context.push('/category/newIn'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=1200&q=85&fit=crop',
                  fit: BoxFit.cover,
                  placeholder: (_, i) => Container(color: colors.primaryContainer),
                ),
                // Dark vignette
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
                // Text
                Positioned(
                  left: AppSpacing.xl,
                  bottom: AppSpacing.xl,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'AUTUMN / WINTER',
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.75),
                          letterSpacing: 2.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'New\nCollection',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -0.5,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Shop Now',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Category Strip
// ---------------------------------------------------------------------------

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        itemCount: mockCategories.length,
        separatorBuilder: (_, i) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, i) => _CategoryChip(data: mockCategories[i]),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final CategoryData data;

  const _CategoryChip({required this.data});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: () => context.push('/category/${data.category.name}'),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.outline, width: 1),
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: data.imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, i) => Container(color: colors.primaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            data.category.label,
            style: context.textTheme.labelSmall?.copyWith(
              color: colors.onSurface,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section Header
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final ProductCategory? targetCategory;

  const _SectionHeader({required this.title, this.actionLabel, this.targetCategory});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            title,
            style: context.textTheme.headlineSmall,
          ),
          const Spacer(),
          if (actionLabel != null && targetCategory != null)
            GestureDetector(
              onTap: () => context.push('/category/${targetCategory!.name}'),
              child: Text(
                actionLabel!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  decoration: TextDecoration.underline,
                  decorationColor: context.colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// New Arrivals Horizontal Row
// ---------------------------------------------------------------------------

class _NewArrivalsRow extends ConsumerWidget {
  final ProductCategory? category;

  const _NewArrivalsRow({this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = category != null
        ? ref.watch(productsByCategoryProvider(category!))
        : ref.watch(newArrivalsProvider);

    return SizedBox(
      height: 310,
      child: provider.when(
        loading: () => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          itemCount: 4,
          separatorBuilder: (_, i) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (_, i) => const SkeletonCard(width: 160),
        ),
        error: (_, i) => const SizedBox(),
        data: (products) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          itemCount: products.take(6).length,
          separatorBuilder: (_, i) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (_, i) {
            final p = products[i];
            return SizedBox(
              width: 160,
              child: ProductCard(
                product: p,
                compact: true,
                onTap: () => context.push('/product/${p.id}'),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Featured Drop Banner
// ---------------------------------------------------------------------------

class _FeaturedDropBanner extends ConsumerWidget {
  const _FeaturedDropBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredProductsProvider);
    return featured.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        child: SkeletonBox(height: 220, radius: AppSpacing.radiusLg),
      ),
      error: (_, i) => const SizedBox(),
      data: (products) {
        if (products.isEmpty) return const SizedBox();
        final product = products.first;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: GestureDetector(
            onTap: () => context.push('/product/${product.id}'),
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                color: context.colors.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "EDITOR'S PICK",
                              style: context.textTheme.labelSmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.name,
                              style: context.textTheme.headlineSmall?.copyWith(height: 1.2),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.price.priceFormatted,
                              style: context.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 20),
                            OutlinedButton(
                              onPressed: () => context.push('/product/${product.id}'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                side: BorderSide(color: context.colors.outline),
                              ),
                              child: Text(
                                'View',
                                style: context.textTheme.labelMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.cover,
                        height: double.infinity,
                        placeholder: (_, i) => Container(color: context.colors.primaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Two-Column Grid
// ---------------------------------------------------------------------------

class _TwoColumnGrid extends ConsumerWidget {
  final ProductCategory category;
  final int count;

  const _TwoColumnGrid({required this.category, required this.count});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsByCategoryProvider(category));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      child: products.when(
        loading: () => GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 0.52,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.base,
          children: List.generate(4, (_) => const SkeletonCard()),
        ),
        error: (_, i) => const SizedBox(),
        data: (items) {
          final sliced = items.take(count).toList();
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.52,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.base,
            ),
            itemCount: sliced.length,
            itemBuilder: (_, i) => ProductCard(
              product: sliced[i],
              onTap: () => context.push('/product/${sliced[i].id}'),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Promo Strip
// ---------------------------------------------------------------------------

class _PromoStrip extends StatelessWidget {
  const _PromoStrip();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Free shipping',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  'On all orders over \$150',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Icon(Icons.local_shipping_outlined, size: 28, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Recently Viewed
// ---------------------------------------------------------------------------

class _RecentlyViewedSection extends ConsumerWidget {
  const _RecentlyViewedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(recentlyViewedProvider);
    if (items.isEmpty) return const SliverToBoxAdapter(child: SizedBox());

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(title: 'Recently Viewed'),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 290,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
              itemCount: items.length,
              separatorBuilder: (_, i) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (_, i) => SizedBox(
                width: 145,
                child: ProductCard(
                  product: items[i],
                  compact: true,
                  onTap: () => context.push('/product/${items[i].id}'),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
