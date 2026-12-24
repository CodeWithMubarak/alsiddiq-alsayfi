import '../models/category_model.dart';
import '../models/product_model.dart';

class FactoryData {
  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'air_conditioners',
      title: 'المكيفات',
      showcaseTitle: 'مجموعة المكيفات\nبالأحجام المختلفة',
      description:
          'أنظمة ومكيفات صحراوية وتبريد متطورة مصممة لمقاومة أقصى درجات الحرارة بكفاءة استهلاك مثالية.',
      imageUrl: 'assets/images/ac_exact_clean_v4.png',
      trioImages: [
        'assets/images/ac_exact_clean_v4.png',
      ],
      iconCode: 'ac_unit',
      productCount: 8,
      badge: 'الأكثر طلباً صيفاً',
    ),
    CategoryModel(
      id: 'large_air_conditioners',
      title: 'المكيفات الكبيرة',
      showcaseTitle: 'مجموعة المكيفات\nالكبيرة',
      description:
          'وحدات تكييف كبيرة للمصانع، المستودعات، الصالات والمشاريع التجارية الكبرى بقوة دفع هائلة.',
      imageUrl: 'assets/images/large_ac_1_v2.png',
      trioImages: [
        'assets/images/large_ac_1_v2.png',
        'assets/images/large_ac_2_v2.png',
      ],
      iconCode: 'hvac',
      productCount: 6,
      badge: 'مشاريع ومستودعات',
    ),
    CategoryModel(
      id: 'refrigerators',
      title: 'البرادات',
      showcaseTitle: 'مجموعة برادات المياه\nالنقـية ستانلس ستيل',
      description:
          'برادات ماء نقية من الستانلس ستيل المقاوم للصدأ وثلاجات تبريد للمساجد، المدارس والمصانع.',
      imageUrl: 'assets/images/cooler_top_v2.png',
      trioImages: [
        'assets/images/cooler_top_v2.png',
        'assets/images/cooler_bl_v2.png',
        'assets/images/cooler_br_v2.png',
      ],
      iconCode: 'kitchen',
      productCount: 7,
      badge: 'ستانلس ستيل 304',
    ),
    CategoryModel(
      id: 'boxes',
      title: 'صناديق العدادات',
      showcaseTitle: 'مجموعة صناديق العدادات\nبالانواع المختلفة',
      description:
          'صناديق عدادات كهربائية ومجلفنة وكبائن حماية متينة مقاومة للعوامل الجوية الصعبة.',
      imageUrl: 'assets/images/box_top_v2.png',
      trioImages: [
        'assets/images/box_top_v2.png',
        'assets/images/box_bl_v2.png',
        'assets/images/box_br_v2.png',
      ],
      iconCode: 'inventory_2',
      productCount: 10,
      badge: 'حديد مجلفن معالج',
    ),
    CategoryModel(
      id: 'electrical_industries',
      title: 'الطبلونات واللوحات الكهربائية',
      showcaseTitle: 'مجموعة الطبلونات\nواللوحات الكهربائية',
      description:
          'طبلونات توزيع كهربائية رئيسية وفرعية ولوحات تحكم آلي مصنعة بأعلى درجات الأمان والسلامة.',
      imageUrl: 'assets/images/panel_top_v2.png',
      trioImages: [
        'assets/images/panel_top_v2.png',
        'assets/images/panel_bl_v2.png',
        'assets/images/panel_br_v2.png',
      ],
      iconCode: 'bolt',
      productCount: 9,
      badge: 'مطابقة لمواصفات ساسو SASO',
    ),
    CategoryModel(
      id: 'cable_trays',
      title: 'حوامل الكيبلات (كيبل تري)',
      showcaseTitle: 'مجموعة حوامل الكيبلات\n(كيبل تري)',
      description:
          'حوامل كابلات مثقبة، تقاطعات رباعية، وصلات وزوايا تثبيت مجلفنة ومطلية بودرة إلكتروستاتيك لجميع المشاريع.',
      imageUrl: 'assets/images/cable_tray_full_v1.png',
      trioImages: [
        'assets/images/cable_tray_full_v1.png',
      ],
      iconCode: 'cable',
      productCount: 6,
      badge: 'مجلفن ومطلي بودرة',
    ),
  ];

  static const List<ProductModel> products = [
    // 1. المكيفات
    ProductModel(
      id: 'ac_thulth_clay',
      categoryId: 'air_conditioners',
      name: 'مكيف ثلث جدار مسلح',
      code: 'ASD-AC-THULTH',
      shortDescription: '',
      detailedDescription: '',
      imageUrl: 'assets/images/ac_thulth_01.jpg',
      galleryImages: [
        'assets/images/ac_thulth_01.jpg',
        'assets/images/ac_thulth_02.jpg',
        'assets/images/ac_thulth_03.jpg',
        'assets/images/ac_thulth_04.jpg',
        'assets/images/ac_thulth_05.jpg',
        'assets/images/ac_thulth_06.jpg',
        'assets/images/ac_thulth_07.jpg',
        'assets/images/ac_thulth_08.jpg',
        'assets/images/ac_thulth_09.jpg',
        'assets/images/ac_thulth_10.jpg',
        'assets/images/ac_thulth_11.jpg',
      ],
      specifications: {},
      isFeatured: true,
      badge: '',
    ),
    ProductModel(
      id: 'ac_thulth_musallah',
      categoryId: 'air_conditioners',
      name: 'مكيف ثلث جدار طين',
      code: 'ASD-AC-THULTH-M',
      shortDescription: '',
      detailedDescription: '',
      imageUrl: 'assets/images/ac_thulth_musallah_01.jpg',
      galleryImages: [
        'assets/images/ac_thulth_musallah_01.jpg',
        'assets/images/ac_thulth_musallah_02.jpg',
        'assets/images/ac_thulth_musallah_03.jpg',
        'assets/images/ac_thulth_musallah_04.jpg',
        'assets/images/ac_thulth_musallah_05.jpg',
        'assets/images/ac_thulth_musallah_06.jpg',
        'assets/images/ac_thulth_musallah_07.jpg',
        'assets/images/ac_thulth_musallah_08.jpg',
        'assets/images/ac_thulth_musallah_09.jpg',
        'assets/images/ac_thulth_musallah_10.jpg',
        'assets/images/ac_thulth_musallah_11.jpg',
      ],
      specifications: {},
      isFeatured: true,
      badge: '',
    ),
    ProductModel(
      id: 'ac_01',
      categoryId: 'air_conditioners',
      name: 'مكيف الصديق الصحراوي الاقتصادي 1/4 حصان',
      code: 'ASD-AC-250',
      shortDescription:
          'تبريد عالي الفعالية مع تدفق هواء هادئ واستهلاك اقتصادي للطاقة.',
      detailedDescription:
          'مكيف صحراوي مصمم بهيكل مقاوم للصدأ والتآكل، مزود بقش أو خلايا كرتونية عالية الجودة لترطيب وتبريد الهواء وتوزيعه بكفاءة في الأجواء الجافة والحارة.',
      imageUrl:
          'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?auto=format&fit=crop&w=800&q=80',
      specifications: {
        'القدرة': '1/4 حصان',
        'معدل تدفق الهواء': '3500 م³/ساعة',
        'نوع الوسيط': 'كرتون سويدي عالي الكثافة',
        'مادة الهيكل': 'صاج مجلفن مدهون بودرة إلكتروستاتيك',
        'الجهد الكهربائي': '220 فولت / 60 هرتز',
      },
      isFeatured: true,
      badge: 'الأكثر مبيعاً',
    ),
    ProductModel(
      id: 'ac_02',
      categoryId: 'air_conditioners',
      name: 'مكيف الصديق الصحراوي المطور 1/2 حصان',
      code: 'ASD-AC-500',
      shortDescription:
          'قوة تبريد مضاعفة للمنازل والاستراحات والمساحات المتوسطة.',
      detailedDescription:
          'يتميز بمروحة مصممة ديناميكياً لتقليل الضوضاء وزيادة قوة الدفع مع مضخة ماء عالية التحمل ونظام توزيع مائي متوازن.',
      imageUrl:
          'https://images.unsplash.com/photo-1585338107529-13afc5f02586?auto=format&fit=crop&w=800&q=80',
      specifications: {
        'القدرة': '1/2 حصان',
        'معدل تدفق الهواء': '5500 م³/ساعة',
        'سعة الخزان': '60 لتر',
        'نظام التبريد': 'خلايا سيلولوز 10 سم',
        'الضمان': 'سنتان شامل',
      },
      isFeatured: true,
      badge: 'جديد',
    ),

    // 2. المكيفات الكبيرة
    ProductModel(
      id: 'lac_jumbo_50',
      categoryId: 'large_air_conditioners',
      name: 'مكيف صحراوي كبير للمساحات الكبيرة (جامبو)',
      code: 'ASD-LAC-JUMBO-50',
      shortDescription:
          'تبريد قوي وفعال للمساحات الكبيرة بمروحة 50 بوصة وحوض ماء 200 لتر يغطي 160 م².',
      detailedDescription:
          'مكيف صحراوي كبير من الصديق الصيفي بخبرة منذ عام 1999م في مجال التكييف. صناعة يمنية بهيكل مقاوم للصدأ، تبريد قوي وفعال، صيانة سهلة مع توفر قطع الغيار الكاملة، مناسب للمساجد والصالات والمستودعات والمشاريع الكبرى.',
      imageUrl: 'assets/images/large_ac_jumbo_spec.jpg',
      galleryImages: [
        'assets/images/large_ac_jumbo_spec.jpg',
        'assets/images/large_ac_1_v2.png',
        'assets/images/large_ac_2_v2.png',
      ],
      specifications: {
        'الجهد': '380 فولت / 3 فيز',
        'الاستهلاك': '1.1 كيلو واط',
        'المروحة': '50 بوصة',
        'الحجم': 'كبير (جامبو)',
        'سعة حوض الماء': '200 لتر',
        'مساحة التبريد': '160 متر مربع',
        'دوران المروحة': '660 دورة/دقيقة',
        'نوع القش': 'كرتوني 10 سم',
        'بلد الصنع': 'صناعة يمنية — خبرة منذ عام 1999م',
        'المزايا':
            'تبريد قوي وفعال • هيكل مقاوم للصدأ • صيانة سهلة • قطع غيار متوفرة',
      },
      isFeatured: true,
      badge: 'جامبو 50 بوصة',
    ),
    ProductModel(
      id: 'lac_01',
      categoryId: 'large_air_conditioners',
      name: 'مكيف صحراوي صناعي مركزي 1.5 حصان',
      code: 'ASD-IND-150',
      shortDescription:
          'وحدة مركزية عملاقة مخصصة للمصانع، المستودعات وقاعات المناسبات.',
      detailedDescription:
          'مكيف صناعي ضخم بنظام دفع أمامي أو سفلي، هيكل حديدي سميك مجلفن ومقاوم للعوامل الجوية، مصمم للعمل المتواصل 24/7 تحت أقصى درجات الحرارة.',
      imageUrl: 'assets/images/large_ac_1_v2.png',
      galleryImages: [
        'assets/images/large_ac_1_v2.png',
        'assets/images/large_ac_2_v2.png',
      ],
      specifications: {
        'القدرة': '1.5 حصان (صناعي)',
        'معدل تدفق الهواء': '18,000 م³/ساعة',
        'الموتور': 'نحاس نقي فئة F عالي العزل',
        'مخارج الهواء': 'سفلي / جانبي حسب الطلب',
        'التحكم': 'لوحة إلكترونية رقمية مع ريموت تحكم',
      },
      isFeatured: true,
      badge: 'قدرة فائقة',
    ),
    ProductModel(
      id: 'lac_02',
      categoryId: 'large_air_conditioners',
      name: 'مكيف صناعي توربيني 2 حصان للمزارع والمصانع',
      code: 'ASD-IND-200',
      shortDescription: 'توربين هواء جبار يغطي مساحات شاسعة بتبريد منعش ورطب.',
      detailedDescription:
          'مخصص للمزارع النموذجية وحظائر الإنتاج وصالات العرض الكبيرة مع نظام تصريف أوتوماتيكي لمنع ترسب الأملاح.',
      imageUrl: 'assets/images/large_ac_2_v2.png',
      galleryImages: [
        'assets/images/large_ac_2_v2.png',
        'assets/images/large_ac_1_v2.png',
      ],
      specifications: {
        'القدرة': '2.0 حصان',
        'معدل تدفق الهواء': '25,000 م³/ساعة',
        'حجم خلايا التبريد': 'سمك 15 سم كرتون معالج',
        'الوزن الصافي': '145 كجم',
      },
      isFeatured: false,
    ),

    // 3. البرادات
    ProductModel(
      id: 'ref_01',
      categoryId: 'refrigerators',
      name: 'برادة ماء ستانلس ستيل 3 بزبوز للمساجد والمدارس',
      code: 'ASD-WTR-300',
      shortDescription:
          'خزان تبريد سريع مصنوع بالكامل من الستانلس ستيل الغذائي 304.',
      detailedDescription:
          'برادة ماء نقية مزودة بفلاتر تنقية متعددة المراحل وضاغط تبريد عالي الكفاءة يضمن ماءً بارداً طوال ساعات الذروة.',
      imageUrl:
          'https://images.unsplash.com/photo-1584992236310-6edddc08acff?auto=format&fit=crop&w=800&q=80',
      specifications: {
        'عدد الصنابير': '3 بزابيز نحاسية مطلية كروم',
        'سعة التبريد': '75 لتر/ساعة',
        'خامة التصنيع': 'ستانلس ستيل 304 غير قابل للصدأ',
        'الكمبروسر': 'دانفوس / هايلي أصلي عالي التحمل',
        'غاز التبريد': 'R134a صديق للبيئة',
      },
      isFeatured: true,
      badge: 'جودة نقية',
    ),
    ProductModel(
      id: 'ref_02',
      categoryId: 'refrigerators',
      name: 'برادة ماء عملاقة 5 بزبوز للمشاريع والمصانع',
      code: 'ASD-WTR-500',
      shortDescription:
          'سعة تبريد كبرى تلبي الكثافة العالية وتجمعات العمال والمصلين.',
      detailedDescription:
          'هيكل مدعم بقاعدة مقاومة للصدمات وتصميم يسهل الصيانة والتنظيف الدوري مع صنبور سفلي لملء القوارير الكبيرة.',
      imageUrl:
          'https://images.unsplash.com/photo-1527515862127-a4fc05baf7a5?auto=format&fit=crop&w=800&q=80',
      specifications: {
        'عدد الصنابير': '5 بزابيز متينة',
        'سعة التبريد': '120 لتر/ساعة',
        'نظام التبريد': 'مكثف هوائي مع مروحة تبريد قوية',
        'الأبعاد': '140 × 80 × 55 سم',
      },
      isFeatured: false,
    ),

    // 4. الصناديق
    ProductModel(
      id: 'box_01',
      categoryId: 'boxes',
      name: 'صندوق عدادات وكبائن حماية معدنية IP65',
      code: 'ASD-BOX-65',
      shortDescription:
          'صناديق حماية معزولة ضد الغبار والماء والأمطار للشوارع والمباني.',
      detailedDescription:
          'صندوق مصنوع من الصاج المجلفن المقاوم للأكسدة بسماكات تبدأ من 1.5 مم وحتى 2.5 مم، مع قفل أمان ومفصلات غير قابلة للاختراق.',
      imageUrl:
          'https://images.unsplash.com/photo-1581092335397-9583fe92d232?auto=format&fit=crop&w=800&q=80',
      specifications: {
        'معيار الحماية': 'IP65 مقاوم للماء والأتربة',
        'سماكة الصاج': '2.0 ملم مجلفن على الساخن',
        'نوع الدهان': 'بوليستر حراري إلكتروستاتيك مقاوم للشمس',
        'الملحقات': 'لوحة تركيب داخلية ومفتاح أمان خاص',
      },
      isFeatured: true,
      badge: 'حماية متكاملة',
    ),
    ProductModel(
      id: 'box_02',
      categoryId: 'boxes',
      name: 'كبينة أدوات وصناديق تجهيزات صناعية متينة',
      code: 'ASD-BOX-IND',
      shortDescription:
          'كبائن مصممة للمستودعات وورش العمل والمنشآت لتنظيم المعدات.',
      detailedDescription:
          'أرفف داخلية قابلة للتعديل والتحميل الثقيل مع أبواب مزودة بقضبان تقوية ثلاثية.',
      imageUrl:
          'https://images.unsplash.com/photo-1586864387967-d02ef85d93e8?auto=format&fit=crop&w=800&q=80',
      specifications: {
        'القدرة التحميلية': 'تصل إلى 500 كجم',
        'الأبعاد': '180 × 90 × 50 سم',
        'مستوى العزل': 'مطاط مانع لتسرب الأتربة محيط بالأبواب',
      },
      isFeatured: false,
    ),

    // 5. الصناعات الكهربائية
    ProductModel(
      id: 'elec_01',
      categoryId: 'electrical_industries',
      name: 'لوحة توزيع كهربائية رئيسية MDB معتمدة',
      code: 'ASD-ELEC-MDB',
      shortDescription:
          'لوحات توزيع رئيسية للمنشآت والمباني مطابقة لكود البناء السعودي.',
      detailedDescription:
          'لوحة توزيع متكاملة مجهزة بقواطع Schneider / ABB / دورمان سميث المعتمدة، مع بارات نحاسية نقية 99.9% معزولة حرارياً.',
      imageUrl:
          'https://images.unsplash.com/photo-1581092160607-ee22621dd758?auto=format&fit=crop&w=800&q=80',
      specifications: {
        'الجهد الاسمي': '380V / 220V 3 Phase',
        'سعة التيار': 'تصل إلى 1600 أمبير',
        'معايير الجودة': 'IEC 61439-1 / SASO',
        'درجة الحماية': 'IP54 / IP55',
      },
      isFeatured: true,
      badge: 'معتمد للمشاريع',
    ),
    ProductModel(
      id: 'elec_02',
      categoryId: 'electrical_industries',
      name: 'لوحة تحويل أوتوماتيكي ATS للمولدات',
      code: 'ASD-ELEC-ATS',
      shortDescription:
          'نظام تحويل ذكي وسريع بين شبكة الكهرباء العامة ومولدات الطوارئ.',
      detailedDescription:
          'تضمن استمرار تدفق الطاقة الكهربائية للمصانع والمستشفيات والمشاريع دون انقطاع مع حماية متكاملة ضد ارتفاع أو انخفاض الجهد.',
      imageUrl:
          'https://images.unsplash.com/photo-1508739773434-c26b3d09e071?auto=format&fit=crop&w=800&q=80',
      specifications: {
        'زمن التحويل': 'أقل من 3 ثوانٍ',
        'وحدة التحكم': 'وحدة رقمية ذكية قابلة للبرمجة',
        'الحمايات': 'Overload, Short Circuit, Phase Failure',
      },
      isFeatured: false,
    ),

    // 6. حوامل الكيبلات (كيبل تري)
    ProductModel(
      id: 'ct_01',
      categoryId: 'cable_trays',
      name: 'حامل كيبلات مجلفن مثقب (Perforated Cable Tray)',
      code: 'ASD-CT-300',
      shortDescription:
          'حامل كابلات مثقب للتهوية وتمرير الكابلات بأطوال ومقاسات متعددة.',
      detailedDescription:
          'مصنع من الصاج المجلفن عالي السماكة على البارد أو الحار لضمان أقصى تحمل للأوزان الثقيلة وسهولة التهوية وتصريف الحرارة في تمديدات المشاريع.',
      imageUrl: 'assets/images/cable_tray_full_v1.png',
      specifications: {
        'العرض المتوفر': '100 إلى 600 ملم',
        'السماكة': '1.2 / 1.5 / 2.0 ملم',
        'المادة': 'حديد مجلفن GI / HDG',
        'الطول القياسي': '3 أمتار',
      },
      isFeatured: true,
      badge: 'مواصفات المشاريع',
    ),
    ProductModel(
      id: 'ct_02',
      categoryId: 'cable_trays',
      name: 'تقاطعات وإكسسوارات كيبل تري مطلية بودرة',
      code: 'ASD-CT-ACC',
      shortDescription:
          'تقاطعات رباعية، كيعان، وصلات ربط وزوايا تثبيت بألوان متعددة.',
      detailedDescription:
          'تشكيلة متكاملة من تقاطعات الكيبل تري (Cross / Tee / Elbow) والوصلات والبراكتات المطلية ببودرة إلكتروستاتيك مقاومة للتآكل والصدأ.',
      imageUrl: 'assets/images/cable_tray_full_v1.png',
      specifications: {
        'الأنواع': 'تقاطع رباعي / حرف T / زاوية 90° / وصلات ربط',
        'التشطيب': 'مجلفن أو دهان بودرة إلكتروستاتيك',
        'الاعتماد': 'مطابق للمواصفات الهندسية السعودية',
      },
      isFeatured: false,
    ),
  ];

  static CategoryModel? getCategoryById(String id) {
    try {
      return categories.firstWhere((cat) => cat.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<ProductModel> getProductsByCategoryId(String categoryId) {
    return products.where((prod) => prod.categoryId == categoryId).toList();
  }

  static ProductModel? getProductById(String id) {
    try {
      return products.firstWhere((prod) => prod.id == id);
    } catch (_) {
      return null;
    }
  }
}
