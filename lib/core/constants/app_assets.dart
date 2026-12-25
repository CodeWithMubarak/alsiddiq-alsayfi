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

  static const Map<String, String> _fastDisplayMap = {
    'assets/images/ac_side.png': 'assets/thumbs/ac_side.webp',
    'assets/images/large_ac_jumbo_spec.jpg': 'assets/thumbs/large_ac_jumbo_spec.webp',
    'assets/images/original_palm_photo.jpg': 'assets/thumbs/original_palm_photo.webp',
    'assets/images/ac_thulth_01.jpg': 'assets/thumbs/ac_thulth_01.webp',
    'assets/images/ac_thulth_02.jpg': 'assets/thumbs/ac_thulth_02.webp',
    'assets/images/ac_thulth_03.jpg': 'assets/thumbs/ac_thulth_03.webp',
    'assets/images/ac_thulth_04.jpg': 'assets/thumbs/ac_thulth_04.webp',
    'assets/images/ac_thulth_05.jpg': 'assets/thumbs/ac_thulth_05.webp',
    'assets/images/ac_thulth_06.jpg': 'assets/thumbs/ac_thulth_06.webp',
    'assets/images/ac_thulth_07.jpg': 'assets/thumbs/ac_thulth_07.webp',
    'assets/images/ac_thulth_08.jpg': 'assets/thumbs/ac_thulth_08.webp',
    'assets/images/ac_thulth_09.jpg': 'assets/thumbs/ac_thulth_09.webp',
    'assets/images/ac_thulth_10.jpg': 'assets/thumbs/ac_thulth_10.webp',
    'assets/images/ac_thulth_11.jpg': 'assets/thumbs/ac_thulth_11.webp',
    'assets/images/ac_thulth_musallah_01.jpg': 'assets/thumbs/ac_thulth_musallah_01.webp',
    'assets/images/ac_thulth_musallah_02.jpg': 'assets/thumbs/ac_thulth_musallah_02.webp',
    'assets/images/ac_thulth_musallah_03.jpg': 'assets/thumbs/ac_thulth_musallah_03.webp',
    'assets/images/ac_thulth_musallah_04.jpg': 'assets/thumbs/ac_thulth_musallah_04.webp',
    'assets/images/ac_thulth_musallah_05.jpg': 'assets/thumbs/ac_thulth_musallah_05.webp',
    'assets/images/ac_thulth_musallah_06.jpg': 'assets/thumbs/ac_thulth_musallah_06.webp',
    'assets/images/ac_thulth_musallah_07.jpg': 'assets/thumbs/ac_thulth_musallah_07.webp',
    'assets/images/ac_thulth_musallah_08.jpg': 'assets/thumbs/ac_thulth_musallah_08.webp',
    'assets/images/ac_thulth_musallah_09.jpg': 'assets/thumbs/ac_thulth_musallah_09.webp',
    'assets/images/ac_thulth_musallah_10.jpg': 'assets/thumbs/ac_thulth_musallah_10.webp',
    'assets/images/ac_thulth_musallah_11.jpg': 'assets/thumbs/ac_thulth_musallah_11.webp',
    // Fast WebP previews for content-addressed Firestore media chunks (including 4.1MB cover)
    'fs_media://p_4a30400b_2bace600_4107026': 'assets/thumbs/p_4a30400b_2bace600_4107026.webp',
    'fs_media://p_53b2d398_66ef1900_95667': 'assets/thumbs/p_53b2d398_66ef1900_95667.webp',
    'fs_media://p_3ecf7e68_67118700_106371': 'assets/thumbs/p_3ecf7e68_67118700_106371.webp',
    'fs_media://p_5c9cdece_1943b800_125319': 'assets/thumbs/p_5c9cdece_1943b800_125319.webp',
    'fs_media://p_1b8f9660_6a839a00_129527': 'assets/thumbs/p_1b8f9660_6a839a00_129527.webp',
    'fs_media://p_19d46467_441ee000_134931': 'assets/thumbs/p_19d46467_441ee000_134931.webp',
    'fs_media://p_78da090a_58622800_131935': 'assets/thumbs/p_78da090a_58622800_131935.webp',
  };

  /// Returns a lightweight WebP preview asset for Home/card thumbnails while
  /// keeping original full-resolution assets untouched for product & zoom views.
  static String previewAssetFor(String url) {
    final trimmed = url.trim();
    return _previewThumbMap[trimmed] ?? trimmed;
  }

  /// Returns the sharp WebP display asset (up to 1280px) for fast initial
  /// rendering in cards, galleries, and as the instant backdrop before lossless
  /// original resolution upgrades inside Zoom.
  static String fastDisplayAssetFor(String url) {
    final trimmed = url.trim();
    return _previewThumbMap[trimmed] ?? _fastDisplayMap[trimmed] ?? trimmed;
  }
}
