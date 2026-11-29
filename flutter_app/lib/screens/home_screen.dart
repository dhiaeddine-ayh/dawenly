import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/design_system/daftar_topbar.dart';
import '../core/design_system/daftar_bottom_nav.dart';
import '../core/design_system/daftar_fabs.dart';
import '../providers/data_provider.dart';
import '../widgets/dw_bottom_nav.dart';
import '../widgets/dw_sidebar.dart';
import '../widgets/more_sheet.dart';
import '../widgets/notif_modal.dart';
import '../widgets/voice_modal.dart';
import 'chat_screen.dart';
import 'tabs/overview_tab.dart';
import 'tabs/health_tab.dart';
import 'tabs/habits_tab.dart';
import 'tabs/goals_tab.dart';
import 'tabs/finances_tab.dart';
import 'tabs/tasks_tab.dart';
import 'tabs/dafter_tab.dart';
import 'tabs/assets_tab.dart';
import 'tabs/about_tab.dart';
import 'tabs/settings_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  DwTab _currentTab = DwTab.overview;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider>().loadAll();
    });
  }

  void _onTabSelected(DwTab tab) {
    setState(() => _currentTab = tab);
  }

  void _openMoreSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MoreSheet(
        onSelectTab: (tab) => setState(() => _currentTab = tab),
        onReportIssue: _openReportModal,
        onAiSettings: () => setState(() => _currentTab = DwTab.settings),
      ),
    );
  }

  void _openReportModal() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.hairline, width: 1.0),
        ),
        title: Text(
          'بلّغ عن مشكلة 🐞',
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.ink,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'إذا واجهتك أي مشكلة أو كان لديك اقتراح، اكتبه وسنتابعه فوراً.',
              style: GoogleFonts.tajawal(
                fontSize: 12.5,
                color: AppColors.inkMuted,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان المشكلة أو الملاحظة',
                hintText: 'مثال: خطأ في إضافة هدف',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'التفاصيل',
                hintText: 'اشرح ما حدث بالتفصيل...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: GoogleFonts.tajawal(color: AppColors.inkMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            onPressed: () async {
              final title = titleController.text.trim();
              final desc = descController.text.trim();
              if (title.isNotEmpty) {
                final fullMsg = desc.isNotEmpty ? '$title\n\n$desc' : title;
                await context.read<DataProvider>().reportIssue(
                  fullMsg,
                  page: '/flutter-home',
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إرسال تقريرك بنجاح، شكراً لك! 🙏'),
                      backgroundColor: AppColors.brand,
                    ),
                  );
                }
              }
            },
            child: Text(
              'إرسال',
              style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRefresh() async {
    await context.read<DataProvider>().loadAll();
  }

  Widget _buildCurrentView() {
    switch (_currentTab) {
      case DwTab.overview:
        return OverviewTab(
          onTabChange: (index) {
            final tabMap = [
              DwTab.overview,
              DwTab.health,
              DwTab.habits,
              DwTab.goals,
              DwTab.finances,
              DwTab.tasks,
              DwTab.dafter,
              DwTab.settings,
            ];
            if (index >= 0 && index < tabMap.length) {
              setState(() => _currentTab = tabMap[index]);
            }
          },
        );
      case DwTab.health:
        return const HealthTab();
      case DwTab.habits:
        return const HabitsTab();
      case DwTab.goals:
        return const GoalsTab();
      case DwTab.finances:
        return const FinancesTab();
      case DwTab.tasks:
        return const TasksTab();
      case DwTab.dafter:
        return const DafterTab();
      case DwTab.assets:
        return const AssetsTab();
      case DwTab.ask:
        return const ChatScreen();
      case DwTab.files:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              '📎 مركز الملفات\nجاري تهيئته.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.inkMuted),
            ),
          ),
        );
      case DwTab.chats:
        return const ChatScreen();
      case DwTab.about:
        return const AboutTab();
      case DwTab.settings:
        return const SettingsTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final unread = data.unreadNotificationsCount;
    final isOverview = _currentTab == DwTab.overview;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        extendBodyBehindAppBar: isOverview,
        extendBody: true,
        backgroundColor: AppColors.paper,
        appBar: isOverview
            ? null
            : DaftarTopBar(
                userName: data.userName.isNotEmpty ? data.userName : 'دَوْلي',
                onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
                onRefresh: _handleRefresh,
                onNotificationsPressed: () => NotifModal.show(context),
                onStatsPressed: () =>
                    setState(() => _currentTab = DwTab.habits),
                onProfilePressed: () =>
                    setState(() => _currentTab = DwTab.settings),
                unreadNotificationsCount: unread,
              ),
        drawer: DwSidebar(
          currentTab: _currentTab,
          onSelectTab: (tab) {
            Navigator.pop(context);
            setState(() => _currentTab = tab);
          },
          onReportIssue: () {
            Navigator.pop(context);
            _openReportModal();
          },
          onAiSettings: () {
            Navigator.pop(context);
            setState(() => _currentTab = DwTab.settings);
          },
          onRefresh: _handleRefresh,
          onNotificationsPressed: () {
            Navigator.pop(context);
            NotifModal.show(context);
          },
          unreadNotificationsCount: unread,
        ),
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/illustrations/hero_misty_bg.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: Stack(
            children: [
              // محتوى الصفحة الحالية
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: KeyedSubtree(
                  key: ValueKey(_currentTab),
                  child: _buildCurrentView(),
                ),
              ),

              // الأزرار العائمة تظهر فقط في الصفحات الأخرى
              if (!isOverview)
                DaftarFabs(
                  onVoicePressed: () async {
                    final dataProvider = context.read<DataProvider>();
                    final result = await VoiceModal.show(
                      context,
                      transcribeOnly: true,
                    );
                    if (!mounted) return;
                    final text =
                        result?['transcript']?.toString() ??
                        result?['clean_text']?.toString();
                    if (text != null && text.trim().isNotEmpty) {
                      if (_currentTab != DwTab.overview) {
                        setState(() => _currentTab = DwTab.overview);
                      }
                      dataProvider.appendVoiceTranscriptToComposer(text);
                    }
                  },
                  onToolsPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatScreen()),
                    );
                  },
                ),
            ],
          ),
        ),
        bottomNavigationBar: DaftarBottomNav(
          currentTab: _currentTab,
          onTabSelected: _onTabSelected,
          onMorePressed: _openMoreSheet,
        ),
      ),
    );
  }
}
