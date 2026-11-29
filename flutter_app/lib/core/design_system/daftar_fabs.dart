import 'package:flutter/material.dart';
import '../constants.dart';
import '../../widgets/dw_icons.dart';
import 'dynamic_animations.dart';

class DaftarFabs extends StatefulWidget {
  final VoidCallback onVoicePressed;
  final VoidCallback onToolsPressed;

  const DaftarFabs({
    super.key,
    required this.onVoicePressed,
    required this.onToolsPressed,
  });

  @override
  State<DaftarFabs> createState() => _DaftarFabsState();
}

class _DaftarFabsState extends State<DaftarFabs> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseScale;
  late Animation<double> _pulseOpacity;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _pulseScale = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutCubic),
    );

    _pulseOpacity = Tween<double>(begin: 0.35, end: 0.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final bottomBase = 68.0 + bottomPadding;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. زر المحادثة والذكاء الاصطناعي (الزر العلوي النظيف)
          Positioned(
            right: 18,
            bottom: bottomBase + 56 + 12,
            child: _buildChatButton(),
          ),

          // 2. زر المايك الصوتي الأخضر الغابي الفاخر مع النبض الديناميكي
          Positioned(
            right: 18,
            bottom: bottomBase,
            child: _buildVoiceButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildChatButton() {
    return DynamicPressable(
      onTap: widget.onToolsPressed,
      pressedScale: 0.93,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.hairline, width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x141A281F),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: DwIcons.svg(
            DwIcons.toolsChat,
            color: AppColors.brand,
            size: 21,
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceButton() {
    return SizedBox(
      width: 76,
      height: 76,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // الهالة الناعمة المحيطة
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.brand.withOpacity(0.10),
            ),
          ),

          // حلقة النبض الديناميكية
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              return Transform.scale(
                scale: _pulseScale.value,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.brand.withOpacity(_pulseOpacity.value),
                      width: 2,
                    ),
                  ),
                ),
              );
            },
          ),

          // الزر الأخضر الأساسي
          DynamicPressable(
            onTap: widget.onVoicePressed,
            pressedScale: 0.92,
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.brand,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x40365F49),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: DwIcons.svg(
                  DwIcons.voiceMic,
                  color: AppColors.onAccent,
                  size: 25,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
