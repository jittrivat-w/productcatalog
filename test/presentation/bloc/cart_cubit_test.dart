import 'package:flutter_test/flutter_test.dart';
import 'package:productcatalog/data/models/product_model.dart';
import 'package:productcatalog/presentation/bloc/cart/cart_cubit.dart';

ProductModel _product(int id, {double price = 10, double discountPercentage = 0}) => ProductModel(
      id: id,
      title: 'Product $id',
      description: 'desc',
      category: 'beauty',
      price: price,
      discountPercentage: discountPercentage,
      rating: 4.5,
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
  group('CartCubit', () {
    test('addProduct adds a new line item', () {
      final cubit = CartCubit();
      cubit.addProduct(_product(1, price: 20));

      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.quantity, 1);
      expect(cubit.state.totalItems, 1);
      expect(cubit.state.totalPrice, 20);
    });

    test('addProduct on an existing product increases its quantity instead of duplicating', () {
      final cubit = CartCubit();
      cubit.addProduct(_product(1, price: 10));
      cubit.addProduct(_product(1, price: 10), quantity: 2);

      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.quantity, 3);
      expect(cubit.state.totalPrice, 30);
    });

    test('incrementQuantity and decrementQuantity adjust an existing line item', () {
      final cubit = CartCubit();
      cubit.addProduct(_product(1, price: 10));

      cubit.incrementQuantity(1);
      expect(cubit.state.items.single.quantity, 2);

      cubit.decrementQuantity(1);
      expect(cubit.state.items.single.quantity, 1);
    });

    test('decrementQuantity below 1 removes the item entirely', () {
      final cubit = CartCubit();
      cubit.addProduct(_product(1, price: 10));

      cubit.decrementQuantity(1);

      expect(cubit.state.items, isEmpty);
      expect(cubit.state.isEmpty, isTrue);
    });

    test('removeItem removes only the targeted product', () {
      final cubit = CartCubit();
      cubit.addProduct(_product(1));
      cubit.addProduct(_product(2));

      cubit.removeItem(1);

      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.product.id, 2);
    });

    test('totalPrice accounts for discounted price, not the original price', () {
      final cubit = CartCubit();
      cubit.addProduct(_product(1, price: 100, discountPercentage: 25), quantity: 2);

      expect(cubit.state.totalPrice, closeTo(150, 0.01));
    });

    test('subTotal and discountAmount reflect the pre-discount price', () {
      final cubit = CartCubit();
      cubit.addProduct(_product(1, price: 100, discountPercentage: 25), quantity: 2);

      expect(cubit.state.subTotal, closeTo(200, 0.01));
      expect(cubit.state.discountAmount, closeTo(50, 0.01));
    });

    test('clear empties the cart', () {
      final cubit = CartCubit();
      cubit.addProduct(_product(1));
      cubit.clear();

      expect(cubit.state.isEmpty, isTrue);
    });
  });
}
