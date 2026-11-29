import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../core/design_system/dawenly_vector_shapes.dart';
import '../core/design_system/dynamic_animations.dart';
import '../models/task_item.dart';

/// كارت المهمة الديناميكي الذي يشكل نفسه هندسياً حسب نوع المهمة (رياضة، تدوين، عمل/برمجة، عام)
/// ومتجاوب بالكامل مع العرض المتاح للتايم لاين والارتفاع الساعي المخصص
class DynamicTaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  final double? customHeight;
  final String? timeRangeText;

  const DynamicTaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    this.onTap,
    this.customHeight,
    this.timeRangeText,
  });

  @override
  Widget build(BuildContext context) {
    final category = task.effectiveCategory;

    if (category == 'sport') {
      return _buildMuscleSportCard(context);
    }

    if (category == 'note') {
      return _buildClippedNoteCard(context);
    }

    if (category == 'online') {
      return _buildCurvedMonitorCard(context);
    }

    // للمهام العامة: كارت كلايمورفيك انسيابي ناعم
    return _buildOrganicStandardCard(context);
  }

  /// كارت مهمة الرياضة والجيم المنحوت بدمبلز الأثقال والحديد برمجياً 100%
  Widget _buildMuscleSportCard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardW = constraints.maxWidth;
        final cardH = customHeight ?? 88.0;

        return DynamicPressable(
          onTap: onTap,
          child: Container(
            width: cardW,
            height: cardH,
            margin: const EdgeInsets.symmetric(vertical: 3.0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. دمبلز الأثقال المنحوت بمتجهات برمجية خالصة
                Positioned.fill(
                  child: CustomPaint(
                    painter: DumbbellTaskShapePainter(isDone: task.done),
                  ),
                ),

                // 2. الحيز الافتراضي للكتيبة والزر في مقبض البار بين أقراص الحديد
                Positioned(
                  left: cardW * 0.08,
                  right: cardW * 0.08,
                  top: (cardH * 0.12).clamp(10.0, 24.0),
                  bottom: (cardH * 0.12).clamp(10.0, 24.0),
                  child: _buildCommonTaskRow(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// كارت مهمة التدوين والكتابة بالورقة ومشبك التدوين المعدني برمجياً 100%
  Widget _buildClippedNoteCard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardW = constraints.maxWidth;
        final cardH = customHeight ?? 88.0;

        return DynamicPressable(
          onTap: onTap,
          child: Container(
            width: cardW,
            height: cardH,
            margin: const EdgeInsets.symmetric(vertical: 3.0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. ورقة التدوين والمشبك المعدني مرسومة برمجياً بدون أي صور
                Positioned.fill(
                  child: CustomPaint(
                    painter: NoteTaskShapePainter(isDone: task.done),
                  ),
                ),

                // 2. الحيز الافتراضي للكتيبة والزر أسفل المشبك
                Positioned(
                  left: cardW * 0.08,
                  right: cardW * 0.08,
                  top: (cardH * 0.20).clamp(16.0, 32.0),
                  bottom: (cardH * 0.08).clamp(8.0, 16.0),
                  child: _buildCommonTaskRow(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// كارت شاشة الحاسوب المنحنية للمهام التقنية: البرمجة، الدراسة والعمل أونلاين برمجياً 100%
  Widget _buildCurvedMonitorCard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardW = constraints.maxWidth;
        final cardH = customHeight ?? 88.0;

        return DynamicPressable(
          onTap: onTap,
          child: Container(
            width: cardW,
            height: cardH,
            margin: const EdgeInsets.symmetric(vertical: 3.0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. شاشة الحاسوب المنحنية مع الحامل مرسومة برمجياً 100%
                Positioned.fill(
                  child: CustomPaint(
                    painter: CurvedMonitorShapePainter(isDone: task.done),
                  ),
                ),

                // 2. الحيز الافتراضي للكتيبة والزر داخل الشاشة فوق الحامل
                Positioned(
                  left: cardW * 0.08,
                  right: cardW * 0.08,
                  top: (cardH * 0.10).clamp(8.0, 18.0),
                  bottom: (cardH * 0.26).clamp(20.0, 38.0),
                  child: _buildCommonTaskRow(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// كارت كلايمورفيك انسيابي ناعم لباقي المهام
  Widget _buildOrganicStandardCard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardW = constraints.maxWidth;
        final cardH = customHeight ?? 88.0;

        return DynamicPressable(
          onTap: onTap,
          child: Container(
            width: cardW,
            height: cardH,
            margin: const EdgeInsets.symmetric(vertical: 3.0),
            padding: EdgeInsets.symmetric(
              horizontal: cardW * 0.08,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF7FE),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
                topRight: Radius.circular(10),
                bottomLeft: Radius.circular(10),
              ),
              border: Border.all(color: const Color(0xFFECE3FA), width: 1.2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x153A1578),
                  offset: Offset(0, 4),
                  blurRadius: 10,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: _buildCommonTaskRow(isDarkText: true),
          ),
        );
      },
    );
  }

  /// الصف المشترك الموحد لجميع الكروت (زر الإنجاز في عمود واحد يميناً + اسم المهمة والوقت)
  Widget _buildCommonTaskRow({bool isDarkText = false}) {
    final titleColor = isDarkText
        ? (task.done ? AppColors.inkFaint : AppColors.ink)
        : Colors.white;
    final subtitleColor = isDarkText
        ? (task.done ? AppColors.inkFaint : AppColors.inkMuted)
        : Colors.white.withOpacity(0.82);

    return Row(
      children: [
        // 1. زر الـ Check المستدير على اليمين (في عمود رأسي مستقيم 100%)
        DynamicPressable(
          onTap: () {
            HapticFeedback.mediumImpact();
            onToggle();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: task.done
                  ? const LinearGradient(
                      colors: [
                        Color(0xFF2ED573),
                        Color(0xFF10AC84),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : (isDarkText
                      ? null
                      : const LinearGradient(
                          colors: [
                            Color(0x45FFFFFF),
                            Color(0x15FFFFFF),
                          ],
                        )),
              color: isDarkText && !task.done ? Colors.white : null,
              border: Border.all(
                color: task.done
                    ? Colors.white
                    : (isDarkText ? const Color(0xFFC7B3E6) : const Color(0x90FFFFFF)),
                width: 1.6,
              ),
              boxShadow: [
                if (task.done)
                  const BoxShadow(
                    color: Color(0x6010AC84),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
              ],
            ),
            child: task.done
                ? const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 14,
                  )
                : null,
          ),
        ),

        const SizedBox(width: 12),

        // 2. يظهر اسم المهمة وتحته الوقت والمكتسب الساعي
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                  decoration: task.done ? TextDecoration.lineThrough : null,
                  decorationColor: isDarkText ? AppColors.inkMuted : Colors.white70,
                  height: 1.25,
                ),
              ),
              if (timeRangeText != null && timeRangeText!.isNotEmpty) ...[
                const SizedBox(height: 2.0),
                Text(
                  timeRangeText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.tajawal(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: subtitleColor,
                    decoration: task.done ? TextDecoration.lineThrough : null,
                    decorationColor: Colors.white54,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
