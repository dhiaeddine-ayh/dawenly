import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/design_system/sketch_button.dart';
import '../../core/design_system/section_header.dart';
import '../../core/design_system/world_card.dart';
import '../../core/design_system/dynamic_animations.dart';
import '../../core/design_system/dawenly_vector_shapes.dart';
import '../../models/task_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../../core/services/greeting_service.dart';
import '../../services/quotes_service.dart';
import '../../widgets/notif_modal.dart';
import '../../widgets/voice_modal.dart';
import '../../widgets/dynamic_task_card.dart';
import '../../widgets/tasks_timeline_view.dart';

class OverviewTab extends StatefulWidget {
  final Function(int) onTabChange;

  const OverviewTab({super.key, required this.onTabChange});

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> with WidgetsBindingObserver {
  final TextEditingController _promptController = TextEditingController();
  final FocusNode _promptFocus = FocusNode();
  bool _isSubmitting = false;
  int? _manualGreetingIndex;
  late String _currentQuote;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentQuote = QuotesService.getRandomQuote();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _promptController.dispose();
    _promptFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {
        _currentQuote = QuotesService.getRandomQuote();
      });
    }
  }

  Future<void> _handlePromptSubmit(DataProvider data) async {
    final text = _promptController.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    HapticFeedback.lightImpact();
    setState(() => _isSubmitting = true);
    try {
      _promptController.clear();
      FocusScope.of(context).unfocus();
      final result = await data.runAgentLog(text);
      if (mounted) {
        final reply =
            result?['reply']?.toString() ??
            (result != null &&
                    result['receipts'] != null &&
                    (result['receipts'] as List).isNotEmpty
                ? 'رتبتهالك وسجلتها كامل بنجاح ✅'
                : 'تدوّن نهارك بنجاح ✍️');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              reply,
              style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
            ),
            backgroundColor: AppColors.brand,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showAddQuickTaskSheet(BuildContext context, DataProvider data) {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    String selectedCategory = 'general';

    final categories = [
      {'id': 'general', 'label': 'عام ✨'},
      {'id': 'online', 'label': 'عمل / برمجة 💻'},
      {'id': 'note', 'label': 'تدوين 📝'},
      {'id': 'sport', 'label': 'رياضة 💪'},
      {'id': 'study', 'label': 'دراسة 📚'},
      {'id': 'work', 'label': 'عمل 💼'},
      {'id': 'finance', 'label': 'مالية 💰'},
      {'id': 'health', 'label': 'صحة ❤️'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                border: Border(
                  top: BorderSide(color: AppColors.hairline, width: 1.0),
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: AppColors.hairlineStrong,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '📋 مهمة جديدة لليوم',
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                          DynamicPressable(
                            onTap: () => Navigator.pop(ctx),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: titleCtrl,
                        autofocus: true,
                        style: GoogleFonts.tajawal(
                          fontSize: 14.5,
                          color: AppColors.ink,
                        ),
                        onChanged: (val) {
                          final t = val.toLowerCase();
                          if (t.contains('رياضة') ||
                              t.contains('جيم') ||
                              t.contains('gym') ||
                              t.contains('تمرين') ||
                              (t.contains('حديد') && !t.contains('تحديد')) ||
                              t.contains('مشي') ||
                              t.contains('جري') ||
                              t.contains('ركض') ||
                              t.contains('fitness') ||
                              t.contains('workout')) {
                            if (selectedCategory != 'sport') {
                              setSheetState(() => selectedCategory = 'sport');
                            }
                          } else if (t.contains('تدوين') ||
                              t.contains('ملاحظة') ||
                              t.contains('كتابة') ||
                              t.contains('خواطر') ||
                              t.contains('دفتر') ||
                              t.contains('فكرة') ||
                              t.contains('journal') ||
                              t.contains('note')) {
                            if (selectedCategory != 'note') {
                              setSheetState(() => selectedCategory = 'note');
                            }
                          } else if (t.contains('برمج') ||
                              t.contains('كود') ||
                              t.contains('code') ||
                              t.contains('coding') ||
                              t.contains('flutter') ||
                              t.contains('python') ||
                              t.contains('dev') ||
                              t.contains('أونلاين') ||
                              t.contains('اونلاين') ||
                              t.contains('online') ||
                              t.contains('كورس') ||
                              t.contains('دورة') ||
                              t.contains('zoom') ||
                              t.contains('زوم') ||
                              t.contains('freelance') ||
                              t.contains('remote') ||
                              t.contains('تصميم')) {
                            if (selectedCategory != 'online') {
                              setSheetState(() => selectedCategory = 'online');
                            }
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'واش هي المهمة اللي راك معول ديرها اليوم؟',
                          hintStyle: GoogleFonts.tajawal(
                            fontSize: 13.5,
                            color: AppColors.inkFaint,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: timeCtrl,
                        style: GoogleFonts.tajawal(
                          fontSize: 14,
                          color: AppColors.ink,
                        ),
                        decoration: InputDecoration(
                          hintText: 'الوقت اختياري (مثال: 15:30)',
                          hintStyle: GoogleFonts.tajawal(
                            fontSize: 13,
                            color: AppColors.inkFaint,
                          ),
                          prefixIcon: const Icon(
                            Icons.access_time_rounded,
                            size: 20,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // شريط اختيار نوع وشكل الكارت الهندسي
                      Text(
                        'نوع وشكل المهمة:',
                        style: GoogleFonts.cairo(
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: categories.map((cat) {
                            final isSel = selectedCategory == cat['id'];
                            return Padding(
                              padding: const EdgeInsets.only(left: 6.0),
                              child: DynamicPressable(
                                onTap: () => setSheetState(() => selectedCategory = cat['id']!),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSel
                                        ? const Color(0xFF6B22C7)
                                        : const Color(0xFFF3EDFC),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSel
                                          ? const Color(0xFF8B42E7)
                                          : const Color(0xFFE2D4F8),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    cat['label']!,
                                    style: GoogleFonts.cairo(
                                      fontSize: 11.5,
                                      fontWeight: isSel ? FontWeight.bold : FontWeight.w600,
                                      color: isSel ? Colors.white : const Color(0xFF4C1896),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SketchButton.primary(
                        text: '✓ حفظ المهمة بالشكل المخصص',
                        onPressed: () async {
                          final title = titleCtrl.text.trim();
                          if (title.isNotEmpty) {
                            await data.addQuickTask(
                              title,
                              time: timeCtrl.text.trim().isNotEmpty
                                  ? timeCtrl.text.trim()
                                  : null,
                              category: selectedCategory,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showTaskDetailSheet(
    BuildContext context,
    TaskModel task,
    DataProvider data,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          border: Border(
            top: BorderSide(color: AppColors.hairline, width: 1.0),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: AppColors.hairlineStrong,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    DynamicPressable(
                      onTap: () => Navigator.pop(ctx),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: task.done
                            ? AppColors.brandWash
                            : AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Text(
                        task.done ? '✅ مكتملة' : '⏳ قيد التنفيذ',
                        style: GoogleFonts.tajawal(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: task.done ? AppColors.brand : AppColors.ink,
                        ),
                      ),
                    ),
                    if (task.time != null && task.time!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.goalsWash,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(color: AppColors.goalsTint),
                        ),
                        child: Text(
                          '⏰ ${task.time}',
                          style: GoogleFonts.tajawal(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.goalsDeep,
                          ),
                        ),
                      ),
                  ],
                ),
                if (task.note != null && task.note!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'الملاحظة:',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    task.note!,
                    style: GoogleFonts.tajawal(
                      fontSize: 13.5,
                      color: AppColors.ink,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SketchButton.primary(
                        text: task.done ? '↩️ إعادة للانتظار' : '✓ كملتها',
                        onPressed: () {
                          data.toggleTask(task);
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    SketchButton.ghost(
                      text: '🗑️ حذف',
                      onPressed: () {
                        data.deleteTask(task.id);
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final data = context.watch<DataProvider>();

    final user = auth.user;
    final effectiveName =
        (data.userName.isNotEmpty && data.userName != 'مستخدم')
        ? data.userName
        : ((user?.name.isNotEmpty == true && user?.name != 'مستخدم دوّنلي')
              ? user?.name ?? ''
              : '');

    // حساب نسبة إنجاز اليوم برمجياً وديناميكياً
    final habitsDone = data.habits.where((h) => h.logs.isNotEmpty).length;
    final totalHabits = data.habits.length;
    final todayTasks = data.todayTasks;
    final tasksDone = todayTasks.where((t) => t.done).length;
    final totalTasks = todayTasks.length;

    final totalItems = totalHabits + totalTasks;
    final completedItems = habitsDone + tasksDone;
    final double completionRate = totalItems > 0
        ? (completedItems / totalItems)
        : 0.63;
    final int completionPercent = totalItems > 0
        ? (completionRate * 100).round()
        : 63;

    final topGoal = data.goals.isNotEmpty ? data.goals.first : null;
    final unread = data.unreadNotificationsCount;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        child: Column(
          children: [
            // 1. المشهد العلوي المندمج مع الخلفية الضبابية (الترحيب وأزرار التحكم)
            _buildNativeHeroHeader(context, effectiveName, unread, data),

            const SizedBox(height: 6),

            // 2. كارت إنجاز اليوم البرمجي المصغر المعتم بالخلفية الضبابية
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: _buildClayAchievementCard(
                completionPercent: completionPercent,
                completionRate: completionRate,
                bgAsset: data.quoteBackgroundAsset,
              ),
            ),

            const SizedBox(height: 8),

            // 3. الأزرار الأربعة الحصوية المصغرة بانتظام دون تمدد بالعرض
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: _buildClayFourButtons(),
            ),

            const SizedBox(height: 12),

            // 4. مهام اليوم مباشرة تحت الأزرار الأربعة
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildTodayTasksSection(context, data, todayTasks),
            ),

            const SizedBox(height: 12),

            // 5. كارت المساعد الذكي البرمجي مع زر الصوت والموجات
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildClayAiAssistantCard(context, data),
            ),

            const SizedBox(height: 10),

            // 7. الصف: التاريخ، النقاط، واقتراح المساعد
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildMiddlePillsRow(),
            ),

            const SizedBox(height: 14),

            // 8. شريط التدوين والعوالم الأربعة
            _buildExpandedSection(context, data, todayTasks, topGoal),

            const SizedBox(height: 110),
          ],
        ),
      ),
    );
  }

  // ================= 1. المشهد العلوي المبني بكود نقي 100% =================
  Widget _buildNativeHeroHeader(
    BuildContext context,
    String effectiveName,
    int unread,
    DataProvider data,
  ) {
    final topPadding = MediaQuery.of(context).padding.top;
    final screenWidth = MediaQuery.of(context).size.width;
    final heroHeight = topPadding + 148.0;

    final habitsDone = data.habits.where((h) => h.logs.isNotEmpty).length;
    final totalHabits = data.habits.length;
    final todayTasks = data.todayTasks;
    final tasksDone = todayTasks.where((t) => t.done).length;
    final totalTasks = todayTasks.length;

    final greeting = GreetingService.getGreeting(
      userName: effectiveName,
      completedTasks: tasksDone,
      totalTasks: totalTasks,
      habitsDone: habitsDone,
      totalHabits: totalHabits,
      manualIndex: _manualGreetingIndex,
    );

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. تدرج غبش علوي ناعم يعطي تبايناً للنصوص وأزرار التحكم
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0x35100222),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

        // 2. الشريط العلوي التفاعلي (البروفايل على اليمين وأزرار التحكم الثلاثة على اليسار)
        Positioned(
          top: topPadding + 6,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // بروفايل المستخدم على اليمين (في اتجاه RTL هو الطفل الأول)
              DynamicPressable(
                onTap: () => widget.onTabChange(7),
                pressedScale: 0.95,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4C2082),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF8E5AEB).withOpacity(0.8),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x503A1270),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      effectiveName.isNotEmpty ? effectiveName : 'دَوْلي',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        shadows: const [
                          Shadow(
                            color: Color(0x60000000),
                            blurRadius: 8,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // أزرار التحكم الثلاثية الزجاجية على اليسار (في اتجاه RTL هي الطفل الأخير)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildGlassCircleBtn(
                    icon: Icons.bar_chart_rounded,
                    onTap: () => widget.onTabChange(2),
                  ),
                  const SizedBox(width: 10),
                  _buildGlassCircleBtn(
                    icon: Icons.notifications_none_rounded,
                    hasBadge: unread > 0,
                    onTap: () => NotifModal.show(context),
                  ),
                  const SizedBox(width: 10),
                  _buildGlassCircleBtn(
                    icon: Icons.menu_rounded,
                    onTap: () => Scaffold.of(context).openDrawer(),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 3. العبارة الترحيبية البرمجية التفاعلية مع الخط العربي الرقعة المميز المُنزّل (ArefRuqaa)
        Positioned(
          top: topPadding + 62,
          right: 18,
          width: screenWidth * 0.55,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _manualGreetingIndex = (_manualGreetingIndex ?? 0) + 1;
              });
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.08),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey<String>('${greeting.title}_${greeting.subtitle}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        greeting.title,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'ArefRuqaa',
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25,
                          letterSpacing: 0.2,
                          shadows: [
                            Shadow(
                              color: Color(0x902A0B4E),
                              blurRadius: 14,
                              offset: Offset(0, 2),
                            ),
                            Shadow(
                              color: Color(0x608E5AEB),
                              blurRadius: 20,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        greeting.subtitle,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.92),
                          height: 1.35,
                          shadows: const [
                            Shadow(
                              color: Color(0x90100220),
                              blurRadius: 8,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildGlassCircleBtn({
    required IconData icon,
    bool hasBadge = false,
    required VoidCallback onTap,
  }) {
    return DynamicPressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      pressedScale: 0.92,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.20),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 21),
            if (hasBadge)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF3B30),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ================= 2. كارت إنجاز اليوم البرمجي المنحوت والمعتم =================
  Widget _buildClayAchievementCard({
    required int completionPercent,
    required double completionRate,
    required String bgAsset,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = w / 3.0; // النسبة الطبيعية المتناسقة
        return SizedBox(
          width: w,
          height: h,
          child: CustomPaint(
            painter: const AchievementCardPainter(isDark: true),
            child: ClipPath(
              clipper: const AchievementCardClipper(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. صورة الخلفية من الإعدادات مع تأثير الضباب المبلور (Misty Blur)
                  Positioned.fill(
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Image.asset(
                        bgAsset,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                  ),

                  // 2. طبقة التعتيم المعتمة الداكنة لراحة العين
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: const [
                            Color(0xDD18092E),
                            Color(0xEE1E0B38),
                            Color(0xF5120524),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. دائرة الإنجاز في مكانها الأصلي تماماً (على اليمين) + النصيحة في منتصف الصورة
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // دائرة الإنجاز المحفوظة في مكانها على اليمين
                          _buildClayGauge(completionPercent, completionRate),

                          const SizedBox(width: 14),

                          // في منتصف الصورة: النصيحة التحفيزية بين علامتي التنصيص ""
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  _currentQuote = QuotesService.getRandomQuote();
                                });
                              },
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  '"$_currentQuote"',
                                  textAlign: TextAlign.center,
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.25,
                                    shadows: const [
                                      Shadow(
                                        color: Color(0x90000000),
                                        blurRadius: 8,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildClayGauge(int percent, double rate) {
    return SizedBox(
      width: 62,
      height: 62,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              value: rate.clamp(0.05, 1.0),
              strokeWidth: 6.8,
              strokeCap: StrokeCap.round,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFB57CFF),
              ),
              backgroundColor: const Color(0x33FFFFFF),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$percent٪',
                style: GoogleFonts.cairo(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              Text(
                'منجز',
                style: GoogleFonts.cairo(
                  fontSize: 9.0,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFD6C2F5),
                  height: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= 3. الأزرار الأربعة الحصوية المنحوتة برمجياً بالمتجهات =================
  Widget _buildClayFourButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // 1. تدوين (اليمين في RTL) - يفتح مباشرة صفحة «دفترك: يوميات وخواطر»
        Expanded(
          child: _buildExactPebble(
            pebbleType: 0,
            icon: Icons.edit_note_rounded,
            label: 'تدوين',
            onTap: () {
              HapticFeedback.lightImpact();
              widget.onTabChange(6);
            },
          ),
        ),
        const SizedBox(width: 8),

        // 2. العادات
        Expanded(
          child: _buildExactPebble(
            pebbleType: 1,
            icon: Icons.sync_rounded,
            label: 'العادات',
            onTap: () => widget.onTabChange(2),
          ),
        ),
        const SizedBox(width: 8),

        // 3. الأهداف
        Expanded(
          child: _buildExactPebble(
            pebbleType: 2,
            icon: Icons.flag_rounded,
            label: 'الأهداف',
            onTap: () => widget.onTabChange(3),
          ),
        ),
        const SizedBox(width: 8),

        // 4. الفلوس (اليسار في RTL)
        Expanded(
          child: _buildExactPebble(
            pebbleType: 3,
            icon: Icons.emoji_events_rounded,
            label: 'الفلوس',
            iconColor: const Color(0xFFFFB800),
            onTap: () => widget.onTabChange(4),
          ),
        ),
      ],
    );
  }

  Widget _buildExactPebble({
    required int pebbleType,
    required IconData icon,
    required String label,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    return DynamicPressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      pressedScale: 0.92,
      child: AspectRatio(
        aspectRatio: 1.18, // نسبة الحصوة الطبيعية الأصلية المصغرة بانتظام
        child: CustomPaint(
          painter: PebbleShapePainter(pebbleType: pebbleType),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: iconColor ?? const Color(0xFF561EB6),
                  size: 22,
                ),
                const SizedBox(height: 2.5),
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF220D45),
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= 3.5 مهام اليوم بالكروت الديناميكية المنحوتة =================
  Widget _buildTodayTasksSection(
    BuildContext context,
    DataProvider data,
    List<TaskModel> todayTasks,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ترويسة قسم المهام مع زر إضافة مهمة جديدة
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '📋 مهام اليوم',
                  style: GoogleFonts.cairo(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: const Color(0x30FFFFFF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${todayTasks.length}',
                    style: GoogleFonts.cairo(
                      fontSize: 11.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DynamicPressable(
                  onTap: () => _showAddQuickTaskSheet(context, data),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B22C7),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(
                        color: const Color(0x60FFFFFF),
                        width: 1.0,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x303B0F7D),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'مهمة جديدة',
                          style: GoogleFonts.cairo(
                            fontSize: 11.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DynamicPressable(
                  onTap: () => widget.onTabChange(5),
                  child: Text(
                    'عرض الكل ←',
                    style: GoogleFonts.cairo(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFD6C2F5),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 8),

        if (todayTasks.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x25FFFFFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x30FFFFFF), width: 1.0),
            ),
            child: Center(
              child: Text(
                'لا توجد مهام لليوم — نهار خفيف ومرتاح 🌤️',
                style: GoogleFonts.tajawal(
                  fontSize: 13.0,
                  color: Colors.white70,
                ),
              ),
            ),
          )
        else
          TasksTimelineView(
            tasks: todayTasks.take(5).toList(),
            onToggle: (task) => data.toggleTask(task),
            onTap: (task) => _showTaskDetailSheet(context, task, data),
          ),
      ],
    );
  }

  // ================= 4. كارت المساعد الذكي البرمجي بالمتجهات الدقيقة =================
  Widget _buildClayAiAssistantCard(BuildContext context, DataProvider data) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = w / 5.32; // exact aspect ratio from reference
        return SizedBox(
          width: w,
          height: h,
          child: CustomPaint(
            painter: const AiCardPainter(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  // 1. زر المايك البنفسجي مع مؤشر الموجات الصوتية على اليسار (في RTL)
                  DynamicPressable(
                    onTap: () async {
                      HapticFeedback.mediumImpact();
                      final result = await VoiceModal.show(
                        context,
                        transcribeOnly: true,
                      );
                      if (mounted) {
                        final text =
                            result?['transcript']?.toString() ??
                            result?['clean_text']?.toString();
                        if (text != null && text.trim().isNotEmpty) {
                          _promptController.text = text;
                          _handlePromptSubmit(data);
                        }
                      }
                    },
                    pressedScale: 0.90,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFF561EB6),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x45561EB6),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mic_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // أعمدة الموجات الصوتية البنفسجية
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildWaveBar(10),
                      const SizedBox(width: 2.5),
                      _buildWaveBar(18),
                      const SizedBox(width: 2.5),
                      _buildWaveBar(24),
                      const SizedBox(width: 2.5),
                      _buildWaveBar(14),
                      const SizedBox(width: 2.5),
                      _buildWaveBar(8),
                    ],
                  ),

                  const SizedBox(width: 12),

                  // 2. النصوص التوجيهية في الوسط
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _promptFocus.requestFocus(),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'المساعد الذكي لتدوين يومك',
                                style: GoogleFonts.cairo(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF241046),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text('✨', style: TextStyle(fontSize: 13)),
                            ],
                          ),
                          Text(
                            'أكتب ملاحظة سريعة عن يومك...',
                            style: GoogleFonts.tajawal(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF674F85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaveBar(double height) {
    return Container(
      width: 3.5,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF7A3FE0),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  // ================= 6. الصف الخامس: التاريخ، النقاط، واقتراح المساعد البرمجي =================
  Widget _buildMiddlePillsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. التاريخ على اليمين (في RTL)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7FE),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEFE6FC), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x153A146E),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'السبت، 15 نوفمبر',
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF220D45),
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.calendar_today_rounded,
                size: 15,
                color: Color(0xFF561EB6),
              ),
            ],
          ),
        ),

        const SizedBox(width: 6),

        // 2. النقاط في الوسط
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7FE),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEFE6FC), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x153A146E),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7.5,
                height: 7.5,
                decoration: const BoxDecoration(
                  color: Color(0xFF561EB6),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 5.5,
                height: 5.5,
                decoration: const BoxDecoration(
                  color: Color(0xFFBCA6E5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 5.5,
                height: 5.5,
                decoration: const BoxDecoration(
                  color: Color(0xFFBCA6E5),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 6),

        // 3. اقتراح المساعد الذكي على اليسار (في RTL)
        Expanded(
          child: DynamicPressable(
            onTap: () {
              HapticFeedback.lightImpact();
              _promptController.text = 'قراءة كتاب';
              _promptFocus.requestFocus();
            },
            pressedScale: 0.95,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6.5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF7FE),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEFE6FC), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x153A146E),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFF561EB6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFB800),
                      size: 15,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'المساعد الذكي',
                          style: GoogleFonts.cairo(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF220D45),
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'اقتراح اليوم: قراءة كتاب',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.tajawal(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF674F85),
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_left_rounded,
                    size: 16,
                    color: Color(0xFF561EB6),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ================= 6. شريط الإدخال السريع =================
  Widget _buildNativePromptBar(DataProvider data) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7FE),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFEFE5FC), width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1842147E),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. اليمين في RTL: النجمة الذهبية المتلألئة
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFFFB800),
              size: 21,
            ),
          ),

          // 2. الوسط: حقل الإدخال النصي
          Expanded(
            child: TextField(
              controller: _promptController,
              focusNode: _promptFocus,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _handlePromptSubmit(data),
              style: GoogleFonts.tajawal(fontSize: 13.5, color: AppColors.ink),
              decoration: InputDecoration(
                hintText: 'اكتب ملاحظة أو تحدي مع مساعدك ...',
                hintStyle: GoogleFonts.tajawal(
                  fontSize: 12.5,
                  color: AppColors.inkFaint,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                fillColor: Colors.transparent,
              ),
            ),
          ),

          // 3. اليسار في RTL: زر الإرسال بالطائرة الورقية
          Padding(
            padding: const EdgeInsets.only(left: 6, right: 6),
            child: DynamicPressable(
              onTap: () => _handlePromptSubmit(data),
              pressedScale: 0.90,
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: Color(0xFF561EB6),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x40561EB6),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Transform.rotate(
                          angle: -0.4,
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= 7. المحتوى الموسع عند النقر على السهم =================
  Widget _buildExpandedSection(
    BuildContext context,
    DataProvider data,
    List<TaskModel> todayTasks,
    dynamic topGoal,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // شريط التدوين السريع في القسم الموسع
          _buildNativePromptBar(data),
          const SizedBox(height: 18),

          // العوالم الأربعة
          const SectionHeader(
            title: 'العوالم الأربعة',
            subtitle: 'انقر على أي عالم لتفاصيل أكثر',
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.82,
            children: [
              WorldCard(
                kind: WorldKind.health,
                title: 'الصحة',
                metric: data.healthItems.isNotEmpty
                    ? '${data.healthItems.length} تدوينات'
                    : 'هادئة',
                caption: data.healthItems.isNotEmpty
                    ? data.healthItems.first.title
                    : 'سجّل نومك وصحتك',
                onTap: () => widget.onTabChange(1),
              ),
              WorldCard(
                kind: WorldKind.habits,
                title: 'العادات',
                metric: data.habits.isNotEmpty
                    ? 'ستريك ${data.habits.first.streak} يوم 🔥'
                    : 'ابدأ عادة جديدة',
                caption: data.habits.isNotEmpty
                    ? data.habits.first.title
                    : 'قول: «ندير سبور كل يوم»',
                onTap: () => widget.onTabChange(2),
              ),
              WorldCard(
                kind: WorldKind.goals,
                title: 'الأهداف',
                metric: topGoal != null
                    ? '${topGoal.progress}٪ من هدفك'
                    : 'حدد هدفاً',
                caption: topGoal != null
                    ? topGoal.title
                    : 'قول: «حاب نوصل لـ…»',
                onTap: () => widget.onTabChange(3),
              ),
              WorldCard(
                kind: WorldKind.finances,
                title: 'الفلوس',
                metric: data.finances.isNotEmpty
                    ? '${data.totalExpenses.toStringAsFixed(0)} د.ج'
                    : 'سجّل مصاريفك',
                caption: data.finances.isNotEmpty
                    ? 'انقر للاطلاع على الميزانية'
                    : 'سجل مشترياتك',
                onTap: () => widget.onTabChange(4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
