part of 'product_bloc.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// Requests the next page for the current filter (initial load or
/// infinite-scroll load-more — the bloc figures out which from its state).
final class ProductPageRequested extends ProductEvent {
  const ProductPageRequested();
}

/// Pull-to-refresh: reloads the first page for the current filter.
final class ProductRefreshRequested extends ProductEvent {
  const ProductRefreshRequested();
}

final class ProductSearchQueryChanged extends ProductEvent {
  const ProductSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Pass `null` to select "All categories".
final class ProductCategorySelected extends ProductEvent {
  const ProductCategorySelected(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

final class ProductCategoriesRequested extends ProductEvent {
  const ProductCategoriesRequested();
}

final class ProductSortOptionChanged extends ProductEvent {
  const ProductSortOptionChanged(this.sortOption);

  final ProductSortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}
