class ProductModel {
  final String id;
  final String categoryId;
  final String name;
  final String code;
  final String shortDescription;
  final String detailedDescription;
  final String imageUrl;
  final List<String> galleryImages;
  final Map<String, String> specifications;
  final bool isFeatured;
  final String badge;

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.code,
    required this.shortDescription,
    required this.detailedDescription,
    required this.imageUrl,
    this.galleryImages = const [],
    required this.specifications,
    this.isFeatured = false,
    this.badge = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'name': name,
      'code': code,
      'shortDescription': shortDescription,
      'detailedDescription': detailedDescription,
      'imageUrl': imageUrl,
      'galleryImages': galleryImages,
      'specifications': specifications,
      'isFeatured': isFeatured,
      'badge': badge,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      categoryId: map['categoryId'] ?? '',
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      shortDescription: map['shortDescription'] ?? '',
      detailedDescription: map['detailedDescription'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      galleryImages: List<String>.from(map['galleryImages'] ?? []),
      specifications: Map<String, String>.from(map['specifications'] ?? {}),
      isFeatured: map['isFeatured'] ?? false,
      badge: map['badge'] ?? '',
    );
  }
}
