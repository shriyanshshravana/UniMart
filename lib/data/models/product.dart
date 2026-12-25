enum ProductCondition {
  brandNew('New'),
  likeNew('Like New'),
  used('Used'),
  heavilyUsed('Heavily Used');

  final String label;
  const ProductCondition(this.label);
}

enum ProductAvailability {
  available('Available'),
  reserved('Reserved'),
  sold('Sold');

  final String label;
  const ProductAvailability(this.label);
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double originalPrice;
  final String categoryId;
  final String categoryName;
  final ProductCondition condition;
  final ProductAvailability availability;
  final List<String> imageUrls;
  final String sellerId;
  final String sellerName;
  final String college;
  final DateTime postedAt;
  final int views;
  final bool isTrending;
  final bool isFeaturedDeal;
  final bool isRecommended;
  final Map<String, String> specs;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.categoryId,
    required this.categoryName,
    required this.condition,
    required this.availability,
    required this.imageUrls,
    required this.sellerId,
    required this.sellerName,
    required this.college,
    required this.postedAt,
    this.views = 0,
    this.isTrending = false,
    this.isFeaturedDeal = false,
    this.isRecommended = false,
    this.specs = const {},
  });

  int get discountPercent {
    if (originalPrice <= 0 || price >= originalPrice) return 0;
    return (((originalPrice - price) / originalPrice) * 100).round();
  }

  String get primaryImage =>
      imageUrls.isNotEmpty ? imageUrls.first : '';

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? originalPrice,
    String? categoryId,
    String? categoryName,
    ProductCondition? condition,
    ProductAvailability? availability,
    List<String>? imageUrls,
    String? sellerId,
    String? sellerName,
    String? college,
    DateTime? postedAt,
    int? views,
    bool? isTrending,
    bool? isFeaturedDeal,
    bool? isRecommended,
    Map<String, String>? specs,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      condition: condition ?? this.condition,
      availability: availability ?? this.availability,
      imageUrls: imageUrls ?? this.imageUrls,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      college: college ?? this.college,
      postedAt: postedAt ?? this.postedAt,
      views: views ?? this.views,
      isTrending: isTrending ?? this.isTrending,
      isFeaturedDeal: isFeaturedDeal ?? this.isFeaturedDeal,
      isRecommended: isRecommended ?? this.isRecommended,
      specs: specs ?? this.specs,
    );
  }
}
