import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/design_system/sketch_card.dart';
import '../../models/goal_item.dart';
import '../../models/metric_item.dart';
import '../../providers/data_provider.dart';

String _arNum(dynamic n) {
  if (n == null) return '٠';
  String s;
  if (n is double) {
    s = (n.truncateToDouble() == n) ? n.toInt().toString() : n.toStringAsFixed(1);
  } else {
    s = n.toString();
  }
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  for (int i = 0; i < 10; i++) {
    s = s.replaceAll(en[i], ar[i]);
  }
  return s;
}

double? _parseArabicDouble(String? input) {
  if (input == null) return null;
  String s = input.trim();
  const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩', '٫', '،'];
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '.'];
  for (int i = 0; i < ar.length; i++) {
    s = s.replaceAll(ar[i], en[i]);
  }
  return double.tryParse(s);
}

double? _parseUpdateVal(String text, double current) {
  String s = text.trim();
  const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩', '٫', '،'];
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '.'];
  for (int i = 0; i < ar.length; i++) {
    s = s.replaceAll(ar[i], en[i]);
  }
  if (s.startsWith('+') || s.startsWith('➕')) {
    final d = double.tryParse(s.replaceAll(RegExp(r'[\+➕]'), '').trim());
    return d != null ? (current + d) : null;
  }
  if (s.startsWith('-') || s.startsWith('−') || s.startsWith('➖')) {
    final d = double.tryParse(s.replaceAll(RegExp(r'[\-−➖]'), '').trim());
    return d != null ? math.max(0.0, current - d) : null;
  }
  return double.tryParse(s);
}

class GoalsTab extends StatefulWidget {
  const GoalsTab({super.key});

  @override
  State<GoalsTab> createState() => _GoalsTabState();
}

class _GoalsTabState extends State<GoalsTab> {
  // Quick Add Goal Form
  final TextEditingController _goalTitleCtrl = TextEditingController();
  final TextEditingController _goalTargetCtrl = TextEditingController();
  final TextEditingController _goalUnitCtrl = TextEditingController();

  // Quick Add Metric Form
  final TextEditingController _metricTitleCtrl = TextEditingController();
  final TextEditingController _metricValueCtrl = TextEditingController();
  final TextEditingController _metricUnitCtrl = TextEditingController();

  // Per-goal quick update controllers cache
  final Map<int, TextEditingController> _goalUpdateControllers = {};
  // Per-metric quick log controllers cache
  final Map<int, TextEditingController> _metricLogControllers = {};

  @override
  void dispose() {
    _goalTitleCtrl.dispose();
    _goalTargetCtrl.dispose();
    _goalUnitCtrl.dispose();
    _metricTitleCtrl.dispose();
    _metricValueCtrl.dispose();
    _metricUnitCtrl.dispose();
    for (final c in _goalUpdateControllers.values) {
      c.dispose();
    }
    for (final c in _metricLogControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _getGoalUpdateCtrl(int id) {
    return _goalUpdateControllers.putIfAbsent(id, () => TextEditingController());
  }

  TextEditingController _getMetricLogCtrl(int id) {
    return _metricLogControllers.putIfAbsent(id, () => TextEditingController());
  }

  Map<String, dynamic> _goalTimeInfo(GoalItemModel g) {
    if (g.targetDate == null || g.targetDate!.isEmpty) {
      return {'expired': false, 'label': ''};
    }
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final parts = g.targetDate!.split('-');
      if (parts.length >= 3) {
        final dDate = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        final diff = dDate.difference(today).inDays;
        if (diff < 0) {
          return {'expired': true, 'label': '⌛ انتهى وقته — ${g.targetDate}'};
        } else if (diff == 0) {
          return {'expired': false, 'label': '⏰ آخر نهار اليوم'};
        } else {
          return {'expired': false, 'label': '⏳ باقي ${_arNum(diff)} يوم · لحد ${g.targetDate}'};
        }
      }
    } catch (_) {}
    return {'expired': false, 'label': ''};
  }

  // ==================== Blue Goals Button (.btn.goals) ====================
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
            vertical: isSmall ? 10 : 12,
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
        borderSide: const BorderSide(color: Color(0xFFDFD7C4), width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF5285A6), width: 1.5),
      ),
    );
  }

  // ==================== Modal: Edit Goal ====================
  void _showEditGoalModal(BuildContext context, GoalItemModel goal) {
    final titleCtrl = TextEditingController(text: goal.title);
    final targetCtrl = TextEditingController(text: goal.target != null ? goal.target!.toString() : '');
    final unitCtrl = TextEditingController(text: goal.unit ?? '');
    final deadlineCtrl = TextEditingController(text: goal.targetDate ?? '');
    String selectedPeriod = goal.period ?? 'مستمر';
    if (!['مستمر', 'أسبوعي', 'شهري', 'بتاريخ محدد'].contains(selectedPeriod)) {
      selectedPeriod = 'مستمر';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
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
                      'تعديل الهدف ✏️',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: _inputDec('اسم الهدف'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: targetCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _inputDec('المستهدف'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: unitCtrl,
                        decoration: _inputDec('الوحدة'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedPeriod,
                  decoration: _inputDec('دورية الهدف'),
                  items: const [
                    DropdownMenuItem(value: 'مستمر', child: Text('مستمر')),
                    DropdownMenuItem(value: 'أسبوعي', child: Text('أسبوعي')),
                    DropdownMenuItem(value: 'شهري', child: Text('شهري')),
                    DropdownMenuItem(value: 'بتاريخ محدد', child: Text('بتاريخ محدد')),
                  ],
                  onChanged: (val) {
                    if (val != null) setModalState(() => selectedPeriod = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deadlineCtrl,
                  decoration: _inputDec('الموعد النهائي (YYYY-MM-DD)'),
                ),
                const SizedBox(height: 20),
                _buildGoalsBtn(
                  text: 'حفظ التعديلات ✨',
                  isSmall: false,
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    final tgt = double.tryParse(targetCtrl.text.trim());
                    final unit = unitCtrl.text.trim().isNotEmpty ? unitCtrl.text.trim() : null;
                    final dl = deadlineCtrl.text.trim().isNotEmpty ? deadlineCtrl.text.trim() : null;

                    await context.read<DataProvider>().updateGoal(
                          id: goal.id,
                          title: title,
                          target: tgt,
                          unit: unit,
                          deadline: dl,
                          period: selectedPeriod,
                          resources: goal.resources,
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== Modal: Goal Details & Progress Log ====================
  void _openGoalDetail(BuildContext context, GoalItemModel goal) {
    bool isEditingResources = false;
    final resCtrl = TextEditingController(text: goal.resources ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final data = context.watch<DataProvider>();
          final freshGoal = data.goals.firstWhere(
            (g) => g.id == goal.id,
            orElse: () => goal,
          );

          final ti = _goalTimeInfo(freshGoal);
          final unit = freshGoal.unit != null && freshGoal.unit!.isNotEmpty ? ' ${freshGoal.unit}' : '';
          final pct = freshGoal.progress;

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
                          '🎯 ${freshGoal.title}',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_arNum(freshGoal.current)}${freshGoal.target != null ? " / ${_arNum(freshGoal.target!)}" : ""}$unit${freshGoal.target != null ? " · %${_arNum(pct)}" : ""}',
                    style: GoogleFonts.tajawal(
                      fontSize: 13,
                      color: AppColors.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (ti['label'] != null && (ti['label'] as String).isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: ti['expired'] == true ? AppColors.healthWash : const Color(0xFFE3EEF4),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: ti['expired'] == true ? AppColors.dangerDeep.withOpacity(0.3) : const Color(0xFFC3DAE7),
                        ),
                      ),
                      child: Text(
                        ti['label'] as String,
                        style: GoogleFonts.tajawal(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: ti['expired'] == true ? AppColors.dangerDeep : const Color(0xFF3A647F),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // 📎 موارد الهدف (Resources)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '📎 موارد الهدف',
                              style: GoogleFonts.tajawal(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.ink,
                              ),
                            ),
                            if (!isEditingResources)
                              IconButton(
                                icon: const Text('✏️', style: TextStyle(fontSize: 14)),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  setModalState(() {
                                    isEditingResources = true;
                                    resCtrl.text = freshGoal.resources ?? '';
                                  });
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (isEditingResources) ...[
                          TextField(
                            controller: resCtrl,
                            maxLines: 3,
                            decoration: _inputDec('وصف، مصادر، روابط مفيدة للهدف…'),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _buildGoalsBtn(
                                text: '💾 حفظ',
                                isSmall: true,
                                onPressed: () async {
                                  await data.saveGoalResources(freshGoal.id, resCtrl.text.trim());
                                  setModalState(() => isEditingResources = false);
                                },
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () => setModalState(() => isEditingResources = false),
                                child: const Text('إلغاء'),
                              ),
                            ],
                          ),
                        ] else ...[
                          Text(
                            freshGoal.resources?.isNotEmpty == true
                                ? freshGoal.resources!
                                : 'ماكانش مراجع — كليكي على ✏️ وزيد وصف ومراجع وروابط.',
                            style: GoogleFonts.tajawal(
                              fontSize: 12,
                              color: freshGoal.resources?.isNotEmpty == true ? AppColors.ink : AppColors.inkFaint,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 📜 سجل تقدّم الهدف (Log History)
                  Text(
                    '📜 سجل التحديثات',
                    style: GoogleFonts.cairo(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),

                  FutureBuilder<List<GoalLogEntryModel>>(
                    future: data.getGoalLog(freshGoal.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF5285A6)),
                          ),
                        );
                      }
                      final logs = snapshot.data ?? [];
                      if (logs.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Center(
                            child: Text(
                              'لا توجد تحديثات على هذا الهدف بعد — بمجرد أن تزيد فيه ستجد السجل هنا.',
                              style: GoogleFonts.tajawal(
                                fontSize: 12,
                                color: AppColors.inkFaint,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: logs.map((entry) {
                          final isPos = (entry.delta ?? 0) >= 0;
                          final deltaText = entry.delta != null
                              ? '${isPos ? "+" : ""}${_arNum(entry.delta!)}$unit'
                              : '—';
                          final dateShort = entry.createdAt.length >= 10
                              ? entry.createdAt.substring(0, 10)
                              : entry.createdAt;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3EEF4),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  deltaText,
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: isPos ? const Color(0xFF3A647F) : AppColors.dangerDeep,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.note?.isNotEmpty == true ? entry.note! : 'تحديث',
                                        style: GoogleFonts.tajawal(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.ink,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        dateShort,
                                        style: GoogleFonts.tajawal(
                                          fontSize: 10.5,
                                          color: AppColors.inkFaint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (entry.currentAfter != null) ...[
                                  Text(
                                    'الإجمالي ${_arNum(entry.currentAfter!)}',
                                    style: GoogleFonts.tajawal(
                                      fontSize: 11,
                                      color: AppColors.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                IconButton(
                                  icon: const Text('✏️', style: TextStyle(fontSize: 14)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                                  onPressed: () {
                                    _showEditGoalLogEntryDialog(context, entry, freshGoal.id);
                                  },
                                ),
                                IconButton(
                                  icon: const Text('🗑️', style: TextStyle(fontSize: 14)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                                  onPressed: () async {
                                    await data.deleteGoalLogEntry(entry.id, freshGoal.id);
                                    setModalState(() {});
                                  },
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditGoalLogEntryDialog(BuildContext context, GoalLogEntryModel entry, int goalId) {
    final deltaCtrl = TextEditingController(text: entry.delta != null ? entry.delta!.toString() : '');
    final noteCtrl = TextEditingController(text: entry.note ?? '');

    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text('تعديل بند السجل ✏️', style: GoogleFonts.cairo(fontSize: 14)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: deltaCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: _inputDec('الفارق (المبلغ/الزيادة)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              decoration: _inputDec('الملاحظة / التفاصيل'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('إلغاء')),
          _buildGoalsBtn(
            text: 'حفظ',
            isSmall: true,
            onPressed: () async {
              final d = double.tryParse(deltaCtrl.text.trim());
              final n = noteCtrl.text.trim();
              await context.read<DataProvider>().updateGoalLogEntry(
                    entry.id,
                    goalId,
                    delta: d,
                    note: n,
                  );
              if (dCtx.mounted) Navigator.pop(dCtx);
            },
          ),
        ],
      ),
    );
  }

  // ==================== Modal: Metric History ====================
  void _openMetricHistory(BuildContext context, MetricItemModel metric) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final data = context.watch<DataProvider>();
          final unit = metric.unit != null && metric.unit!.isNotEmpty ? ' ${metric.unit}' : '';

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                      Text(
                        '${metric.emoji ?? "📊"} ${metric.title}',
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    metric.dailyTarget != null
                        ? 'الهدف اليومي: ${_arNum(metric.dailyTarget!)}$unit'
                        : 'سجل الأرقام اليومية',
                    style: GoogleFonts.tajawal(fontSize: 12.5, color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<List<MetricLogEntryModel>>(
                    future: data.getMetricHistory(metric.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF5285A6)),
                          ),
                        );
                      }
                      final logs = snapshot.data ?? [];
                      if (logs.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              'مازال ماكانش أرقام مسجلة فهاد المتتبع.',
                              style: GoogleFonts.tajawal(fontSize: 12.5, color: AppColors.inkFaint),
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: logs.map((h) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3EEF4),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '${_arNum(h.value)}$unit',
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF3A647F),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h.note?.isNotEmpty == true ? h.note! : '—',
                                        style: GoogleFonts.tajawal(fontSize: 12, color: AppColors.ink),
                                      ),
                                      Text(
                                        h.entryDate,
                                        style: GoogleFonts.tajawal(fontSize: 10.5, color: AppColors.inkFaint),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Text('🗑️', style: TextStyle(fontSize: 14)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                                  onPressed: () async {
                                    await data.deleteMetricLog(h.id, metric.id);
                                    setModalState(() {});
                                  },
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ==================== Modal: Edit Metric ====================
  void _showEditMetricModal(BuildContext context, MetricItemModel metric) {
    final titleCtrl = TextEditingController(text: metric.title);
    final targetCtrl = TextEditingController(
      text: metric.dailyTarget != null ? metric.dailyTarget!.toString() : '',
    );
    final unitCtrl = TextEditingController(text: metric.unit ?? '');
    String emoji = metric.emoji ?? '📊';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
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
                      'تعديل المتتبِّع ✏️',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: _inputDec('اسم المتتبِّع'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: targetCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _inputDec('الهدف اليومي (اختياري)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: unitCtrl,
                        decoration: _inputDec('الوحدة (ساعة/لتر)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Emoji row
                Row(
                  children: [
                    Text('الأيقونة: ', style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Wrap(
                      spacing: 8,
                      children: ['📊', '⏳', '💧', '📖', '🏃', '💻', '🎯'].map((e) {
                        final isSel = emoji == e;
                        return InkWell(
                          onTap: () => setModalState(() => emoji = e),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isSel ? const Color(0xFFE3EEF4) : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: isSel ? const Color(0xFF5285A6) : AppColors.hairline),
                            ),
                            child: Text(e, style: const TextStyle(fontSize: 18)),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildGoalsBtn(
                  text: 'حفظ التعديلات ✨',
                  isSmall: false,
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    final unit = unitCtrl.text.trim().isNotEmpty ? unitCtrl.text.trim() : null;
                    final tgt = double.tryParse(targetCtrl.text.trim());

                    await context.read<DataProvider>().updateMetric(
                          metric.id,
                          title: title,
                          unit: unit,
                          emoji: emoji,
                          dailyTarget: tgt,
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== Animated Circular Ring (%١٤) ====================
  Widget _buildGoalRing(double progress, {double size = 130}) {
    final targetPct = progress.clamp(0.0, 100.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: targetPct),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, animatedPct, child) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  progress: animatedPct / 100.0,
                  trackColor: const Color(0xFFC3DAE7),
                  fillColor: const Color(0xFF5285A6),
                  strokeWidth: 12,
                ),
              ),
              // Center percentage: %١٤ matching screenshot
              Text(
                '%${_arNum(animatedPct.round())}',
                style: GoogleFonts.cairo(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3A647F),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================== Widget: Sparkline 7-Day Bars ====================
  Widget _buildSparkline(MetricStats stats, double? target) {
    final days = stats.sparkDays.isNotEmpty
        ? stats.sparkDays
        : List.generate(7, (i) {
            final d = DateTime.now().subtract(Duration(days: 6 - i));
            return d.toIso8601String().substring(0, 10);
          });

    final Map<String, double> byDate = {
      for (final e in stats.last7) e.entryDate: e.value,
    };

    final vals = days.map((d) => byDate[d] ?? 0.0).toList();
    final maxVal = math.max(target ?? 1.0, vals.fold(1.0, (prev, v) => math.max(prev, v)));

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(days.length, (i) {
          final v = vals[i];
          final h = math.max(4.0, (v / maxVal) * 32.0);
          final hit = target != null && target > 0 && v >= target;
          final on = v > 0;

          final color = hit
              ? const Color(0xFF3A647F)
              : (on ? const Color(0xFF5285A6) : const Color(0xFFDFD7C4));

          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              height: h,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final goals = data.goals;
    final metrics = data.metrics;

    return RefreshIndicator(
      onRefresh: () => data.loadAll(),
      color: const Color(0xFF5285A6),
      backgroundColor: AppColors.surfaceCard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 120),
        children: [
          // 1. كارت: هدف جديد (Sketch Card exactly like screenshot)
          SketchCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هدف جديد',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: TextField(
                        controller: _goalTitleCtrl,
                        decoration: _inputDec('اسم الهدف (أوصل ٥٠ ألف)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _goalTargetCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _inputDec('المستهدف'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _goalUnitCtrl,
                        decoration: _inputDec('الوحدة'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildGoalsBtn(
                      text: '+ إضافة',
                      isSmall: true,
                      onPressed: () async {
                        final title = _goalTitleCtrl.text.trim();
                        if (title.isEmpty) return;
                        final tgt = _parseArabicDouble(_goalTargetCtrl.text.trim());
                        final unit = _goalUnitCtrl.text.trim().isNotEmpty ? _goalUnitCtrl.text.trim() : null;

                        await data.addGoal(title, target: tgt, unit: unit);
                        _goalTitleCtrl.clear();
                        _goalTargetCtrl.clear();
                        _goalUnitCtrl.clear();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'أو قل لدوّني «أريد الوصول إلى ٥٠ ألف» وعندما تتقدّم قل له «أنجزت ٥ آلاف».',
                  style: GoogleFonts.tajawal(
                    fontSize: 11.5,
                    color: AppColors.inkFaint,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 2. كروت الأهداف وحلقات التقدّم الدائرية (.ring-card matching screenshot)
          if (goals.isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFDFD7C4), width: 1.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C34302A),
                    offset: Offset(0, 4),
                    blurRadius: 12,
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              child: Column(
                children: [
                  _buildGoalRing(0.0, size: 120),
                  const SizedBox(height: 12),
                  Text(
                    'لا توجد أهداف بعد',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'أضف هدفًا بالأعلى، أو قل لدوّنلي «هدفي الوصول إلى ٥٠٠ ألف».',
                    style: GoogleFonts.tajawal(
                      fontSize: 12.5,
                      color: AppColors.inkFaint,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...goals.map((g) {
              final ti = _goalTimeInfo(g);
              final unit = g.unit != null && g.unit!.isNotEmpty ? ' ${g.unit}' : '';
              final updateCtrl = _getGoalUpdateCtrl(g.id);
              final isExpired = ti['expired'] == true;

              return Opacity(
                opacity: isExpired ? 0.62 : 1.0,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFDFD7C4), width: 1.0),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C34302A),
                        offset: Offset(0, 4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Badge "انتهى وقته" at top-right if expired
                      if (isExpired)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.dangerDeep,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'انتهى وقته',
                              style: GoogleFonts.tajawal(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Clickable section (.rc-tap)
                            InkWell(
                              onTap: () => _openGoalDetail(context, g),
                              borderRadius: BorderRadius.circular(12),
                              child: Column(
                                children: [
                                  // Ring SVG
                                  if (g.target != null && g.target! > 0)
                                    _buildGoalRing(g.progress.toDouble(), size: 130)
                                  else
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 20),
                                      child: Text('🎯', style: TextStyle(fontSize: 44)),
                                    ),
                                  const SizedBox(height: 12),

                                  // Caption
                                  Text(
                                    g.title,
                                    style: GoogleFonts.tajawal(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF6E665A),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 4),

                                  // Meta (٧ / ٥٠ ساعة · باقي ٤٣)
                                  Text(
                                    '${_arNum(g.current)}${g.target != null ? " / ${_arNum(g.target!)}" : ""}$unit${g.target != null ? " · باقي ${_arNum(math.max(0, g.target! - g.current))}" : ""}',
                                    style: GoogleFonts.tajawal(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF34302A),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),

                                  if (ti['label'] != null && (ti['label'] as String).isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      ti['label'] as String,
                                      style: GoogleFonts.tajawal(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isExpired ? AppColors.dangerDeep : const Color(0xFF3A647F),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                  const SizedBox(height: 6),

                                  // Hint (اضغط تشوف السجل ›)
                                  Text(
                                    'اضغط تشوف السجل ›',
                                    style: GoogleFonts.tajawal(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF5285A6),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Bottom Update Bar (.rc-update exactly matching screenshot)
                            // Right: [حدّث الرقم] | [تحديث] | [✏️] | [🗑️] :Left
                            Row(
                              children: [
                                // TextField (takes ~55% of width)
                                Expanded(
                                  child: TextField(
                                    controller: updateCtrl,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: _inputDec('حدّث الرقم'),
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Blue 'تحديث' button
                                _buildGoalsBtn(
                                  text: 'تحديث',
                                  isSmall: true,
                                  onPressed: () async {
                                    final val = _parseUpdateVal(updateCtrl.text, g.current);
                                    if (val == null) return;
                                    await data.updateGoalCurrent(g.id, val);
                                    updateCtrl.clear();
                                  },
                                ),
                                const SizedBox(width: 6),

                                // Pencil icon
                                IconButton(
                                  icon: const Text('✏️', style: TextStyle(fontSize: 18)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                  onPressed: () => _showEditGoalModal(context, g),
                                  tooltip: 'تعديل',
                                ),
                                const SizedBox(width: 2),

                                // Trash icon
                                IconButton(
                                  icon: const Text('🗑️', style: TextStyle(fontSize: 18)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (dCtx) => AlertDialog(
                                        title: Text('حذف الهدف؟', style: GoogleFonts.cairo(fontSize: 14)),
                                        content: Text('هل أنت متأكد من حذف هدف «${g.title}»؟', style: GoogleFonts.tajawal()),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('إلغاء')),
                                          TextButton(
                                            onPressed: () {
                                              data.deleteGoal(g.id);
                                              Navigator.pop(dCtx);
                                            },
                                            child: const Text('حذف', style: TextStyle(color: AppColors.dangerDeep)),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  tooltip: 'حذف',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 16),

          // 3. شارة: 📊 أرقامك اليومية (.metrics-head exactly matching screenshot)
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE3EEF4),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFC3DAE7), width: 1),
              ),
              child: Text(
                '📊 أرقامك اليومية',
                style: GoogleFonts.tajawal(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF3A647F),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // 4. كارت: متتبّع جديد (Sketch Card matching screenshot exactly)
          SketchCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'متتبّع جديد',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: TextField(
                        controller: _metricTitleCtrl,
                        decoration: _inputDec('اسم المتتبّع (ساعات العمل)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _metricValueCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _inputDec('اليوم'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _metricUnitCtrl,
                        decoration: _inputDec('الوحدة (ساعة)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildGoalsBtn(
                      text: '+ إضافة',
                      isSmall: true,
                      onPressed: () async {
                        final title = _metricTitleCtrl.text.trim();
                        if (title.isEmpty) return;
                        final val = _parseArabicDouble(_metricValueCtrl.text.trim());
                        final unit = _metricUnitCtrl.text.trim().isNotEmpty ? _metricUnitCtrl.text.trim() : null;

                        await data.addMetric(title, value: val, unit: unit);
                        _metricTitleCtrl.clear();
                        _metricValueCtrl.clear();
                        _metricUnitCtrl.clear();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'ولا قول لدوّنلي «اليوم خدمت 6 سوايع» وهو يسجلها ويتبعها نهار بنهار.',
                  style: GoogleFonts.tajawal(
                    fontSize: 11.5,
                    color: AppColors.inkFaint,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 5. كروت المتتبِّعات اليومية (.metric-card matching screenshot)
          if (metrics.isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDFD7C4), width: 1.0),
              ),
              padding: const EdgeInsets.all(22.0),
              child: Column(
                children: [
                  const Text('📊', style: TextStyle(fontSize: 34)),
                  const SizedBox(height: 8),
                  Text(
                    'لا توجد متتبِّعات بعد',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'زيد رقم من الفوق، ولا قول «اليوم خدمت 6 سوايع».',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      color: AppColors.inkFaint,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...metrics.map((m) {
              final s = m.stats;
              final unit = m.unit != null && m.unit!.isNotEmpty ? ' ${m.unit}' : '';
              final todayTxt = s.today != null ? '${_arNum(s.today!)}$unit' : 'مازال';
              final tgtTxt = m.dailyTarget != null ? ' / هدف ${_arNum(m.dailyTarget!)}' : '';
              final logCtrl = _getMetricLogCtrl(m.id);

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDFD7C4), width: 1.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A34302A),
                      offset: Offset(0, 3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // .mc-head: Title on right, Icons (📜, ✏️, 🗑️) on left
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${m.emoji != null && m.emoji!.isNotEmpty ? "${m.emoji} " : ""}${m.title}',
                            style: GoogleFonts.tajawal(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Text('📜', style: TextStyle(fontSize: 16)),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                              onPressed: () => _openMetricHistory(context, m),
                              tooltip: 'السجل',
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Text('✏️', style: TextStyle(fontSize: 16)),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                              onPressed: () => _showEditMetricModal(context, m),
                              tooltip: 'تعديل',
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Text('🗑️', style: TextStyle(fontSize: 16)),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (dCtx) => AlertDialog(
                                    title: Text('حذف المتتبِّع؟', style: GoogleFonts.cairo(fontSize: 14)),
                                    content: Text('هل تريد حذف متتبِّع «${m.title}» وسجلاته؟', style: GoogleFonts.tajawal()),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('إلغاء')),
                                      TextButton(
                                        onPressed: () {
                                          data.deleteMetric(m.id);
                                          Navigator.pop(dCtx);
                                        },
                                        child: const Text('حذف', style: TextStyle(color: AppColors.dangerDeep)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              tooltip: 'حذف',
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // .mc-today
                    Text.rich(
                      TextSpan(
                        style: GoogleFonts.tajawal(fontSize: 13, color: AppColors.inkMuted),
                        children: [
                          const TextSpan(text: 'اليوم: '),
                          TextSpan(
                            text: todayTxt,
                            style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF3A647F), fontSize: 14),
                          ),
                          if (tgtTxt.isNotEmpty) TextSpan(text: tgtTxt),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // .mspark: 7-day mini bars
                    _buildSparkline(s, m.dailyTarget),
                    const SizedBox(height: 10),

                    // .mc-stats: avg, week total, month total
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text.rich(
                          TextSpan(
                            style: GoogleFonts.tajawal(fontSize: 11.5, color: AppColors.inkMuted),
                            children: [
                              const TextSpan(text: 'المتوسط '),
                              TextSpan(
                                text: _arNum(s.weekAvg),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink),
                              ),
                            ],
                          ),
                        ),
                        Text.rich(
                          TextSpan(
                            style: GoogleFonts.tajawal(fontSize: 11.5, color: AppColors.inkMuted),
                            children: [
                              const TextSpan(text: 'إجمالي الأسبوع '),
                              TextSpan(
                                text: _arNum(s.weekTotal),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink),
                              ),
                            ],
                          ),
                        ),
                        Text.rich(
                          TextSpan(
                            style: GoogleFonts.tajawal(fontSize: 11.5, color: AppColors.inkMuted),
                            children: [
                              const TextSpan(text: 'الشهر '),
                              TextSpan(
                                text: _arNum(s.monthTotal),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Quick log entry (.mc-log)
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: logCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: _inputDec('قيمة اليوم'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildGoalsBtn(
                          text: 'سجّل',
                          isSmall: true,
                          onPressed: () async {
                            final v = _parseArabicDouble(logCtrl.text.trim());
                            if (v == null) return;
                            await data.logMetricToday(m.id, v);
                            logCtrl.clear();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ==================== CustomPainter for Ring Progress ====================
class _RingPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color trackColor;
  final Color fillColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track circle (background ring)
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc (fills up smoothly)
    if (progress > 0) {
      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth;

      const startAngle = -math.pi / 2;
      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.trackColor != trackColor;
  }
}
