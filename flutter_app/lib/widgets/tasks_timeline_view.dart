import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/task_item.dart';
import 'dynamic_task_card.dart';

/// رسام خطوط الهاتش المائلة للفواصل الزمنية (Diagonal Stripes Hatch Painter)
class DiagonalStripesPainter extends CustomPainter {
  final Color stripeColor;
  final double spacing;
  final double strokeWidth;

  const DiagonalStripesPainter({
    this.stripeColor = const Color(0x18FFFFFF),
    this.spacing = 13.0,
    this.strokeWidth = 1.3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(12),
      ),
    );

    final paint = Paint()
      ..color = stripeColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final total = size.width + size.height;
    for (double i = -size.height; i < total; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DiagonalStripesPainter oldDelegate) => false;
}

/// رسام الخط المنقط العمودي لمسار التايم لاين
class DottedVerticalLinePainter extends CustomPainter {
  final Color dotColor;
  final double dotRadius;
  final double spacing;

  const DottedVerticalLinePainter({
    this.dotColor = const Color(0x755CAEFF),
    this.dotRadius = 1.7,
    this.spacing = 6.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;

    final centerX = size.width / 2;
    for (double y = 2.0; y < size.height; y += spacing) {
      canvas.drawCircle(Offset(centerX, y), dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DottedVerticalLinePainter oldDelegate) => false;
}

/// عنصر يمثل إما مهمة أو فجوة زمنية (Gap) في الخط الزمني
class TimelineSlotItem {
  final bool isGap;
  final TaskModel? task;
  final String startTime;
  final String? endTime;
  final int durationMinutes;
  final String label;

  TimelineSlotItem.task({
    required this.task,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
  })  : isGap = false,
        label = '';

  TimelineSlotItem.gap({
    required this.startTime,
    required this.durationMinutes,
    required this.label,
  })  : isGap = true,
        task = null,
        endTime = null;
}

class _SlotTemplate {
  final int startH;
  final int startM;
  final int duration;

  const _SlotTemplate(this.startH, this.startM, this.duration);
}

/// ويدجت تنظيم المهام بالتايم لاين الحديث متناسقة مع الحجم الساعي وعرض الشاشة
class TasksTimelineView extends StatelessWidget {
  final List<TaskModel> tasks;
  final void Function(TaskModel task) onToggle;
  final void Function(TaskModel task)? onTap;

  const TasksTimelineView({
    super.key,
    required this.tasks,
    required this.onToggle,
    this.onTap,
  });

  static String _formatTime12h(int hour, int minute) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final period = hour < 12 ? 'ص' : 'م';
    final hh = h12.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm $period';
  }

  static String _formatGapLabel(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h > 0 && m > 0) return '$h س و $m د بين المهام';
    if (h > 0) return '$h ساعات بين المهام';
    return '$m دقيقة بين المهام';
  }

  /// حساب الارتفاع بدقة بناء على الحجم الساعي (Duration) ليتطابق مع طلب المستخدم
  static double calculateHeightForDuration(int durationMinutes) {
    // 45 دقيقة -> ~84px
    // 60 دقيقة -> ~93px
    // 90 دقيقة -> ~111px
    // 120 دقيقة -> ~129px
    final extra = ((durationMinutes - 45).clamp(0, 150)) * 0.60;
    return (84.0 + extra).clamp(82.0, 150.0);
  }

  List<TimelineSlotItem> _generateSlots(List<TaskModel> taskList) {
    if (taskList.isEmpty) return [];

    final result = <TimelineSlotItem>[];

    // جدول توقيتات افتراضي واقعي ومتناسق يضمن وجود فواصل بين المهام كما في الصورة
    const templates = [
      _SlotTemplate(9, 0, 45),     // 09:00 ص - 09:45 ص (45 د)
      _SlotTemplate(14, 0, 90),    // 02:00 م - 03:30 م (90 د)
      _SlotTemplate(18, 0, 60),    // 06:00 م - 07:00 م (60 د)
      _SlotTemplate(20, 30, 120),  // 08:30 م - 10:30 م (120 د)
      _SlotTemplate(23, 0, 50),    // 11:00 م - 11:50 م (50 د)
    ];

    // 1. فجوة الصباح الأولى (12:00AM حتى أول مهمة)
    final first = templates[0];
    final firstStartTotal = first.startH * 60 + first.startM;
    result.add(
      TimelineSlotItem.gap(
        startTime: '12:00 ص',
        durationMinutes: firstStartTotal,
        label: _formatGapLabel(firstStartTotal),
      ),
    );

    int prevEndTotal = firstStartTotal;

    for (int i = 0; i < taskList.length; i++) {
      final task = taskList[i];
      final template = i < templates.length
          ? templates[i]
          : _SlotTemplate(
              (templates.last.startH + (i - templates.length + 1) * 2) % 24,
              0,
              60,
            );

      int startH = template.startH;
      int startM = template.startM;
      int duration = template.duration;

      // تخصيص مدة افتراضية حسب فئة المهمة إذا لم تكن محددة
      final cat = task.effectiveCategory;
      if (cat == 'sport') {
        duration = 90; // الرياضة 90 دقيقة
      } else if (cat == 'online') {
        duration = i == 0 ? 45 : 120; // البرمجة والدراسة جلسات تركيز عميقة
      } else if (cat == 'note') {
        duration = 60; // التدوين 60 دقيقة
      }

      // إذا كان لدى المهمة وقت محدد مسبقاً
      if (task.time != null && task.time!.contains(':')) {
        try {
          final parts = task.time!.split(':');
          startH = int.parse(parts[0].trim());
          startM = int.parse(parts[1].trim().split(' ')[0]);
        } catch (_) {}
      }

      final startTotal = startH * 60 + startM;

      // فجوة بين المهمة السابقة والحالية
      if (startTotal > prevEndTotal && i > 0) {
        final gapMin = startTotal - prevEndTotal;
        result.add(
          TimelineSlotItem.gap(
            startTime: _formatTime12h(prevEndTotal ~/ 60, prevEndTotal % 60),
            durationMinutes: gapMin,
            label: _formatGapLabel(gapMin),
          ),
        );
      }

      final endTotal = (startTotal + duration) % 1440;
      final startStr = _formatTime12h(startH, startM);
      final endStr = _formatTime12h(endTotal ~/ 60, endTotal % 60);

      result.add(
        TimelineSlotItem.task(
          task: task,
          startTime: startStr,
          endTime: endStr,
          durationMinutes: duration,
        ),
      );

      prevEndTotal = endTotal;
    }

    // فجوة ختامية في نهاية اليوم
    if (prevEndTotal < 1440 && prevEndTotal > 0) {
      final remMin = 1440 - prevEndTotal;
      if (remMin >= 30) {
        result.add(
          TimelineSlotItem.gap(
            startTime: _formatTime12h(prevEndTotal ~/ 60, prevEndTotal % 60),
            durationMinutes: remMin,
            label: _formatGapLabel(remMin),
          ),
        );
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final slots = _generateSlots(tasks);

    if (slots.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        alignment: Alignment.center,
        child: Text(
          'لا توجد مهام مجدولة لليوم ✨',
          style: GoogleFonts.cairo(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
      );
    }

    return Directionality(
      // التايم لاين يكون على اليسار كما في التصميم تماماً والكروت تتمدد بعرض الشاشة
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          ...slots.map((slot) => _buildTimelineRow(slot)),
          // نقطة نهاية التايم لاين في الأسفل
          _buildTerminalNode(),
        ],
      ),
    );
  }

  Widget _buildTimelineRow(TimelineSlotItem item) {
    final double itemHeight = item.isGap
        ? 44.0
        : calculateHeightForDuration(item.durationMinutes);

    return SizedBox(
      height: itemHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. عمود التايم لاين الأيسر (ساعة البداية + النقطة المضيئة + الخط المنقط)
          SizedBox(
            width: 58.0,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // أ) نص التوقيت بجانب الخط
                Positioned(
                  left: 0,
                  top: item.isGap ? 13 : 8,
                  child: SizedBox(
                    width: 44,
                    child: Text(
                      item.startTime,
                      style: GoogleFonts.tajawal(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFC0B2E8),
                        height: 1.1,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),

                // ب) النقطة الدائرية المضيئة للتايم لاين
                Positioned(
                  left: 48,
                  top: item.isGap ? 16 : 11,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF4FA8FF),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x994FA8FF),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),

                // ج) الخط المنقط الرأسي الذي يصل للأسفل
                Positioned(
                  left: 50.5,
                  top: item.isGap ? 24 : 19,
                  bottom: 0,
                  child: CustomPaint(
                    size: const Size(2, double.infinity),
                    painter: const DottedVerticalLinePainter(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // 2. محتوى المهمة أو الفجوة الزمنية بعرض كامل متجاوب
          Expanded(
            child: item.isGap
                ? _buildGapCard(item.label, itemHeight)
                : Directionality(
                    textDirection: TextDirection.rtl,
                    child: DynamicTaskCard(
                      task: item.task!,
                      onToggle: () => onToggle(item.task!),
                      onTap: onTap != null ? () => onTap!(item.task!) : null,
                      customHeight: itemHeight,
                      timeRangeText: '${item.startTime} - ${item.endTime} (${item.durationMinutes} دقيقة)',
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// كارت الفجوة الزمنية بين المهام مع خطوط الهاتش المائلة
  Widget _buildGapCard(String label, double height) {
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(vertical: 3.0),
      decoration: BoxDecoration(
        color: const Color(0x12000000),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0x18FFFFFF),
          width: 1.0,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: const DiagonalStripesPainter(),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0x751E0C3F),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0x25FFFFFF),
                  width: 0.8,
                ),
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  label,
                  style: GoogleFonts.tajawal(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xCCFFFFFF),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// نقطة إغلاق التايم لاين في الأسفل
  Widget _buildTerminalNode() {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          SizedBox(
            width: 58.0,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 48,
                  top: 2,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF4FA8FF),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
