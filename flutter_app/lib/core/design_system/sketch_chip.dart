import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import 'dynamic_animations.dart';

/// رقاقة تفاعلية عصرية بيضاوية (Dynamic Modern Chip)
/// متناسقة مع أسلوب البطاقات والكبسولات العصرية في التصميم الهادئ
class SketchChip extends StatelessWidget {
  final String text;
  final Widget? icon;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;
  final bool isSelected;
  final VoidCallback? onTap;

  const SketchChip({
    super.key,
    required this.text,
    this.icon,
    this.backgroundColor = AppColors.surfaceCard,
    this.textColor = AppColors.inkMuted,
    this.borderColor = AppColors.hairline,
    this.isSelected = false,
    this.onTap,
  });

  factory SketchChip.date({required String date, VoidCallback? onTap}) {
    return SketchChip(
      text: date,
      icon: const Text('🗓️', style: TextStyle(fontSize: 13)),
      backgroundColor: AppColors.surfaceCard,
      textColor: AppColors.ink,
      borderColor: AppColors.hairline,
      onTap: onTap,
    );
  }

  factory SketchChip.streak({required String streak, VoidCallback? onTap}) {
    return SketchChip(
      text: streak,
      icon: const Text('🔥', style: TextStyle(fontSize: 13)),
      backgroundColor: AppColors.habitsWash,
      textColor: AppColors.habitsDeep,
      borderColor: AppColors.habitsTint,
      onTap: onTap,
    );
  }

  factory SketchChip.cost({required String cost, VoidCallback? onTap}) {
    return SketchChip(
      text: cost,
      icon: const Text('💸', style: TextStyle(fontSize: 13)),
      backgroundColor: AppColors.financesWash,
      textColor: AppColors.financesDeep,
      borderColor: AppColors.financesTint,
      onTap: onTap,
    );
  }

  factory SketchChip.filter({
    required String text,
    required bool isSelected,
    VoidCallback? onTap,
  }) {
    return SketchChip(
      text: text,
      isSelected: isSelected,
      backgroundColor: isSelected ? AppColors.brand : AppColors.surfaceCard,
      textColor: isSelected ? AppColors.onAccent : AppColors.inkMuted,
      borderColor: isSelected ? AppColors.brand : AppColors.hairline,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7.5),
      decoration: BoxDecoration(
        color: isSelected ? null : backgroundColor,
        gradient: isSelected
            ? const LinearGradient(
                colors: [Color(0xFF6E28E0), Color(0xFF4A149E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : (backgroundColor == AppColors.surfaceCard
                ? const LinearGradient(
                    colors: [Colors.white, Color(0xFFFBF8FE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(
          color: isSelected ? const Color(0xFFFFC42E).withOpacity(0.5) : borderColor,
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? const Color(0x304A149E)
                : const Color(0x104B1D82),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: GoogleFonts.tajawal(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isSelected ? AppColors.onAccent : textColor,
              height: 1.1,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return DynamicPressable(
        onTap: onTap,
        pressedScale: 0.95,
        child: content,
      );
    }

    return content;
  }
}

typedef DynamicChip = SketchChip;
