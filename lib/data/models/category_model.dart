import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  const CategoryModel({required this.slug, required this.name});

  final String slug;
  final String name;

  /// `/products/categories` returns a list of `{slug, name, url}` objects,
  /// but tolerate a plain string list too in case the API shape changes.
  factory CategoryModel.fromJson(dynamic json) {
    if (json is String) {
      return CategoryModel(slug: json, name: _titleCase(json));
    }
    final map = json as Map<String, dynamic>;
    final slug = map['slug'] as String? ?? '';
    return CategoryModel(slug: slug, name: map['name'] as String? ?? _titleCase(slug));
  }

  static String _titleCase(String value) => value
      .split('-')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');

  @override
  List<Object?> get props => [slug, name];
}
