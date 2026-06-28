import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/mock/mock_data.dart';
import '../../../data/models/product.dart';
import '../../providers/search_provider.dart';
import '../../widgets/common/product_card.dart';
import '../../widgets/common/skeleton_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _search(String q) {
    ref.read(searchQueryProvider.notifier).state = q;
    if (q.trim().isNotEmpty) {
      ref.read(searchHistoryProvider.notifier).add(q.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.base,
                AppSpacing.pagePadding,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      onChanged: (v) {
                        if (v.isEmpty) ref.read(searchQueryProvider.notifier).state = '';
                      },
                      onSubmitted: _search,
                      textInputAction: TextInputAction.search,
                      style: textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Search products, brands...',
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Icon(Icons.search_rounded, size: 20, color: colors.onSurfaceVariant),
                        ),
                        suffixIcon: query.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.close_rounded, size: 18, color: colors.onSurfaceVariant),
                                onPressed: () {
                                  _controller.clear();
                                  ref.read(searchQueryProvider.notifier).state = '';
                                  HapticUtil.selection();
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  if (_focused) ...[
                    const SizedBox(width: AppSpacing.sm),
                    TextButton(
                      onPressed: () {
                        _focus.unfocus();
                        _controller.clear();
                        ref.read(searchQueryProvider.notifier).state = '';
                      },
                      child: const Text('Cancel'),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: query.isEmpty
                  ? _EmptySearchState()
                  : _SearchResults(query: query),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearchState extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(searchHistoryProvider);
    final colors = context.colors;
    final textTheme = context.textTheme;

    final suggestions = ['merino', 'leather', 'sneaker', 'linen', 'skincare', 'candle', 'wool'];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      children: [
        if (history.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent', style: textTheme.titleSmall),
              TextButton(
                onPressed: () {
                  ref.read(searchHistoryProvider.notifier).clear();
                  HapticUtil.selection();
                },
                child: Text(
                  'Clear all',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...history.map((q) => _HistoryTile(
                query: q,
                onTap: () {
                  ref.read(searchQueryProvider.notifier).state = q;
                },
                onRemove: () => ref.read(searchHistoryProvider.notifier).remove(q),
              )),
          const SizedBox(height: AppSpacing.xl),
        ],
        Text('Popular searches', style: textTheme.titleSmall),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: suggestions
              .map(
                (s) => ActionChip(
                  label: Text(s),
                  onPressed: () {
                    ref.read(searchQueryProvider.notifier).state = s;
                    HapticUtil.selection();
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text('Browse by category', style: textTheme.titleSmall),
        const SizedBox(height: AppSpacing.md),
        ...mockCategories.map(
          (c) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(Icons.category_outlined, size: 18, color: colors.onSurfaceVariant),
            ),
            title: Text(c.category.label, style: textTheme.bodyMedium),
            subtitle: Text(c.description, style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: colors.onSurfaceVariant),
            onTap: () => GoRouter.of(context).push('/category/${c.category.name}'),
          ),
        ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final String query;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _HistoryTile({required this.query, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.history_rounded, size: 18, color: context.colors.onSurfaceVariant),
      title: Text(query, style: context.textTheme.bodyMedium),
      trailing: GestureDetector(
        onTap: onRemove,
        child: Icon(Icons.close_rounded, size: 16, color: context.colors.onSurfaceVariant),
      ),
      onTap: onTap,
    );
  }
}

class _SearchResults extends ConsumerWidget {
  final String query;

  const _SearchResults({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider(query));

    return results.when(
      loading: () => GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.52,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.base,
        ),
        itemCount: 4,
        itemBuilder: (_, i) => const SkeletonCard(),
      ),
      error: (_, i) => Center(child: Text('Something went wrong', style: context.textTheme.bodyMedium)),
      data: (products) {
        if (products.isEmpty) {
          return _NoResults(query: query);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.md,
                AppSpacing.pagePadding,
                AppSpacing.sm,
              ),
              child: Text(
                '${products.length} results for "$query"',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  0,
                  AppSpacing.pagePadding,
                  AppSpacing.pagePadding,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.52,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.base,
                ),
                itemCount: products.length,
                itemBuilder: (_, i) => ProductCard(
                  product: products[i],
                  onTap: () => context.push('/product/${products[i].id}'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NoResults extends StatelessWidget {
  final String query;

  const _NoResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: context.colors.onSurfaceVariant),
            const SizedBox(height: AppSpacing.base),
            Text(
              'No results for "$query"',
              style: context.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Try a different term or browse by category.',
              style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
