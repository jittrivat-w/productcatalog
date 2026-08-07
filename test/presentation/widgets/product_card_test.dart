import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productcatalog/data/models/product_model.dart';
import 'package:productcatalog/presentation/widgets/product_card.dart';

ProductModel _buildProduct({
  double price = 20,
  double discountPercentage = 0,
  int stock = 10,
}) {
  return ProductModel(
    id: 1,
    title: 'Wireless Headphones',
    description: 'desc',
    category: 'electronics',
    price: price,
    discountPercentage: discountPercentage,
    rating: 4.2,
    stock: stock,
    tags: const [],
    brand: 'AudioCo',
    sku: 'sku-1',
    availabilityStatus: stock > 0 ? 'In Stock' : 'Out of Stock',
    warrantyInformation: '',
    shippingInformation: '',
    returnPolicy: '',
    minimumOrderQuantity: 1,
    thumbnail: 'https://example.com/thumb.png',
    images: const [],
    reviews: const [],
  );
}

void main() {
  Future<void> pumpCard(WidgetTester tester, ProductModel product) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 320,
            child: ProductCard(product: product, onTap: () {}),
          ),
        ),
      ),
    );
  }

  testWidgets('shows title, rating and price', (tester) async {
    await pumpCard(tester, _buildProduct());
    await tester.pump();

    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('4.2'), findsOneWidget);
    expect(find.text('\$20.00'), findsOneWidget);
  });

  testWidgets('shows discount badge and strikethrough price when discounted', (tester) async {
    await pumpCard(tester, _buildProduct(price: 100, discountPercentage: 25));
    await tester.pump();

    expect(find.text('-25%'), findsOneWidget);
    expect(find.text('\$75.00'), findsOneWidget);
    expect(find.text('\$100.00'), findsOneWidget);
  });

  testWidgets('shows out-of-stock badge when stock is zero', (tester) async {
    await pumpCard(tester, _buildProduct(stock: 0));
    await tester.pump();

    expect(find.text('สินค้าหมด'), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 320,
            child: ProductCard(product: _buildProduct(), onTap: () => tapped = true),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(ProductCard));
    expect(tapped, isTrue);
  });
}
