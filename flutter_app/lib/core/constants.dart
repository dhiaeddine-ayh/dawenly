import 'package:flutter/material.dart';

class AppColors {
  // ---- أسطح التطبيق الحالمة (Lavender & Soft Violet Dream) ----
  static const Color paper = Color(0xFFEDE5FA);
  static const Color paperDeep = Color(0xFFE2D4F7);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceRaised = Color(0xFFFFFFFF);

  // ---- الحبر والخطوط (Deep Charcoal Violet & Slate) ----
  static const Color ink = Color(0xFF22153F);
  static const Color inkMuted = Color(0xFF6B5D87);
  static const Color inkFaint = Color(0xFF9E91B8);
  static const Color hairline = Color(0xFFEADFF7);
  static const Color hairlineStrong = Color(0xFFD6C5F0);

  // ---- البراند: بنفسجي ملكي ناعم (Dreamy Royal Purple) ----
  static const Color brand = Color(0xFF6A26CD);
  static const Color brandDeep = Color(0xFF4C159A);
  static const Color brandTint = Color(0xFFB58CF7);
  static const Color brandWash = Color(0xFFF1E9FD);
  static const Color brandSubtle = Color(0xFFF8F4FE);

  // ---- الألوان المضيئة والنجوم (Star & Golden Accents) ----
  static const Color accent = Color(0xFFFFB800);
  static const Color accentLight = Color(0xFFFFF8E5);
  static const Color starYellow = Color(0xFFFFC107);
  static const Color gold = Color(0xFFFFB800);
  static const Color coin = Color(0xFFFFB800);

  // ---- بطاقة الاقتباس الليلي (Dark Night Twilight Card) ----
  static const Color nightCard = Color(0xFF241445);
  static const Color nightCardEnd = Color(0xFF160B2E);

  // ---- العوالم الأربعة المتناغمة مع الهوية الجديدة ----
  // الصحة (وردي بنفسجي ناعم / Soft Berry Rose)
  static const Color health = Color(0xFFE05688);
  static const Color healthDeep = Color(0xFFB83264);
  static const Color healthTint = Color(0xFFF8CFDE);
  static const Color healthWash = Color(0xFFFDF0F5);

  // العادات (بنفسجي ملكي / Royal Violet)
  static const Color habits = Color(0xFF6A26CD);
  static const Color habitsDeep = Color(0xFF4C159A);
  static const Color habitsTint = Color(0xFFD4BEFA);
  static const Color habitsWash = Color(0xFFF1E9FD);

  // الأهداف (أزرق نيلي ليلي / Deep Indigo Night)
  static const Color goals = Color(0xFF4F46E5);
  static const Color goalsDeep = Color(0xFF3730A3);
  static const Color goalsTint = Color(0xFFC7D2FE);
  static const Color goalsWash = Color(0xFFEEF2FF);

  // الفلوس (عسلي ذهبي / Warm Amber & Gold)
  static const Color finances = Color(0xFFD97706);
  static const Color financesDeep = Color(0xFFB45309);
  static const Color financesTint = Color(0xFFFDE68A);
  static const Color financesWash = Color(0xFFFFFBEB);

  // الحالات
  static const Color success = Color(0xFF6A26CD);
  static const Color warning = Color(0xFFFFB800);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerDeep = Color(0xFFB91C1C);

  // الأفكار والمشاكل
  static const Color ideas = Color(0xFF7C3AED);
  static const Color ideasDeep = Color(0xFF5B21B6);
  static const Color ideasTint = Color(0xFFDDD6FE);
  static const Color ideasWash = Color(0xFFF5F3FF);

  static const Color problems = Color(0xFFDB2777);
  static const Color problemsDeep = Color(0xFF9D174D);
  static const Color problemsTint = Color(0xFFFBCFE8);
  static const Color problemsWash = Color(0xFFFDF2F8);

  static const Color onAccent = Color(0xFFFFFFFF);

  // Aliases for compatibility with existing tab widgets
  static const Color bgLight = paper;
  static const Color cardLight = surfaceCard;
  static const Color cardAltLight = paperDeep;
  static const Color borderLight = hairline;
  static const Color textPrimaryLight = ink;
  static const Color textSecondaryLight = inkMuted;
  static const Color brandLight = brandWash;
  static const Color brandDark = brandDeep;
  static const Color bgDark = Color(0xFF160E2A);
  static const Color cardDark = Color(0xFF22173E);
  static const Color borderDark = Color(0xFF342657);
  static const Color textPrimaryDark = Color(0xFFF3EEFD);
  static const Color textSecondaryDark = Color(0xFFAFA2C7);
}

class AppRadii {
  static const double sm = 16.0;
  static const double md = 26.0;
  static const double lg = 32.0;
  static const double xl = 42.0;
  static const double pill = 999.0;
}

class AppShadows {
  static const BoxShadow sm = BoxShadow(
    color: Color(0x124E1985),
    blurRadius: 12,
    offset: Offset(0, 4),
  );

  static const BoxShadow md = BoxShadow(
    color: Color(0x1A4E1985),
    blurRadius: 24,
    offset: Offset(0, 8),
  );

  static const BoxShadow lg = BoxShadow(
    color: Color(0x244E1985),
    blurRadius: 36,
    offset: Offset(0, 14),
  );

  static const BoxShadow glow = BoxShadow(
    color: Color(0x386A26CD),
    blurRadius: 20,
    offset: Offset(0, 4),
  );

  static const BoxShadow voiceFab = BoxShadow(
    color: Color(0x406A26CD),
    blurRadius: 24,
    offset: Offset(0, 8),
  );

  static const BoxShadow toolsFab = BoxShadow(
    color: Color(0x204E1985),
    blurRadius: 20,
    offset: Offset(0, 6),
  );
}

class AppConstants {
  static const String appName = 'دوّنلي';
  static const String appTagline = 'احكِ لي يومك وأنا أرتّبه';
  static const String defaultServerUrl = 'http://10.0.2.2:3000';
  static const String defaultLocalUrl = 'http://localhost:3000';

  // Category Icons for Finances
  static const Map<String, String> catIcons = {
    'أكل': '🍔',
    'مواصلات': '🚌',
    'فواتير': '🧾',
    'صحة': '💊',
    'تسوق': '🛍️',
    'ترفيه': '🎮',
    'بيت': '🏠',
    'شغل': '💼',
    'تعليم': '📚',
    'أخرى': '📦',
  };

  // Health Category Icons
  static const Map<String, String> healthIcons = {
    'تمرين': '🏃',
    'دواء': '💊',
    'أكل': '🍽️',
    'عرض': '🤒',
    'نوم': '😴',
    'نفسية': '🧠',
    'ملاحظة': '📝',
  };

  // Days of week (Arabic letter)
  static const List<String> dayLetters = ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س'];
}
