import 'review.dart';

enum ProductCategory {
  newIn,
  clothing,
  shoes,
  accessories,
  home,
  beauty,
}

extension ProductCategoryX on ProductCategory {
  String get label {
    switch (this) {
      case ProductCategory.newIn:
        return 'New In';
      case ProductCategory.clothing:
        return 'Clothing';
      case ProductCategory.shoes:
        return 'Shoes';
      case ProductCategory.accessories:
        return 'Accessories';
      case ProductCategory.home:
        return 'Home';
      case ProductCategory.beauty:
        return 'Beauty';
    }
  }
}

class Product {
  final String id;
  final String brand;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final String imageUrl;
  final List<String> additionalImages;
  final ProductCategory category;
  final List<String> sizes;
  final List<String> colors;
  final double rating;
  final int reviewCount;
  final List<Review> reviews;
  final int stock;
  final bool isNew;
  final bool isFeatured;
  final String? badgeLabel;
  final String shippingEstimate;
  final List<String> tags;

  const Product({
    required this.id,
    required this.brand,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.imageUrl,
    this.additionalImages = const [],
    required this.category,
    this.sizes = const [],
    this.colors = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.reviews = const [],
    this.stock = 10,
    this.isNew = false,
    this.isFeatured = false,
    this.badgeLabel,
    this.shippingEstimate = 'Ships in 3-5 days',
    this.tags = const [],
  });

  bool get isOnSale => originalPrice != null && originalPrice! > price;

  double get discountPercent {
    if (!isOnSale) return 0;
    return ((originalPrice! - price) / originalPrice! * 100).roundToDouble();
  }

  bool get isLowStock => stock > 0 && stock <= 3;
  bool get isOutOfStock => stock == 0;
}
