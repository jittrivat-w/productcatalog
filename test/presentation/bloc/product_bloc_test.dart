import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productcatalog/core/error/app_exception.dart';
import 'package:productcatalog/data/models/category_model.dart';
import 'package:productcatalog/data/models/product_model.dart';
import 'package:productcatalog/data/models/products_response_model.dart';
import 'package:productcatalog/domain/repositories/product_repository.dart';
import 'package:productcatalog/presentation/bloc/product/product_bloc.dart';

class MockProductRepository extends Mock implements ProductRepository {}

ProductModel _product(int id, {double price = 10, double rating = 4.5}) => ProductModel(
      id: id,
      title: 'Product $id',
      description: 'Description',
      category: 'beauty',
      price: price,
      discountPercentage: 0,
      rating: rating,
      stock: 10,
      tags: const [],
      brand: 'Brand',
      sku: 'sku',
      availabilityStatus: 'In Stock',
      warrantyInformation: '',
      shippingInformation: '',
      returnPolicy: '',
      minimumOrderQuantity: 1,
      thumbnail: 'https://example.com/thumb.png',
      images: const [],
      reviews: const [],
    );

void main() {
  late MockProductRepository repository;

  setUp(() {
    repository = MockProductRepository();
  });

  ProductsResponseModel page(List<ProductModel> products, {int total = 100}) =>
      ProductsResponseModel(products: products, total: total, skip: 0, limit: 20);

  group('ProductBloc', () {
    blocTest<ProductBloc, ProductState>(
      'emits [loading, success] with products when ProductPageRequested succeeds',
      setUp: () {
        when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
            .thenAnswer((_) async => page([_product(1), _product(2)], total: 2));
      },
      build: () => ProductBloc(repository),
      act: (bloc) => bloc.add(const ProductPageRequested()),
      expect: () => [
        predicate<ProductState>((s) => s.status == ProductStatus.loading),
        predicate<ProductState>(
          (s) => s.status == ProductStatus.success && s.products.length == 2 && s.hasReachedMax,
        ),
      ],
      verify: (_) {
        verify(() => repository.getProducts(limit: 20, skip: 0)).called(1);
      },
    );

    blocTest<ProductBloc, ProductState>(
      'emits [loading, failure] with the exception message when the repository throws',
      setUp: () {
        when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
            .thenThrow(const AppException('network error'));
      },
      build: () => ProductBloc(repository),
      act: (bloc) => bloc.add(const ProductPageRequested()),
      expect: () => [
        predicate<ProductState>((s) => s.status == ProductStatus.loading),
        predicate<ProductState>(
          (s) => s.status == ProductStatus.failure && s.errorMessage == 'network error',
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'ProductSearchQueryChanged resets pagination and queries the search endpoint',
      setUp: () {
        when(() => repository.searchProducts(
              query: any(named: 'query'),
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            )).thenAnswer((_) async => page([_product(3)], total: 1));
      },
      build: () => ProductBloc(repository),
      act: (bloc) => bloc.add(const ProductSearchQueryChanged('phone')),
      wait: const Duration(milliseconds: 500),
      expect: () => [
        predicate<ProductState>((s) => s.searchQuery == 'phone' && s.products.isEmpty),
        predicate<ProductState>((s) => s.status == ProductStatus.loading),
        predicate<ProductState>(
          (s) => s.status == ProductStatus.success && s.products.single.id == 3,
        ),
      ],
      verify: (_) {
        verify(() => repository.searchProducts(query: 'phone', limit: 20, skip: 0)).called(1);
      },
    );

    blocTest<ProductBloc, ProductState>(
      'ProductCategoriesRequested populates categories on success',
      setUp: () {
        when(() => repository.getCategories())
            .thenAnswer((_) async => const [CategoryModel(slug: 'beauty', name: 'Beauty')]);
      },
      build: () => ProductBloc(repository),
      act: (bloc) => bloc.add(const ProductCategoriesRequested()),
      expect: () => [
        predicate<ProductState>((s) => s.categories.length == 1 && s.categories.first.slug == 'beauty'),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'ProductSortOptionChanged re-sorts the currently loaded products by price',
      seed: () => ProductState(
        status: ProductStatus.success,
        products: [
          _product(1, price: 30),
          _product(2, price: 10),
          _product(3, price: 20),
        ],
      ),
      build: () => ProductBloc(repository),
      act: (bloc) => bloc.add(const ProductSortOptionChanged(ProductSortOption.priceLowToHigh)),
      expect: () => [
        predicate<ProductState>(
          (s) =>
              s.sortOption == ProductSortOption.priceLowToHigh &&
              s.products.map((p) => p.id).toList().join() == '231',
        ),
      ],
      verify: (_) {
        verifyZeroInteractions(repository);
      },
    );

    blocTest<ProductBloc, ProductState>(
      'success state with an empty product list is treated as empty',
      setUp: () {
        when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
            .thenAnswer((_) async => page(const [], total: 0));
      },
      build: () => ProductBloc(repository),
      act: (bloc) => bloc.add(const ProductPageRequested()),
      verify: (bloc) {
        expect(bloc.state.isEmpty, isTrue);
      },
    );
  });
}
