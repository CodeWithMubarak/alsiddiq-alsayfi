# 🏭 الصديق الصيفي | Alsiddiq Alsayfi

> **رمز التميز في زمن التعدد**  
> المنصة الرسمية لمنتجات أنظمة التكييف، التبريد، الصناديق المعدنية، والصناعات الكهربائية.

---

## 🌐 الرابط المباشر للمعاينة الحية (Live Demo)
يمكن للعميل والجميع مشاهدة الموقع مباشرة بكافة التحديثات عبر الرابط الموحد:  
👉 **[https://alsadeeq-alsayfi.web.app](https://alsadeeq-alsayfi.web.app)**

---

## ✨ المميزات الرئيسية للمشروع

1. **تصميم عصري متجاوب (Responsive Glassmorphism):**
   - تصميم زجاجي لؤلؤي راقٍ يبرز المنتجات مع تأثيرات بصرية تفاعلية عند تمرير المؤشر (Hover Depth & Glow).
   - متوافق تماماً مع جميع الشاشات (الهواتف الذكية، الأجهزة اللوحية، والشاشات المكتبية واللابتوب).

2. **شعار تفاعلي ثلاثي الأبعاد (Interactive 3D Hero Logo):**
   - استجابة تفاعلية لحركة الماوس (3D Parallax Tilt).
   - تأثير الطفو الديناميكي (Floating Levitation) ولمعة ضوء ذكية (Light Sheen Sweep).
   - دقة بصرية متكاملة للشعار: الترس الأسود، النخلة الخضراء، الجذع العسلي المائل للأصفر، وعبارة "رمز التميز في زمن التعدد".

3. **لوحة تحكم كاملة للإدارة (Admin Dashboard):**
   - متاحة عبر المسار: `/#/admin` (وعبر القائمة الجانبية وتذييل الصفحة).
   - إضافة وحذف وتعديل الأقسام الرئيسية والفرعية.
   - إضافة وتعديل وحذف المنتجات ورفع مواصفاتها وتفاصيلها.
   - حفظ فوري للبيانات وإحصائيات مباشرة لعدد الأقسام والمنتجات.

4. **بنية تحتية سريعة ومحمية (Firebase Hosting):**
   - استضافة سحابية فائقة السرعة مع CDN عالمي وشهادة أمان SSL/HTTPS مجانية.
   - إعدادات مضادة للكاش القديم (`Cache-Control: no-cache, no-store, must-revalidate`) تضمن ظهور أي تعديل جديد فوراً للعميل.

---

## 🚀 كيفية تشغيل المشروع وتحديثه

### 1. التشغيل المحلي للتطوير:
```bash
# تثبيت الحزم
flutter pub get

# تشغيل الموقع محلياً على المتصفح
flutter run -d chrome
```

### 2. بناء ونشر أي تعديل جديد للعميل:
عند قيامك بأي تعديل وترغب في أن يراه العميل فوراً على الرابط المباشر:
```bash
# بناء نسخة الويب
flutter build web --no-tree-shake-icons

# الرفع المباشر إلى Firebase Hosting
firebase deploy --only hosting
```

---

## 📁 هيكلية المشروع (Architecture)

```text
lib/
├── core/
│   ├── constants/       # الألوان، النصوص، ومسارات الوسائط (AppColors, AppStrings, AppAssets)
│   └── theme/           # السمة العامة للموقع والخطوط العربية (Cairo)
├── data/
│   ├── models/          # نماذج البيانات (Category, Product)
│   └── services/        # خدمة إدارة الكتالوج ولوحة التحكم (CatalogService)
└── presentation/
    ├── screens/         # الشاشات (Home, Category, ProductDetails, About, Contact, Admin)
    └── widgets/         # المكونات التفاعلية (InteractiveHeroLogo, GlassCategoryCard, Navbar, Footer)
```

---

## 🛠️ التقنيات المستخدمة
- **Flutter Web (3.x)** & **Dart**
- **Firebase Hosting**
- **Google Fonts (Cairo Arabic Typography)**
- **SharedPreferences** للتخزين المحلي المستمر
