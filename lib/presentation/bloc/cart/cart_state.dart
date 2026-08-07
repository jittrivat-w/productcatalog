part of 'cart_cubit.dart';

final class CartState extends Equatable {
  const CartState({this.items = const []});

  final List<CartItem> items;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => items.fold(0, (sum, item) => sum + item.subtotal);

  double get subTotal => items.fold(0, (sum, item) => sum + item.originalSubtotal);

  double get discountAmount => subTotal - totalPrice;

  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => [items];
}
