import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../core/error/app_exception.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/products_response_model.dart';
import '../../../domain/repositories/product_repository.dart';

part 'product_event.dart';
part 'product_state.dart';

const _pageSize = 20;
const _searchDebounce = Duration(milliseconds: 400);

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc(this._repository) : super(const ProductState()) {
    on<ProductPageRequested>(_onPageRequested, transformer: droppable());
    on<ProductRefreshRequested>(_onRefreshRequested, transformer: droppable());
    on<ProductCategorySelected>(_onCategorySelected, transformer: restartable());
    on<ProductCategoriesRequested>(_onCategoriesRequested, transformer: droppable());
    on<ProductSortOptionChanged>(_onSortOptionChanged, transformer: restartable());
    on<ProductSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) => events.debounce(_searchDebounce).switchMap(mapper),
    );
  }

  final ProductRepository _repository;

  Future<void> _onPageRequested(
    ProductPageRequested event,
    Emitter<ProductState> emit,
  ) async {
    if (state.hasReachedMax || state.status == ProductStatus.loading) return;
    await _fetchPage(emit, reset: state.status == ProductStatus.initial);
  }

  Future<void> _onRefreshRequested(
    ProductRefreshRequested event,
    Emitter<ProductState> emit,
  ) async {
    await _fetchPage(emit, reset: true);
  }

  Future<void> _onSearchQueryChanged(
    ProductSearchQueryChanged event,
    Emitter<ProductState> emit,
  ) async {
    final query = event.query.trim();
    emit(state.copyWith(
      searchQuery: query,
      selectedCategory: () => null,
      products: const [],
      hasReachedMax: false,
    ));
    await _fetchPage(emit, reset: true);
  }

  Future<void> _onCategorySelected(
    ProductCategorySelected event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(
      selectedCategory: () => event.category,
      searchQuery: '',
      products: const [],
      hasReachedMax: false,
    ));
    await _fetchPage(emit, reset: true);
  }

  Future<void> _onSortOptionChanged(
    ProductSortOptionChanged event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(
      sortOption: event.sortOption,
      products: _sorted(state.products, event.sortOption),
    ));
  }

  Future<void> _onCategoriesRequested(
    ProductCategoriesRequested event,
    Emitter<ProductState> emit,
  ) async {
    try {
      final categories = await _repository.getCategories();
      emit(state.copyWith(categories: categories));
    } catch (_) {
      // Category chips are a nice-to-have; failing silently keeps the
      // primary product list usable even if this secondary call fails.
    }
  }

  Future<void> _fetchPage(Emitter<ProductState> emit, {required bool reset}) async {
    final skip = reset ? 0 : state.products.length;
    emit(state.copyWith(
      status: skip == 0 ? ProductStatus.loading : ProductStatus.loadingMore,
      errorMessage: () => null,
    ));

    try {
      final response = await _requestForCurrentFilter(skip: skip);
      final combined = reset ? response.products : [...state.products, ...response.products];
      emit(state.copyWith(
        status: ProductStatus.success,
        products: _sorted(combined, state.sortOption),
        hasReachedMax: combined.length >= response.total || response.products.isEmpty,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(status: ProductStatus.failure, errorMessage: () => e.message));
    } catch (e) {
      emit(state.copyWith(
        status: ProductStatus.failure,
        errorMessage: () => 'เกิดข้อผิดพลาดที่ไม่คาดคิด: $e',
      ));
    }
  }

  List<ProductModel> _sorted(List<ProductModel> products, ProductSortOption option) {
    final sorted = [...products];
    switch (option) {
      case ProductSortOption.relevance:
        break;
      case ProductSortOption.priceLowToHigh:
        sorted.sort((a, b) => a.discountedPrice.compareTo(b.discountedPrice));
      case ProductSortOption.priceHighToLow:
        sorted.sort((a, b) => b.discountedPrice.compareTo(a.discountedPrice));
      case ProductSortOption.ratingHighToLow:
        sorted.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return sorted;
  }

  Future<ProductsResponseModel> _requestForCurrentFilter({required int skip}) {
    if (state.isSearching) {
      return _repository.searchProducts(query: state.searchQuery, limit: _pageSize, skip: skip);
    }
    if (state.selectedCategory != null) {
      return _repository.getProductsByCategory(
        category: state.selectedCategory!,
        limit: _pageSize,
        skip: skip,
      );
    }
    return _repository.getProducts(limit: _pageSize, skip: skip);
  }
}
