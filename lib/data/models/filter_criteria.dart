import 'product.dart';

enum SortOption {
  newest('Newest First'),
  priceLowHigh('Price: Low to High'),
  priceHighLow('Price: High to Low'),
  popular('Most Popular');

  final String label;
  const SortOption(this.label);
}

class FilterCriteria {
  final double minPrice;
  final double maxPrice;
  final Set<ProductCondition> conditions;
  final String? categoryId;
  final SortOption sortBy;

  const FilterCriteria({
    this.minPrice = 0,
    this.maxPrice = 65000,
    this.conditions = const {},
    this.categoryId,
    this.sortBy = SortOption.newest,
  });

  bool get hasActiveFilters =>
      minPrice > 0 ||
      maxPrice < 65000 ||
      conditions.isNotEmpty ||
      categoryId != null ||
      sortBy != SortOption.newest;

  int get activeFilterCount {
    int count = 0;
    if (minPrice > 0 || maxPrice < 65000) count++;
    if (conditions.isNotEmpty) count += conditions.length;
    if (categoryId != null) count++;
    if (sortBy != SortOption.newest) count++;
    return count;
  }

  FilterCriteria copyWith({
    double? minPrice,
    double? maxPrice,
    Set<ProductCondition>? conditions,
    String? categoryId,
    bool clearCategory = false,
    SortOption? sortBy,
  }) {
    return FilterCriteria(
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      conditions: conditions ?? this.conditions,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  List<Product> apply(List<Product> input) {
    var list = input.where((p) {
      if (p.price < minPrice || p.price > maxPrice) return false;
      if (conditions.isNotEmpty && !conditions.contains(p.condition)) {
        return false;
      }
      if (categoryId != null && p.categoryId != categoryId) return false;
      return true;
    }).toList();

    switch (sortBy) {
      case SortOption.newest:
        list.sort((a, b) => b.postedAt.compareTo(a.postedAt));
      case SortOption.priceLowHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHighLow:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.popular:
        list.sort((a, b) => b.views.compareTo(a.views));
    }
    return list;
  }
}
