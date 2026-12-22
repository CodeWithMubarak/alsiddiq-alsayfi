class SubcategoryModel {
  final String id;
  final String parentCategoryId;
  final String title;
  final String description;
  final String imageUrl;
  final String altText;
  final String badge;
  final int sortOrder;
  final bool isVisible;

  const SubcategoryModel({
    required this.id,
    required this.parentCategoryId,
    required this.title,
    this.description = '',
    this.imageUrl = '',
    this.altText = '',
    this.badge = '',
    this.sortOrder = 0,
    this.isVisible = true,
  });

  SubcategoryModel copyWith({
    String? id,
    String? parentCategoryId,
    String? title,
    String? description,
    String? imageUrl,
    String? altText,
    String? badge,
    int? sortOrder,
    bool? isVisible,
  }) {
    return SubcategoryModel(
      id: id ?? this.id,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      altText: altText ?? this.altText,
      badge: badge ?? this.badge,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'parentCategoryId': parentCategoryId,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'altText': altText,
      'badge': badge,
      'sortOrder': sortOrder,
      'isVisible': isVisible,
    };
  }

  factory SubcategoryModel.fromMap(Map<String, dynamic> map) {
    return SubcategoryModel(
      id: map['id'] ?? '',
      parentCategoryId: map['parentCategoryId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      altText: map['altText'] ?? '',
      badge: map['badge'] ?? '',
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      isVisible: map['isVisible'] is bool ? map['isVisible'] as bool : true,
    );
  }
}
