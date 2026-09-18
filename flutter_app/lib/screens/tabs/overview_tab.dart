import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/design_system/sketch_card.dart';
import '../../core/design_system/sketch_chip.dart';
import '../../core/design_system/sketch_button.dart';
import '../../core/design_system/section_header.dart';
import '../../core/design_system/composer_card.dart';
import '../../core/design_system/world_card.dart';
import '../../models/task_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../../widgets/voice_modal.dart';

class OverviewTab extends StatelessWidget {
  final Function(int) onTabChange;

  const OverviewTab({super.key, required this.onTabChange});

  String _getGreeting(String? userName) {
    final namePart = (userName != null && userName.trim().isNotEmpty)
        ? ' يا ${userName.trim().split(" ").first}'
        : '';
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير$namePart 👋';
    if (hour < 18) return 'واش راك اليوم$namePart 👋';
    return 'مساء الخير$namePart 🌙';
  }

  String _formatTimeAgo(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 2) return 'درك';
    if (diff.inMinutes < 60) return 'عندو ${diff.inMinutes} د';
    if (diff.inHours < 24 && dt.day == now.day) {
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return 'اليوم $h:$m';
    }
    if (diff.inDays == 1 || (diff.inHours < 48 && dt.day == now.day - 1)) {
      return 'البارح';
    }
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  void _showStreakSheet(BuildContext context, int streak) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🔥', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(
                  'ستريك $streak ${streak == 1 ? "يوم" : "أيام"} متابعة!',
                  style: GoogleFonts.lemonada(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'كي راك مكمل تدون كل يوم وتتبع عاداتك، راك تبني فتركيزك وتوصل لأهدافك حبة حبة 🌿',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.tajawal(
                    fontSize: 14,
                    color: AppColors.inkMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                SketchButton.primary(
                  text: 'شوف العادات والستريك ←',
                  onPressed: () {
                    Navigator.pop(ctx);
                    onTabChange(2);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCostSheet(BuildContext context, DataProvider data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text('💸', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: 8),
                    Text(
                      'ملخص واش صرفت هذا الشهر',
                      style: GoogleFonts.lemonada(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.financesWash,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.financesTint, width: 1.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'مجموع المصاريف:',
                        style: GoogleFonts.tajawal(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        '${data.totalExpenses.toStringAsFixed(0)} د.ج',
                        style: GoogleFonts.lemonada(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.financesDeep,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${data.finances.length} عمليات مسجلة في سجل الفلوس والميزانية.',
                  style: GoogleFonts.tajawal(fontSize: 13, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 20),
                SketchButton.primary(
                  text: 'افتح سجل الفلوس والميزانية ←',
                  onPressed: () {
                    Navigator.pop(ctx);
                    onTabChange(4);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDateSheet(BuildContext context, String today) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🗓️', style: TextStyle(fontSize: 44)),
                const SizedBox(height: 10),
                Text(
                  'تاريخ اليوم: $today',
                  style: GoogleFonts.lemonada(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '«نهار جديد وفرصة جديدة باه ترتب أولوياتك وتقدم خطوة للقدام.»',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.tajawal(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: AppColors.inkMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                SketchButton.secondary(
                  text: '✓ غلق',
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTaskDetailSheet(BuildContext context, TaskModel task, DataProvider data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: GoogleFonts.lemonada(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                          decoration: task.done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(ctx),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close, size: 20, color: AppColors.inkMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: task.done ? AppColors.brandTint.withOpacity(0.3) : AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Text(
                        task.done ? '✅ مخدومة' : '⏳ قيد الخدمة',
                        style: GoogleFonts.tajawal(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (task.time != null && task.time!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.goalsWash,
                          borderRadius: BorderRadius.circular(8),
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
                  Text('الملاحظة:', style: GoogleFonts.tajawal(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.inkMuted)),
                  const SizedBox(height: 3),
                  Text(task.note!, style: GoogleFonts.tajawal(fontSize: 13.5, color: AppColors.ink)),
                ],
                if (task.resources != null && task.resources!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('📎 الروابط والمراجع:', style: GoogleFonts.tajawal(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.inkMuted)),
                  const SizedBox(height: 3),
                  Text(task.resources!, style: GoogleFonts.tajawal(fontSize: 13, color: AppColors.brand)),
                ],
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SketchButton.primary(
                        text: task.done ? '↩️ رجعها للانتظار' : '✓ كملتها',
                        onPressed: () {
                          data.toggleTask(task);
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    SketchButton.ghost(
                      text: '🗑️ نحيها',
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

  void _showAddQuickTaskSheet(BuildContext context, DataProvider data) {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
          ),
          child: SafeArea(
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
                        '📋 زيد مهمة لليوم',
                        style: GoogleFonts.lemonada(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(ctx),
                        child: const Icon(Icons.close, size: 20, color: AppColors.inkMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    style: GoogleFonts.tajawal(fontSize: 14.5, color: AppColors.ink),
                    decoration: InputDecoration(
                      hintText: 'واش هي المهمة اللي راك معول ديرها اليوم؟',
                      hintStyle: GoogleFonts.tajawal(fontSize: 13.5, color: AppColors.inkFaint),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.brand, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: timeCtrl,
                    style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.ink),
                    decoration: InputDecoration(
                      hintText: 'الوقت اختياري (مثال: 15:30)',
                      hintStyle: GoogleFonts.tajawal(fontSize: 13, color: AppColors.inkFaint),
                      prefixIcon: const Icon(Icons.access_time, size: 20, color: AppColors.inkMuted),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.brand, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SketchButton.primary(
                    text: '✓ حفظ المهمة',
                    onPressed: () async {
                      final title = titleCtrl.text.trim();
                      if (title.isNotEmpty) {
                        await data.addQuickTask(
                          title,
                          time: timeCtrl.text.trim().isNotEmpty ? timeCtrl.text.trim() : null,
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
      ),
    );
  }

  Color _domainBg(String domain) {
    switch (domain) {
      case 'health':
        return AppColors.health.withOpacity(0.12);
      case 'finances':
        return AppColors.finances.withOpacity(0.12);
      case 'habits':
        return AppColors.habits.withOpacity(0.12);
      case 'goals':
        return AppColors.goals.withOpacity(0.12);
      default:
        return AppColors.surfaceCard;
    }
  }

  Color _domainBorder(String domain) {
    switch (domain) {
      case 'health':
        return AppColors.health.withOpacity(0.4);
      case 'finances':
        return AppColors.finances.withOpacity(0.4);
      case 'habits':
        return AppColors.habits.withOpacity(0.4);
      case 'goals':
        return AppColors.goals.withOpacity(0.4);
      default:
        return AppColors.hairline;
    }
  }

  void _navigateToDomain(String domain) {
    switch (domain) {
      case 'health':
        onTabChange(1);
        break;
      case 'habits':
        onTabChange(2);
        break;
      case 'goals':
        onTabChange(3);
        break;
      case 'finances':
        onTabChange(4);
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final data = context.watch<DataProvider>();

    final user = auth.user;
    final effectiveName = (data.userName.isNotEmpty && data.userName != 'مستخدم')
        ? data.userName
        : ((user?.name.isNotEmpty == true && user?.name != 'مستخدم دوّنلي') ? user?.name ?? '' : '');
    final streak = data.computedStreak;
    final today = user?.today ?? DateTime.now().toIso8601String().substring(0, 10);

    // بيانات العوالم الأربعة
    final habitsDone = data.habits.where((h) => h.logs.isNotEmpty).length;
    final topGoal = data.goals.isNotEmpty ? data.goals.first : null;
    final todayTasks = data.todayTasks;
    final recentActs = data.recentActivities;

    return RefreshIndicator(
      onRefresh: () => data.loadAll(),
      color: AppColors.brand,
      backgroundColor: AppColors.surfaceCard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 120),
        children: [
          // 1. رأس الصفحة: الترحيب والبادجات (page-head)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(effectiveName),
                style: GoogleFonts.lemonada(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                streak > 0
                    ? 'هاهي حياتك مرتبة — لحد الساعة.'
                    : 'ابدا بخطوة صغيرة — احكيلي على نهارك.',
                style: GoogleFonts.tajawal(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.inkMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              // صف البادجات البيضاوية التفاعلية (date, streak, cost)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SketchChip.date(
                    date: today,
                    onTap: () => _showDateSheet(context, today),
                  ),
                  SketchChip.streak(
                    streak: '$streak ${streak == 1 ? "يوم" : "أيام"}',
                    onTap: () => _showStreakSheet(context, streak),
                  ),
                  SketchChip.cost(
                    cost: data.totalExpenses > 0
                        ? '${data.totalExpenses.toStringAsFixed(0)} د.ج'
                        : '٠ د.ج',
                    onTap: () => _showCostSheet(context, data),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 2. كارت الكومبوزر السكتش المرسوم باليد (احكيلي واش درت اليوم...)
          ComposerCard(
            controller: data.composerController,
            onSubmit: (text) async {
              final result = await data.runAgentLog(text);
              if (context.mounted) {
                final reply = result?['reply']?.toString() ??
                    (result != null && result['receipts'] != null && (result['receipts'] as List).isNotEmpty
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
                  ),
                );
              }
              return result;
            },
            onRecordVoice: () async {
              final result = await VoiceModal.show(context, transcribeOnly: true);
              return result?['transcript']?.toString() ?? result?['clean_text']?.toString();
            },
          ),

          // 3. قسم "العوالم الأربعة"
          const SectionHeader(
            title: 'العوالم الأربعة',
            subtitle: 'كليكي على أي عالم باه تشوف تفاصيلو',
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85,
            children: [
              WorldCard(
                kind: WorldKind.health,
                title: 'الصحة',
                metric: data.healthItems.isNotEmpty
                    ? '${data.healthItems.length} تدوينات'
                    : 'مازالت هادية',
                caption: data.healthItems.isNotEmpty
                    ? data.healthItems.first.title
                    : 'احكيلي على رقادك وصحتك',
                onTap: () => onTabChange(1),
              ),
              WorldCard(
                kind: WorldKind.habits,
                title: 'العادات',
                metric: data.habits.isNotEmpty
                    ? 'ستريك ${data.habits.first.streak} يوم 🔥'
                    : 'ابدا عادة جديدة',
                caption: data.habits.isNotEmpty
                    ? '${data.habits.first.title} · $habitsDone/${data.habits.length} اليوم'
                    : 'قول لدوّنلي «ندير سبور كل يوم»',
                onTap: () => onTabChange(2),
              ),
              WorldCard(
                kind: WorldKind.goals,
                title: 'الأهداف',
                metric: topGoal != null
                    ? '${topGoal.progress}٪ من هدفك'
                    : 'حدد هدف',
                caption: topGoal != null
                    ? topGoal.title
                    : 'قول لدوّنلي «حاب نوصل لـ…»',
                onTap: () => onTabChange(3),
              ),
              WorldCard(
                kind: WorldKind.finances,
                title: 'الفلوس',
                metric: data.finances.isNotEmpty
                    ? 'صرفت ${data.totalExpenses.toStringAsFixed(0)} د.ج'
                    : 'سجّل أول مصاريف',
                caption: data.finances.isNotEmpty
                    ? 'كليكي باه تشوف واش صرفت هذا الشهر'
                    : 'قول لدوّنلي «صرفت 200 على الماكلة»',
                onTap: () => onTabChange(4),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 4. قسم "مهام اليوم"
          SectionHeader(
            title: '📋 مهام اليوم',
            actionText: 'كامل المهام ←',
            onAction: () => onTabChange(5),
          ),
          SketchCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            margin: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${todayTasks.length} مهام لليوم',
                      style: GoogleFonts.tajawal(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    InkWell(
                      onTap: () => _showAddQuickTaskSheet(context, data),
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.add, size: 16, color: AppColors.brand),
                            const SizedBox(width: 2),
                            Text(
                              '＋ مهمة جديدة',
                              style: GoogleFonts.tajawal(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brand,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (todayTasks.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Text(
                        'ماكانش مهام اليوم — نهار خفيف 🌤️',
                        style: GoogleFonts.tajawal(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.inkFaint,
                        ),
                      ),
                    ),
                  )
                else
                  ...todayTasks.take(5).map((task) {
                    return InkWell(
                      onTap: () => _showTaskDetailSheet(context, task, data),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          children: [
                            Checkbox(
                              value: task.done,
                              activeColor: AppColors.brand,
                              onChanged: (_) => data.toggleTask(task),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                task.title,
                                style: GoogleFonts.tajawal(
                                  fontSize: 14,
                                  decoration: task.done ? TextDecoration.lineThrough : null,
                                  color: task.done ? AppColors.inkFaint : AppColors.ink,
                                ),
                              ),
                            ),
                            if (task.time != null && task.time!.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.goalsWash,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.goalsTint),
                                ),
                                child: Text(
                                  '⏰ ${task.time}',
                                  style: GoogleFonts.tajawal(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.goalsDeep,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),

          // 5. قسم "آخر ما دوّنت" (الفيد الموحد)
          const SectionHeader(
            title: 'آخر ما دوّنت',
          ),
          if (recentActs.isEmpty)
            SketchCard(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'دفترك مازال فارغ — سجّل أول خاطرة من الفوق ✍️',
                  style: GoogleFonts.tajawal(
                    fontSize: 13,
                    color: AppColors.inkFaint,
                  ),
                ),
              ),
            )
          else
            ...recentActs.take(6).map(
                  (act) => InkWell(
                    onTap: () => _navigateToDomain(act.domain),
                    borderRadius: BorderRadius.circular(16),
                    child: SketchCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  act.text,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.tajawal(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.ink,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _formatTimeAgo(act.dateTime),
                                style: GoogleFonts.tajawal(
                                  fontSize: 11,
                                  color: AppColors.inkFaint,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _domainBg(act.domain),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: _domainBorder(act.domain), width: 1.1),
                            ),
                            child: Text(
                              act.chipText,
                              style: GoogleFonts.tajawal(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

