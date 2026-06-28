import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product.dart';
import '../../data/mock/mock_data.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider.family<List<Product>, String>((ref, query) async {
  if (query.trim().isEmpty) return [];
  await Future.delayed(const Duration(milliseconds: 300));
  final lower = query.toLowerCase();
  return mockProducts.where((p) {
    return p.name.toLowerCase().contains(lower) ||
        p.brand.toLowerCase().contains(lower) ||
        p.tags.any((t) => t.toLowerCase().contains(lower)) ||
        p.category.label.toLowerCase().contains(lower);
  }).toList();
});

class SearchHistoryNotifier extends Notifier<List<String>> {
  static const _maxItems = 8;

  @override
  List<String> build() => [];

  void add(String query) {
    if (query.trim().isEmpty) return;
    final filtered = state.where((q) => q != query).toList();
    state = [query, ...filtered].take(_maxItems).toList();
  }

  void remove(String query) {
    state = state.where((q) => q != query).toList();
  }

  void clear() => state = [];
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(SearchHistoryNotifier.new);
