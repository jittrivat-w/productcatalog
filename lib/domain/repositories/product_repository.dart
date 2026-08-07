import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/products_response_model.dart';

/// Contract the presentation layer (Bloc/Cubit) depends on. Keeping this as
/// an abstraction — rather than using the Dio-backed data source directly —
/// is what lets blocs be unit tested with a fake/mock implementation.
abstract class ProductRepository {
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
