import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import 'dynamic_animations.dart';

enum SketchButtonType {
  primary,
  secondary,
  ghost,
}

/// زر تفاعلي ديناميكي (Dynamic Pill Button)
/// مستوحى من أزرار "Optimize with AI" و "View E-Ticket" في التصميم الحديث
class SketchButton extends StatelessWidget {
  final String text;
  final Widget? icon;
  final VoidCallback? onPressed;
  final SketchButtonType type;
  final bool isSmall;
  final bool isLoading;
  final BorderRadius? borderRadius;

  const SketchButton({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.type = SketchButtonType.primary,
    this.isSmall = false,
    this.isLoading = false,
    this.borderRadius,
  });

  const SketchButton.primary({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.isSmall = false,
    this.isLoading = false,
    this.borderRadius,
  }) : type = SketchButtonType.primary;

  const SketchButton.secondary({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.isSmall = false,
    this.isLoading = false,
    this.borderRadius,
  }) : type = SketchButtonType.secondary;

  const SketchButton.ghost({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.isSmall = false,
    this.isLoading = false,
    this.borderRadius,
  }) : type = SketchButtonType.ghost;

  @override
  Widget build(BuildContext context) {
    Gradient? gradient;
    Color fg;
    Border? border;
    List<BoxShadow> shadows = [];

    switch (type) {
      case SketchButtonType.primary:
        gradient = const LinearGradient(
          colors: [Color(0xFF6E28E0), Color(0xFF4A149E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        fg = Colors.white;
        border = Border.all(
          color: const Color(0xFFFFC42E).withOpacity(0.4),
          width: 1.2,
        );
        shadows = const [
          BoxShadow(
            color: Color(0x384A149E),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x18FFC42E),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ];
        break;
      case SketchButtonType.secondary:
        gradient = const LinearGradient(
          colors: [Colors.white, Color(0xFFFAF6FE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        fg = const Color(0xFF4A149E);
        border = Border.all(
          color: const Color(0xFFDCCBF7),
          width: 1.2,
        );
        shadows = const [
          BoxShadow(
            color: Color(0x104A149E),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ];
        break;
      case SketchButtonType.ghost:
        gradient = null;
        fg = const Color(0xFF6E28E0);
        border = null;
        shadows = [];
        break;
    }

    final verticalPadding = isSmall ? 9.0 : 13.0;
    final horizontalPadding = isSmall ? 16.0 : 24.0;
    final fontSize = isSmall ? 13.0 : 15.0;
    final radius = borderRadius ?? BorderRadius.circular(AppRadii.pill);

    Widget buttonContent = Container(
      decoration: BoxDecoration(
        color: gradient == null && type == SketchButtonType.ghost ? Colors.transparent : null,
        gradient: gradient,
        borderRadius: radius,
        border: border,
        boxShadow: shadows,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading) ...[
            SizedBox(
              width: fontSize,
              height: fontSize,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(fg),
              ),
            ),
            const SizedBox(width: 8),
          ] else if (icon != null) ...[
            icon!,
            const SizedBox(width: 8),
          ],
          Text(
            text,
            style: GoogleFonts.tajawal(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1.1,
            ),
          ),
        ],
      ),
    );

    return DynamicPressable(
      onTap: isLoading ? null : onPressed,
      pressedScale: 0.95,
      child: buttonContent,
    );
  }
}

typedef DynamicButton = SketchButton;
