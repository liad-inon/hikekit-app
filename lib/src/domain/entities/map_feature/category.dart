/// Represent the categorization of a map feature.
class MapFeatureCategory {
  MapFeatureCategory({required this.name, required this.parentCategory});

  /// Category name.
  final String name;

  /// Parent category. If 'null' the category is a root category.
  final MapFeatureCategory? parentCategory;
}