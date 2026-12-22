class SitePageSection {
  final String id;
  final String title;
  final String description;

  const SitePageSection({
    required this.id,
    required this.title,
    required this.description,
  });
}

class SiteTextFieldDef {
  final String key;
  final String pageId;
  final String label;
  final String hint;
  final String defaultValue;
  final bool multiline;

  const SiteTextFieldDef({
    required this.key,
    required this.pageId,
    required this.label,
    required this.defaultValue,
    this.hint = '',
    this.multiline = false,
  });
}

class SiteMediaSlotDef {
  final String key;
  final String pageId;
  final String label;
  final String defaultUrl;
  final String defaultAlt;

  const SiteMediaSlotDef({
    required this.key,
    required this.pageId,
    required this.label,
    required this.defaultUrl,
    required this.defaultAlt,
  });
}

class SiteMediaValue {
  final String url;
  final String alt;

  const SiteMediaValue({
    required this.url,
    required this.alt,
  });

  Map<String, dynamic> toMap() => {'url': url, 'alt': alt};

  factory SiteMediaValue.fromMap(
    Map<String, dynamic>? map, {
    required SiteMediaSlotDef fallback,
  }) {
    if (map == null) {
      return SiteMediaValue(url: fallback.defaultUrl, alt: fallback.defaultAlt);
    }
    return SiteMediaValue(
      url: (map['url'] as String?) ?? fallback.defaultUrl,
      alt: (map['alt'] as String?) ?? fallback.defaultAlt,
    );
  }
}

class ContentRevisionModel {
  final String id;
  final String targetType;
  final String targetKey;
  final String pageId;
  final String pageName;
  final String beforeValue;
  final String afterValue;
  final String editedAt;
  final String editedBy;

  const ContentRevisionModel({
    required this.id,
    required this.targetType,
    required this.targetKey,
    required this.pageId,
    required this.pageName,
    required this.beforeValue,
    required this.afterValue,
    required this.editedAt,
    required this.editedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'targetType': targetType,
      'targetKey': targetKey,
      'pageId': pageId,
      'pageName': pageName,
      'beforeValue': beforeValue,
      'afterValue': afterValue,
      'editedAt': editedAt,
      'editedBy': editedBy,
    };
  }

  factory ContentRevisionModel.fromMap(Map<String, dynamic> map) {
    return ContentRevisionModel(
      id: map['id'] ?? '',
      targetType: map['targetType'] ?? 'site_text',
      targetKey: map['targetKey'] ?? '',
      pageId: map['pageId'] ?? 'global',
      pageName: map['pageName'] ?? '',
      beforeValue: map['beforeValue'] ?? '',
      afterValue: map['afterValue'] ?? '',
      editedAt: map['editedAt'] ?? '',
      editedBy: map['editedBy'] ?? '',
    );
  }
}
