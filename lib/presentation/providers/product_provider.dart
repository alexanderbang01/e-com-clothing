import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product.dart';
import '../../data/mock/mock_data.dart';

// Simulate async loading
final productsProvider = FutureProvider<List<Product>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 600));
  return mockProducts;
});

final productsByCategoryProvider =
    FutureProvider.family<List<Product>, ProductCategory>((ref, category) async {
  await Future.delayed(const Duration(milliseconds: 400));
  return mockProducts.where((p) => p.category == category).toList();
});

final featuredProductsProvider = FutureProvider<List<Product>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 400));
  return mockProducts.where((p) => p.isFeatured).toList();
});

final newArrivalsProvider = FutureProvider<List<Product>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 300));
  return mockProducts.where((p) => p.isNew).toList();
});

final productProvider = Provider.family<Product?, String>((ref, id) {
  try {
    return mockProducts.firstWhere((p) => p.id == id);
  } catch (_) {
    return null;
  }
});
