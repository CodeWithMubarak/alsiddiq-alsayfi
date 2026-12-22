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
  final String subcategoryId;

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
    this.subcategoryId = '',
  });

  ProductModel copyWith({
    String? id,
    String? categoryId,
    String? name,
    String? code,
    String? shortDescription,
    String? detailedDescription,
    String? imageUrl,
    List<String>? galleryImages,
    Map<String, String>? specifications,
    bool? isFeatured,
    String? badge,
    String? subcategoryId,
  }) {
    return ProductModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      code: code ?? this.code,
      shortDescription: shortDescription ?? this.shortDescription,
      detailedDescription: detailedDescription ?? this.detailedDescription,
      imageUrl: imageUrl ?? this.imageUrl,
      galleryImages: galleryImages ?? this.galleryImages,
      specifications: specifications ?? this.specifications,
      isFeatured: isFeatured ?? this.isFeatured,
      badge: badge ?? this.badge,
      subcategoryId: subcategoryId ?? this.subcategoryId,
    );
  }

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
      'subcategoryId': subcategoryId,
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
      subcategoryId: map['subcategoryId'] ?? '',
    );
  }
}
