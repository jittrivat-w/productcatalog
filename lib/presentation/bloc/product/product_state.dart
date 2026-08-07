part of 'product_bloc.dart';

enum ProductStatus { initial, loading, loadingMore, success, failure }

enum ProductSortOption { relevance, priceLowToHigh, priceHighToLow, ratingHighToLow }

extension ProductSortOptionLabel on ProductSortOption {
  String get label => switch (this) {
        ProductSortOption.relevance => 'ความเกี่ยวข้อง',
        ProductSortOption.priceLowToHigh => 'ราคา: ต่ำ - สูง',
        ProductSortOption.priceHighToLow => 'ราคา: สูง - ต่ำ',
        ProductSortOption.ratingHighToLow => 'คะแนนรีวิวสูงสุด',
      };
}

final class ProductState extends Equatable {
  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.categories = const [],
    this.hasReachedMax = false,
    this.searchQuery = '',
    this.selectedCategory,
    this.sortOption = ProductSortOption.relevance,
    this.errorMessage,
  });

  final ProductStatus status;
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final bool hasReachedMax;
  final String searchQuery;
  final String? selectedCategory;
  final ProductSortOption sortOption;
  final String? errorMessage;

  bool get isSearching => searchQuery.isNotEmpty;

  bool get isEmpty =>
      status == ProductStatus.success && products.isEmpty;

  ProductState copyWith({
    ProductStatus? status,
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    bool? hasReachedMax,
    String? searchQuery,
    ValueGetter<String?>? selectedCategory,
    ProductSortOption? sortOption,
    ValueGetter<String?>? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory != null ? selectedCategory() : this.selectedCategory,
      sortOption: sortOption ?? this.sortOption,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        products,
        categories,
        hasReachedMax,
        searchQuery,
        selectedCategory,
        sortOption,
        errorMessage,
      ];
}
