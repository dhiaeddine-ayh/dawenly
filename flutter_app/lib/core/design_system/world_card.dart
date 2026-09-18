import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import 'sketch_card.dart';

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
    return SketchCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // رأس الكارت: خلفية ملونة ناعمة مع الرسم التوضيحي الأصلي
          Container(
            height: 70,
            color: _washColor,
            alignment: Alignment.center,
            child: SvgPicture.asset(
              _assetPath,
              width: 50,
              height: 50,
              fit: BoxFit.contain,
            ),
          ),

          // جسم الكارت
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // التاج الصغير
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: _washColor,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          title,
                          style: GoogleFonts.tajawal(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _deepColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),

                      // الرقم أو المقياس
                      Text(
                        metric,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.lemonada(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),

                  // الوصف التوضيحي
                  Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.tajawal(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.inkMuted,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
