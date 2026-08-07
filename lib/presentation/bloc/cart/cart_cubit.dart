import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/cart_item.dart';
import '../../../data/models/product_model.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addProduct(ProductModel product, {int quantity = 1}) {
    final items = [...state.items];
    final index = items.indexWhere((item) => item.product.id == product.id);
    if (index == -1) {
      items.add(CartItem(product: product, quantity: quantity));
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + quantity);
    }
    emit(CartState(items: items));
  }

  void incrementQuantity(int productId) {
    _updateQuantity(productId, delta: 1);
  }

  void decrementQuantity(int productId) {
    _updateQuantity(productId, delta: -1);
  }

  void removeItem(int productId) {
    emit(CartState(items: state.items.where((item) => item.product.id != productId).toList()));
  }

  void clear() => emit(const CartState());

  void _updateQuantity(int productId, {required int delta}) {
    final items = [...state.items];
    final index = items.indexWhere((item) => item.product.id == productId);
    if (index == -1) return;

    final newQuantity = items[index].quantity + delta;
    if (newQuantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: newQuantity);
    }
    emit(CartState(items: items));
  }
}
