import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  void addItem(Product product, {String? size, String? color, int quantity = 1}) {
    final existingIndex = state.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.selectedSize == size &&
          item.selectedColor == color,
    );

    if (existingIndex >= 0) {
      final updated = [...state];
      updated[existingIndex] = updated[existingIndex].copyWith(
        quantity: updated[existingIndex].quantity + quantity,
      );
      state = updated;
    } else {
      state = [
        ...state,
        CartItem(
          product: product,
          quantity: quantity,
          selectedSize: size,
          selectedColor: color,
        ),
      ];
    }
  }

  void removeItem(String productId, {String? size, String? color}) {
    state = state
        .where(
          (item) =>
              !(item.product.id == productId &&
                  item.selectedSize == size &&
                  item.selectedColor == color),
        )
        .toList();
  }

  void updateQuantity(String productId, int quantity, {String? size, String? color}) {
    if (quantity <= 0) {
      removeItem(productId, size: size, color: color);
      return;
    }
    state = state.map((item) {
      if (item.product.id == productId &&
          item.selectedSize == size &&
          item.selectedColor == color) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();
  }

  void clear() => state = [];

  bool contains(String productId) => state.any((i) => i.product.id == productId);
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).fold(0.0, (sum, item) => sum + item.totalPrice);
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity);
});
