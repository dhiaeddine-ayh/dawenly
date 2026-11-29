import 'package:flutter/material.dart';

/// =========================================================================
/// مكتبة مسارات وأشكال التصميم المخصصة (Dawenly Vector Shapes & Claymorphic Painters)
/// مرسومة برمجياً 100% بلغة دارت عبر متجهات Canvas و CustomPainter
/// =========================================================================


class AchievementCardPainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;
  final Color shadowColor;
  final bool isDark;

  const AchievementCardPainter({
    this.fillColor = const Color(0xFFFAF7FE),
    this.borderColor = Colors.white,
    this.shadowColor = const Color(0x3540167F),
    this.isDark = false,
  });

  static Path buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    path.moveTo(w * 0.9967, h * 0.3070);
    path.quadraticBezierTo(w * 0.9967, h * 0.3070, w * 0.9754, h * 0.2018);
    path.quadraticBezierTo(w * 0.9541, h * 0.0965, w * 0.9041, h * 0.0482);
    path.quadraticBezierTo(w * 0.8541, h * 0.0000, w * 0.8008, h * 0.0132);
    path.quadraticBezierTo(w * 0.7475, h * 0.0263, w * 0.6410, h * 0.1316);
    path.quadraticBezierTo(w * 0.5344, h * 0.2368, w * 0.3648, h * 0.1864);
    path.quadraticBezierTo(w * 0.1951, h * 0.1360, w * 0.1238, h * 0.2390);
    path.quadraticBezierTo(w * 0.0525, h * 0.3421, w * 0.0311, h * 0.4145);
    path.quadraticBezierTo(w * 0.0098, h * 0.4868, w * 0.0049, h * 0.5636);
    path.quadraticBezierTo(w * 0.0000, h * 0.6404, w * 0.0172, h * 0.7281);
    path.quadraticBezierTo(w * 0.0344, h * 0.8158, w * 0.0689, h * 0.8575);
    path.quadraticBezierTo(w * 0.1033, h * 0.8991, w * 0.1984, h * 0.8904);
    path.quadraticBezierTo(w * 0.2934, h * 0.8816, w * 0.4385, h * 0.9386);
    path.quadraticBezierTo(w * 0.5836, h * 0.9956, w * 0.7074, h * 0.9803);
    path.quadraticBezierTo(w * 0.8311, h * 0.9649, w * 0.8689, h * 0.9254);
    path.quadraticBezierTo(w * 0.9066, h * 0.8860, w * 0.9344, h * 0.8048);
    path.quadraticBezierTo(w * 0.9623, h * 0.7237, w * 0.9795, h * 0.5154);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size);

    if (isDark) {
      // 1. الظل الداكن الليلي العميق
      final shadowPaint = Paint()
        ..color = const Color(0x55120524)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawPath(path.shift(const Offset(0, 8)), shadowPaint);

      // 2. السطح المتدرج الداكن الليلي
      final fillPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF241042),
            Color(0xFF180A2E),
            Color(0xFF120524),
          ],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      // 3. خط الحافة المتوهج اللطيف (Translucent Violet Rim)
      final borderPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x66B57CFF),
            Color(0x228B4AE0),
            Color(0x446B2DC0),
          ],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      canvas.drawPath(path, borderPaint);
    } else {
      // 1. الظل البنفسجي الكلايمورفيك الناعم
      final shadowPaint = Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawPath(path.shift(const Offset(0, 9)), shadowPaint);

      // 2. السطح المتدرج فائق النعومة (Porcelain Clay)
      final fillPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFAF6FE),
            Color(0xFFF2EAFE),
          ],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      // 3. خط الحافة العلوي الناعم المتلألئ
      final borderPaint = Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AchievementCardClipper extends CustomClipper<Path> {
  const AchievementCardClipper();

  @override
  Path getClip(Size size) => AchievementCardPainter.buildPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================



/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================

class PebbleShapePainter extends CustomPainter {
  final int pebbleType; // 0: Tadwin, 1: Habits, 2: Goals, 3: Money
  final Color fillColor;
  final Color borderColor;
  final Color shadowColor;

  const PebbleShapePainter({
    required this.pebbleType,
    this.fillColor = Colors.white,
    this.borderColor = Colors.white,
    this.shadowColor = const Color(0x303E1478),
  });

  Path buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    if (pebbleType == 0) {
      // تدوين (Tadwin)
      path.moveTo(w * 0.7429, h * 0.0403);
      path.quadraticBezierTo(w * 0.7429, h * 0.0403, w * 0.6821, h * 0.0202);
      path.quadraticBezierTo(w * 0.6214, h * 0.0000, w * 0.5607, h * 0.0040);
      path.quadraticBezierTo(w * 0.5000, h * 0.0081, w * 0.4214, h * 0.0403);
      path.quadraticBezierTo(w * 0.3429, h * 0.0726, w * 0.2250, h * 0.1734);
      path.quadraticBezierTo(w * 0.1071, h * 0.2742, w * 0.0643, h * 0.3548);
      path.quadraticBezierTo(w * 0.0214, h * 0.4355, w * 0.0107, h * 0.5282);
      path.quadraticBezierTo(w * 0.0000, h * 0.6210, w * 0.0143, h * 0.6855);
      path.quadraticBezierTo(w * 0.0286, h * 0.7500, w * 0.0714, h * 0.8145);
      path.quadraticBezierTo(w * 0.1143, h * 0.8790, w * 0.1964, h * 0.9274);
      path.quadraticBezierTo(w * 0.2786, h * 0.9758, w * 0.3786, h * 0.9839);
      path.quadraticBezierTo(w * 0.4786, h * 0.9919, w * 0.6214, h * 0.9556);
      path.quadraticBezierTo(w * 0.7643, h * 0.9194, w * 0.8357, h * 0.8669);
      path.quadraticBezierTo(w * 0.9071, h * 0.8145, w * 0.9500, h * 0.7177);
      path.quadraticBezierTo(w * 0.9929, h * 0.6210, w * 0.9893, h * 0.5202);
      path.quadraticBezierTo(w * 0.9857, h * 0.4194, w * 0.9321, h * 0.2944);
      path.quadraticBezierTo(w * 0.8786, h * 0.1694, w * 0.8107, h * 0.1048);
      path.close();
    } else if (pebbleType == 1) {
      // العادات (Habits)
      path.moveTo(w * 0.6950, h * 0.0385);
      path.quadraticBezierTo(w * 0.6950, h * 0.0385, w * 0.6348, h * 0.0192);
      path.quadraticBezierTo(w * 0.5745, h * 0.0000, w * 0.4291, h * 0.0192);
      path.quadraticBezierTo(w * 0.2837, h * 0.0385, w * 0.2305, h * 0.0654);
      path.quadraticBezierTo(w * 0.1773, h * 0.0923, w * 0.1099, h * 0.1654);
      path.quadraticBezierTo(w * 0.0426, h * 0.2385, w * 0.0213, h * 0.3038);
      path.quadraticBezierTo(w * 0.0000, h * 0.3692, w * 0.0106, h * 0.5115);
      path.quadraticBezierTo(w * 0.0213, h * 0.6538, w * 0.0638, h * 0.7500);
      path.quadraticBezierTo(w * 0.1064, h * 0.8462, w * 0.1596, h * 0.8962);
      path.quadraticBezierTo(w * 0.2128, h * 0.9462, w * 0.2801, h * 0.9692);
      path.quadraticBezierTo(w * 0.3475, h * 0.9923, w * 0.4787, h * 0.9769);
      path.quadraticBezierTo(w * 0.6099, h * 0.9615, w * 0.7128, h * 0.9154);
      path.quadraticBezierTo(w * 0.8156, h * 0.8692, w * 0.8794, h * 0.8038);
      path.quadraticBezierTo(w * 0.9433, h * 0.7385, w * 0.9681, h * 0.6731);
      path.quadraticBezierTo(w * 0.9929, h * 0.6077, w * 0.9787, h * 0.4923);
      path.quadraticBezierTo(w * 0.9645, h * 0.3769, w * 0.9078, h * 0.2769);
      path.quadraticBezierTo(w * 0.8511, h * 0.1769, w * 0.7730, h * 0.1077);
      path.close();
    } else if (pebbleType == 2) {
      // الأهداف (Goals)
      path.moveTo(w * 0.8333, h * 0.1210);
      path.quadraticBezierTo(w * 0.8333, h * 0.1210, w * 0.7500, h * 0.0726);
      path.quadraticBezierTo(w * 0.6667, h * 0.0242, w * 0.5764, h * 0.0121);
      path.quadraticBezierTo(w * 0.4861, h * 0.0000, w * 0.3889, h * 0.0242);
      path.quadraticBezierTo(w * 0.2917, h * 0.0484, w * 0.2222, h * 0.1008);
      path.quadraticBezierTo(w * 0.1528, h * 0.1532, w * 0.1042, h * 0.2298);
      path.quadraticBezierTo(w * 0.0556, h * 0.3065, w * 0.0278, h * 0.4194);
      path.quadraticBezierTo(w * 0.0000, h * 0.5323, w * 0.0139, h * 0.6411);
      path.quadraticBezierTo(w * 0.0278, h * 0.7500, w * 0.0590, h * 0.8065);
      path.quadraticBezierTo(w * 0.0903, h * 0.8629, w * 0.1667, h * 0.9153);
      path.quadraticBezierTo(w * 0.2431, h * 0.9677, w * 0.3542, h * 0.9798);
      path.quadraticBezierTo(w * 0.4653, h * 0.9919, w * 0.6007, h * 0.9637);
      path.quadraticBezierTo(w * 0.7361, h * 0.9355, w * 0.8125, h * 0.8871);
      path.quadraticBezierTo(w * 0.8889, h * 0.8387, w * 0.9306, h * 0.7621);
      path.quadraticBezierTo(w * 0.9722, h * 0.6855, w * 0.9826, h * 0.5887);
      path.quadraticBezierTo(w * 0.9931, h * 0.4919, w * 0.9757, h * 0.3992);
      path.quadraticBezierTo(w * 0.9583, h * 0.3065, w * 0.8958, h * 0.2137);
      path.close();
    } else {
      // الفلوس (Money)
      path.moveTo(w * 0.0654, h * 0.2240);
      path.quadraticBezierTo(w * 0.0654, h * 0.2240, w * 0.0359, h * 0.3000);
      path.quadraticBezierTo(w * 0.0065, h * 0.3760, w * 0.0065, h * 0.4840);
      path.quadraticBezierTo(w * 0.0065, h * 0.5920, w * 0.0458, h * 0.6920);
      path.quadraticBezierTo(w * 0.0850, h * 0.7920, w * 0.1667, h * 0.8720);
      path.quadraticBezierTo(w * 0.2484, h * 0.9520, w * 0.3137, h * 0.9720);
      path.quadraticBezierTo(w * 0.3791, h * 0.9920, w * 0.4902, h * 0.9920);
      path.quadraticBezierTo(w * 0.6013, h * 0.9920, w * 0.6732, h * 0.9720);
      path.quadraticBezierTo(w * 0.7451, h * 0.9520, w * 0.8170, h * 0.9040);
      path.quadraticBezierTo(w * 0.8889, h * 0.8560, w * 0.9314, h * 0.7720);
      path.quadraticBezierTo(w * 0.9739, h * 0.6880, w * 0.9804, h * 0.5760);
      path.quadraticBezierTo(w * 0.9869, h * 0.4640, w * 0.9673, h * 0.4040);
      path.quadraticBezierTo(w * 0.9477, h * 0.3440, w * 0.8824, h * 0.2480);
      path.quadraticBezierTo(w * 0.8170, h * 0.1520, w * 0.7549, h * 0.1040);
      path.quadraticBezierTo(w * 0.6928, h * 0.0560, w * 0.6078, h * 0.0280);
      path.quadraticBezierTo(w * 0.5229, h * 0.0000, w * 0.4281, h * 0.0080);
      path.quadraticBezierTo(w * 0.3333, h * 0.0160, w * 0.2680, h * 0.0480);
      path.quadraticBezierTo(w * 0.2026, h * 0.0800, w * 0.1340, h * 0.1520);
      path.close();
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size);

    // 1. الظل الخارجي
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawPath(path.shift(const Offset(0, 6)), shadowPaint);

    // 2. السطح الأبيض الكلايمورفيك
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFFAF6FE),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 3. خط الحافة الأبيض اللامع
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================



/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================

class AiCardPainter extends CustomPainter {
  final Color borderColor;
  final Color shadowColor;

  const AiCardPainter({
    this.borderColor = Colors.white,
    this.shadowColor = const Color(0x253B1278),
  });

  static Path buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    path.moveTo(w * 0.9984, h * 0.3675);
    path.quadraticBezierTo(w * 0.9984, h * 0.3675, w * 0.9847, h * 0.2393);
    path.quadraticBezierTo(w * 0.9711, h * 0.1111, w * 0.9437, h * 0.0598);
    path.quadraticBezierTo(w * 0.9164, h * 0.0085, w * 0.7500, h * 0.0085);
    path.quadraticBezierTo(w * 0.5836, h * 0.0085, w * 0.4670, h * 0.0940);
    path.quadraticBezierTo(w * 0.3505, h * 0.1795, w * 0.2146, h * 0.0940);
    path.quadraticBezierTo(w * 0.0788, h * 0.0085, w * 0.0482, h * 0.0983);
    path.quadraticBezierTo(w * 0.0177, h * 0.1880, w * 0.0088, h * 0.3718);
    path.quadraticBezierTo(w * 0.0000, h * 0.5556, w * 0.0153, h * 0.7137);
    path.quadraticBezierTo(w * 0.0305, h * 0.8718, w * 0.0571, h * 0.9231);
    path.quadraticBezierTo(w * 0.0836, h * 0.9744, w * 0.4887, h * 0.9829);
    path.quadraticBezierTo(w * 0.8939, h * 0.9915, w * 0.9357, h * 0.9060);
    path.quadraticBezierTo(w * 0.9775, h * 0.8205, w * 0.9879, h * 0.5940);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size);

    // 1. الظل البنفسجي
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawPath(path.shift(const Offset(0, 6)), shadowPaint);

    // 2. تدرج اللافندر الكلايمورفيك
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFEADBFC),
          Color(0xFFD6BEF5),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 3. خط الحافة الأبيض اللامع
    final borderPaint = Paint()
      ..color = borderColor.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================



/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================

class QuoteCardShapePainter extends CustomPainter {
  final Color shadowColor;

  const QuoteCardShapePainter({
    this.shadowColor = const Color(0x351B0B38),
  });

  static Path buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    path.moveTo(w * 0.0000, h * 0.5407);
    path.quadraticBezierTo(w * 0.0000, h * 0.5407, w * 0.0164, h * 0.6852);
    path.quadraticBezierTo(w * 0.0327, h * 0.8296, w * 0.0696, h * 0.8963);
    path.quadraticBezierTo(w * 0.1064, h * 0.9630, w * 0.2520, h * 0.9037);
    path.quadraticBezierTo(w * 0.3977, h * 0.8444, w * 0.5802, h * 0.9185);
    path.quadraticBezierTo(w * 0.7627, h * 0.9926, w * 0.8478, h * 0.9037);
    path.quadraticBezierTo(w * 0.9329, h * 0.8148, w * 0.9583, h * 0.7111);
    path.quadraticBezierTo(w * 0.9836, h * 0.6074, w * 0.9910, h * 0.4852);
    path.quadraticBezierTo(w * 0.9984, h * 0.3630, w * 0.9902, h * 0.2556);
    path.quadraticBezierTo(w * 0.9820, h * 0.1481, w * 0.9517, h * 0.0815);
    path.quadraticBezierTo(w * 0.9214, h * 0.0148, w * 0.8003, h * 0.0111);
    path.quadraticBezierTo(w * 0.6792, h * 0.0074, w * 0.5630, h * 0.0852);
    path.quadraticBezierTo(w * 0.4468, h * 0.1630, w * 0.3118, h * 0.0815);
    path.quadraticBezierTo(w * 0.1768, h * 0.0000, w * 0.1105, h * 0.0667);
    path.quadraticBezierTo(w * 0.0442, h * 0.1333, w * 0.0278, h * 0.2111);
    path.quadraticBezierTo(w * 0.0115, h * 0.2889, w * 0.0057, h * 0.4148);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size);

    // 1. الظل الليلي
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawPath(path.shift(const Offset(0, 8)), shadowPaint);

    // 2. التدرج الليلي الداكن
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF28134F),
          Color(0xFF1B0B38),
          Color(0xFF120626),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 3. الإطار المتوهج البنفسجي الأنيق (Glowing Specular Violet Rim)
    final rimPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x998D59E6),
          Color(0x336336A8),
          Color(0x664A1988),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(path, rimPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================



/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================

class QuoteCardClipper extends CustomClipper<Path> {
  const QuoteCardClipper();

  @override
  Path getClip(Size size) => QuoteCardShapePainter.buildPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// 5. رسام شريط التنقل السحابي المنحوت بدقة (Cloud Navigation Bar Path)

class CloudNavExactPainter extends CustomPainter {
  final Color shadowColor;

  const CloudNavExactPainter({
    this.shadowColor = const Color(0x283E1574),
  });

  static Path buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    path.moveTo(w * 0.0000, h * 0.5902);
    path.quadraticBezierTo(w * 0.0000, h * 0.5902, w * 0.0104, h * 0.7254);
    path.quadraticBezierTo(w * 0.0208, h * 0.8607, w * 0.0561, h * 0.9180);
    path.quadraticBezierTo(w * 0.0913, h * 0.9754, w * 0.3021, h * 0.9303);
    path.quadraticBezierTo(w * 0.5128, h * 0.8852, w * 0.7196, h * 0.9385);
    path.quadraticBezierTo(w * 0.9263, h * 0.9918, w * 0.9495, h * 0.9426);
    path.quadraticBezierTo(w * 0.9728, h * 0.8934, w * 0.9856, h * 0.7910);
    path.quadraticBezierTo(w * 0.9984, h * 0.6885, w * 0.9944, h * 0.5451);
    path.quadraticBezierTo(w * 0.9904, h * 0.4016, w * 0.9607, h * 0.2828);
    path.quadraticBezierTo(w * 0.9311, h * 0.1639, w * 0.8526, h * 0.2049);
    path.quadraticBezierTo(w * 0.7740, h * 0.2459, w * 0.7284, h * 0.1967);
    path.quadraticBezierTo(w * 0.6827, h * 0.1475, w * 0.6426, h * 0.2008);
    path.quadraticBezierTo(w * 0.6026, h * 0.2541, w * 0.5577, h * 0.1270);
    path.quadraticBezierTo(w * 0.5128, h * 0.0000, w * 0.4535, h * 0.1270);
    path.quadraticBezierTo(w * 0.3942, h * 0.2541, w * 0.3542, h * 0.1926);
    path.quadraticBezierTo(w * 0.3141, h * 0.1311, w * 0.2676, h * 0.1844);
    path.quadraticBezierTo(w * 0.2212, h * 0.2377, w * 0.1530, h * 0.2008);
    path.quadraticBezierTo(w * 0.0849, h * 0.1639, w * 0.0577, h * 0.2336);
    path.quadraticBezierTo(w * 0.0304, h * 0.3033, w * 0.0152, h * 0.4467);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size);

    // 1. الظل السحابي
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawPath(path.shift(const Offset(0, 5)), shadowPaint);

    // 2. السطح الأبيض الكلايمورفيك
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFFAF7FE),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 3. خط الحافة العلوي
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================



/// =========================================================================
/// 7. رسام وقاطع كروت العوالم الأربعة السائلة العضوية (Liquid World Cards)
/// =========================================================================

class WorldCardShapePainter extends CustomPainter {
  final int worldType; // 0: health, 1: habits, 2: goals, 3: finances
  final Color washColor;
  final Color shadowColor;

  const WorldCardShapePainter({
    required this.worldType,
    required this.washColor,
    this.shadowColor = const Color(0x223A126E),
  });

  static Path buildPath(Size size, int worldType) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    if (worldType == 0) {
      // الصحة (Health) - مسار سائل انسيابي ومريح مع تموج علوي وسفلي متناغم
      path.moveTo(w * 0.12, h * 0.05);
      path.cubicTo(w * 0.35, h * 0.01, w * 0.68, h * 0.07, w * 0.88, h * 0.03);
      path.cubicTo(w * 0.99, h * 0.02, w * 0.99, h * 0.25, w * 0.98, h * 0.55);
      path.cubicTo(w * 0.99, h * 0.82, w * 0.94, h * 0.98, w * 0.78, h * 0.98);
      path.cubicTo(w * 0.55, h * 0.96, w * 0.32, h * 0.99, w * 0.15, h * 0.97);
      path.cubicTo(w * 0.03, h * 0.95, w * 0.01, h * 0.75, w * 0.02, h * 0.48);
      path.cubicTo(w * 0.02, h * 0.20, w * 0.04, h * 0.09, w * 0.12, h * 0.05);
      path.close();
    } else if (worldType == 1) {
      // العادات (Habits) - موجة سائلة حيوية متدفقة
      path.moveTo(w * 0.15, h * 0.04);
      path.cubicTo(w * 0.42, h * 0.09, w * 0.70, h * 0.02, w * 0.88, h * 0.06);
      path.cubicTo(w * 0.99, h * 0.12, w * 0.99, h * 0.42, w * 0.98, h * 0.70);
      path.cubicTo(w * 0.97, h * 0.88, w * 0.88, h * 0.98, w * 0.68, h * 0.97);
      path.cubicTo(w * 0.45, h * 0.99, w * 0.25, h * 0.95, w * 0.12, h * 0.93);
      path.cubicTo(w * 0.02, h * 0.86, w * 0.01, h * 0.55, w * 0.02, h * 0.32);
      path.cubicTo(w * 0.03, h * 0.12, w * 0.06, h * 0.02, w * 0.15, h * 0.04);
      path.close();
    } else if (worldType == 2) {
      // الأهداف (Goals) - تموج سائل قطبي ملهم
      path.moveTo(w * 0.12, h * 0.05);
      path.cubicTo(w * 0.38, h * 0.01, w * 0.66, h * 0.06, w * 0.88, h * 0.03);
      path.cubicTo(w * 0.99, h * 0.05, w * 0.99, h * 0.34, w * 0.98, h * 0.58);
      path.cubicTo(w * 0.99, h * 0.82, w * 0.94, h * 0.98, w * 0.76, h * 0.97);
      path.cubicTo(w * 0.50, h * 0.99, w * 0.28, h * 0.94, w * 0.14, h * 0.97);
      path.cubicTo(w * 0.03, h * 0.97, w * 0.01, h * 0.72, w * 0.02, h * 0.45);
      path.cubicTo(w * 0.02, h * 0.22, w * 0.04, h * 0.08, w * 0.12, h * 0.05);
      path.close();
    } else {
      // الفلوس (Finances) - قطرة سائلة بلورية لولبية
      path.moveTo(w * 0.16, h * 0.04);
      path.cubicTo(w * 0.46, h * 0.01, w * 0.72, h * 0.09, w * 0.88, h * 0.04);
      path.cubicTo(w * 0.99, h * 0.07, w * 0.98, h * 0.36, w * 0.98, h * 0.64);
      path.cubicTo(w * 0.99, h * 0.86, w * 0.90, h * 0.98, w * 0.72, h * 0.98);
      path.cubicTo(w * 0.46, h * 0.96, w * 0.25, h * 0.99, w * 0.12, h * 0.95);
      path.cubicTo(w * 0.03, h * 0.90, w * 0.01, h * 0.62, w * 0.02, h * 0.36);
      path.cubicTo(w * 0.02, h * 0.15, w * 0.05, h * 0.04, w * 0.16, h * 0.04);
      path.close();
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size, worldType);

    // 1. ظل ناعم محيطي
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.save();
    canvas.translate(0, 5);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // 2. تدرج كلايمورفيكي عضوي ناعم يحاكي السيولة
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(Colors.white, washColor, 0.20)!,
          Color.lerp(Colors.white, washColor, 0.45)!,
          Color.lerp(const Color(0xFFF3EDF7), washColor, 0.65)!,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, fillPaint);

    // 3. لمعان مائي علوي أنيق
    final innerHighlightPath = Path();
    final w = size.width;
    final h = size.height;
    innerHighlightPath.moveTo(w * 0.18, h * 0.08);
    innerHighlightPath.cubicTo(w * 0.35, h * 0.04, w * 0.65, h * 0.09, w * 0.82, h * 0.06);
    innerHighlightPath.cubicTo(w * 0.72, h * 0.16, w * 0.30, h * 0.15, w * 0.18, h * 0.08);
    innerHighlightPath.close();

    final highlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.70),
          Colors.white.withOpacity(0.05),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(innerHighlightPath, highlightPaint);

    // 4. إطار ناعم متدرج بانعكاس زجاجي
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.95),
          washColor.withOpacity(0.45),
          Colors.white.withOpacity(0.35),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant WorldCardShapePainter oldDelegate) =>
      oldDelegate.worldType != worldType ||
      oldDelegate.washColor != washColor ||
      oldDelegate.shadowColor != shadowColor;
}

class WorldCardClipper extends CustomClipper<Path> {
  final int worldType;

  const WorldCardClipper({required this.worldType});

  @override
  Path getClip(Size size) {
    return WorldCardShapePainter.buildPath(size, worldType);
  }

  @override
  bool shouldReclip(covariant WorldCardClipper oldClipper) =>
      oldClipper.worldType != worldType;
}

/// =========================================================================
/// 8. رسام وقاطع كارت مهام الرياضة بالمتجهات الدقيقة (Muscle Flex Task Shape)
/// مستوحى من شكل العضلات المفتولة للرياضيين والجيم 100%
/// =========================================================================

class MuscleTaskShapePainter extends CustomPainter {
  final bool isDone;
  final Color? customFill;

  const MuscleTaskShapePainter({
    this.isDone = false,
    this.customFill,
  });

  static Path buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    path.moveTo(w * 0.2152, h * 0.0013);
    path.quadraticBezierTo(w * 0.2152, h * 0.0013, w * 0.1817, h * 0.0199);
    path.quadraticBezierTo(w * 0.1482, h * 0.0385, w * 0.1255, h * 0.1037);
    path.quadraticBezierTo(w * 0.1027, h * 0.1689, w * 0.0804, h * 0.2400);
    path.quadraticBezierTo(w * 0.0581, h * 0.3112, w * 0.0371, h * 0.3862);
    path.quadraticBezierTo(w * 0.0161, h * 0.4612, w * 0.0110, h * 0.5547);
    path.quadraticBezierTo(w * 0.0059, h * 0.6481, w * 0.0119, h * 0.7334);
    path.quadraticBezierTo(w * 0.0180, h * 0.8187, w * 0.0483, h * 0.8572);
    path.quadraticBezierTo(w * 0.0787, h * 0.8957, w * 0.1101, h * 0.9273);
    path.quadraticBezierTo(w * 0.1416, h * 0.9589, w * 0.1758, h * 0.9505);
    path.quadraticBezierTo(w * 0.2100, h * 0.9420, w * 0.2389, h * 0.9497);
    path.quadraticBezierTo(w * 0.2677, h * 0.9573, w * 0.3011, h * 0.9760);
    path.quadraticBezierTo(w * 0.3345, h * 0.9947, w * 0.3707, h * 0.9948);
    path.quadraticBezierTo(w * 0.4069, h * 0.9948, w * 0.4431, h * 0.9948);
    path.quadraticBezierTo(w * 0.4793, h * 0.9948, w * 0.5156, h * 0.9948);
    path.quadraticBezierTo(w * 0.5518, h * 0.9948, w * 0.5880, h * 0.9948);
    path.quadraticBezierTo(w * 0.6242, h * 0.9949, w * 0.6604, h * 0.9952);
    path.quadraticBezierTo(w * 0.6967, h * 0.9955, w * 0.7262, h * 0.9508);
    path.quadraticBezierTo(w * 0.7556, h * 0.9062, w * 0.7876, h * 0.9345);
    path.quadraticBezierTo(w * 0.8195, h * 0.9628, w * 0.8537, h * 0.9498);
    path.quadraticBezierTo(w * 0.8878, h * 0.9369, w * 0.9179, h * 0.8968);
    path.quadraticBezierTo(w * 0.9481, h * 0.8566, w * 0.9730, h * 0.8006);
    path.quadraticBezierTo(w * 0.9979, h * 0.7446, w * 0.9949, h * 0.6491);
    path.quadraticBezierTo(w * 0.9920, h * 0.5536, w * 0.9783, h * 0.4699);
    path.quadraticBezierTo(w * 0.9647, h * 0.3862, w * 0.9411, h * 0.3183);
    path.quadraticBezierTo(w * 0.9175, h * 0.2504, w * 0.8988, h * 0.1724);
    path.quadraticBezierTo(w * 0.8802, h * 0.0944, w * 0.8500, h * 0.0552);
    path.quadraticBezierTo(w * 0.8198, h * 0.0160, w * 0.7858, h * 0.0144);
    path.quadraticBezierTo(w * 0.7517, h * 0.0128, w * 0.7418, h * 0.0966);
    path.quadraticBezierTo(w * 0.7320, h * 0.1804, w * 0.7569, h * 0.2044);
    path.quadraticBezierTo(w * 0.7819, h * 0.2284, w * 0.8126, h * 0.2396);
    path.quadraticBezierTo(w * 0.8433, h * 0.2509, w * 0.8542, h * 0.3374);
    path.quadraticBezierTo(w * 0.8652, h * 0.4239, w * 0.8526, h * 0.4646);
    path.quadraticBezierTo(w * 0.8400, h * 0.5053, w * 0.8068, h * 0.5107);
    path.quadraticBezierTo(w * 0.7737, h * 0.5161, w * 0.7430, h * 0.4793);
    path.quadraticBezierTo(w * 0.7124, h * 0.4424, w * 0.6779, h * 0.4527);
    path.quadraticBezierTo(w * 0.6433, h * 0.4630, w * 0.6135, h * 0.4201);
    path.quadraticBezierTo(w * 0.5838, h * 0.3771, w * 0.5505, h * 0.3577);
    path.quadraticBezierTo(w * 0.5172, h * 0.3383, w * 0.4818, h * 0.3437);
    path.quadraticBezierTo(w * 0.4464, h * 0.3492, w * 0.4156, h * 0.3850);
    path.quadraticBezierTo(w * 0.3848, h * 0.4208, w * 0.3540, h * 0.4325);
    path.quadraticBezierTo(w * 0.3233, h * 0.4442, w * 0.2890, h * 0.4550);
    path.quadraticBezierTo(w * 0.2546, h * 0.4658, w * 0.2246, h * 0.4851);
    path.quadraticBezierTo(w * 0.1946, h * 0.5044, w * 0.1623, h * 0.5142);
    path.quadraticBezierTo(w * 0.1301, h * 0.5240, w * 0.1354, h * 0.4310);
    path.quadraticBezierTo(w * 0.1407, h * 0.3380, w * 0.1608, h * 0.2803);
    path.quadraticBezierTo(w * 0.1808, h * 0.2227, w * 0.2136, h * 0.2384);
    path.quadraticBezierTo(w * 0.2464, h * 0.2541, w * 0.2549, h * 0.1774);
    path.quadraticBezierTo(w * 0.2633, h * 0.1007, w * 0.2393, h * 0.0510);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size);

    // 1. الظل الساقط الناعم (Drop Shadow)
    final shadowPaint = Paint()
      ..color = const Color(0x45200647)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawPath(path.shift(const Offset(0, 7)), shadowPaint);

    // 2. تدرج السطح (كلايمورفيك بنفسجي ملكي فخم مستوحى من اللوحة)
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDone
            ? const [
                Color(0xCC48198C),
                Color(0xBB310E65),
              ]
            : const [
                Color(0xFF6B22C7),
                Color(0xFF501699),
                Color(0xFF380C75),
              ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 3. إطار الحواف المتوهج الأنيق (Luminous Specular Rim)
    final rimPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x80DAB8FF),
          Color(0x25B27AFF),
          Color(0x507A32E6),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(path, rimPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MuscleTaskClipper extends CustomClipper<Path> {
  const MuscleTaskClipper();

  @override
  Path getClip(Size size) => MuscleTaskShapePainter.buildPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// =========================================================================
/// 6. كارت شاشة الحاسوب المنحنية للمهام البرمجية والعمل والدراسة أونلاين
/// مرسوم بمتجهات برمجية خالصة 100% بنمط الكلايمورفيك الموحد للتطبيق
/// =========================================================================

class CurvedMonitorShapePainter extends CustomPainter {
  final bool isDone;
  final Color? customFill;

  const CurvedMonitorShapePainter({
    this.isDone = false,
    this.customFill,
  });

  /// مسار الإطار الخارجي للشاشة المنحنية
  static Path buildBezelPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    // الشاشة تأخذ الجزء العلوي بارتفاع 72% من الكارت
    path.moveTo(w * 0.04, h * 0.05);
    // القوس العلوي المنحني بانسيابية
    path.quadraticBezierTo(w * 0.50, h * 0.10, w * 0.96, h * 0.05);
    // الزاوية العلوية اليمنى
    path.quadraticBezierTo(w * 0.985, h * 0.065, w * 0.985, h * 0.12);
    // الحافة اليمنى
    path.lineTo(w * 0.985, h * 0.67);
    // الزاوية السفلية اليمنى
    path.quadraticBezierTo(w * 0.985, h * 0.725, w * 0.96, h * 0.74);
    // القوس السفلي المنحني موازياً للعلوي
    path.quadraticBezierTo(w * 0.50, h * 0.79, w * 0.04, h * 0.74);
    // الزاوية السفلية اليسرى
    path.quadraticBezierTo(w * 0.015, h * 0.725, w * 0.015, h * 0.67);
    // الحافة اليسرى
    path.lineTo(w * 0.015, h * 0.12);
    // إغلاق الزاوية
    path.quadraticBezierTo(w * 0.015, h * 0.065, w * 0.04, h * 0.05);
    path.close();

    return path;
  }

  /// مسار حامل الشاشة المعدني المنحني
  static Path buildStandPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    final cx = w * 0.50;
    // عمود الحامل (Neck)
    path.moveTo(cx - 7, h * 0.74);
    path.lineTo(cx + 7, h * 0.74);
    path.lineTo(cx + 9, h * 0.88);
    path.lineTo(cx - 9, h * 0.88);
    path.close();

    // قوس القاعدة المنحني (Curved Base Arc)
    path.moveTo(cx - 48, h * 0.96);
    path.quadraticBezierTo(cx, h * 0.88, cx + 48, h * 0.96);
    path.quadraticBezierTo(cx + 50, h * 0.98, cx + 46, h * 1.00);
    path.quadraticBezierTo(cx, h * 0.92, cx - 46, h * 1.00);
    path.quadraticBezierTo(cx - 50, h * 0.98, cx - 48, h * 0.96);
    path.close();

    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bezelPath = buildBezelPath(size);
    final standPath = buildStandPath(size);

    // 1. الظل الساقط الناعم للشاشة والحامل
    final shadowPaint = Paint()
      ..color = const Color(0x40200647)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawPath(bezelPath.shift(const Offset(0, 5)), shadowPaint);
    canvas.drawPath(standPath.shift(const Offset(0, 3)), shadowPaint);

    // 2. تلوين حامل الشاشة (تدرج معدني بنفسجي كلايمورفيك)
    final standPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF8B64CC),
          Color(0xFF552E99),
          Color(0xFF38146D),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(standPath, standPaint);

    // 3. تلوين إطار الشاشة (كلايمورفيك بنفسجي ملكي موحد مع التطبيق)
    final bezelPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDone
            ? const [
                Color(0xCC48198C),
                Color(0xBB310E65),
              ]
            : const [
                Color(0xFF6B22C7),
                Color(0xFF501699),
                Color(0xFF380C75),
              ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(bezelPath, bezelPaint);

    // 4. السطح الداخلي للشاشة (شاشة زجاجية داكنة غامرة)
    final innerScreenPath = Path();
    final w = size.width;
    final h = size.height;
    innerScreenPath.moveTo(w * 0.045, h * 0.08);
    innerScreenPath.quadraticBezierTo(w * 0.50, h * 0.13, w * 0.955, h * 0.08);
    innerScreenPath.lineTo(w * 0.97, h * 0.69);
    innerScreenPath.quadraticBezierTo(w * 0.50, h * 0.74, w * 0.03, h * 0.69);
    innerScreenPath.close();

    final innerScreenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDone
            ? const [
                Color(0x70180833),
                Color(0x80100424),
              ]
            : const [
                Color(0x55250B4E),
                Color(0x65160533),
              ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(innerScreenPath, innerScreenPaint);

    // 5. إطار الحواف المتوهج الأنيق (Specular Rim)
    final rimPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x80DAB8FF),
          Color(0x20B27AFF),
          Color(0x00000000),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawPath(bezelPath, rimPaint);
    canvas.drawPath(standPath, rimPaint);
  }

  @override
  bool shouldRepaint(covariant CurvedMonitorShapePainter oldDelegate) =>
      oldDelegate.isDone != isDone || oldDelegate.customFill != customFill;
}

/// =========================================================================
/// 7. كارت ورقة التدوين مع المشبك المعدني البرمجي (Vector Binder Clip)
/// مرسوم بمتجهات برمجية خالصة 100% بنمط الكلايمورفيك الموحد للتطبيق
/// =========================================================================

class NoteTaskShapePainter extends CustomPainter {
  final bool isDone;
  final Color? customFill;

  const NoteTaskShapePainter({
    this.isDone = false,
    this.customFill,
  });

  /// مسار ورقة التدوين
  static Path buildPaperPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    // ورقة مستديرة الحواف تبدأ أسفل مشبك التدوين
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.02, h * 0.10, w * 0.96, h * 0.88),
      const Radius.circular(14.0),
    );
    path.addRRect(rrect);
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paperPath = buildPaperPath(size);

    // 1. الظل الساقط الناعم للورقة
    final shadowPaint = Paint()
      ..color = const Color(0x40200647)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawPath(paperPath.shift(const Offset(0, 5)), shadowPaint);

    // 2. تلوين الورقة بتدرج كلايمورفيك بنفسجي ملكي موحد
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDone
            ? const [
                Color(0xCC48198C),
                Color(0xBB310E65),
              ]
            : const [
                Color(0xFF6B22C7),
                Color(0xFF501699),
                Color(0xFF380C75),
              ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(paperPath, fillPaint);

    // 3. إطار الحواف المتوهج الأنيق (Specular Rim) للورقة
    final rimPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x80DAB8FF),
          Color(0x20B27AFF),
          Color(0x00000000),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawPath(paperPath, rimPaint);

    // 4. رسم مشبك التدوين المعدني (Vector Binder Clip) برمجياً أعلى المنتصف
    final cx = w * 0.50;

    // أ) سلك المشبك المعدني العلوي (Chrome Wire Loop)
    final wirePath = Path();
    wirePath.moveTo(cx - 7, h * 0.12);
    wirePath.lineTo(cx - 7, h * 0.035);
    wirePath.quadraticBezierTo(cx - 7, 0, cx - 3, 0);
    wirePath.lineTo(cx + 3, 0);
    wirePath.quadraticBezierTo(cx + 7, 0, cx + 7, h * 0.035);
    wirePath.lineTo(cx + 7, h * 0.12);

    final wirePaint = Paint()
      ..color = const Color(0xFFE0D4F7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(wirePath, wirePaint);

    // ب) جسم المشبك الأسود / الداكن (Binder Clamp Base)
    final clampPath = Path();
    clampPath.moveTo(cx - 15, h * 0.19);
    clampPath.lineTo(cx + 15, h * 0.19);
    clampPath.lineTo(cx + 10, h * 0.09);
    clampPath.lineTo(cx - 10, h * 0.09);
    clampPath.close();

    final clampShadow = Paint()
      ..color = const Color(0x60000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(clampPath.shift(const Offset(0, 2)), clampShadow);

    final clampPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF321A52),
          Color(0xFF1B0930),
        ],
      ).createShader(Rect.fromLTWH(cx - 15, h * 0.09, 30, h * 0.10));
    canvas.drawPath(clampPath, clampPaint);

    // لمعان معدني على حافة المشبك
    final clampRim = Paint()
      ..color = const Color(0x90C8A8F5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(clampPath, clampRim);
  }

  @override
  bool shouldRepaint(covariant NoteTaskShapePainter oldDelegate) =>
      oldDelegate.isDone != isDone || oldDelegate.customFill != customFill;
}

/// =========================================================================
/// 8. كارت دمبلز الأثقال والحديد لمهام الرياضة والجيم (Realistic Dumbbell)
/// مرسوم بمتجهات برمجية خالصة 100% بأقراص الأوزان المعدنية ومحاور التثبيت
/// =========================================================================

class DumbbellTaskShapePainter extends CustomPainter {
  final bool isDone;
  final Color? customFill;

  const DumbbellTaskShapePainter({
    this.isDone = false,
    this.customFill,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. الظل الساقط الناعم للدمبلز بالكامل
    final shadowPaint = Paint()
      ..color = const Color(0x40200647)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    final fullBounds = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.02, h * 0.08, w * 0.96, h * 0.84),
      const Radius.circular(12.0),
    );
    canvas.drawRRect(fullBounds.shift(const Offset(0, 5)), shadowPaint);

    // 2. قضيب المقبض الأوسط (Center Bar Body) حيث تستقر المهمة
    final centerBarRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.065, h * 0.12, w * 0.870, h * 0.76),
      const Radius.circular(10.0),
    );

    final centerBarPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDone
            ? const [Color(0xCC48198C), Color(0xBB310E65)]
            : const [Color(0xFF6B22C7), Color(0xFF501699), Color(0xFF380C75)],
      ).createShader(Offset.zero & size);
    canvas.drawRRect(centerBarRect, centerBarPaint);

    // لمعان الحواف الأنيق لمقبض البار
    final rimPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x80DAB8FF),
          Color(0x20B27AFF),
          Color(0x00000000),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawRRect(centerBarRect, rimPaint);

    // خطوط مسننات قبضة الحديد الناعمة (Knurling Grip Lines)
    // نضعها كحلقات ناعمة فقط بجانب أطواق التثبيت مباشرة
    final knurlPaint = Paint()
      ..color = const Color(0x12FFFFFF)
      ..strokeWidth = 1.0;
    for (double gx = w * 0.080; gx <= w * 0.110; gx += 4.5) {
      canvas.drawLine(Offset(gx, h * 0.18), Offset(gx, h * 0.82), knurlPaint);
    }
    for (double gx = w * 0.890; gx <= w * 0.920; gx += 4.5) {
      canvas.drawLine(Offset(gx, h * 0.18), Offset(gx, h * 0.82), knurlPaint);
    }

    // 3. أطراف محور الحديد الفضية اللامعة (Chrome Bar Tips)
    final chromePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFEDE7F6),
          Color(0xFFB39DDB),
          Color(0xFFEDE7F6),
        ],
      ).createShader(Offset.zero & size);

    final chromeRim = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // طرف البار الأيسر
    final leftTip = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, h * 0.38, w * 0.010, h * 0.24),
      const Radius.circular(2.0),
    );
    canvas.drawRRect(leftTip, chromePaint);
    canvas.drawRRect(leftTip, chromeRim);

    // طرف البار الأيمن
    final rightTip = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.990, h * 0.38, w * 0.010, h * 0.24),
      const Radius.circular(2.0),
    );
    canvas.drawRRect(rightTip, chromePaint);
    canvas.drawRRect(rightTip, chromeRim);

    // 4. أطواق تثبيت الأوزان (Chrome Collar Clamps)
    final leftCollar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.055, h * 0.16, w * 0.018, h * 0.68),
      const Radius.circular(3.0),
    );
    canvas.drawRRect(leftCollar, chromePaint);
    canvas.drawRRect(leftCollar, chromeRim);

    final rightCollar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.927, h * 0.16, w * 0.018, h * 0.68),
      const Radius.circular(3.0),
    );
    canvas.drawRRect(rightCollar, chromePaint);
    canvas.drawRRect(rightCollar, chromeRim);

    // 5. أقراص أوزان الحديد الضخمة على اليمين واليسار (Heavy Weight Plates)
    final plateOuterPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDone
            ? const [Color(0xFF5A22A8), Color(0xFF381270)]
            : const [Color(0xFF7C30DE), Color(0xFF551BA8), Color(0xFF380C75)],
      ).createShader(Offset.zero & size);

    final plateInnerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDone
            ? const [Color(0xFF4C1896), Color(0xFF2E0960)]
            : const [Color(0xFF6B22C7), Color(0xFF4C1594), Color(0xFF350B6E)],
      ).createShader(Offset.zero & size);

    // القرص الخارجي الأيسر (القرص الكبير)
    final leftOuterPlate = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.010, h * 0.03, w * 0.025, h * 0.94),
      const Radius.circular(6.0),
    );
    canvas.drawRRect(leftOuterPlate, plateOuterPaint);
    canvas.drawRRect(leftOuterPlate, rimPaint);

    // القرص الداخلي الأيسر (قرص الوزن الثاني)
    final leftInnerPlate = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.033, h * 0.08, w * 0.024, h * 0.84),
      const Radius.circular(5.0),
    );
    canvas.drawRRect(leftInnerPlate, plateInnerPaint);
    canvas.drawRRect(leftInnerPlate, rimPaint);

    // تجويف الوزن الداخلي الأيسر
    final groovePaint = Paint()
      ..color = const Color(0x35000000)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(w * 0.022, h * 0.16), Offset(w * 0.022, h * 0.84), groovePaint);

    // القرص الداخلي الأيمن
    final rightInnerPlate = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.943, h * 0.08, w * 0.024, h * 0.84),
      const Radius.circular(5.0),
    );
    canvas.drawRRect(rightInnerPlate, plateInnerPaint);
    canvas.drawRRect(rightInnerPlate, rimPaint);

    // القرص الخارجي الأيمن (القرص الكبير)
    final rightOuterPlate = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.965, h * 0.03, w * 0.025, h * 0.94),
      const Radius.circular(6.0),
    );
    canvas.drawRRect(rightOuterPlate, plateOuterPaint);
    canvas.drawRRect(rightOuterPlate, rimPaint);

    // تجويف الوزن الداخلي الأيمن
    canvas.drawLine(Offset(w * 0.978, h * 0.16), Offset(w * 0.978, h * 0.84), groovePaint);
  }

  @override
  bool shouldRepaint(covariant DumbbellTaskShapePainter oldDelegate) =>
      oldDelegate.isDone != isDone || oldDelegate.customFill != customFill;
}
