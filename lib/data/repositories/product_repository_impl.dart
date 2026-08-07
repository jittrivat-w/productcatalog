import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/products_response_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<ProductsResponseModel> getProducts({required int limit, required int skip}) {
    return _remoteDataSource.getProducts(limit: limit, skip: skip);
  }

  @override
  Future<ProductModel> getProductById(int id) {
    return _remoteDataSource.getProductById(id);
  }

  @override
  Future<ProductsResponseModel> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _remoteDataSource.searchProducts(query: query, limit: limit, skip: skip);
  }

  @override
  Future<ProductsResponseModel> getProductsByCategory({
    required String category,
    required int limit,
    required int skip,
  }) {
    return _remoteDataSource.getProductsByCategory(category: category, limit: limit, skip: skip);
  }

  @override
  Future<List<CategoryModel>> getCategories() {
    return _remoteDataSource.getCategories();
  }
}
