import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import 'dynamic_animations.dart';

/// =========================================================================
/// 1. كارت السائل الانسيابي العضوي (Liquid Blob Card)
/// مرسوم بمتجهات Bezier نقية 100% بدقة لانهائية وظلال كلايمورفيك
/// =========================================================================
class LiquidBlobCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const LiquidBlobCard({
    super.key,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _LiquidBlobPainter(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          child: child,
        ),
      ),
    );
  }
}

class _LiquidBlobPainter extends CustomPainter {
  const _LiquidBlobPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // مسار المنحنى الانسيابي العضوي المطابق للأصل بنسبة 100%
    final path = Path();
    path.moveTo(w * 0.12, h * 0.18);
    // 1. الحافة العلوية: تقعر ناعم ثم صعود لقبة العداد الدائري
    path.cubicTo(w * 0.25, h * 0.14, w * 0.42, h * 0.25, w * 0.58, h * 0.18);
    path.cubicTo(w * 0.68, h * 0.12, w * 0.72, h * 0.03, w * 0.83, h * 0.03);
    // 2. قبة العداد الدائري الأيمن
    path.cubicTo(w * 0.98, h * 0.03, w * 0.99, h * 0.35, w * 0.98, h * 0.65);
    path.cubicTo(w * 0.98, h * 0.82, w * 0.90, h * 0.93, w * 0.75, h * 0.93);
    // 3. الحافة السفلية الانسيابية
    path.cubicTo(w * 0.55, h * 0.92, w * 0.35, h * 0.96, w * 0.18, h * 0.94);
    // 4. الفص الأيسر البيضاوي
    path.cubicTo(w * 0.05, h * 0.93, w * 0.01, h * 0.72, w * 0.01, h * 0.50);
    path.cubicTo(w * 0.01, h * 0.28, w * 0.04, h * 0.19, w * 0.12, h * 0.18);
    path.close();

    // 1. الظل الخارجي الناعم البنفسجي العميق (Deep Ambient Purple Shadow)
    final shadowPaint = Paint()
      ..color = const Color(0x283A126E)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);

    final shadowOffsetPath = path.shift(const Offset(0, 9));
    canvas.drawPath(shadowOffsetPath, shadowPaint);

    // 2. السطح الأبيض الكلايمورفيك مع تدرج رأسي فائق النعومة
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFFAF7FF),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 3. خط الحافة العلوي الناعم (Rim Light Highlight)
    final borderPaint = Paint()
      ..color = const Color(0xFFF1E8FC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// =========================================================================
/// 2. الأزرار الحصوية العضوية الأربعة (Organic Pebble Button)
/// أشكال حرة غير متماثلة تتبع التصميم الكلايمورفيك الأصلي
/// =========================================================================
class OrganicPebbleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  const OrganicPebbleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DynamicPressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      pressedScale: 0.93,
      child: Container(
        width: 84,
        height: 76,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFF9F5FE),
            ],
          ),
          borderRadius: borderRadius,
          border: Border.all(
            color: Colors.white,
            width: 1.8,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x24401579),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.white,
              blurRadius: 4,
              offset: Offset(-2, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: AppColors.brand,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// =========================================================================
/// 3. رسم المتجهات لظلال الجبال في كارت الاقتباس الليلي (Vector Mountains)
/// =========================================================================
class VectorMountainPainter extends CustomPainter {
  const VectorMountainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // طبقة الجبال البعيدة (تدرج بنفسجي خافت)
    final p1 = Path()..moveTo(0, h);
    p1.lineTo(0, h * 0.48);
    p1.lineTo(w * 0.32, h * 0.16);
    p1.lineTo(w * 0.62, h * 0.52);
    p1.lineTo(w * 0.82, h * 0.36);
    p1.lineTo(w, h * 0.62);
    p1.lineTo(w, h);
    p1.close();
    canvas.drawPath(p1, Paint()..color = const Color(0xFF43227A).withOpacity(0.85));

    // طبقة الجبال الوسطى
    final p2 = Path()..moveTo(0, h);
    p2.lineTo(0, h * 0.62);
    p2.lineTo(w * 0.24, h * 0.34);
    p2.lineTo(w * 0.52, h * 0.68);
    p2.lineTo(w * 0.78, h * 0.48);
    p2.lineTo(w, h * 0.80);
    p2.lineTo(w, h);
    p2.close();
    canvas.drawPath(p2, Paint()..color = const Color(0xFF331763).withOpacity(0.92));

    // طبقة التلال الأمامية الداكنة
    final p3 = Path()..moveTo(0, h);
    p3.lineTo(0, h * 0.76);
    p3.lineTo(w * 0.28, h * 0.52);
    p3.lineTo(w * 0.58, h * 0.80);
    p3.lineTo(w * 0.88, h * 0.66);
    p3.lineTo(w, h * 0.90);
    p3.lineTo(w, h);
    p3.close();
    canvas.drawPath(p3, Paint()..color = const Color(0xFF220E45));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// =========================================================================
/// 4. رسم الشمس والشفق والطيور في المشهد العلوي (Sunset & Twilight Painter)
/// =========================================================================
class ScenicSunsetPainter extends CustomPainter {
  const ScenicSunsetPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. خلفية السماء المسائية المتدرجة
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF4C277E),
          Color(0xFF6F43A8),
          Color(0xFF9E72CF),
          Color(0xFFC7A7EC),
          Color(0xFFEDE4FA),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // 2. قرص الشمس الذهبي المضيء فوق الأفق
    final sunCenter = Offset(w * 0.36, h * 0.46);
    final sunGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF0B8),
          const Color(0xFFFFB800).withOpacity(0.7),
          const Color(0xFFFF9500).withOpacity(0.25),
          Colors.transparent,
        ],
        stops: const [0.2, 0.55, 0.78, 1.0],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: 64));
    canvas.drawCircle(sunCenter, 64, sunGlow);

    final sunDisk = Paint()..color = const Color(0xFFFFF7D6);
    canvas.drawCircle(sunCenter, 32, sunDisk);

    // 3. الجبال البعيدة المتدرجة في الأفق
    final bgMountains = Path()..moveTo(0, h);
    bgMountains.lineTo(0, h * 0.58);
    bgMountains.lineTo(w * 0.28, h * 0.48);
    bgMountains.lineTo(w * 0.52, h * 0.62);
    bgMountains.lineTo(w * 0.76, h * 0.46);
    bgMountains.lineTo(w, h * 0.60);
    bgMountains.lineTo(w, h);
    bgMountains.close();
    canvas.drawPath(
      bgMountains,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8B62B8), Color(0xFF653995)],
        ).createShader(Rect.fromLTWH(0, h * 0.45, w, h * 0.55)),
    );

    // 4. الجبال القريبة الداكنة
    final midMountains = Path()..moveTo(0, h);
    midMountains.lineTo(0, h * 0.68);
    midMountains.lineTo(w * 0.42, h * 0.58);
    midMountains.lineTo(w * 0.72, h * 0.74);
    midMountains.lineTo(w, h * 0.65);
    midMountains.lineTo(w, h);
    midMountains.close();
    canvas.drawPath(
      midMountains,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF532880), Color(0xFF38145C)],
        ).createShader(Rect.fromLTWH(0, h * 0.55, w, h * 0.45)),
    );

    // 5. طيور صغيرة محلقة في السماء
    _drawBird(canvas, Offset(w * 0.42, h * 0.36), 7);
    _drawBird(canvas, Offset(w * 0.48, h * 0.32), 9);
    _drawBird(canvas, Offset(w * 0.52, h * 0.38), 6);
  }

  void _drawBird(Canvas canvas, Offset center, double size) {
    final birdPaint = Paint()
      ..color = const Color(0xFF3C1965)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(center.dx - size, center.dy);
    path.quadraticBezierTo(center.dx - size * 0.5, center.dy - size * 0.5, center.dx, center.dy);
    path.quadraticBezierTo(center.dx + size * 0.5, center.dy - size * 0.5, center.dx + size, center.dy);
    canvas.drawPath(path, birdPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
