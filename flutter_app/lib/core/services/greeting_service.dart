import 'dart:math';

/// نموذج يمثل بطاقة عبارة ترحيبية ذكية
class GreetingItem {
  final String title;
  final String subtitle;
  final String category;

  const GreetingItem({
    required this.title,
    required this.subtitle,
    required this.category,
  });
}

/// محرك ذكي للعبارات الترحيبية السياقية والتفاعلية
/// يتكيف تلقائياً مع:
/// 1. التوقيت (الفجر، الصباح، الظهيرة والعصر، المساء، الليل)
/// 2. أيام الأسبوع (الجمعة المباركة، السبت وبداية الأسبوع، ختام الأسبوع)
/// 3. إنجاز المهام والعادات (إنجاز استثنائي، مهام متبقية بحاجة لتشجيع، سلاسل الاستمرارية)
class GreetingService {
  GreetingService._();

  /// بنك العبارات الترحيبية الشامل
  static final List<GreetingItem> _fajrGreetings = [
    const GreetingItem(
      title: 'صباح الفجر والسكينة',
      subtitle: 'استفتح يومك بنية طيبة وطاقة متجددة 🌅',
      category: 'fajr',
    ),
    const GreetingItem(
      title: 'فجر يوم مشرق',
      subtitle: 'البدايات الهادئة تصنع إنجازات عظيمة لا تُنسى ✨',
      category: 'fajr',
    ),
    const GreetingItem(
      title: 'نسائم الفجر العطرة',
      subtitle: 'خطواتك الباكرة سر تفوقك وصفاء ذهنك اليوم 🕊️',
      category: 'fajr',
    ),
    const GreetingItem(
      title: 'صباح النقاء والبدايات',
      subtitle: 'يومك يبدأ بنور وبركة، اصنع منه يوماً جميلاً ☕',
      category: 'fajr',
    ),
    const GreetingItem(
      title: 'بداية مباركة وموفقة',
      subtitle: 'مع بزوغ الفجر تتجدد الأحلام وتولد العزائم 🌿',
      category: 'fajr',
    ),
  ];

  static final List<GreetingItem> _morningGreetings = [
    const GreetingItem(
      title: 'صباح الخير والنشاط',
      subtitle: 'يوم جديد وفرص عظيمة بانتظارك، انطلق بحماس ☀️',
      category: 'morning',
    ),
    const GreetingItem(
      title: 'صباح الإنجاز والهمة',
      subtitle: 'اجعل اليوم خطوة حقيقية تقربك من أحلامك الكبيرة 🎯',
      category: 'morning',
    ),
    const GreetingItem(
      title: 'صباح التفاؤل والأمل',
      subtitle: 'طاقتك الإيجابية اليوم هي مفتاح كل إنجاز رائع 🚀',
      category: 'morning',
    ),
    const GreetingItem(
      title: 'صباح مشرق وواعد',
      subtitle: 'كل خطوة صغيرة تصنع فرقاً حقيقياً في حياتك 🌱',
      category: 'morning',
    ),
    const GreetingItem(
      title: 'أهلاً بك هذا الصباح',
      subtitle: 'ركّز على أولوياتك، وابدأ يومك بثقة وتفاؤل ☕',
      category: 'morning',
    ),
    const GreetingItem(
      title: 'صباح العزيمة الصادقة',
      subtitle: 'يوم رائع بانتظارك، ثق بقدرتك وتوكل على الله 💫',
      category: 'morning',
    ),
    const GreetingItem(
      title: 'صباح التوفيق والبركة',
      subtitle: 'استقبل ساعات الصباح بشغف وعطاء مستمر 🌸',
      category: 'morning',
    ),
    const GreetingItem(
      title: 'صباح الهمة العالية',
      subtitle: 'اصنع من تفاصيل يومك الصغير مجداً حقيقياً ⚡',
      category: 'morning',
    ),
  ];

  static final List<GreetingItem> _afternoonGreetings = [
    const GreetingItem(
      title: 'طاب يومك بكل خير',
      subtitle: 'واصل بنفس الحماس، خطواتك تقربك من خط النهاية ⚡',
      category: 'afternoon',
    ),
    const GreetingItem(
      title: 'مساء الخير والبركة',
      subtitle: 'نصف اليوم مضى، والنصف الأفضل بانتظار إنجازك 🌟',
      category: 'afternoon',
    ),
    const GreetingItem(
      title: 'يومك مكلل بالنجاح',
      subtitle: 'استمر في التقدم، جهدك الآن يصنع فارق المساء 🌿',
      category: 'afternoon',
    ),
    const GreetingItem(
      title: 'عزيمة لا تهدأ',
      subtitle: 'دقائق من التركيز تصنع إنجازاً يدوم طويلاً 🎯',
      category: 'afternoon',
    ),
    const GreetingItem(
      title: 'تحية طيبة مفعمة بالأمل',
      subtitle: 'خذ نفساً عميقاً، وأكمل ما بدأت بروح متجددة 💫',
      category: 'afternoon',
    ),
    const GreetingItem(
      title: 'طاب سعيك وبارك الله في جهدك',
      subtitle: 'كل مجهود تبذله يقربك خطوة نحو طموحاتك 🏆',
      category: 'afternoon',
    ),
  ];

  static final List<GreetingItem> _sunsetGreetings = [
    const GreetingItem(
      title: 'مساء الخير والنقاء',
      subtitle: 'كل خطوة قطعتها اليوم هي فخر لك ورصيد لغدك 🌄',
      category: 'sunset',
    ),
    const GreetingItem(
      title: 'مساء الهدوء والسكينة',
      subtitle: 'لحظات الغروب بداية راحة وتأمل مستحق 🌿',
      category: 'sunset',
    ),
    const GreetingItem(
      title: 'أمسية سعيدة وموفقة',
      subtitle: 'حصاد اليوم يُبنى لحظة بلحظة، طاب مساؤك 💜',
      category: 'sunset',
    ),
    const GreetingItem(
      title: 'مساء الإنجازات',
      subtitle: 'أمسية جميلة للاحتفاء بما أنجزته والتخطيط للغد ✨',
      category: 'sunset',
    ),
    const GreetingItem(
      title: 'مساء السلام الداخلي',
      subtitle: 'دع ضغوط اليوم خلفك واستمتع بجمال هذه اللحظة 🌌',
      category: 'sunset',
    ),
    const GreetingItem(
      title: 'طابت أمسيتك بالخير',
      subtitle: 'شمس اليوم تغرب حاملة معها ثمار سعيك الدؤوب 🌅',
      category: 'sunset',
    ),
  ];

  static final List<GreetingItem> _nightGreetings = [
    const GreetingItem(
      title: 'ليلتك هادئة وجميلة',
      subtitle: 'راجع إنجازاتك اليومية واشحن طاقتك لغدٍ أجمل 🌙',
      category: 'night',
    ),
    const GreetingItem(
      title: 'مساء السكون والراحة',
      subtitle: 'يوم انتهى بفخر وعمل، وغدٌ يبدأ بأمل جديد ⭐',
      category: 'night',
    ),
    const GreetingItem(
      title: 'طابت ليلتك بالسلام',
      subtitle: 'راحة الليل الهادئة هي وقود نجاح الصباح الباكر 💤',
      category: 'night',
    ),
    const GreetingItem(
      title: 'أحلام سعيدة ومحققة',
      subtitle: 'أغمض عينيك ببال مطمئن، لقد قدمت ما بوسعك 🌌',
      category: 'night',
    ),
    const GreetingItem(
      title: 'سكون الليل الملهم',
      subtitle: 'لحظات صفاء لترتيب الأفكار والامتنان لكل النعم 🕯️',
      category: 'night',
    ),
    const GreetingItem(
      title: 'ختام يوم مبارك',
      subtitle: 'استرح جيداً واستعد ليوم قادم مليء بالفرص 🌠',
      category: 'night',
    ),
  ];

  static final List<GreetingItem> _fridayGreetings = [
    const GreetingItem(
      title: 'جمعة مباركة وطيبة',
      subtitle: 'تقبل الله طاعاتكم وغمر يومكم بالسكينة والبركة 🕊️',
      category: 'friday',
    ),
    const GreetingItem(
      title: 'طابت جمعتكم بالنور',
      subtitle: 'ساعة إجابة ونفحات إيمانية تملأ قلبك وسعيك ✨',
      category: 'friday',
    ),
    const GreetingItem(
      title: 'نور وسكينة الجمعة',
      subtitle: 'عطّر يومك بالصلاة على النبي وسورة الكهف 🌿',
      category: 'friday',
    ),
    const GreetingItem(
      title: 'جمعة هادئة ومباركة',
      subtitle: 'استثمر بركة هذا اليوم في شحن طاقتك وتجديد نواياك 🤍',
      category: 'friday',
    ),
    const GreetingItem(
      title: 'يوم البركة والصفاء',
      subtitle: 'جعل الله جمعتك نوراً وأيامك كلها توفيقاً وبشائر 🌸',
      category: 'friday',
    ),
  ];

  static final List<GreetingItem> _saturdayGreetings = [
    const GreetingItem(
      title: 'بداية أسبوع ملهمة',
      subtitle: 'خطط بذكاء واجعل هذا الأسبوع انطلاقة لإنجازاتك 🚀',
      category: 'saturday',
    ),
    const GreetingItem(
      title: 'أسبوع جديد وبشائر خير',
      subtitle: 'كل بداية جديدة تحمل معها فرصاً استثنائية 🎯',
      category: 'saturday',
    ),
    const GreetingItem(
      title: 'انطلاقة واثقة',
      subtitle: 'رتب أولوياتك وابدأ بأهم ما لديك بخطوات ثابتة 📋',
      category: 'saturday',
    ),
    const GreetingItem(
      title: 'همة أسبوعية متجددة',
      subtitle: 'أسبوعك بيدك، اصنع منه قصة نجاح جديدة ومشرقة ✨',
      category: 'saturday',
    ),
  ];

  static final List<GreetingItem> _highAchievementGreetings = [
    const GreetingItem(
      title: 'أداء استثنائي اليوم!',
      subtitle: 'أكملت معظم مهامك بتفوق، يومك كان مليئاً بالانتصارات 🏆',
      category: 'achievement',
    ),
    const GreetingItem(
      title: 'بطل الإنجاز والهمة',
      subtitle: 'الانضباط يصنع المعجزات، فخورون بما حققته اليوم 🌟',
      category: 'achievement',
    ),
    const GreetingItem(
      title: 'قمة التميز والتألق',
      subtitle: 'كل خطوة خطوتها صنعت فارقاً حقيقياً، استمر في التقدم 👑',
      category: 'achievement',
    ),
    const GreetingItem(
      title: 'إنجاز يرفع الرأس',
      subtitle: 'خطتك تحققت بعزيمتك، استمتع بشعور الفوز والراحة 💫',
      category: 'achievement',
    ),
  ];

  static final List<GreetingItem> _pendingTaskGreetings = [
    const GreetingItem(
      title: 'ما زال في اليوم متسع',
      subtitle: 'خطوة بخطوة وستصل للهدف، ابدأ بالأسهل الآن 🎯',
      category: 'tasks',
    ),
    const GreetingItem(
      title: 'كل خطوة تقربك',
      subtitle: 'ركّز على مهمة واحدة وأنجزها بكل هدوء وإتقان ⚡',
      category: 'tasks',
    ),
    const GreetingItem(
      title: 'همتك تصنع الفارق',
      subtitle: 'لا تؤجل شغفك، دقيقة واحدة تكفي للبدء والانطلاق 🚀',
      category: 'tasks',
    ),
  ];

  static final List<GreetingItem> _habitStreakGreetings = [
    const GreetingItem(
      title: 'سلسلة نجاح مستمرة',
      subtitle: 'عاداتك الصغيرة تصنع فارقاً استثنائياً في مستقبلك 🔥',
      category: 'habits',
    ),
    const GreetingItem(
      title: 'انضباط يومي مذهل!',
      subtitle: 'الاستمرارية هي سر النجاح، واصل البناء يوماً بعد يوم 🌟',
      category: 'habits',
    ),
    const GreetingItem(
      title: 'عاداتك تبني مستقبلك',
      subtitle: 'كل يوم تلتزم فيه بعاداتك يقربك خطوة من حلمك الكبير 🌿',
      category: 'habits',
    ),
  ];

  /// يُرجع عبارة ترحيبية ذكية ومناسبة تماماً للحظة الحالية
  static GreetingItem getGreeting({
    String userName = '',
    int completedTasks = 0,
    int totalTasks = 0,
    int habitsDone = 0,
    int totalHabits = 0,
    DateTime? dateTime,
    int? manualIndex,
  }) {
    final now = dateTime ?? DateTime.now();
    final hour = now.hour;
    final weekday = now.weekday; // 1 = Monday, 5 = Friday, 6 = Saturday, 7 = Sunday

    final List<GreetingItem> pool = [];

    // 1. فحص يوم الجمعة
    final isFriday = (weekday == DateTime.friday);
    if (isFriday) {
      pool.addAll(_fridayGreetings);
    }

    // 2. فحص يوم السبت (بداية الأسبوع)
    final isSaturday = (weekday == DateTime.saturday);
    if (isSaturday && hour < 14) {
      pool.addAll(_saturdayGreetings);
    }

    // 3. فحص مستوى الإنجاز في المهام والعادات
    final totalItems = totalTasks + totalHabits;
    final completedItems = completedTasks + habitsDone;
    final double completionRate = totalItems > 0 ? (completedItems / totalItems) : 0.0;

    if (completionRate >= 0.75 && totalItems > 0) {
      pool.addAll(_highAchievementGreetings);
    } else if (habitsDone >= 3 && habitsDone == totalHabits && totalHabits > 0) {
      pool.addAll(_habitStreakGreetings);
    } else if (totalTasks > 0 && completedTasks == 0 && hour >= 13 && hour <= 19) {
      pool.addAll(_pendingTaskGreetings);
    }

    // 4. تقسيم التوقيت الفلكي واليومي
    if (hour >= 4 && hour < 7) {
      // الفجر والصباح الباكر
      pool.addAll(_fajrGreetings);
    } else if (hour >= 7 && hour < 12) {
      // الصباح المشرق
      pool.addAll(_morningGreetings);
    } else if (hour >= 12 && hour < 16) {
      // الظهيرة
      pool.addAll(_afternoonGreetings);
    } else if (hour >= 16 && hour < 20) {
      // الغروب والمساء الباكر
      pool.addAll(_sunsetGreetings);
    } else {
      // الليل والمساء المتأخر (20:00 - 03:59)
      pool.addAll(_nightGreetings);
    }

    // الاحتياط في حال كانت القائمة فارغة لأي سبب
    if (pool.isEmpty) {
      pool.addAll(_sunsetGreetings);
    }

    // اختيار عنصر بناءً على الترتيب أو العشوائية المتوازنة
    final Random random = Random(now.minute ~/ 10 + now.hour * 6 + now.day * 100);
    final selectedIndex = manualIndex != null
        ? (manualIndex % pool.length)
        : random.nextInt(pool.length);
    final item = pool[selectedIndex];

    // إضافة اسم المستخدم بأسلوب عربي أنيق إذا كان متاحاً وفي سياق مناسب
    final cleanName = userName.trim();
    if (cleanName.isNotEmpty &&
        cleanName != 'مستخدم' &&
        cleanName != 'مستخدم دوّنلي' &&
        cleanName != 'دَوْلي') {
      // صياغة اللقب الترحيبي مع الاسم إذا لم يكن مضافاً
      if (item.category == 'morning' ||
          item.category == 'afternoon' ||
          item.category == 'sunset' ||
          item.category == 'fajr') {
        return GreetingItem(
          title: '${item.title} يا $cleanName',
          subtitle: item.subtitle,
          category: item.category,
        );
      }
    }

    return item;
  }
}
