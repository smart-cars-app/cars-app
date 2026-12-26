/// Database-shaped JSON seed tables mimicking real backend/SQL/Supabase rows.
///
/// Every model hydrates from these exact JSON maps via `Model.fromJson(...)`,
/// so replacing this mock layer with a live database or REST API requires
/// zero UI or model changes.
abstract final class MockDatabase {
  static const String demoUserPhone = '0554321987';
  static const String demoUserEmail = 'demo@nokhba-cars.sa';
  static const String demoUserPassword = '123456';

  /// 18 sequential watermark-free 360° studio frames (every 20°) of the exact
  /// same luxury showroom vehicle for realistic, flicker-free 360° rotation.
  static const List<String> _sedanShowroom360 = [
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-1.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-3.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-5.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-7.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-9.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-11.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-13.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-15.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-17.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-19.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-21.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-23.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-25.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-27.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-29.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-31.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-33.jpeg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-35.jpeg?w=800',
  ];

  /// 18 sequential watermark-free 360° frames (every 20°) of the exact same
  /// 4x4 SUV for realistic full-orbit rotation.
  static const List<String> _suvShowroom360 = [
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-1.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-3.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-5.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-7.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-9.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-11.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-13.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-15.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-17.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-19.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-21.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-23.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-25.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-27.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-29.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-31.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-33.jpg?w=800',
    'https://scaleflex.cloudimg.io/v7/demo/suv-orange-car-360/orange-35.jpg?w=800',
  ];

  static const List<String> _sedanGallery360 = _sedanShowroom360;
  static const List<String> _luxuryGallery360 = _sedanShowroom360;
  static const List<String> _suvGallery360 = _suvShowroom360;

  /// Table: `users`
  static const List<Map<String, dynamic>> usersTable = [
    {
      'id': 'usr-sa-1001',
      'name': 'عبدالله العتيبي',
      'phone': demoUserPhone,
      'email': demoUserEmail,
      'password': demoUserPassword,
      'is_guest': false,
    },
    {
      'id': 'usr-sa-1002',
      'name': 'سارة القحطاني',
      'phone': '0501122334',
      'email': 'sara@nokhba-cars.sa',
      'password': demoUserPassword,
      'is_guest': false,
    },
  ];

  /// Table: `user_favorites`
  static const List<Map<String, dynamic>> favoritesTable = [
    {
      'user_id': 'usr-sa-1001',
      'car_id': 'car-toyota-camry-2026',
    },
    {
      'user_id': 'usr-sa-1001',
      'car_id': 'car-lexus-es350-2026',
    },
  ];

  /// Table: `brands`
  static const List<Map<String, dynamic>> brandsTable = [
    {
      'id': 'toyota',
      'name': 'تويوتا',
      'english_name': 'Toyota',
      'logo_url': 'https://logo.clearbit.com/toyota.com',
    },
    {
      'id': 'hyundai',
      'name': 'هيونداي',
      'english_name': 'Hyundai',
      'logo_url': 'https://logo.clearbit.com/hyundai.com',
    },
    {
      'id': 'lexus',
      'name': 'لكزس',
      'english_name': 'Lexus',
      'logo_url': 'https://logo.clearbit.com/lexus.com',
    },
    {
      'id': 'mercedes',
      'name': 'مرسيدس',
      'english_name': 'Mercedes-Benz',
      'logo_url': 'https://logo.clearbit.com/mercedes-benz.com',
    },
    {
      'id': 'ford',
      'name': 'فورد',
      'english_name': 'Ford',
      'logo_url': 'https://logo.clearbit.com/ford.com',
    },
    {
      'id': 'kia',
      'name': 'كيا',
      'english_name': 'Kia',
      'logo_url': 'https://logo.clearbit.com/kia.com',
    },
    {
      'id': 'nissan',
      'name': 'نيسان',
      'english_name': 'Nissan',
      'logo_url': 'https://logo.clearbit.com/nissanusa.com',
    },
    {
      'id': 'gmc',
      'name': 'جي إم سي',
      'english_name': 'GMC',
      'logo_url': 'https://logo.clearbit.com/gmc.com',
    },
  ];

  /// Table: `cars`
  static const List<Map<String, dynamic>> carsTable = [
    {
      'id': 'car-toyota-camry-2026',
      'name': 'تويوتا كامري GLE هايبرد',
      'brand_id': 'toyota',
      'brand_name': 'تويوتا',
      'model_year': 2026,
      'price_sar': 129500.0,
      'fuel_type': 'هايبرد',
      'transmission': 'أوتوماتيك E-CVT',
      'engine': '2.5 لتر 4 سلندر هايبرد - 226 حصان',
      'mileage': 0,
      'condition': 'جديدة',
      'main_image':
          'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?auto=format&fit=crop&w=1200&q=80',
      'images_360': _sedanGallery360,
      'features': [
        'فتحة سقف كهربائية',
        'شاشة لمس 12.3 بوصة تدعم Apple CarPlay',
        'كاميرا خلفية وحساسات أمامية وخلفية',
        'مثبت سرعة راداري ونظام البقاء في المسار',
        'دخول ذكي وتشغيل عن بُعد',
        'شاحن لاسلكي وتكييف أوتوماتيكي مزدوج',
      ],
      'description':
          'تويوتا كامري 2026 هايبرد بمواصفات سعودية، تجمع بين الاعتمادية الفائقة والاقتصاد الممتاز في استهلاك الوقود (27.7 كم/لتر) مع ضمان الوكيل لمدة 3 سنوات أو 100,000 كم وضمان بطارية الهجين 8 سنوات.',
      'is_latest': true,
    },
    {
      'id': 'car-hyundai-elantra-2026',
      'name': 'هيونداي النترا سمارت',
      'brand_id': 'hyundai',
      'brand_name': 'هيونداي',
      'model_year': 2026,
      'price_sar': 91800.0,
      'fuel_type': 'بنزين',
      'transmission': 'أوتوماتيك 6 سرعات',
      'engine': '2.0 لتر 4 سلندر - 159 حصان',
      'mileage': 0,
      'condition': 'جديدة',
      'main_image':
          'https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=1200&q=80',
      'images_360': _sedanGallery360,
      'features': [
        'إضاءة أمامية LED نهارية وعالية',
        'تشغيل بالبصمة ودخول ذكي',
        'شاشة وسطية 10.25 بوصة مع Android Auto وCarPlay',
        'مكيف خلفي وفتحة سقف',
        'نظام مراقبة ضغط الإطارات وحساسات ركن',
        'جنوط ألمنيوم مقاس 17 بوصة',
      ],
      'description':
          'هيونداي النترا 2026 فئة سمارت بتصميم عصري جريء ومقصورة واسعة مريحة للاستخدام اليومي داخل المدن والسفر، مشمولة بضمان 5 سنوات أو 100,000 كم وخيارات تمويل ميسّرة بدون دفعة أولى.',
      'is_latest': true,
    },
    {
      'id': 'car-lexus-es350-2026',
      'name': 'لكزس ES 350 فئة DD',
      'brand_id': 'lexus',
      'brand_name': 'لكزس',
      'model_year': 2026,
      'price_sar': 248000.0,
      'fuel_type': 'بنزين',
      'transmission': 'أوتوماتيك 8 سرعات',
      'engine': '3.5 لتر V6 - 302 حصان',
      'mileage': 0,
      'condition': 'جديدة',
      'main_image':
          'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=1200&q=80',
      'images_360': _luxuryGallery360,
      'features': [
        'مقاعد جلد طبيعي فاخر مع تبريد وتدفئة',
        'نظام صوتي Mark Levinson بـ 17 سماعة',
        'كاميرات محيطية 360 درجة',
        'ستارة خلفية كهربائية وسقف بانورامي',
        'حزمة لكزس للأمان المتقدم ونقطة عمياء',
        'شاشة عرض على الزجاج الأمامي (Head-Up Display)',
      ],
      'description':
          'لكزس ES 350 موديل 2026 عنوان الفخامة والهدوء على الطرق السعودية، بمحرك V6 سلس وعزل صوتي استثنائي، مع باقة صيانة وضمان الوكيل المعتمد في المملكة.',
      'is_latest': true,
    },
    {
      'id': 'car-mercedes-c200-2026',
      'name': 'مرسيدس C200 AMG Line',
      'brand_id': 'mercedes',
      'brand_name': 'مرسيدس',
      'model_year': 2026,
      'price_sar': 295000.0,
      'fuel_type': 'بنزين',
      'transmission': 'أوتوماتيك 9G-TRONIC',
      'engine': '1.5 لتر تيربو EQ Boost - 204 حصان',
      'mileage': 0,
      'condition': 'جديدة',
      'main_image':
          'https://scaleflex.cloudimg.io/v7/demo/360-car/iris-1.jpeg?w=800',
      'images_360': _luxuryGallery360,
      'features': [
        'باقة AMG الرياضية الداخلية والخارجية',
        'شاشة MBUX طولية 11.9 بوصة وإضاءة محيطية 64 لوناً',
        'سقف بانورامي زجاجي كامل',
        'نظام الركن الذاتي وكاميرات 360 درجة',
        'مقاعد رياضية بذاكرة وحفظ وضعيات',
        'نظام صوتي Burmester ثلاثي الأبعاد',
      ],
      'description':
          'مرسيدس-بنز C200 AMG Line 2026 بمواصفات خليجية، تجمع بين الأداء الألماني الرياضي وتقنيات المقصورة الفاخرة المستوحاة من الفئة S مع ضمان ممتد وخيارات تمويل مرنة.',
      'is_latest': true,
    },
    {
      'id': 'car-ford-taurus-2026',
      'name': 'فورد تورس تيتانيوم',
      'brand_id': 'ford',
      'brand_name': 'فورد',
      'model_year': 2026,
      'price_sar': 154900.0,
      'fuel_type': 'بنزين',
      'transmission': 'أوتوماتيك 8 سرعات',
      'engine': '2.0 لتر إيكوبوست تيربو - 232 حصان',
      'mileage': 0,
      'condition': 'جديدة',
      'main_image':
          'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=1200&q=80',
      'images_360': _sedanGallery360,
      'features': [
        'سقف بانورامي مزدوج اللوحات',
        'شاشة ترفيه عملاقة 13.2 بوصة وعداد رقمي 8 بوصات',
        'مقاعد جلدية بتبريد وتعديل كهربائي',
        'نظام Co-Pilot360 لتفادي التصادم والنقطة العمياء',
        'تشغيل عن بُعد ومكيف أوتوماتيكي قوي للأجواء الحارة',
        'جنوط رياضية مقاس 19 بوصة',
      ],
      'description':
          'فورد تورس تيتانيوم 2026 سيدان عائلية رحبة ومحبوبة في السوق السعودي، توفر ثباتاً عالياً على الطرق السريعة ومقصورة فسيحة بتقنيات حديثة.',
      'is_latest': true,
    },
    {
      'id': 'car-kia-k5-2026',
      'name': 'كيا K5 فل كامل GT-Line',
      'brand_id': 'kia',
      'brand_name': 'كيا',
      'model_year': 2026,
      'price_sar': 118500.0,
      'fuel_type': 'بنزين',
      'transmission': 'أوتوماتيك 8 سرعات',
      'engine': '2.5 لتر 4 سلندر GDI - 194 حصان',
      'mileage': 0,
      'condition': 'جديدة',
      'main_image':
          'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80',
      'images_360': _sedanGallery360,
      'features': [
        'شاشة بانورامية منحنية مزدوجة',
        'كاميرا النقطة العمياء على شاشة العدادات',
        'سقف بانورامي ومقاعد جلدية رياضية',
        'نظام صوتي BOSE بـ 12 سماعة',
        'تبريد وتسخين المقاعد الأمامية',
        'إضاءة أمامية وخلفية LED بتصميم رياضي',
      ],
      'description':
          'كيا K5 2026 GT-Line بتصميم فاستباك جذاب وتجهيزات تقنية شاملة، خيار مثالي للشباب والعائلات الباحثين عن الأناقة والسعر التنافسي.',
      'is_latest': false,
    },
    {
      'id': 'car-gmc-yukon-2026',
      'name': 'جي إم سي يوكن دينالي',
      'brand_id': 'gmc',
      'brand_name': 'جي إم سي',
      'model_year': 2026,
      'price_sar': 389000.0,
      'fuel_type': 'بنزين',
      'transmission': 'أوتوماتيك 10 سرعات',
      'engine': '6.2 لتر V8 - 420 حصان',
      'mileage': 0,
      'condition': 'جديدة',
      'main_image':
          'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=1200&q=80',
      'images_360': _suvGallery360,
      'features': [
        'دفع رباعي ذكي ونظام تعليق هوائي متكيف',
        'مقاعد صف أول وثانٍ جلدية فاخرة بمساج وتبريد',
        'شاشتان خلفيتان للترفيه 12.6 بوصة',
        'نظام صوتي BOSE Performance بـ 18 سماعة',
        'دعاسات جانبية كهربائية وشنطة كهربائية ذكية',
        'كاميرات محيطية عالية الدقة مع رؤية للمقطورة',
      ],
      'description':
          'جي إم سي يوكن دينالي 2026 الفاخرة للعائلة السعودية، حضور مهيب على الطريق وقوة محرك V8 الجبارة مع أقصى درجات الراحة في السفر الطويل.',
      'is_latest': true,
    },
    {
      'id': 'car-nissan-patrol-2026',
      'name': 'نيسان باترول بلاتينيوم توين تيربو',
      'brand_id': 'nissan',
      'brand_name': 'نيسان',
      'model_year': 2026,
      'price_sar': 345000.0,
      'fuel_type': 'بنزين',
      'transmission': 'أوتوماتيك 9 سرعات',
      'engine': '3.5 لتر V6 توين تيربو - 425 حصان',
      'mileage': 0,
      'condition': 'جديدة',
      'main_image':
          'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=1200&q=80',
      'images_360': _suvGallery360,
      'features': [
        'نظام ProPILOT للقيادة المساعدة',
        'تبريد مقاعد بتقنية الاستشعار الحيوي للأجواء الحارة',
        'شاشة مزدوجة 28.6 بوصة ونظام صوتي Klipsch',
        'وضعيات قيادة متعددة للرمال والصخور والطرق السريعة',
        'نظام تعليق هوائي إلكتروني متطور',
        'ثلاجة وسطية واسعة وسقف بانورامي',
      ],
      'description':
          'الجيل الجديد من نيسان باترول بلاتينيوم 2026 بطل الدروب، يجمع بين الأداء الأسطوري في البر والفخامة المطلقة في المدينة بضمان الوكيل المعتمد.',
      'is_latest': true,
    },
    {
      'id': 'car-toyota-lc-diesel-2025',
      'name': 'تويوتا لاندكروزر GXR ديزل',
      'brand_id': 'toyota',
      'brand_name': 'تويوتا',
      'model_year': 2025,
      'price_sar': 318000.0,
      'fuel_type': 'ديزل',
      'transmission': 'أوتوماتيك 10 سرعات',
      'engine': '3.3 لتر V6 توين تيربو ديزل - 302 حصان',
      'mileage': 14500,
      'condition': 'مستعملة',
      'main_image':
          'https://images.unsplash.com/photo-1606664515524-ed2f786a0bd6?auto=format&fit=crop&w=1200&q=80',
      'images_360': _suvGallery360,
      'features': [
        'دبل ثقيل وخفيف مع دفلوك خلفي ووسطي',
        'ثلاجة وسطية وتكييف رباعي المناطق',
        'كاميرا خلفية وحساسات شاملة',
        'شاشة 12.3 بوصة وملاحة مدمجة',
        'فحص شامل معتمد (بدي وكالة بالكامل)',
        'ضمان ممتد سارٍ لدى الوكيل',
      ],
      'description':
          'تويوتا لاندكروزر GXR ديزل 2025 مستعملة بحالة الوكالة وممشى قليل 14,500 كم فقط، مفحوصة بالكامل مع تقرير صيانة منتظم في الوكالة وعزم دوران قوي واقتصادي.',
      'is_latest': false,
    },
    {
      'id': 'car-mercedes-eqe-2025',
      'name': 'مرسيدس EQE 350 الكهربائية',
      'brand_id': 'mercedes',
      'brand_name': 'مرسيدس',
      'model_year': 2025,
      'price_sar': 365000.0,
      'fuel_type': 'كهرباء',
      'transmission': 'أوتوماتيك كهربائي أحادي السرعة',
      'engine': 'محرك كهربائي بالكامل - مدى 610 كم',
      'mileage': 6200,
      'condition': 'مستعملة',
      'main_image':
          'https://images.unsplash.com/photo-1605559424843-9e4c228bf1c2?auto=format&fit=crop&w=1200&q=80',
      'images_360': _luxuryGallery360,
      'features': [
        'شحن سريع من 10% إلى 80% خلال 32 دقيقة',
        'شاحن منزلي مجاني معتمد مع السيارة',
        'نظام تعليق هوائي AIRMATIC وتوجيه خلفي',
        'سقف بانورامي ومقصورة رقمية فائقة الهدوء',
        'باقة مساعدة القيادة المتقدمة',
        'ضمان بطارية 10 سنوات أو 250,000 كم',
      ],
      'description':
          'مرسيدس EQE 350 الكهربائية 2025 مستعملة معتمدة بممشى 6,200 كم فقط، تجربة قيادة صامتة وفائقة الفخامة بمدى طويل يناسب التنقل اليومي داخل المدن الكبرى.',
      'is_latest': false,
    },
  ];

  /// Table: `banners`
  static const List<Map<String, dynamic>> bannersTable = [
    {
      'id': 'banner-zero-down',
      'title': 'عروض التمويل بدون دفعة أولى',
      'subtitle':
          'قسط سيارتك الجديدة حتى 60 شهراً بهامش ربح تنافسي وموافقة فورية',
      'badge_text': 'عرض حصري',
      'image_url':
          'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?auto=format&fit=crop&w=1400&q=80',
      'cta_text': 'احسب تمويلك الآن',
      'target_car_id': 'car-toyota-camry-2026',
    },
    {
      'id': 'banner-2026-arrivals',
      'title': 'وصول موديلات 2026 الجديدة كلياً',
      'subtitle': 'اكتشف أحدث إصدارات تويوتا كامري ونيسان باترول وجي إم سي يوكن',
      'badge_text': 'جديد 2026',
      'image_url':
          'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=1400&q=80',
      'cta_text': 'تصفح الموديلات',
      'target_car_id': 'car-nissan-patrol-2026',
    },
    {
      'id': 'banner-luxury-offers',
      'title': 'عروض النخبة على السيارات الفاخرة',
      'subtitle': 'لكزس ومرسيدس مع صيانة مجانية وتأمين شامل للسنة الأولى',
      'badge_text': 'فئة النخبة',
      'image_url':
          'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=1400&q=80',
      'cta_text': 'استكشف العروض',
      'target_car_id': 'car-lexus-es350-2026',
    },
    {
      'id': 'banner-certified-used',
      'title': 'سيارات مستعملة معتمدة بضمان شامل',
      'subtitle': 'فحص فني شامل لأكثر من 150 نقطة مع تقارير صيانة الوكالة',
      'badge_text': 'معتمدة ومضمونة',
      'image_url':
          'https://images.unsplash.com/photo-1606664515524-ed2f786a0bd6?auto=format&fit=crop&w=1400&q=80',
      'cta_text': 'شاهد المتاح',
      'target_car_id': 'car-toyota-lc-diesel-2025',
    },
  ];

  /// Table: `financing_partners`
  static const List<Map<String, dynamic>> partnersTable = [
    {
      'id': 'alrajhi',
      'name': 'مصرف الراجحي',
      'short_name': 'الراجحي',
      'logo_url': 'https://logo.clearbit.com/alrajhibank.com.sa',
      'min_apr_percent': 2.49,
      'max_tenure_months': 60,
      'tagline': 'تمويل تأجيري متوافق مع الشريعة بموافقة رقمية سريعة',
    },
    {
      'id': 'snb',
      'name': 'البنك الأهلي السعودي',
      'short_name': 'الأهلي SNB',
      'logo_url': 'https://logo.clearbit.com/alahli.com',
      'min_apr_percent': 2.59,
      'max_tenure_months': 60,
      'tagline': 'خيارات مرنة للدفعة الأولى والأخيرة مع تأمين شامل',
    },
    {
      'id': 'riyadbank',
      'name': 'بنك الرياض',
      'short_name': 'بنك الرياض',
      'logo_url': 'https://logo.clearbit.com/riyadbank.com',
      'min_apr_percent': 2.65,
      'max_tenure_months': 60,
      'tagline': 'عروض خاصة لمحولي الرواتب وبدون رسوم إدارية',
    },
    {
      'id': 'bankalbilad',
      'name': 'بنك البلاد',
      'short_name': 'بنك البلاد',
      'logo_url': 'https://logo.clearbit.com/bankalbilad.com',
      'min_apr_percent': 2.75,
      'max_tenure_months': 60,
      'tagline': 'تمويل سيارات ميسّر بإجراءات إلكترونية بالكامل',
    },
    {
      'id': 'aljuf',
      'name': 'شركة عبد اللطيف جميل للتمويل',
      'short_name': 'عبد اللطيف جميل',
      'logo_url': 'https://logo.clearbit.com/aljfinance.com',
      'min_apr_percent': 2.95,
      'max_tenure_months': 60,
      'tagline': 'تغطية لجميع مناطق المملكة وخطط سداد مرنة',
    },
    {
      'id': 'alyusr',
      'name': 'شركة اليسر للإجارة والتمويل',
      'short_name': 'اليسر',
      'logo_url': 'https://logo.clearbit.com/alyusr.com.sa',
      'min_apr_percent': 3.10,
      'max_tenure_months': 60,
      'tagline': 'موافقة فورية لعملاء القطاع الحكومي والخاص بدون تحويل راتب',
    },
  ];

  /// Table: `notifications`
  static const List<Map<String, dynamic>> notificationsTable = [
    {
      'id': 'notif-1',
      'title': 'وصول تويوتا كامري 2026 هايبرد الجديدة',
      'body':
          'أصبحت تويوتا كامري 2026 فئة GLE هايبرد متوفرة الآن في صالة العرض بسعر يبدأ من 129,500 ر.س مع إمكانية الحجز الفوري.',
      'timestamp': '2026-12-24T01:15:00.000',
      'is_read': false,
      'type': 'new_arrival',
      'related_car_id': 'car-toyota-camry-2026',
    },
    {
      'id': 'notif-2',
      'title': 'عرض تمويل 0% دفعة أولى مع مصرف الراجحي',
      'body':
          'استفد من عرض التمويل التأجيري بدون دفعة أولى وبدون رسوم إدارية على مختارات موديلات 2026 حتى نهاية الشهر.',
      'timestamp': '2026-12-23T18:30:00.000',
      'is_read': false,
      'type': 'financing_offer',
      'related_car_id': 'car-hyundai-elantra-2026',
    },
    {
      'id': 'notif-3',
      'title': 'تحديث حالة طلب التمويل الخاص بك',
      'body':
          'تم استلام طلب التمويل لسيارة لكزس ES 350 2026 وجارٍ مراجعته مع شريك التمويل. سنشعرك فور صدور الموافقة.',
      'timestamp': '2026-12-22T14:10:00.000',
      'is_read': false,
      'type': 'order_update',
      'related_car_id': 'car-lexus-es350-2026',
    },
    {
      'id': 'notif-4',
      'title': 'وصول نيسان باترول 2026 بلاتينيوم توين تيربو',
      'body':
          'شاهد نيسان باترول 2026 بتفاصيلها الكاملة عبر العرض التفاعلي 360 درجة واحجز تجربة قيادة في فرع الرياض.',
      'timestamp': '2026-12-21T11:00:00.000',
      'is_read': true,
      'type': 'new_arrival',
      'related_car_id': 'car-nissan-patrol-2026',
    },
    {
      'id': 'notif-5',
      'title': 'خصم خاص على فورد تورس 2026 تيتانيوم',
      'body':
          'وفّر حتى 6,000 ر.س عند الشراء النقدي لسيارة فورد تورس 2026 مع باقة عازل حراري وحماية واجهة مجاناً.',
      'timestamp': '2026-12-19T16:45:00.000',
      'is_read': true,
      'type': 'price_drop',
      'related_car_id': 'car-ford-taurus-2026',
    },
  ];

  /// Table: `orders`
  static const List<Map<String, dynamic>> ordersTable = [
    {
      'id': 'ORD-2026-8412',
      'car_id': 'car-lexus-es350-2026',
      'car_name': 'لكزس ES 350 فئة DD 2026',
      'car_image':
          'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=1200&q=80',
      'type': 'financing',
      'status': 'under_review',
      'created_at': '2026-12-22T13:20:00.000',
      'total_price_sar': 248000.0,
      'partner_name': 'مصرف الراجحي',
      'down_payment_sar': 24800.0,
      'months': 60,
      'monthly_installment_sar': 3985.0,
      'notes': 'طلب تمويل مع تحويل راتب - فرع الرياض طريق خريص',
    },
    {
      'id': 'ORD-2026-8205',
      'car_id': 'car-ford-taurus-2026',
      'car_name': 'فورد تورس تيتانيوم 2026',
      'car_image':
          'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=1200&q=80',
      'type': 'financing',
      'status': 'confirmed',
      'created_at': '2026-12-20T09:15:00.000',
      'total_price_sar': 154900.0,
      'partner_name': 'البنك الأهلي السعودي',
      'down_payment_sar': 15490.0,
      'months': 60,
      'monthly_installment_sar': 2595.0,
      'notes': 'تمت الموافقة المبدئية - جاهز لتوقيع العقد الإلكتروني',
    },
    {
      'id': 'ORD-2026-7930',
      'car_id': 'car-toyota-camry-2026',
      'car_name': 'تويوتا كامري GLE هايبرد 2026',
      'car_image':
          'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?auto=format&fit=crop&w=1200&q=80',
      'type': 'booking',
      'status': 'confirmed',
      'created_at': '2026-12-18T10:45:00.000',
      'total_price_sar': 129500.0,
      'partner_name': null,
      'down_payment_sar': null,
      'months': null,
      'monthly_installment_sar': null,
      'notes': 'حجز اللون الأبيض اللؤلؤي - موعد المعاينة يوم الخميس الساعة 5 مساءً',
    },
    {
      'id': 'ORD-2026-6504',
      'car_id': 'car-hyundai-elantra-2026',
      'car_name': 'هيونداي النترا سمارت 2026',
      'car_image':
          'https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=1200&q=80',
      'type': 'booking',
      'status': 'completed',
      'created_at': '2026-11-28T17:15:00.000',
      'total_price_sar': 91800.0,
      'partner_name': null,
      'down_payment_sar': null,
      'months': null,
      'monthly_installment_sar': null,
      'notes': 'تم استلام المركبة وإصدار اللوحات والاستمارة بنجاح',
    },
  ];
}
