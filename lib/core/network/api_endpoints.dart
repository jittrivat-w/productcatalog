/// Centralized endpoint paths for the DummyJSON product API.
abstract class ApiEndpoints {
  static const String products = '/products';
  static const String productSearch = '/products/search';
  static const String productCategories = '/products/categories';

  static String productById(int id) => '/products/$id';
  static String productsByCategory(String category) =>
      '/products/category/$category';
}
