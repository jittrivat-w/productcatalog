import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/app_exception.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/repositories/product_repository.dart';

part 'product_detail_state.dart';

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit(this._repository) : super(const ProductDetailLoading());

  final ProductRepository _repository;

  Future<void> fetchProduct(int id) async {
    emit(const ProductDetailLoading());
    try {
      final product = await _repository.getProductById(id);
      emit(ProductDetailLoaded(product));
    } on AppException catch (e) {
      emit(ProductDetailError(e.message));
    } catch (e) {
      emit(ProductDetailError('เกิดข้อผิดพลาดที่ไม่คาดคิด: $e'));
    }
  }
}
