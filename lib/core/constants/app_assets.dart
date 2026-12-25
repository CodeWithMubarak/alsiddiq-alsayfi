class AppAssets {
  static const String logo = 'assets/images/alsadeeq_logo_hq_v6.png';
  static const String originalPalmStory = 'assets/images/original_palm_story.jpg';
  static const String originalPalmPhoto = 'assets/images/original_palm_photo.jpg';

  static const Map<String, String> _previewThumbMap = {
    'assets/images/ac_exact_clean_v4.png': 'assets/thumbs/ac_exact_clean_v4.webp',
    'assets/images/large_ac_1_v2.png': 'assets/thumbs/large_ac_1_v2.webp',
    'assets/images/large_ac_2_v2.png': 'assets/thumbs/large_ac_2_v2.webp',
    'assets/images/cooler_top_v2.png': 'assets/thumbs/cooler_top_v2.webp',
    'assets/images/cooler_bl_v2.png': 'assets/thumbs/cooler_bl_v2.webp',
    'assets/images/cooler_br_v2.png': 'assets/thumbs/cooler_br_v2.webp',
    'assets/images/box_top_v2.png': 'assets/thumbs/box_top_v2.webp',
    'assets/images/box_bl_v2.png': 'assets/thumbs/box_bl_v2.webp',
    'assets/images/box_br_v2.png': 'assets/thumbs/box_br_v2.webp',
    'assets/images/panel_top_v2.png': 'assets/thumbs/panel_top_v2.webp',
    'assets/images/panel_bl_v2.png': 'assets/thumbs/panel_bl_v2.webp',
    'assets/images/panel_br_v2.png': 'assets/thumbs/panel_br_v2.webp',
    'assets/images/cable_tray_full_v1.png': 'assets/thumbs/cable_tray_full_v1.webp',
    'assets/images/original_palm_story.jpg': 'assets/thumbs/original_palm_story.webp',
    'assets/images/alsadeeq_logo_hq_v6.png': 'assets/thumbs/alsadeeq_logo_hq_v6.webp',
  };

  /// Returns a lightweight WebP preview asset for Home/card thumbnails while
  /// keeping original full-resolution assets untouched for product & zoom views.
  static String previewAssetFor(String url) {
    final trimmed = url.trim();
    return _previewThumbMap[trimmed] ?? trimmed;
  }
}
