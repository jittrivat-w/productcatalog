import 'package:equatable/equatable.dart';

import 'product_model.dart';

/// Wraps the paginated envelope returned by `/products`, `/products/search`
/// and `/products/category/{category}` — they all share this shape.
class ProductsResponseModel extends Equatable {
  const ProductsResponseModel({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<ProductModel> products;
  final int total;
  final int skip;
  final int limit;

  factory ProductsResponseModel.fromJson(Map<String, dynamic> json) {
    return ProductsResponseModel(
      products: (json['products'] as List?)
              ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [products, total, skip, limit];
}
