// Basic smoke test: the app boots and shows the home screen header.

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productcatalog/app.dart';
import 'package:productcatalog/core/di/service_locator.dart';
import 'package:productcatalog/data/models/products_response_model.dart';
import 'package:productcatalog/domain/repositories/auth_repository.dart';
import 'package:productcatalog/domain/repositories/product_repository.dart';

class _MockProductRepository extends Mock implements ProductRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('ProductCatalogApp boots and shows the home screen header', (tester) async {
    final repository = _MockProductRepository();
    await sl.reset();
    sl.registerSingleton<ProductRepository>(repository);
    sl.registerSingleton<AuthRepository>(_MockAuthRepository());
    when(() => repository.getCategories()).thenAnswer((_) async => const []);
    when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
        .thenAnswer(
      (_) async => const ProductsResponseModel(products: [], total: 0, skip: 0, limit: 20),
    );

    await tester.pumpWidget(const ProductCatalogApp());
    await tester.pump();

    expect(find.text('ค้นหาสินค้า\nที่ใช่สำหรับคุณ'), findsOneWidget);
  });
}
