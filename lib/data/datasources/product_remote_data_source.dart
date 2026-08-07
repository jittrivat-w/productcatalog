import 'package:dio/dio.dart';

import '../../core/error/app_exception.dart';
import '../../core/network/api_endpoints.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/products_response_model.dart';

abstract class ProductRemoteDataSource {
  Future<ProductsResponseModel> getProducts({required int limit, required int skip});

  Future<ProductModel> getProductById(int id);

  Future<ProductsResponseModel> searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<ProductsResponseModel> getProductsByCategory({
    required String category,
    required int limit,
    required int skip,
  });

  Future<List<CategoryModel>> getCategories();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ProductsResponseModel> getProducts({required int limit, required int skip}) {
    return _getPage(ApiEndpoints.products, {'limit': limit, 'skip': skip});
  }

  @override
  Future<ProductsResponseModel> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _getPage(ApiEndpoints.productSearch, {'q': query, 'limit': limit, 'skip': skip});
  }

  @override
  Future<ProductsResponseModel> getProductsByCategory({
    required String category,
    required int limit,
    required int skip,
  }) {
    return _getPage(
      ApiEndpoints.productsByCategory(category),
      {'limit': limit, 'skip': skip},
    );
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await _dio.get(ApiEndpoints.productById(id));
      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get(ApiEndpoints.productCategories);
      return (response.data as List).map(CategoryModel.fromJson).toList();
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  Future<ProductsResponseModel> _getPage(
    String path,
    Map<String, dynamic> queryParameters,
  ) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      return ProductsResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }
}
