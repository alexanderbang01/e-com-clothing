import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product.dart';

class RecentlyViewedNotifier extends Notifier<List<Product>> {
  static const _maxItems = 10;

  @override
  List<Product> build() => [];

  void add(Product product) {
    final filtered = state.where((p) => p.id != product.id).toList();
    state = [product, ...filtered].take(_maxItems).toList();
  }
}

final recentlyViewedProvider =
    NotifierProvider<RecentlyViewedNotifier, List<Product>>(RecentlyViewedNotifier.new);
