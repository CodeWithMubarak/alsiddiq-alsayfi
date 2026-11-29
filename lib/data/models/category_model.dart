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
  });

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
      productCount: map['productCount'] ?? 0,
      badge: map['badge'] ?? '',
    );
  }
}
