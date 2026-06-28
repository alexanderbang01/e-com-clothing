import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product.dart';

class WishlistNotifier extends Notifier<List<Product>> {
  @override
  List<Product> build() => [];

  void toggle(Product product) {
    if (contains(product.id)) {
      state = state.where((p) => p.id != product.id).toList();
    } else {
      state = [...state, product];
    }
  }

  bool contains(String id) => state.any((p) => p.id == id);
}

final wishlistProvider = NotifierProvider<WishlistNotifier, List<Product>>(WishlistNotifier.new);

final isWishedProvider = Provider.family<bool, String>((ref, id) {
  return ref.watch(wishlistProvider).any((p) => p.id == id);
});
