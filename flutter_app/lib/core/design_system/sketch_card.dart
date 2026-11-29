import 'package:flutter/material.dart';
import '../constants.dart';
import 'dynamic_animations.dart';

/// بطاقة كلايمورفيكية عصرية (Claymorphic Modern Card)
/// تتميز بنعومة فائقة، تدرجات باستيل وظلال مزدوجة متناسقة مع هوية دوّنلي
class SketchCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? shadows;
  final bool isAlt;
  final VoidCallback? onTap;

  static const List<BoxShadow> defaultClayShadows = [
    BoxShadow(
      color: Color(0x144B1D82),
      blurRadius: 18,
      offset: Offset(0, 8),
      spreadRadius: -2,
    ),
    BoxShadow(
      color: Color(0x0A4B1D82),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  const SketchCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor = AppColors.surfaceCard,
    this.borderColor = const Color(0xFFEFE8FB),
    this.borderWidth = 1.2,
    this.borderRadius,
    this.shadows,
    this.isAlt = false,
    this.onTap,
  });

  BorderRadius get _effectiveRadius {
    if (borderRadius != null) return borderRadius!;
    return BorderRadius.circular(isAlt ? 26 : 22);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveShadows = shadows ?? defaultClayShadows;
    final radius = _effectiveRadius;

    final isDefaultBg = backgroundColor == AppColors.surfaceCard;

    Widget card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDefaultBg ? null : backgroundColor,
        gradient: isDefaultBg
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFFBF8FE),
                ],
              )
            : null,
        borderRadius: radius,
        border: Border.all(
          color: borderColor,
          width: borderWidth,
        ),
        boxShadow: effectiveShadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16.0),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return DynamicPressable(
        onTap: onTap,
        pressedScale: 0.97,
        child: card,
      );
    }

    return card;
  }
}

/// Alias for new code
typedef DynamicCard = SketchCard;
