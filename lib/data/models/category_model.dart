class CategoryModel {
  final String id;
  final String title;
  final String showcaseTitle;
  final String description;
  final String imageUrl;
  final List<String> trioImages;
  final String iconCode;
  final int productCount;
  final String badge;
  final int sortOrder;
  final bool isVisible;

  const CategoryModel({
    required this.id,
    required this.title,
    this.showcaseTitle = '',
    required this.description,
    required this.imageUrl,
    this.trioImages = const [],
    required this.iconCode,
    required this.productCount,
    this.badge = '',
    this.sortOrder = 0,
    this.isVisible = true,
  });

  CategoryModel copyWith({
    String? id,
    String? title,
    String? showcaseTitle,
    String? description,
    String? imageUrl,
    List<String>? trioImages,
    String? iconCode,
    int? productCount,
    String? badge,
    int? sortOrder,
    bool? isVisible,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      title: title ?? this.title,
      showcaseTitle: showcaseTitle ?? this.showcaseTitle,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      trioImages: trioImages ?? this.trioImages,
      iconCode: iconCode ?? this.iconCode,
      productCount: productCount ?? this.productCount,
      badge: badge ?? this.badge,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
    );
  }

  String get effectiveShowcaseTitle =>
      showcaseTitle.isNotEmpty ? showcaseTitle : title;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'showcaseTitle': showcaseTitle,
      'description': description,
      'imageUrl': imageUrl,
      'trioImages': trioImages,
      'iconCode': iconCode,
      'productCount': productCount,
      'badge': badge,
      'sortOrder': sortOrder,
      'isVisible': isVisible,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      showcaseTitle: map['showcaseTitle'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      trioImages: List<String>.from(map['trioImages'] ?? []),
      iconCode: map['iconCode'] ?? '',
      productCount: (map['productCount'] as num?)?.toInt() ?? 0,
      badge: map['badge'] ?? '',
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      isVisible: map['isVisible'] is bool ? map['isVisible'] as bool : true,
    );
  }
}
