import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import 'dynamic_animations.dart';
import 'dawenly_vector_shapes.dart';

enum WorldKind {
  health,
  habits,
  goals,
  finances,
}

class WorldCard extends StatelessWidget {
  final WorldKind kind;
  final String title;
  final String metric;
  final String caption;
  final VoidCallback? onTap;

  const WorldCard({
    super.key,
    required this.kind,
    required this.title,
    required this.metric,
    required this.caption,
    this.onTap,
  });

  int get _worldIndex {
    switch (kind) {
      case WorldKind.health:
        return 0;
      case WorldKind.habits:
        return 1;
      case WorldKind.goals:
        return 2;
      case WorldKind.finances:
        return 3;
    }
  }

  Color get _washColor {
    switch (kind) {
      case WorldKind.health:
        return AppColors.healthWash;
      case WorldKind.habits:
        return AppColors.habitsWash;
      case WorldKind.goals:
        return AppColors.goalsWash;
      case WorldKind.finances:
        return AppColors.financesWash;
    }
  }

  Color get _deepColor {
    switch (kind) {
      case WorldKind.health:
        return AppColors.healthDeep;
      case WorldKind.habits:
        return AppColors.habitsDeep;
      case WorldKind.goals:
        return AppColors.goalsDeep;
      case WorldKind.finances:
        return AppColors.financesDeep;
    }
  }

  String get _assetPath {
    switch (kind) {
      case WorldKind.health:
        return 'assets/illustrations/world-health.svg';
      case WorldKind.habits:
        return 'assets/illustrations/world-habits.svg';
      case WorldKind.goals:
        return 'assets/illustrations/world-goals.svg';
      case WorldKind.finances:
        return 'assets/illustrations/world-finances.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return DynamicPressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      pressedScale: 0.95,
      child: CustomPaint(
        painter: WorldCardShapePainter(
          worldType: _worldIndex,
          washColor: _washColor,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Container(
            // الكادر الداخلي المتناسق والمحكم لحماية المحتوى من التداخل
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.60),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withOpacity(0.90),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: _deepColor.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. رأس الكادر: أيقونة العالم + شارة الاسم + سهم تفاعلي
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // اليمين (في RTL): أيقونة العالم مع اسمها معاً
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // فقاعة الأيقونة
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _washColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _deepColor.withOpacity(0.12),
                                blurRadius: 4,
                                offset: const Offset(0, 1.5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              _assetPath,
                              width: 19,
                              height: 19,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),

                        // شارة اسم العالم
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7.5,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: _washColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _deepColor.withOpacity(0.15),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            title,
                            style: GoogleFonts.tajawal(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: _deepColor,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // اليسار (في RTL): زر السهم الزجاجي الأنيق
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _washColor,
                          width: 1.0,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: _deepColor,
                      ),
                    ),
                  ],
                ),

                // 2. مقياس أو رقم العالم (بارز وواضح)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    metric,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF20103A),
                      height: 1.2,
                    ),
                  ),
                ),

                // 3. الوصف التوضيحي المنسق داخل الكادر
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.tajawal(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF674F85),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
