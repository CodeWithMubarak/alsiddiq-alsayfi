import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../models/site_content_model.dart';
import 'admin_auth_service.dart';
import 'image_upload_codec.dart';

class SiteContentService extends ChangeNotifier {
  static final SiteContentService _instance = SiteContentService._internal();
  static SiteContentService get instance => _instance;

  SiteContentService._internal();

  static const String _cacheTextsKey = 'alsadeeq_site_texts_v1';
  static const String _cacheMediaKey = 'alsadeeq_site_media_v1';
  static const String _cacheRevisionsKey = 'alsadeeq_content_revisions_v1';
  static const String _mediaChunkPrefix = 'sc_media://';
  static const int _maxInlineMediaChars = 240000;

  static const List<SitePageSection> pages = [
    SitePageSection(
      id: 'identity_footer',
      title: 'الهوية والتنقل والتذييل',
      description: 'اسم المصنع، الشعار اللفظي، القائمة الجانبية، بيانات التواصل والتذييل.',
    ),
    SitePageSection(
      id: 'home',
      title: 'الصفحة الرئيسية والإعلانات',
      description: 'التنبيهات الإعلانية، عناوين الأقسام الرئيسية، شارات الثقة، وشريط الدعوة للتواصل.',
    ),
    SitePageSection(
      id: 'story_social',
      title: 'حكاية النخلة والتواصل الاجتماعي',
      description: 'القصة الترحيبية للتراث والهوية، وأزرار وروابط الإنستقرام والفيسبوك والواتساب.',
    ),
    SitePageSection(
      id: 'category_page',
      title: 'صفحات الأقسام الرئيسية والفرعية',
      description: 'العناوين والأزرار والتنبيهات الظاهرة داخل صفحات تصفح الأقسام وبطاقات المنتجات.',
    ),
    SitePageSection(
      id: 'product_details',
      title: 'صفحة تفاصيل المنتج والاستفسار',
      description: 'عناوين المواصفات، صندوق الطلب المباشر، وأرقام الواتساب والاتصال.',
    ),
    SitePageSection(
      id: 'contact_page',
      title: 'صفحة تواصل معنا',
      description: 'عناوين صفحة التواصل، بطاقة بيانات المصنع، ورسالة تأكيد الإرسال.',
    ),
    SitePageSection(
      id: 'whatsapp_inquiries',
      title: 'استفسارات واتساب للصور',
      description: 'تعديل مواضيع الاستفسار لكل صورة (من 1 إلى 11) في أقسام المكيفات الصغيرة مباشرة دون تعديل الكود.',
    ),
  ];

  static const List<SiteTextFieldDef> textFields = [
    // --- Identity, Navigation & Footer ---
    SiteTextFieldDef(
      key: 'appTitle',
      pageId: 'identity_footer',
      label: 'اسم الموقع / المصنع',
      defaultValue: AppStrings.appTitle,
    ),
    SiteTextFieldDef(
      key: 'appSlogan',
      pageId: 'identity_footer',
      label: 'الشعار اللفظي (Slogan)',
      defaultValue: AppStrings.appSlogan,
    ),
    SiteTextFieldDef(
      key: 'brandSubtitle',
      pageId: 'identity_footer',
      label: 'النص التعريفي في التذييل',
      defaultValue: AppStrings.brandSubtitle,
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'menuButtonLabel',
      pageId: 'identity_footer',
      label: 'زر القائمة الجانبية',
      defaultValue: 'القائمة',
    ),
    SiteTextFieldDef(
      key: 'navHome',
      pageId: 'identity_footer',
      label: 'رابط الرئيسية',
      defaultValue: AppStrings.navHome,
    ),
    SiteTextFieldDef(
      key: 'navCategories',
      pageId: 'identity_footer',
      label: 'رابط أقسام المنتجات',
      defaultValue: AppStrings.navCategories,
    ),
    SiteTextFieldDef(
      key: 'navContact',
      pageId: 'identity_footer',
      label: 'رابط تواصل معنا',
      defaultValue: AppStrings.navContact,
    ),
    SiteTextFieldDef(
      key: 'drawerContactHeading',
      pageId: 'identity_footer',
      label: 'عنوان التواصل في القائمة الجانبية',
      defaultValue: 'بيانات التواصل المباشر',
    ),
    SiteTextFieldDef(
      key: 'drawerShortPhone',
      pageId: 'identity_footer',
      label: 'أرقام القائمة الجانبية المختصرة',
      defaultValue: '777416219 - 780461000',
    ),
    SiteTextFieldDef(
      key: 'drawerShortLocation',
      pageId: 'identity_footer',
      label: 'الموقع المختصر في القائمة الجانبية',
      defaultValue: 'حضرموت - تريم (دمون)',
    ),
    SiteTextFieldDef(
      key: 'footerCategoriesTitle',
      pageId: 'identity_footer',
      label: 'عنوان عمود الأقسام في التذييل',
      defaultValue: 'أقسام المنتجات',
    ),
    SiteTextFieldDef(
      key: 'footerQuickLinksTitle',
      pageId: 'identity_footer',
      label: 'عنوان الروابط السريعة في التذييل',
      defaultValue: 'روابط سريعة',
    ),
    SiteTextFieldDef(
      key: 'footerContactTitle',
      pageId: 'identity_footer',
      label: 'عنوان التواصل في التذييل',
      defaultValue: 'بيانات التواصل بالمصنع',
    ),
    SiteTextFieldDef(
      key: 'footerCopyright',
      pageId: 'identity_footer',
      label: 'نص حقوق النشر في التذييل',
      defaultValue: 'جميع الحقوق محفوظة © الصديق الصيفي',
    ),
    SiteTextFieldDef(
      key: 'factoryPhone',
      pageId: 'identity_footer',
      label: 'أرقام هواتف المصنع الكاملة',
      defaultValue: AppStrings.factoryPhone,
    ),
    SiteTextFieldDef(
      key: 'factoryEmail',
      pageId: 'identity_footer',
      label: 'البريد الإلكتروني الرسمي',
      defaultValue: AppStrings.factoryEmail,
    ),
    SiteTextFieldDef(
      key: 'factoryLocation',
      pageId: 'identity_footer',
      label: 'عنوان المعرض والمصنع',
      defaultValue: AppStrings.factoryLocation,
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'workingHours',
      pageId: 'identity_footer',
      label: 'أوقات الدوام الرسمي',
      defaultValue: AppStrings.workingHours,
    ),

    // --- Home Page & Announcements ---
    SiteTextFieldDef(
      key: 'homeAnnouncement',
      pageId: 'home',
      label: 'الشريط الإعلاني / التنبيه أعلى الصفحة الرئيسية (اختياري)',
      hint: 'اتركه فارغاً لإخفاء الشريط الإعلاني',
      defaultValue: '',
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'homeCategoriesBadge',
      pageId: 'home',
      label: 'شارة قسم خطوط الإنتاج',
      defaultValue: 'خطوط الإنتاج والتصنيع',
    ),
    SiteTextFieldDef(
      key: 'homeCategoriesTitle',
      pageId: 'home',
      label: 'عنوان قسم الأقسام الرئيسية',
      defaultValue: AppStrings.categoriesSectionTitle,
    ),
    SiteTextFieldDef(
      key: 'homeCategoriesSubtitle',
      pageId: 'home',
      label: 'الوصف الفرعي للأقسام الرئيسية',
      defaultValue: AppStrings.categoriesSectionSubtitle,
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'homeCardActionLabel',
      pageId: 'home',
      label: 'نص زر بطاقة القسم الزجاجية',
      defaultValue: 'انقر لعرض المزيد',
    ),
    SiteTextFieldDef(
      key: 'homeStat1Title',
      pageId: 'home',
      label: 'بطاقة الثقة (1) - العنوان',
      defaultValue: 'مطابقة المواصفات',
    ),
    SiteTextFieldDef(
      key: 'homeStat1Desc',
      pageId: 'home',
      label: 'بطاقة الثقة (1) - الوصف',
      defaultValue: 'تصنيع مطابق للمقاييس الهندسية المعتمدة',
    ),
    SiteTextFieldDef(
      key: 'homeStat2Title',
      pageId: 'home',
      label: 'بطاقة الثقة (2) - العنوان',
      defaultValue: 'طاقة إنتاجية كبرى',
    ),
    SiteTextFieldDef(
      key: 'homeStat2Desc',
      pageId: 'home',
      label: 'بطاقة الثقة (2) - الوصف',
      defaultValue: 'خطوط إنتاج متقدمة لتلبية كبرى المشاريع',
    ),
    SiteTextFieldDef(
      key: 'homeStat3Title',
      pageId: 'home',
      label: 'بطاقة الثقة (3) - العنوان',
      defaultValue: 'ضمان شامل',
    ),
    SiteTextFieldDef(
      key: 'homeStat3Desc',
      pageId: 'home',
      label: 'بطاقة الثقة (3) - الوصف',
      defaultValue: 'ضمان حقيقي وقطع غيار أصلية متوفرة دائماً',
    ),
    SiteTextFieldDef(
      key: 'homeStat4Title',
      pageId: 'home',
      label: 'بطاقة الثقة (4) - العنوان',
      defaultValue: 'دعم وصيانة احترافية',
    ),
    SiteTextFieldDef(
      key: 'homeStat4Desc',
      pageId: 'home',
      label: 'بطاقة الثقة (4) - الوصف',
      defaultValue: 'فريق هندسي متخصص للمساندة والمتابعة',
    ),
    SiteTextFieldDef(
      key: 'homeCtaTitle',
      pageId: 'home',
      label: 'عنوان إعلان التواصل أسفل الرئيسية',
      defaultValue: 'هل لديك مشروع أو استفسار عن مواصفات المنتجات؟',
    ),
    SiteTextFieldDef(
      key: 'homeCtaSubtitle',
      pageId: 'home',
      label: 'النص الإعلاني أسفل الرئيسية',
      defaultValue:
          'تواصل مباشرة مع فريق المبيعات والمشاريع للحصول على أفضل عروض الأسعار والحلول المناسبة.',
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'homeCtaButton',
      pageId: 'home',
      label: 'زر إعلان التواصل أسفل الرئيسية',
      defaultValue: 'تواصل معنا الآن',
    ),

    // --- Story & Social ---
    SiteTextFieldDef(
      key: 'storyBadge',
      pageId: 'story_social',
      label: 'شارة حكاية الهوية',
      defaultValue: 'حكاية الهوية • تريم - حضرموت',
    ),
    SiteTextFieldDef(
      key: 'storyHeading',
      pageId: 'story_social',
      label: 'عنوان حكاية النخلة',
      defaultValue: 'من نخلةٍ على قارعة الطريق... وُلد رمز التميز',
    ),
    SiteTextFieldDef(
      key: 'storyIntro',
      pageId: 'story_social',
      label: 'العبارة الترحيبية التعريفية للنخلة',
      defaultValue:
          'بدأت حكاية شعار الصديق الصيفي على جانب طريق في مدينة تريم بحضرموت، حين استوقفت نخلةٌ متفرعة الجذوع من أصل واحد مؤسسَ المشروع العم عبيد رحمه الله، فاختارها لتصبح رمزاً لصناعةٍ تجمع بين الأصالة والجودة وتنوع الإنتاج منذ عام 1999م.',
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'storyQuote',
      pageId: 'story_social',
      label: 'الاقتباس الختامي للشعار',
      defaultValue:
          '«هذه ليست نخلةً تشبه شعارنا... هذه هي النخلة التي وُلد منها شعارنا» 🌴',
    ),
    SiteTextFieldDef(
      key: 'storyReadMoreBtn',
      pageId: 'story_social',
      label: 'زر قراءة الحكاية كاملة',
      defaultValue: 'اقرأ حكاية النخلة كاملة',
    ),
    SiteTextFieldDef(
      key: 'storyHideBtn',
      pageId: 'story_social',
      label: 'زر إخفاء تفاصيل الحكاية',
      defaultValue: 'إخفاء تفاصيل الحكاية',
    ),
    SiteTextFieldDef(
      key: 'storyPalmCardTitle',
      pageId: 'story_social',
      label: 'عنوان بطاقة صورة النخلة',
      defaultValue: 'النخلة الأصلية • تريم - حضرموت',
    ),
    SiteTextFieldDef(
      key: 'storyPalmCardSubtitle',
      pageId: 'story_social',
      label: 'وصف بطاقة صورة النخلة',
      defaultValue: 'منذ عام 1999م — أصلٌ واحد وفروعٌ متعددة',
    ),
    SiteTextFieldDef(
      key: 'storyPhotoCaption',
      pageId: 'story_social',
      label: 'تعليق الصورة الثانية للنخلة',
      defaultValue: 'صورة النخلة الأصلية على قارعة الطريق في تريم',
    ),
    SiteTextFieldDef(
      key: 'socialCardHeading',
      pageId: 'story_social',
      label: 'عنوان بطاقة حسابات التواصل',
      defaultValue:
          'نتشرف بمتابعتكم عبر حساباتنا في مواقع التواصل الاجتماعي',
    ),
    SiteTextFieldDef(
      key: 'socialInstagramBtn',
      pageId: 'story_social',
      label: 'نص زر الإنستقرام',
      defaultValue: 'الإنستقرام',
    ),
    SiteTextFieldDef(
      key: 'socialFacebookBtn',
      pageId: 'story_social',
      label: 'نص زر الفيسبوك',
      defaultValue: 'الفيسبوك',
    ),
    SiteTextFieldDef(
      key: 'socialWhatsappBtn',
      pageId: 'story_social',
      label: 'نص زر كتالوج واتساب',
      defaultValue: 'للاطلاع على منتجاتنا (كتالوج واتساب)',
    ),
    SiteTextFieldDef(
      key: 'instagramUrl',
      pageId: 'story_social',
      label: 'رابط حساب الإنستقرام',
      defaultValue: AppStrings.instagramUrl,
    ),
    SiteTextFieldDef(
      key: 'facebookUrl',
      pageId: 'story_social',
      label: 'رابط صفحة الفيسبوك',
      defaultValue: AppStrings.facebookUrl,
    ),
    SiteTextFieldDef(
      key: 'whatsappCatalogUrl',
      pageId: 'story_social',
      label: 'رابط كتالوج الواتساب',
      defaultValue: AppStrings.whatsappCatalogUrl,
    ),

    // --- Category Page ---
    SiteTextFieldDef(
      key: 'airConditionersHeading',
      pageId: 'category_page',
      label: 'عنوان صفحة قسم المكيفات',
      defaultValue: 'اقسام المكيفات بالاحجام المختلفة',
    ),
    SiteTextFieldDef(
      key: 'subcategoriesSectionTitle',
      pageId: 'category_page',
      label: 'عنوان الأقسام الفرعية داخل القسم',
      defaultValue: 'الأقسام الفرعية',
    ),
    SiteTextFieldDef(
      key: 'categoryProductsHeadingPrefix',
      pageId: 'category_page',
      label: 'بادئة عنوان منتجات القسم',
      defaultValue: 'منتجات القسم',
    ),
    SiteTextFieldDef(
      key: 'categoryShowAllPrefix',
      pageId: 'category_page',
      label: 'نص فرعي أعلى منتجات القسم',
      defaultValue: 'عرض جميع منتجات',
    ),
    SiteTextFieldDef(
      key: 'productCardGalleryBtn',
      pageId: 'category_page',
      label: 'نص زر عرض صور المنتج والاستفسار',
      defaultValue: 'عرض كافة صور المنتج او الاستفسار',
    ),
    SiteTextFieldDef(
      key: 'categoryNotFoundMsg',
      pageId: 'category_page',
      label: 'رسالة القسم غير موجود',
      defaultValue: 'القسم غير موجود أو قيد التحديث',
    ),
    SiteTextFieldDef(
      key: 'backToHome',
      pageId: 'category_page',
      label: 'نص زر العودة للرئيسية (المختصر)',
      defaultValue: AppStrings.backToHome,
    ),
    SiteTextFieldDef(
      key: 'backToHomeFull',
      pageId: 'category_page',
      label: 'نص زر العودة إلى الصفحة الرئيسية',
      defaultValue: 'العودة إلى الصفحة الرئيسية',
    ),

    // --- Product Details Page ---
    SiteTextFieldDef(
      key: 'productNotFoundMsg',
      pageId: 'product_details',
      label: 'رسالة المنتج غير موجود',
      defaultValue: 'المنتج غير موجود',
    ),
    SiteTextFieldDef(
      key: 'productCodePrefix',
      pageId: 'product_details',
      label: 'بادئة رمز المنتج',
      defaultValue: AppStrings.productCode,
    ),
    SiteTextFieldDef(
      key: 'technicalSpecsTitle',
      pageId: 'product_details',
      label: 'عنوان جدول المواصفات الفنية',
      defaultValue: AppStrings.technicalSpecs,
    ),
    SiteTextFieldDef(
      key: 'directInquiryTitle',
      pageId: 'product_details',
      label: 'عنوان صندوق الطلب والاستفسار المباشر',
      defaultValue: 'للاستفسار والطلب المباشر',
    ),
    SiteTextFieldDef(
      key: 'directInquirySubtitle',
      pageId: 'product_details',
      label: 'النص التعريفي في صندوق الطلب المباشر',
      defaultValue:
          'للاستفسار عن السعر والتفاصيل أو طلب المنتج، تواصل معنا مباشرة عبر الواتساب أو بالاتصال بالأرقام التالية:',
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'whatsappPrimary',
      pageId: 'product_details',
      label: 'رقم الواتساب والاتصال الرئيسي',
      defaultValue: '777416219',
    ),
    SiteTextFieldDef(
      key: 'whatsappSecondary',
      pageId: 'product_details',
      label: 'رقم الواتساب والاتصال الثانوي',
      defaultValue: '780461000',
    ),
    SiteTextFieldDef(
      key: 'landlinePrimary',
      pageId: 'product_details',
      label: 'الهاتف الثابت الأول',
      defaultValue: '05 416219',
    ),
    SiteTextFieldDef(
      key: 'landlineSecondary',
      pageId: 'product_details',
      label: 'الهاتف الثابت الثاني',
      defaultValue: '05 461000',
    ),

    // --- Contact Page ---
    SiteTextFieldDef(
      key: 'contactHeaderTag',
      pageId: 'contact_page',
      label: 'شارة رأس صفحة تواصل معنا',
      defaultValue: 'تواصل معنا',
    ),
    SiteTextFieldDef(
      key: 'contactHeaderTitle',
      pageId: 'contact_page',
      label: 'العنوان الرئيسي لصفحة تواصل معنا',
      defaultValue: 'نسعد بخدمتكم وتلبية استفساراتكم',
    ),
    SiteTextFieldDef(
      key: 'contactHeaderSubtitle',
      pageId: 'contact_page',
      label: 'الوصف التعريفي في صفحة تواصل معنا',
      defaultValue:
          'تواصل مباشرة مع إدارة المبيعات والمشاريع بمصنع الصديق الصيفي لطلب عروض الأسعار والكتالوجات الفنية.',
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'contactCardTitle',
      pageId: 'contact_page',
      label: 'عنوان بطاقة الاتصال والمصنع',
      defaultValue: 'بيانات الاتصال والمصنع',
    ),
    SiteTextFieldDef(
      key: 'contactCardSubtitle',
      pageId: 'contact_page',
      label: 'وصف بطاقة الاتصال والمصنع',
      defaultValue:
          'يسعدنا استقبال اتصالاتكم وزيارتكم لمقر المصنع خلال أوقات الدوام الرسمي.',
      multiline: true,
    ),
    SiteTextFieldDef(
      key: 'contactVerifiedNote',
      pageId: 'contact_page',
      label: 'عبارة المشاريع والمنشآت',
      defaultValue: 'جاهزون لتوريد المشاريع الحكومية والخاصة والمنشآت الصناعية.',
    ),
    SiteTextFieldDef(
      key: 'contactFormTitle',
      pageId: 'contact_page',
      label: 'عنوان نموذج إرسال الرسالة',
      defaultValue: 'أرسل رسالتك واستفسارك',
    ),
    SiteTextFieldDef(
      key: 'contactSubmitBtn',
      pageId: 'contact_page',
      label: 'نص زر إرسال الطلب',
      defaultValue: 'إرسال الطلب الآن',
    ),
    SiteTextFieldDef(
      key: 'contactSuccessToast',
      pageId: 'contact_page',
      label: 'رسالة التأكيد بعد إرسال نموذج التواصل',
      defaultValue:
          'شكراً لتواصلك! تم استلام طلبك وسيتواصل معك فريق مصنع الصديق الصيفي قريباً.',
      multiline: true,
    ),

    // --- WhatsApp Per-Image Inquiry Topics (Small Air Conditioners 1..11) ---
    SiteTextFieldDef(
      key: 'waAcTopic1',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 1 (المكيفات الصغيرة)',
      defaultValue: 'السعر والتوفر',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic2',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 2 (المكيفات الصغيرة)',
      defaultValue: 'السعر والتوفر',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic3',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 3 (المكيفات الصغيرة)',
      defaultValue: 'السعر والتوفر',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic4',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 4 (المكيفات الصغيرة)',
      defaultValue: 'السعر والتوفر',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic5',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 5 (المكيفات الصغيرة)',
      defaultValue: 'السعر والتوفر',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic6',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 6 (المكيفات الصغيرة)',
      defaultValue: 'السعر والتوفر',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic7',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 7 (أنواع القش)',
      defaultValue: 'أنواع القش',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic8',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 8 (أنواع الواجهات)',
      defaultValue: 'أنواع الواجهات',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic9',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 9 (المكيفات الصغيرة)',
      defaultValue: 'السعر والتوفر',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic10',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 10 (الفيبر جلاس)',
      defaultValue: 'سعر الفيبر جلاس',
    ),
    SiteTextFieldDef(
      key: 'waAcTopic11',
      pageId: 'whatsapp_inquiries',
      label: 'موضوع الاستفسار — الصورة 11 (المكيفات الصغيرة)',
      defaultValue: 'السعر والتوفر',
    ),
  ];

  static const List<SiteMediaSlotDef> mediaSlots = [
    SiteMediaSlotDef(
      key: 'heroLogo',
      pageId: 'identity_footer',
      label: 'الشعار الرئيسي للمصنع (الهيرو والتذييل)',
      defaultUrl: AppAssets.logo,
      defaultAlt: 'شعار مصنع الصديق الصيفي',
    ),
    SiteMediaSlotDef(
      key: 'homePromoBannerImage',
      pageId: 'home',
      label: 'صورة البنر الإعلاني أعلى الرئيسية (اختياري)',
      defaultUrl: '',
      defaultAlt: 'إعلان مصنع الصديق الصيفي',
    ),
    SiteMediaSlotDef(
      key: 'palmStoryImage',
      pageId: 'story_social',
      label: 'الصورة الرئيسية في قسم حكاية النخلة',
      defaultUrl: AppAssets.originalPalmStory,
      defaultAlt: 'حكاية النخلة الأصلية - مصنع الصديق الصيفي',
    ),
    SiteMediaSlotDef(
      key: 'palmOriginalPhoto',
      pageId: 'story_social',
      label: 'صورة النخلة الأصلية على طريق تريم',
      defaultUrl: AppAssets.originalPalmPhoto,
      defaultAlt: 'صورة النخلة الأصلية على قارعة الطريق في تريم',
    ),
  ];

  final Map<String, String> _texts = <String, String>{};
  final Map<String, SiteMediaValue> _media = <String, SiteMediaValue>{};
  final Map<String, String> _resolvedChunkCache = <String, String>{};
  List<ContentRevisionModel> _revisions = [];
  bool _initialized = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _contentSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _revisionsSub;
  Future<void> Function(
    Map<String, dynamic> globalPayload,
    List<ContentRevisionModel> revisions,
  )? _debugBatchCommitOverride;

  bool get isInitialized => _initialized;
  List<ContentRevisionModel> get revisions => List.unmodifiable(_revisions);

  static SiteTextFieldDef? fieldDefFor(String key) {
    for (final f in textFields) {
      if (f.key == key) return f;
    }
    return null;
  }

  static SiteMediaSlotDef? mediaSlotFor(String key) {
    for (final s in mediaSlots) {
      if (s.key == key) return s;
    }
    return null;
  }

  static String pageTitleFor(String pageId) {
    for (final p in pages) {
      if (p.id == pageId) return p.title;
    }
    return 'عام';
  }

  Future<void> init() async {
    if (_initialized) return;
    _seedDefaultsInMemory();

    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedTexts = prefs.getString(_cacheTextsKey);
      if (cachedTexts != null && cachedTexts.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(cachedTexts);
        for (final entry in decoded.entries) {
          if (entry.value is String) {
            _texts[entry.key] = entry.value as String;
          }
        }
      }

      final cachedMedia = prefs.getString(_cacheMediaKey);
      if (cachedMedia != null && cachedMedia.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(cachedMedia);
        for (final slot in mediaSlots) {
          final raw = decoded[slot.key];
          if (raw is Map) {
            _media[slot.key] = SiteMediaValue.fromMap(
              Map<String, dynamic>.from(raw),
              fallback: slot,
            );
          }
        }
      }

      final cachedRevs = prefs.getString(_cacheRevisionsKey);
      if (cachedRevs != null && cachedRevs.isNotEmpty) {
        final List decoded = jsonDecode(cachedRevs);
        _revisions = decoded
            .map((e) =>
                ContentRevisionModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (e) {
      debugPrint('SiteContent cache load notice: $e');
    }

    _initialized = true;
    notifyListeners();
    _initFirestoreListeners();
  }

  void seedDefaultsSync() {
    if (_texts.isEmpty || _media.isEmpty) {
      _seedDefaultsInMemory();
    }
  }

  void _seedDefaultsInMemory() {
    for (final def in textFields) {
      _texts.putIfAbsent(def.key, () => def.defaultValue);
    }
    for (final slot in mediaSlots) {
      _media.putIfAbsent(
        slot.key,
        () => SiteMediaValue(url: slot.defaultUrl, alt: slot.defaultAlt),
      );
    }
  }

  void _initFirestoreListeners() {
    if (Firebase.apps.isEmpty) return;

    try {
      _contentSub?.cancel();
      _contentSub = FirebaseFirestore.instance
          .collection('site_content')
          .doc('global')
          .snapshots()
          .listen((doc) {
        final data = doc.data();
        if (data == null) return;

        final rawTexts = data['texts'];
        if (rawTexts is Map) {
          for (final def in textFields) {
            final v = rawTexts[def.key];
            _texts[def.key] = v is String ? v : def.defaultValue;
          }
        }

        final rawMedia = data['media'];
        if (rawMedia is Map) {
          for (final slot in mediaSlots) {
            final item = rawMedia[slot.key];
            if (item is Map) {
              final rawUrl = (item['url'] as String?) ?? slot.defaultUrl;
              final alt = (item['alt'] as String?) ?? slot.defaultAlt;
              final resolved = rawUrl.startsWith(_mediaChunkPrefix)
                  ? (_resolvedChunkCache[
                          rawUrl.substring(_mediaChunkPrefix.length)] ??
                      slot.defaultUrl)
                  : rawUrl;
              _media[slot.key] = SiteMediaValue(url: resolved, alt: alt);
              if (rawUrl.startsWith(_mediaChunkPrefix)) {
                _hydrateMediaChunk(
                  slot.key,
                  rawUrl.substring(_mediaChunkPrefix.length),
                  alt,
                );
              }
            }
          }
        }

        _saveToCache();
        notifyListeners();
      }, onError: (e) {
        debugPrint('Firestore site_content stream notice: $e');
      });
    } catch (e) {
      debugPrint('SiteContent Firestore init notice: $e');
    }
  }

  Future<String?> _fetchResolvedMediaChunk(String chunkId) async {
    final cached = _resolvedChunkCache[chunkId];
    if (cached != null && cached.isNotEmpty) return cached;
    if (Firebase.apps.isEmpty) return null;

    final col = FirebaseFirestore.instance.collection('site_content_media');
    final snap = await col.doc(chunkId).get();
    final map = snap.data();
    if (map == null) return null;

    final directData = map['data'];
    if (directData is String && directData.isNotEmpty) {
      _resolvedChunkCache[chunkId] = directData;
      return directData;
    }

    final rawParts = map['parts'];
    if (rawParts is List && rawParts.isNotEmpty) {
      final partIds = rawParts.whereType<String>().toList();
      final snaps = await Future.wait(partIds.map((id) => col.doc(id).get()));
      final slices = <String>[];
      for (final pSnap in snaps) {
        final slice = pSnap.data()?['data'];
        if (slice is! String || slice.isEmpty) return null;
        slices.add(slice);
      }
      final expectedLen = map['totalLength'] is int
          ? map['totalLength'] as int
          : null;
      final reassembled = MediaChunkCodec.reassembleLossless(
        slices,
        expectedLength: expectedLen,
      );
      if (reassembled != null) {
        _resolvedChunkCache[chunkId] = reassembled;
        return reassembled;
      }
    }
    return null;
  }

  Future<void> _hydrateMediaChunk(
    String slotKey,
    String chunkId,
    String alt,
  ) async {
    if (Firebase.apps.isEmpty) return;
    try {
      final data = await _fetchResolvedMediaChunk(chunkId);
      if (data != null && data.isNotEmpty) {
        _media[slotKey] = SiteMediaValue(url: data, alt: alt);
        await _saveToCache();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('SiteContent media chunk load notice: $e');
    }
  }

  /// Subscribes to admin-only revision history after admin authentication succeeds.
  void attachAdminRevisionsListener() {
    if (Firebase.apps.isEmpty || !AdminAuthService.instance.isAuthorized) {
      return;
    }
    _revisionsSub?.cancel();
    _revisionsSub = FirebaseFirestore.instance
        .collection('content_revisions')
        .orderBy('editedAt', descending: true)
        .limit(80)
        .snapshots()
        .listen((snap) {
      _revisions = snap.docs
          .map((d) => ContentRevisionModel.fromMap(d.data()))
          .toList();
      _saveToCache();
      notifyListeners();
    }, onError: (e) {
      debugPrint('Firestore content_revisions notice: $e');
    });
  }

  void detachAdminRevisionsListener() {
    _revisionsSub?.cancel();
    _revisionsSub = null;
  }

  String text(String key, [String? explicitFallback]) {
    final val = _texts[key];
    if (val != null) return val;
    final def = fieldDefFor(key);
    return def?.defaultValue ?? explicitFallback ?? '';
  }

  String nonEmptyText(String key, [String? explicitFallback]) {
    final val = text(key, explicitFallback).trim();
    if (val.isNotEmpty) return val;
    final def = fieldDefFor(key);
    return def?.defaultValue ?? explicitFallback ?? '';
  }

  SiteMediaValue media(String key) {
    final existing = _media[key];
    if (existing != null) return existing;
    final slot = mediaSlotFor(key);
    if (slot != null) {
      return SiteMediaValue(url: slot.defaultUrl, alt: slot.defaultAlt);
    }
    return const SiteMediaValue(url: '', alt: '');
  }

  List<SiteTextFieldDef> fieldsForPage(String pageId) =>
      textFields.where((f) => f.pageId == pageId).toList();

  List<SiteMediaSlotDef> mediaForPage(String pageId) =>
      mediaSlots.where((m) => m.pageId == pageId).toList();

  String? _requireAdmin() {
    if (Firebase.apps.isNotEmpty && !AdminAuthService.instance.isAuthorized) {
      return 'غير مصرح: يجب تسجيل الدخول بحساب مدير معتمد لتعديل محتوى الموقع.';
    }
    return null;
  }

  ContentRevisionModel buildRevision({
    required String targetType,
    required String targetKey,
    required String pageId,
    required String pageName,
    required String beforeValue,
    required String afterValue,
  }) {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final actor = AdminAuthService.instance.adminEmail ??
        AdminAuthService.instance.user?.uid ??
        'admin';
    return ContentRevisionModel(
      id: 'rev_${DateTime.now().microsecondsSinceEpoch}_$targetKey',
      targetType: targetType,
      targetKey: targetKey,
      pageId: pageId,
      pageName: pageName,
      beforeValue: beforeValue,
      afterValue: afterValue,
      editedAt: nowIso,
      editedBy: actor,
    );
  }

  Future<void> prependRevisionsLocally(
    List<ContentRevisionModel> revisions,
  ) async {
    if (revisions.isEmpty) return;
    _revisions = [...revisions, ..._revisions].take(80).toList();
    await _saveToCache();
    notifyListeners();
  }

  Future<String?> updateText(String key, String newValue) async {
    return updatePageTexts({key: newValue});
  }

  Future<String?> updatePageTexts(Map<String, String> updates) async {
    final err = _requireAdmin();
    if (err != null) return err;

    final Map<String, String> nextTexts = Map<String, String>.from(_texts);
    final List<ContentRevisionModel> createdRevisions = [];
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final actor = AdminAuthService.instance.adminEmail ??
        AdminAuthService.instance.user?.uid ??
        'admin';

    for (final entry in updates.entries) {
      final before =
          nextTexts[entry.key] ?? fieldDefFor(entry.key)?.defaultValue ?? '';
      final after = entry.value;
      if (before == after) continue;

      nextTexts[entry.key] = after;
      final def = fieldDefFor(entry.key);
      final pageId = def?.pageId ?? 'global';
      createdRevisions.add(
        ContentRevisionModel(
          id: 'rev_${DateTime.now().microsecondsSinceEpoch}_${entry.key}',
          targetType: 'site_text',
          targetKey: entry.key,
          pageId: pageId,
          pageName: '${pageTitleFor(pageId)} • ${def?.label ?? entry.key}',
          beforeValue: before,
          afterValue: after,
          editedAt: nowIso,
          editedBy: actor,
        ),
      );
    }

    if (createdRevisions.isEmpty) return null;

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        final serializedMedia = _serializeMediaForStorage(
          nextMedia: _media,
          pendingChunkDocs: {},
        );
        final payload = <String, dynamic>{
          'texts': nextTexts,
          'media': serializedMedia,
          'updatedAt': nowIso,
          'updatedBy': actor,
        };
        await _commitGlobalAndRevisionsAtomically(
          globalPayload: payload,
          revisions: createdRevisions,
        );
      } catch (e) {
        debugPrint('SiteContent atomic save failed: $e');
        return _mapSyncError(e);
      }
    }

    _texts
      ..clear()
      ..addAll(nextTexts);
    _revisions = [...createdRevisions, ..._revisions].take(80).toList();
    await _saveToCache();
    notifyListeners();
    return null;
  }

  Future<String?> updateMediaSlot(
    String key, {
    required String url,
    required String alt,
    Iterable<String> externalReferencedUrls = const [],
  }) async {
    final err = _requireAdmin();
    if (err != null) return err;

    final slot = mediaSlotFor(key);
    final oldVal = media(key);
    final cleanUrl = url.trim();
    final cleanAlt = alt.trim();
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final actor = AdminAuthService.instance.adminEmail ??
        AdminAuthService.instance.user?.uid ??
        'admin';

    final beforeJson = jsonEncode(oldVal.toMap());
    final nextVal = SiteMediaValue(url: cleanUrl, alt: cleanAlt);
    final afterJson = jsonEncode(nextVal.toMap());
    if (beforeJson == afterJson) return null;

    final Map<String, SiteMediaValue> nextMedia =
        Map<String, SiteMediaValue>.from(_media)..[key] = nextVal;
    final rev = ContentRevisionModel(
      id: 'rev_${DateTime.now().microsecondsSinceEpoch}_media_$key',
      targetType: 'site_media',
      targetKey: key,
      pageId: slot?.pageId ?? 'global',
      pageName: '${pageTitleFor(slot?.pageId ?? '')} • ${slot?.label ?? key}',
      beforeValue: beforeJson,
      afterValue: afterJson,
      editedAt: nowIso,
      editedBy: actor,
    );

    final Map<String, Map<String, dynamic>> chunksToUpload =
        <String, Map<String, dynamic>>{};
    final Set<String> activeChunkIds = <String>{};
    final serializedMedia = _serializeMediaForStorage(
      nextMedia: nextMedia,
      pendingChunkDocs: chunksToUpload,
      activeChunkIdsOut: activeChunkIds,
    );

    if (Firebase.apps.isNotEmpty || _debugBatchCommitOverride != null) {
      try {
        if (Firebase.apps.isNotEmpty) {
          for (final entry in chunksToUpload.entries) {
            await FirebaseFirestore.instance
                .collection('site_content_media')
                .doc(entry.key)
                .set({...entry.value, 'updatedAt': nowIso});
          }
          if (cleanUrl.startsWith('data:image') &&
              cleanUrl.length > _maxInlineMediaChars) {
            final manifestId = MediaChunkCodec.stableChunkId(
              'slot_${slot?.key ?? key}',
              cleanUrl,
            );
            _resolvedChunkCache[manifestId] = cleanUrl;
          }
        }
        final payload = <String, dynamic>{
          'texts': _texts,
          'media': serializedMedia,
          'updatedAt': nowIso,
          'updatedBy': actor,
        };
        await _commitGlobalAndRevisionsAtomically(
          globalPayload: payload,
          revisions: [rev],
        );
      } catch (e) {
        debugPrint('SiteContent media atomic save failed: $e');
        return _mapSyncError(e);
      }
    }

    // Apply in memory & cache ONLY after atomic commit succeeds
    _media[key] = nextVal;
    _revisions = [rev, ..._revisions].take(80).toList();
    await _saveToCache();
    notifyListeners();

    // Deferred post-save cleanup: never deletes chunks referenced by published media or restorable revisions
    if (Firebase.apps.isNotEmpty) {
      await _cleanupUnusedMediaChunksDeferred(
        activeChunkIds: activeChunkIds,
        externalReferencedUrls: externalReferencedUrls,
      );
    }

    return null;
  }

  /// Checks whether an image URL or media chunk is still referenced by any
  /// published media slot, external catalog item, or restorable revision entry.
  bool isImageUrlStillUsed(
    String candidateUrl, {
    String? excludingSlotKey,
    String? candidateChunkId,
    Iterable<String> externalReferencedUrls = const [],
    Iterable<ContentRevisionModel>? additionalRevisions,
  }) {
    final clean = candidateUrl.trim();
    if (clean.isEmpty) return true;
    final chunkToken =
        candidateChunkId != null && candidateChunkId.isNotEmpty
            ? '$_mediaChunkPrefix$candidateChunkId'
            : null;

    bool matchesRef(String ref) {
      final r = ref.trim();
      if (r.isEmpty) return false;
      if (r == clean) return true;
      if (chunkToken != null && r == chunkToken) return true;
      return false;
    }

    for (final entry in _media.entries) {
      if (entry.key != excludingSlotKey && matchesRef(entry.value.url)) {
        return true;
      }
    }
    for (final ext in externalReferencedUrls) {
      if (matchesRef(ext)) return true;
    }

    final allRevs = <ContentRevisionModel>[
      ..._revisions,
      if (additionalRevisions != null) ...additionalRevisions,
    ];
    for (final rev in allRevs) {
      if (_revisionReferencesImage(rev, clean, chunkToken)) {
        return true;
      }
    }

    return false;
  }

  bool _revisionReferencesImage(
    ContentRevisionModel rev,
    String candidateUrl,
    String? chunkToken,
  ) {
    for (final raw in [rev.beforeValue, rev.afterValue]) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed == candidateUrl ||
          (chunkToken != null && trimmed.contains(chunkToken))) {
        return true;
      }
      if (trimmed.startsWith('{')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map) {
            for (final v in decoded.values) {
              if (v is String &&
                  (v.trim() == candidateUrl ||
                      (chunkToken != null && v.trim() == chunkToken))) {
                return true;
              }
              if (v is List &&
                  v.any((e) =>
                      e is String &&
                      (e.trim() == candidateUrl ||
                          (chunkToken != null && e.trim() == chunkToken)))) {
                return true;
              }
            }
          }
        } catch (_) {}
      }
    }
    return false;
  }

  Future<String?> recordExternalRevision({
    required String targetType,
    required String targetKey,
    required String pageId,
    required String pageName,
    required String beforeValue,
    required String afterValue,
  }) async {
    final err = _requireAdmin();
    if (err != null) return err;
    if (beforeValue == afterValue) return null;

    final rev = buildRevision(
      targetType: targetType,
      targetKey: targetKey,
      pageId: pageId,
      pageName: pageName,
      beforeValue: beforeValue,
      afterValue: afterValue,
    );

    if (Firebase.apps.isNotEmpty) {
      try {
        await FirebaseFirestore.instance
            .collection('content_revisions')
            .doc(rev.id)
            .set(rev.toMap());
      } catch (e) {
        debugPrint('Revision log error: $e');
        return _mapSyncError(e);
      }
    }

    await prependRevisionsLocally([rev]);
    return null;
  }

  Future<String?> restoreRevision(
    ContentRevisionModel revision, {
    Future<String?> Function(ContentRevisionModel rev)? externalRestoreHandler,
    Iterable<String> externalReferencedUrls = const [],
  }) async {
    final err = _requireAdmin();
    if (err != null) return err;

    if (revision.targetType == 'site_text') {
      return updateText(revision.targetKey, revision.beforeValue);
    }

    if (revision.targetType == 'site_media') {
      final decoded = jsonDecode(revision.beforeValue) as Map<String, dynamic>;
      String restoredUrl = (decoded['url'] as String?) ?? '';
      if (restoredUrl.startsWith(_mediaChunkPrefix)) {
        final chunkId = restoredUrl.substring(_mediaChunkPrefix.length);
        try {
          final resolved = await _fetchResolvedMediaChunk(chunkId);
          if (resolved != null && resolved.isNotEmpty) {
            restoredUrl = resolved;
          }
        } catch (_) {}
      }
      return updateMediaSlot(
        revision.targetKey,
        url: restoredUrl,
        alt: (decoded['alt'] as String?) ?? '',
        externalReferencedUrls: externalReferencedUrls,
      );
    }

    if (externalRestoreHandler != null) {
      return externalRestoreHandler(revision);
    }
    return 'لا يمكن استعادة هذا النوع من التعديلات تلقائياً.';
  }

  Map<String, dynamic> _serializeMediaForStorage({
    required Map<String, SiteMediaValue> nextMedia,
    required Map<String, Map<String, dynamic>> pendingChunkDocs,
    Set<String>? activeChunkIdsOut,
  }) {
    final Map<String, dynamic> serializedMedia = <String, dynamic>{};
    for (final slot in mediaSlots) {
      final val = nextMedia[slot.key] ??
          SiteMediaValue(url: slot.defaultUrl, alt: slot.defaultAlt);
      String storedUrl = val.url;
      if (val.url.startsWith('data:image') &&
          val.url.length > _maxInlineMediaChars) {
        final chunkId = MediaChunkCodec.stableChunkId(
          'slot_${slot.key}',
          val.url,
        );
        activeChunkIdsOut?.add(chunkId);
        if (val.url.length <= MediaChunkCodec.safeSingleDocChars) {
          pendingChunkDocs[chunkId] = {'data': val.url};
        } else {
          final parts = MediaChunkCodec.splitLossless(val.url);
          final partIds = <String>[];
          for (int i = 0; i < parts.length; i++) {
            final partId = '${chunkId}_p$i';
            partIds.add(partId);
            activeChunkIdsOut?.add(partId);
            pendingChunkDocs[partId] = {
              'data': parts[i],
              'partOf': chunkId,
              'index': i,
            };
          }
          pendingChunkDocs[chunkId] = {
            'parts': partIds,
            'totalLength': val.url.length,
          };
        }
        storedUrl = '$_mediaChunkPrefix$chunkId';
      }
      serializedMedia[slot.key] = {'url': storedUrl, 'alt': val.alt};
    }
    return serializedMedia;
  }

  Future<void> _commitGlobalAndRevisionsAtomically({
    required Map<String, dynamic> globalPayload,
    required List<ContentRevisionModel> revisions,
  }) async {
    if (_debugBatchCommitOverride != null) {
      await _debugBatchCommitOverride!(globalPayload, revisions);
      return;
    }

    final batch = FirebaseFirestore.instance.batch();
    batch.set(
      FirebaseFirestore.instance.collection('site_content').doc('global'),
      globalPayload,
      SetOptions(merge: true),
    );
    for (final rev in revisions) {
      batch.set(
        FirebaseFirestore.instance.collection('content_revisions').doc(rev.id),
        rev.toMap(),
      );
    }
    await batch.commit();
  }

  Future<void> _cleanupUnusedMediaChunksDeferred({
    required Set<String> activeChunkIds,
    required Iterable<String> externalReferencedUrls,
  }) async {
    try {
      // Fail safe: verify against both cloud revisions and local revisions before deleting anything
      final revSnap = await FirebaseFirestore.instance
          .collection('content_revisions')
          .where('targetType', isEqualTo: 'site_media')
          .get();
      final cloudRevs = revSnap.docs
          .map((d) => ContentRevisionModel.fromMap(d.data()))
          .toList();

      final existingChunks =
          await FirebaseFirestore.instance.collection('site_content_media').get();
      for (final doc in existingChunks.docs) {
        if (activeChunkIds.contains(doc.id)) continue;
        final docData = doc.data();
        final partOf = docData['partOf'];
        if (partOf is String && partOf.isNotEmpty) {
          if (activeChunkIds.contains(partOf) ||
              isImageUrlStillUsed(
                '',
                candidateChunkId: partOf,
                externalReferencedUrls: externalReferencedUrls,
                additionalRevisions: cloudRevs,
              )) {
            continue;
          }
          await doc.reference.delete();
          continue;
        }
        if (docData['parts'] is List) {
          final stillUsed = isImageUrlStillUsed(
            '',
            candidateChunkId: doc.id,
            externalReferencedUrls: externalReferencedUrls,
            additionalRevisions: cloudRevs,
          );
          if (!stillUsed) {
            await doc.reference.delete();
          }
          continue;
        }
        final rawData = docData['data'];
        if (rawData is! String || rawData.isEmpty) continue;
        final stillUsed = isImageUrlStillUsed(
          rawData,
          candidateChunkId: doc.id,
          externalReferencedUrls: externalReferencedUrls,
          additionalRevisions: cloudRevs,
        );
        if (!stillUsed) {
          await doc.reference.delete();
        }
      }
    } catch (e) {
      // Conservative policy: if verification fails or there is any doubt, do NOT delete.
      debugPrint('Deferred media cleanup skipped for safety: $e');
    }
  }

  String _mapSyncError(Object e) {
    if (e is FirebaseException && e.code == 'permission-denied') {
      return 'تم رفض العملية من خادم Firestore لعدم وجود صلاحية مدير معتمدة.';
    }
    return 'تعذر الحفظ والمزامنة مع السحابة، لم يتم اعتماد التعديل: $e';
  }

  Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheTextsKey, jsonEncode(_texts));
      await prefs.setString(
        _cacheMediaKey,
        jsonEncode({
          for (final e in _media.entries) e.key: e.value.toMap(),
        }),
      );
      await prefs.setString(
        _cacheRevisionsKey,
        jsonEncode(_revisions.map((r) => r.toMap()).toList()),
      );
    } catch (e) {
      debugPrint('SiteContent cache save notice: $e');
    }
  }

  @visibleForTesting
  void debugSetBatchCommitOverride(
    Future<void> Function(
      Map<String, dynamic> globalPayload,
      List<ContentRevisionModel> revisions,
    )? handler,
  ) {
    _debugBatchCommitOverride = handler;
  }

  @visibleForTesting
  Future<void> debugResetToDefaults() async {
    _texts.clear();
    _media.clear();
    _revisions.clear();
    _resolvedChunkCache.clear();
    _debugBatchCommitOverride = null;
    _seedDefaultsInMemory();
    await _saveToCache();
    notifyListeners();
  }

  @override
  void dispose() {
    _contentSub?.cancel();
    _revisionsSub?.cancel();
    super.dispose();
  }
}
