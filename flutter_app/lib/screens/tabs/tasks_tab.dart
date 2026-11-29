import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/design_system/sketch_card.dart';
import '../../models/task_item.dart';
import '../../providers/data_provider.dart';

// ==================== أرقام عربية / هندية زي التصميم ====================
String _arNum(dynamic n) {
  if (n == null) return '٠';
  final s = n.toString();
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var res = s;
  for (int i = 0; i < 10; i++) {
    res = res.replaceAll(en[i], ar[i]);
  }
  return res;
}

class TasksTab extends StatefulWidget {
  const TasksTab({super.key});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  late DateTime _selectedDate;
  late DateTime _calendarMonth;

  // New task form controllers
  final TextEditingController _taskTitleCtrl = TextEditingController();
  final TextEditingController _taskTimeCtrl = TextEditingController();
  final TextEditingController _taskResourcesCtrl = TextEditingController();

  bool _isGeneralTask = false;
  bool _showResources = false;

  // أسماء الأيام والشهور مطابقة للموقع بالضبط
  // السبت أول الأسبوع زي كود الويب: const AR_WD = ["سبت", "حد", "اتنين", "تلات", "أربع", "خميس", "جمعة"]
  static const List<String> _weekdaysAr = [
    'سبت',
    'حد',
    'اتنين',
    'تلات',
    'أربع',
    'خميس',
    'جمعة',
  ];

  static const List<String> _weekdaysLongAr = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _monthNamesAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _calendarMonth = DateTime(now.year, now.month, 1);
  }

  @override
  void dispose() {
    _taskTitleCtrl.dispose();
    _taskTimeCtrl.dispose();
    _taskResourcesCtrl.dispose();
    super.dispose();
  }

  // ==================== دوال المساعدة للتواريخ ====================
  String _formatDateIso(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatDateArabic(DateTime dt) {
    // Dart: Monday = 1, Sunday = 7
    final weekday = _weekdaysLongAr[dt.weekday - 1];
    final day = _arNum(dt.day);
    final month = _monthNamesAr[dt.month - 1];
    return '$weekday، $day $month';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _prevMonth() {
    setState(() {
      _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1, 1);
    });
  }

  void _goToday() {
    final now = DateTime.now();
    setState(() {
      _selectedDate = DateTime(now.year, now.month, now.day);
      _calendarMonth = DateTime(now.year, now.month, 1);
    });
  }

  // اختيار الوقت
  Future<void> _pickTime(BuildContext context) async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5285A6),
              onPrimary: Colors.white,
              surface: AppColors.surfaceCard,
              onSurface: AppColors.ink,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final h = picked.hour.toString().padLeft(2, '0');
      final m = picked.minute.toString().padLeft(2, '0');
      setState(() {
        _taskTimeCtrl.text = '$h:$m';
      });
    }
  }

  // إضافة مهمة جديدة
  Future<void> _submitNewTask() async {
    final title = _taskTitleCtrl.text.trim();
    if (title.isEmpty) return;

    final dateStr = _isGeneralTask ? null : _formatDateIso(_selectedDate);
    final timeStr = _taskTimeCtrl.text.trim().isNotEmpty ? _taskTimeCtrl.text.trim() : null;
    final resourcesStr = _taskResourcesCtrl.text.trim().isNotEmpty ? _taskResourcesCtrl.text.trim() : null;

    await context.read<DataProvider>().addTask(
          title,
          date: dateStr,
          time: timeStr,
          resources: resourcesStr,
        );

    _taskTitleCtrl.clear();
    _taskTimeCtrl.clear();
    _taskResourcesCtrl.clear();
    setState(() {
      _isGeneralTask = false;
      _showResources = false;
    });
  }

  // ==================== أزرار بتصميم الدفتر ====================
  Widget _buildGoalsBtn({
    required String text,
    required VoidCallback onPressed,
    bool isSmall = true,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF5285A6),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF3A647F), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A3A647F),
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isSmall ? 16 : 22,
            vertical: isSmall ? 8 : 12,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: GoogleFonts.tajawal(
              fontSize: isSmall ? 13 : 14.5,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryBtn({
    required String text,
    required VoidCallback onPressed,
    bool isSmall = true,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.ink, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1034302A),
                offset: Offset(0, 1),
                blurRadius: 3,
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isSmall ? 16 : 20,
            vertical: isSmall ? 8 : 11,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: GoogleFonts.tajawal(
              fontSize: isSmall ? 13 : 14,
              fontWeight: FontWeight.bold,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.tajawal(
        fontSize: 12.5,
        color: const Color(0xFF9A9082),
      ),
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDFD7C4), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF5285A6), width: 1.6),
      ),
    );
  }

  // ==================== نافذة تأكيد الحذف (askConfirm) ====================
  Future<void> _showConfirmDelete(BuildContext context, TaskModel task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x6634302A),
      builder: (dCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.ink, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2434302A),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.healthWash,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.healthTint, width: 1.5),
                ),
                alignment: Alignment.center,
                child: const Text('🗑️', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(height: 14),
              Text(
                'متأكد أنك تريد حذفها؟',
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'لن تستطيع استرجاعها بعد ذلك.',
                style: GoogleFonts.tajawal(
                  fontSize: 13,
                  color: AppColors.inkMuted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildSecondaryBtn(
                      text: 'إلغاء',
                      onPressed: () => Navigator.pop(dCtx, false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.pop(dCtx, true),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.dangerDeep,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFA83824), width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          child: Text(
                            'امسح',
                            style: GoogleFonts.tajawal(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<DataProvider>().deleteTask(task.id);
    }
  }

  // ==================== نافذة عرض تفاصيل المهمة (openTaskDetail) ====================
  void _openTaskDetail(BuildContext context, TaskModel task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final data = context.watch<DataProvider>();
          final freshTask = data.tasks.firstWhere(
            (t) => t.id == task.id,
            orElse: () => task,
          );

          final isGeneral = freshTask.date == null || freshTask.date!.isEmpty;
          String whenText;
          if (isGeneral) {
            whenText = '📌 مهمة عامة (من غير يوم محدّد)';
          } else {
            DateTime? d;
            try {
              d = DateTime.parse(freshTask.date!);
            } catch (_) {}
            final dStr = d != null ? _formatDateArabic(d) : freshTask.date!;
            final timePart = freshTask.time != null && freshTask.time!.isNotEmpty ? ' · ⏰ ${freshTask.time}' : '';
            whenText = '🗓 $dStr$timePart';
          }

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: AppColors.hairline, width: 1.0)),
            ),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${freshTask.done ? "✅ " : "📋 "}${freshTask.title}',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20, color: AppColors.ink),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    whenText,
                    style: GoogleFonts.tajawal(
                      fontSize: 13,
                      color: AppColors.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  // ملاحظة إذا وجدت
                  if (freshTask.note != null && freshTask.note!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'ملاحظة',
                      style: GoogleFonts.tajawal(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Text(
                        freshTask.note!,
                        style: GoogleFonts.tajawal(
                          fontSize: 13,
                          color: AppColors.ink,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // 📎 الموارد (روابط / مصادر / وصف)
                  Text(
                    '📎 الموارد',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: freshTask.resources != null && freshTask.resources!.isNotEmpty
                        ? _buildResourcesContent(freshTask.resources!)
                        : Text(
                            'ماكانش مراجع لحد الآن — كليكي على «تعديل» وزيد وصف ومراجع وروابط.',
                            style: GoogleFonts.tajawal(
                              fontSize: 12.5,
                              color: AppColors.inkFaint,
                            ),
                          ),
                  ),

                  const SizedBox(height: 22),

                  // أزرار الإجراءات
                  Row(
                    children: [
                      Expanded(
                        child: _buildSecondaryBtn(
                          text: '✏️ تعديل',
                          onPressed: () {
                            Navigator.pop(ctx);
                            _showEditTaskModal(context, freshTask);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildGoalsBtn(
                          text: freshTask.done ? '↩️ رجّعها' : '✓ خلصت',
                          onPressed: () async {
                            await context.read<DataProvider>().toggleTask(freshTask);
                            setModalState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // عرض الموارد مع دعم الروابط التفاعلية والنسخ
  Widget _buildResourcesContent(String text) {
    final urlRegex = RegExp(r'(https?:\/\/[^\s]+)');
    final matches = urlRegex.allMatches(text);

    if (matches.isEmpty) {
      return Text(
        text,
        style: GoogleFonts.tajawal(
          fontSize: 13,
          color: AppColors.ink,
          height: 1.6,
        ),
      );
    }

    final spans = <InlineSpan>[];
    int lastIndex = 0;

    for (final match in matches) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: text.substring(lastIndex, match.start),
          style: GoogleFonts.tajawal(fontSize: 13, color: AppColors.ink, height: 1.6),
        ));
      }

      final url = match.group(0)!;
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: url));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم نسخ الرابط: $url', style: GoogleFonts.tajawal()),
                  backgroundColor: AppColors.goalsDeep,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.goalsWash,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                url,
                style: GoogleFonts.tajawal(
                  fontSize: 12.5,
                  color: AppColors.goalsDeep,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      );

      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastIndex),
        style: GoogleFonts.tajawal(fontSize: 13, color: AppColors.ink, height: 1.6),
      ));
    }

    return RichText(text: TextSpan(children: spans));
  }

  // ==================== نافذة تعديل المهمة (openEdit) ====================
  void _showEditTaskModal(BuildContext context, TaskModel task) {
    final titleCtrl = TextEditingController(text: task.title);
    final timeCtrl = TextEditingController(text: task.time ?? '');
    final noteCtrl = TextEditingController(text: task.note ?? '');
    final resourcesCtrl = TextEditingController(text: task.resources ?? '');
    String? selectedDateStr = task.date;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: AppColors.hairline, width: 1.0)),
            ),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'تعديل مهمة ✏️',
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20, color: AppColors.ink),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 1. العنوان
                  Text(
                    'المهمة',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: titleCtrl,
                    style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.ink),
                    decoration: _inputDec('اسم المهمة'),
                  ),
                  const SizedBox(height: 12),

                  // 2. التاريخ (سيبه فاضي = مهمة عامة)
                  Text(
                    'التاريخ (سيبه فاضي = مهمة عامة)',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFDFD7C4), width: 1.2),
                          ),
                          child: Text(
                            selectedDateStr != null && selectedDateStr!.isNotEmpty
                                ? selectedDateStr!
                                : 'مهمة عامة (بدون تاريخ)',
                            style: GoogleFonts.tajawal(
                              fontSize: 13,
                              color: selectedDateStr != null && selectedDateStr!.isNotEmpty
                                  ? AppColors.ink
                                  : AppColors.inkFaint,
                              fontWeight: selectedDateStr != null ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // زر اختيار التاريخ
                      InkWell(
                        onTap: () async {
                          final now = DateTime.now();
                          DateTime initial = now;
                          if (selectedDateStr != null && selectedDateStr!.isNotEmpty) {
                            try {
                              initial = DateTime.parse(selectedDateStr!);
                            } catch (_) {}
                          }
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: initial,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: Color(0xFF5285A6),
                                    onPrimary: Colors.white,
                                    surface: AppColors.surfaceCard,
                                    onSurface: AppColors.ink,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setModalState(() {
                              selectedDateStr = _formatDateIso(picked);
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.goalsWash,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.goalsTint, width: 1.2),
                          ),
                          child: const Text('📅 اختار', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      if (selectedDateStr != null && selectedDateStr!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        // زر تفريغ التاريخ لتكون عامة
                        InkWell(
                          onTap: () {
                            setModalState(() {
                              selectedDateStr = null;
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.healthWash,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.healthTint, width: 1.2),
                            ),
                            child: const Text('✕ عامة', style: TextStyle(fontSize: 12, color: AppColors.dangerDeep)),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 3. الوقت
                  Text(
                    'الوقت',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: timeCtrl,
                          style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.ink),
                          decoration: _inputDec('مثال: 14:30'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () async {
                          final now = TimeOfDay.now();
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: now,
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: Color(0xFF5285A6),
                                    onPrimary: Colors.white,
                                    surface: AppColors.surfaceCard,
                                    onSurface: AppColors.ink,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            final h = picked.hour.toString().padLeft(2, '0');
                            final m = picked.minute.toString().padLeft(2, '0');
                            setModalState(() {
                              timeCtrl.text = '$h:$m';
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.goalsWash,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.goalsTint, width: 1.2),
                          ),
                          child: const Text('⏰ ساعة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 4. ملاحظة
                  Text(
                    'ملاحظة',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: noteCtrl,
                    style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.ink),
                    decoration: _inputDec('ملاحظات إضافية…'),
                  ),
                  const SizedBox(height: 12),

                  // 5. موارد (وصف/مصادر/روابط)
                  Text(
                    'موارد (وصف/مصادر/روابط)',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: resourcesCtrl,
                    maxLines: 4,
                    style: GoogleFonts.tajawal(fontSize: 13, color: AppColors.ink, height: 1.5),
                    decoration: _inputDec('وصف تفصيلي، مصادر، روابط مفيدة…'),
                  ),
                  const SizedBox(height: 20),

                  // أزرار الحفظ والإلغاء
                  Row(
                    children: [
                      Expanded(
                        child: _buildSecondaryBtn(
                          text: 'إلغاء',
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildGoalsBtn(
                          text: '💾 حفظ',
                          onPressed: () async {
                            final title = titleCtrl.text.trim();
                            if (title.isEmpty) return;

                            await context.read<DataProvider>().updateTask(
                                  task.id,
                                  title: title,
                                  date: selectedDateStr,
                                  time: timeCtrl.text.trim().isNotEmpty ? timeCtrl.text.trim() : null,
                                  note: noteCtrl.text.trim().isNotEmpty ? noteCtrl.text.trim() : null,
                                  resources: resourcesCtrl.text.trim().isNotEmpty ? resourcesCtrl.text.trim() : null,
                                );

                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ==================== بناء الواجهة الرئيسية ====================
  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final allTasks = data.tasks;
    final selectedIso = _formatDateIso(_selectedDate);
    final now = DateTime.now();
    final isTodaySelected = _isSameDay(_selectedDate, now);

    // فرز مهام اليوم المحدد
    final dayTasks = allTasks.where((t) => t.date == selectedIso).toList()
      ..sort((a, b) => (a.time ?? '99').compareTo(b.time ?? '99'));

    // فرز المهام العامة (بدون تاريخ)
    final generalTasks = allTasks.where((t) => t.date == null || t.date!.isEmpty).toList()
      ..sort((a, b) {
        if (a.done == b.done) return 0;
        return a.done ? 1 : -1;
      });

    return RefreshIndicator(
      onRefresh: () => data.loadAll(),
      color: const Color(0xFF5285A6),
      backgroundColor: AppColors.surfaceCard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 120),
        children: [
          // 1. رأس الصفحة (Page Head)
          _buildPageHead(),
          const SizedBox(height: 18),

          // 2. بطاقة التقويم الشهري التفاعلي
          _buildCalendarCard(allTasks),
          const SizedBox(height: 18),

          // 3. بطاقة مهام اليوم المحدد
          _buildDayTasksCard(dayTasks, isTodaySelected, data),
          const SizedBox(height: 18),

          // 4. بطاقة المهام العامة (بدون تاريخ محدد)
          _buildGeneralTasksCard(generalTasks, data),
          const SizedBox(height: 18),

          // 5. نصيحة دوّنلي الذكية في الأسفل
          _buildSmartTipCard(),
        ],
      ),
    );
  }

  // 1. رأس الصفحة
  Widget _buildPageHead() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.goalsWash,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.goalsTint, width: 1.5),
                ),
                child: Text(
                  'عالم الأهداف · دفترك 🎯',
                  style: GoogleFonts.tajawal(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goalsDeep,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'المهام والتقويم',
                style: GoogleFonts.cairo(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'خطواتك اليومية، تفتح لك أبواب الغد ✨',
                style: GoogleFonts.tajawal(
                  fontSize: 13,
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: _goToday,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.ink, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1034302A),
                  offset: Offset(0, 1),
                  blurRadius: 3,
                ),
              ],
            ),
            child: Text(
              'اليوم 📅',
              style: GoogleFonts.tajawal(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 2. بطاقة التقويم
  Widget _buildCalendarCard(List<TaskModel> allTasks) {
    final year = _calendarMonth.year;
    final month = _calendarMonth.month;
    final monthTitle = '${_monthNamesAr[month - 1]} ${_arNum(year)}';

    final daysInMonth = DateTime(year, month + 1, 0).day;
    // السبت = 0، الأحد = 1، الإثنين = 2 ...
    // في Dart: weekday 6 = السبت -> (6 + 1) % 7 = 0
    final firstWeekday = DateTime(year, month, 1).weekday;
    final leadBlanks = (firstWeekday + 1) % 7;

    // تجميع المهام حسب التاريخ لمعرفة النقاط
    final Map<String, List<TaskModel>> byDate = {};
    for (final t in allTasks) {
      if (t.date != null && t.date!.isNotEmpty) {
        byDate.putIfAbsent(t.date!, () => []).add(t);
      }
    }

    final todayIso = _formatDateIso(DateTime.now());
    final selectedIso = _formatDateIso(_selectedDate);

    return SketchCard(
      backgroundColor: AppColors.surfaceCard,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // شريط عنوان الشهر والتنقل
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                monthTitle,
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              Row(
                children: [
                  _buildNavArrow('‹', _prevMonth),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _goToday,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.ink, width: 1.5),
                      ),
                      child: Text(
                        'اليوم',
                        style: GoogleFonts.tajawal(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildNavArrow('›', _nextMonth),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // أسماء أيام الأسبوع مطابقة لـ AR_WD
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _weekdaysAr.map((wd) {
              return Expanded(
                child: Center(
                  child: Text(
                    wd,
                    style: GoogleFonts.tajawal(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkFaint,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.hairline, height: 1),
          const SizedBox(height: 10),

          // شبكة خلايا التقويم
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.05,
            ),
            itemCount: leadBlanks + daysInMonth,
            itemBuilder: (context, index) {
              if (index < leadBlanks) {
                return const SizedBox.shrink();
              }

              final dayNum = index - leadBlanks + 1;
              final cellDate = DateTime(year, month, dayNum);
              final cellIso = _formatDateIso(cellDate);
              final isSelected = cellIso == selectedIso;
              final isToday = cellIso == todayIso;

              final tasksForDay = byDate[cellIso] ?? [];
              final hasPending = tasksForDay.any((t) => !t.done);
              final hasDone = tasksForDay.any((t) => t.done);

              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedDate = cellDate;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.surfaceCard : AppColors.paperDeep,
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected
                        ? Border.all(color: AppColors.ink, width: 1.8)
                        : Border.all(color: Colors.transparent, width: 1.5),
                    boxShadow: isSelected
                        ? const [
                            BoxShadow(
                              color: Color(0x1834302A),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isToday)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: AppColors.brand,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            _arNum(dayNum),
                            style: GoogleFonts.tajawal(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        Text(
                          _arNum(dayNum),
                          style: GoogleFonts.tajawal(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: AppColors.ink,
                          ),
                        ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (hasPending)
                            Container(
                              width: 5.5,
                              height: 5.5,
                              margin: const EdgeInsets.symmetric(horizontal: 1.5),
                              decoration: const BoxDecoration(
                                color: Color(0xFF5285A6), // goals blue
                                shape: BoxShape.circle,
                              ),
                            ),
                          if (hasDone)
                            Container(
                              width: 5.5,
                              height: 5.5,
                              margin: const EdgeInsets.symmetric(horizontal: 1.5),
                              decoration: const BoxDecoration(
                                color: Color(0xFF6FA84A), // finances green
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavArrow(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.ink, width: 1.5),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.ink,
            height: 1,
          ),
        ),
      ),
    );
  }

  // 3. بطاقة مهام اليوم المحدد
  Widget _buildDayTasksCard(
    List<TaskModel> dayTasks,
    bool isTodaySelected,
    DataProvider data,
  ) {
    final title = isTodaySelected ? 'مهام اليوم 📋' : 'مهام ${_formatDateArabic(_selectedDate)} 📋';

    return SketchCard(
      backgroundColor: AppColors.surfaceCard,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.brandWash,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.brand, width: 1),
                ),
                child: Text(
                  '${_arNum(dayTasks.where((t) => t.done).length)} / ${_arNum(dayTasks.length)} مكتملة',
                  style: GoogleFonts.tajawal(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // نموذج إضافة مهمة جديدة
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.ink, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _taskTitleCtrl,
                  style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.ink),
                  decoration: InputDecoration(
                    hintText: 'مهمة جديدة…',
                    hintStyle: GoogleFonts.tajawal(fontSize: 13, color: AppColors.inkMuted),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFDFD7C4), width: 1.2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF5285A6), width: 1.6),
                    ),
                  ),
                ),

                // حقل الموارد الاختياري
                if (_showResources) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _taskResourcesCtrl,
                    maxLines: 3,
                    style: GoogleFonts.tajawal(fontSize: 12.5, color: AppColors.ink, height: 1.5),
                    decoration: InputDecoration(
                      hintText: 'موارد (اختياري): وصف، مصادر، روابط… — هتظهر في «عرض المهمة»',
                      hintStyle: GoogleFonts.tajawal(fontSize: 12, color: AppColors.inkFaint),
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFDFD7C4), width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF5285A6), width: 1.6),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 8),

                // سطر التحكم: الوقت + عامة + زر الموارد + زر الإضافة
                Row(
                  children: [
                    // حقل اختيار الوقت
                    Expanded(
                      flex: 4,
                      child: InkWell(
                        onTap: () => _pickTime(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFDFD7C4), width: 1.2),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _taskTimeCtrl.text.isNotEmpty ? '⏰ ${_taskTimeCtrl.text}' : '⏰ الوقت',
                                style: GoogleFonts.tajawal(
                                  fontSize: 11.5,
                                  fontWeight: _taskTimeCtrl.text.isNotEmpty ? FontWeight.bold : FontWeight.normal,
                                  color: _taskTimeCtrl.text.isNotEmpty ? AppColors.ink : AppColors.inkMuted,
                                ),
                              ),
                              if (_taskTimeCtrl.text.isNotEmpty) ...[
                                const Spacer(),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _taskTimeCtrl.clear();
                                    });
                                  },
                                  child: const Icon(Icons.close, size: 14, color: AppColors.inkFaint),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // عامة (من غير يوم)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: _isGeneralTask,
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          activeColor: const Color(0xFF5285A6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          side: const BorderSide(color: AppColors.ink, width: 1.5),
                          onChanged: (val) {
                            setState(() {
                              _isGeneralTask = val ?? false;
                            });
                          },
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'عامة',
                          style: GoogleFonts.tajawal(fontSize: 12, color: AppColors.ink),
                        ),
                      ],
                    ),
                    const SizedBox(width: 6),

                    // زر إظهار الموارد
                    InkWell(
                      onTap: () {
                        setState(() {
                          _showResources = !_showResources;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                        decoration: BoxDecoration(
                          color: _showResources ? AppColors.goalsWash : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _showResources ? const Color(0xFF5285A6) : AppColors.ink,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          '📎 موارد',
                          style: GoogleFonts.tajawal(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: _showResources ? const Color(0xFF3A647F) : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // زر الإضافة الأزرق (.btn.goals.sm)
                    _buildGoalsBtn(
                      text: '＋ إضافة',
                      isSmall: true,
                      onPressed: _submitNewTask,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // قائمة مهام اليوم
          if (dayTasks.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              alignment: Alignment.center,
              child: Column(
                children: [
                  const Text('✍️', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 8),
                  Text(
                    'ماكانش مهام فهاد النهار — زيد وحدة من الفوق ✍️',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.tajawal(
                      fontSize: 13,
                      color: AppColors.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            ...dayTasks.map((task) => _buildTaskRow(task, data)),
        ],
      ),
    );
  }

  // 4. بطاقة المهام العامة
  Widget _buildGeneralTasksCard(List<TaskModel> generalTasks, DataProvider data) {
    return SketchCard(
      backgroundColor: AppColors.surfaceCard,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '📌 مهام عامة',
                style: GoogleFonts.cairo(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '— ملهاش يوم محدّد',
                style: GoogleFonts.tajawal(
                  fontSize: 12,
                  color: AppColors.inkMuted,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.paperDeep,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_arNum(generalTasks.length)} مهمة',
                  style: GoogleFonts.tajawal(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (generalTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'ماكانش مهام عامة — فعّل «عامة» كي تكون تزيد في مهمة ما عندهاش نهار محدد 📌',
                textAlign: TextAlign.center,
                style: GoogleFonts.tajawal(
                  fontSize: 12.5,
                  color: AppColors.inkMuted,
                ),
              ),
            )
          else
            ...generalTasks.map((task) => _buildTaskRow(task, data)),
        ],
      ),
    );
  }

  // صف المهمة المشترك (.task-row)
  Widget _buildTaskRow(TaskModel task, DataProvider data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: task.done ? AppColors.surfaceCard.withOpacity(0.85) : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: task.done ? const Color(0xFF6FA84A).withOpacity(0.4) : AppColors.hairline,
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A34302A),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Row(
        children: [
          // مربع التحديد بتصميم الدفتر (.task-check)
          GestureDetector(
            onTap: () => data.toggleTask(task),
            child: Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: task.done ? const Color(0xFF6FA84A) : AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: task.done ? const Color(0xFF527F35) : const Color(0xFF5285A6),
                  width: 2,
                ),
              ),
              child: task.done
                  ? const Text('✓', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, height: 1))
                  : null,
            ),
          ),
          const SizedBox(width: 12),

          // محتوى المهمة: العنوان + الملاحظة + شارة الموارد (عند الضغط يفتح التفاصيل)
          Expanded(
            child: InkWell(
              onTap: () => _openTaskDetail(context, task),
              borderRadius: BorderRadius.circular(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: GoogleFonts.tajawal(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            decoration: task.done ? TextDecoration.lineThrough : null,
                            color: task.done ? AppColors.inkFaint : AppColors.ink,
                          ),
                        ),
                      ),
                      if (task.resources != null && task.resources!.isNotEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text('📎', style: TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                  if (task.note != null && task.note!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      task.note!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.tajawal(
                        fontSize: 11.5,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // إجراءات السطر (الوقت + 👁 عرض + ✏️ تعديل + 🗑️ حذف)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (task.time != null && task.time!.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.goalsWash,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.goalsTint, width: 1),
                  ),
                  child: Text(
                    '⏰ ${task.time}',
                    style: GoogleFonts.tajawal(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goalsDeep,
                    ),
                  ),
                ),
              ],
              // زر عرض التفاصيل
              IconButton(
                icon: const Text('👁', style: TextStyle(fontSize: 14)),
                tooltip: 'عرض المهمة',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                onPressed: () => _openTaskDetail(context, task),
              ),
              // زر التعديل
              IconButton(
                icon: const Text('✏️', style: TextStyle(fontSize: 14)),
                tooltip: 'تعديل',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                onPressed: () => _showEditTaskModal(context, task),
              ),
              // زر الحذف
              IconButton(
                icon: const Text('🗑️', style: TextStyle(fontSize: 14)),
                tooltip: 'حذف',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                onPressed: () => _showConfirmDelete(context, task),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 5. نصيحة دوّنلي الذكية في الأسفل
  Widget _buildSmartTipCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.goalsWash,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.goalsTint, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⏰', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'قل لدوّنلي «عندي اجتماع غدًا الساعة ٥» وستجدها هنا، وسيذكّرك في موعدها ⏰',
              style: GoogleFonts.tajawal(
                fontSize: 12.5,
                height: 1.5,
                color: AppColors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
