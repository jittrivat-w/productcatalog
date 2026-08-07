import 'package:equatable/equatable.dart';

import 'product_model.dart';

class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity});

  final ProductModel product;
  final int quantity;

  double get subtotal => product.discountedPrice * quantity;

  /// Subtotal before the per-product discount is applied — used to show a
  /// "you saved" line in the cart summary.
  double get originalSubtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }

  @override
  List<Object?> get props => [product, quantity];
}
