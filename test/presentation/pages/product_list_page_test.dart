import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productcatalog/core/di/service_locator.dart';
import 'package:productcatalog/core/error/app_exception.dart';
import 'package:productcatalog/data/models/product_model.dart';
import 'package:productcatalog/data/models/products_response_model.dart';
import 'package:productcatalog/domain/repositories/product_repository.dart';
import 'package:productcatalog/presentation/pages/product_list_page.dart';

class MockProductRepository extends Mock implements ProductRepository {}

ProductModel _product(int id) => ProductModel(
      id: id,
      title: 'Product $id',
      description: 'desc',
      category: 'beauty',
      price: 10,
      discountPercentage: 0,
      rating: 4,
      stock: 5,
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

  setUp(() async {
    repository = MockProductRepository();
    await sl.reset();
    sl.registerSingleton<ProductRepository>(repository);
    when(() => repository.getCategories()).thenAnswer((_) async => const []);
  });

  // Network images inside ProductCard would keep pumpAndSettle waiting
  // indefinitely in an offline test environment, so drive frames manually
  // instead of using pumpAndSettle.
  Future<void> settleWithoutImages(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    // Let the AnimatedSwitcher cross-fade between states finish.
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('shows a loading indicator while the first page loads', (tester) async {
    // A never-completing future keeps the bloc in the loading state without
    // leaving a real Timer/Future pending past the end of the test.
    when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
        .thenAnswer((_) => Completer<ProductsResponseModel>().future);

    await tester.pumpWidget(const MaterialApp(home: ProductListPage()));
    await tester.pump();
    // Let the AnimatedSwitcher cross-fade between the initial and loading
    // views finish so only the loading indicator remains.
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders the product grid once products are loaded', (tester) async {
    when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
        .thenAnswer(
      (_) async => ProductsResponseModel(
        products: [_product(1), _product(2)],
        total: 2,
        skip: 0,
        limit: 20,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ProductListPage()));
    await settleWithoutImages(tester);

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('Product 2'), findsOneWidget);
  });

  testWidgets('shows the error view with a retry button when loading fails', (tester) async {
    when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
        .thenThrow(const AppException('เชื่อมต่อไม่สำเร็จ'));

    await tester.pumpWidget(const MaterialApp(home: ProductListPage()));
    await settleWithoutImages(tester);

    expect(find.text('โหลดข้อมูลไม่สำเร็จ'), findsOneWidget);
    expect(find.text('เชื่อมต่อไม่สำเร็จ'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'ลองใหม่อีกครั้ง'), findsOneWidget);
  });

  testWidgets('shows the empty view when the product list is empty', (tester) async {
    when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
        .thenAnswer(
      (_) async => const ProductsResponseModel(products: [], total: 0, skip: 0, limit: 20),
    );

    await tester.pumpWidget(const MaterialApp(home: ProductListPage()));
    await settleWithoutImages(tester);

    expect(find.text('ไม่มีสินค้าในหมวดนี้'), findsOneWidget);
  });
}
