import 'package:flutter_test/flutter_test.dart';
import 'package:productcatalog/data/models/product_model.dart';
import 'package:productcatalog/data/models/products_response_model.dart';

void main() {
  final productJson = {
    'id': 1,
    'title': 'Essence Mascara Lash Princess',
    'description': 'The Essence Mascara Lash Princess is a popular mascara.',
    'category': 'beauty',
    'price': 9.99,
    'discountPercentage': 10.48,
    'rating': 2.56,
    'stock': 99,
    'tags': ['beauty', 'mascara'],
    'brand': 'Essence',
    'sku': 'BEA-ESS-ESS-001',
    'availabilityStatus': 'In Stock',
    'warrantyInformation': '1 month warranty',
    'shippingInformation': 'Ships in 1 month',
    'returnPolicy': 'No return policy',
    'minimumOrderQuantity': 48,
    'thumbnail': 'https://cdn.dummyjson.com/product-images/1/thumbnail.webp',
    'images': ['https://cdn.dummyjson.com/product-images/1/1.webp'],
    'reviews': [
      {
        'rating': 5,
        'comment': 'Would not recommend!',
        'date': '2024-05-23T08:56:21.618Z',
        'reviewerName': 'Eleanor Collins',
      },
    ],
  };

  group('ProductModel.fromJson', () {
    test('parses a full product JSON payload correctly', () {
      final product = ProductModel.fromJson(productJson);

      expect(product.id, 1);
      expect(product.title, 'Essence Mascara Lash Princess');
      expect(product.category, 'beauty');
      expect(product.price, 9.99);
      expect(product.discountPercentage, 10.48);
      expect(product.stock, 99);
      expect(product.tags, ['beauty', 'mascara']);
      expect(product.brand, 'Essence');
      expect(product.images, hasLength(1));
      expect(product.reviews, hasLength(1));
      expect(product.reviews.first.reviewerName, 'Eleanor Collins');
    });

    test('computes discountedPrice and hasDiscount correctly', () {
      final product = ProductModel.fromJson(productJson);

      expect(product.hasDiscount, isTrue);
      expect(product.discountedPrice, closeTo(8.94, 0.01));
    });

    test('isInStock is false when stock is zero', () {
      final product = ProductModel.fromJson({...productJson, 'stock': 0});
      expect(product.isInStock, isFalse);
    });

    test('falls back to safe defaults when fields are missing', () {
      final product = ProductModel.fromJson(const {'id': 42});

      expect(product.id, 42);
      expect(product.title, 'Untitled product');
      expect(product.brand, isNull);
      expect(product.tags, isEmpty);
      expect(product.images, isEmpty);
      expect(product.reviews, isEmpty);
      expect(product.hasDiscount, isFalse);
    });
  });

  group('ProductsResponseModel.fromJson', () {
    test('parses the paginated envelope', () {
      final response = ProductsResponseModel.fromJson({
        'products': [productJson],
        'total': 194,
        'skip': 0,
        'limit': 30,
      });

      expect(response.products, hasLength(1));
      expect(response.total, 194);
      expect(response.skip, 0);
      expect(response.limit, 30);
    });
  });
}
