import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/design_system/sketch_button.dart';
import '../../core/design_system/sketch_card.dart';
import '../../models/profile_fact.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';

class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  void _showAddFactModal(BuildContext context, {String? defaultCategory, String? initialKey, String? initialValue}) {
    final keyController = TextEditingController(text: initialKey ?? '');
    final valueController = TextEditingController(text: initialValue ?? '');
    String selectedCategory = defaultCategory ?? 'هوية';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: AppColors.ink, width: 2.5)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'إضافة معلومة جديدة للذاكرة 🧠',
                        style: GoogleFonts.lemonada(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.inkMuted),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'اختر القسم:',
                    style: GoogleFonts.tajawal(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ProfileFact.categories.values.map((cat) {
                      final isSelected = selectedCategory == cat.key;
                      return ChoiceChip(
                        label: Text('${cat.emoji} ${cat.label}'),
                        selected: isSelected,
                        selectedColor: AppColors.brandWash,
                        backgroundColor: AppColors.surfaceCard,
                        side: BorderSide(
                          color: isSelected ? AppColors.brand : AppColors.inkFaint,
                          width: isSelected ? 1.8 : 1.0,
                        ),
                        labelStyle: GoogleFonts.tajawal(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? AppColors.brandDeep : AppColors.ink,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setModalState(() => selectedCategory = cat.key);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: keyController,
                    style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.ink),
                    decoration: InputDecoration(
                      labelText: 'الموضوع أو الخاصية (Key)',
                      hintText: 'مثلاً: الوظيفة، الجامعة، الحساسية، الهواية…',
                      labelStyle: GoogleFonts.tajawal(color: AppColors.inkMuted),
                      hintStyle: GoogleFonts.tajawal(color: AppColors.inkFaint, fontSize: 12),
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: valueController,
                    style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.ink),
                    decoration: InputDecoration(
                      labelText: 'القيمة أو التفاصيل (Value)',
                      hintText: 'مثلاً: مهندس برمجيات، جامعة باب الزوار، الفراولة…',
                      labelStyle: GoogleFonts.tajawal(color: AppColors.inkMuted),
                      hintStyle: GoogleFonts.tajawal(color: AppColors.inkFaint, fontSize: 12),
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SketchButton(
                    text: 'حفظ المعلومة في الذاكرة ✨',
                    icon: const Icon(Icons.check, size: 18, color: Colors.white),
                    onPressed: () {
                      final k = keyController.text.trim();
                      final v = valueController.text.trim();
                      if (k.isNotEmpty && v.isNotEmpty) {
                        context.read<DataProvider>().addProfileFact(
                              selectedCategory,
                              k,
                              v,
                            );
                        final kLow = k.toLowerCase();
                        if (kLow == 'الاسم' || kLow == 'اسم' || kLow == 'name') {
                          context.read<AuthProvider>().updateUserName(v);
                        }
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'تم حفظ "$k: $v" في ذاكرة دوّنلي! 🧠',
                              style: GoogleFonts.tajawal(),
                            ),
                            backgroundColor: AppColors.brandDeep,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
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

  void _showEditCoreFactDialog(
    BuildContext context, {
    required String title,
    required String keyName,
    required String currentValue,
    required String category,
  }) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: AppColors.paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.ink, width: 2),
          ),
          title: Text(
            title,
            style: GoogleFonts.lemonada(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.ink,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.ink),
            decoration: InputDecoration(
              labelText: keyName,
              filled: true,
              fillColor: AppColors.surfaceCard,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'إلغاء',
                style: GoogleFonts.tajawal(color: AppColors.inkMuted),
              ),
            ),
            SketchButton(
              text: 'تعديل',
              onPressed: () {
                final val = controller.text.trim();
                if (val.isNotEmpty) {
                  context.read<DataProvider>().addProfileFact(category, keyName, val);
                  final kLow = keyName.toLowerCase();
                  if (kLow == 'الاسم' || kLow == 'اسم' || kLow == 'name') {
                    context.read<AuthProvider>().updateUserName(val);
                  }
                  Navigator.pop(ctx);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final facts = data.profileFacts;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.paper,
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.ink, width: 2),
          ),
          elevation: 3,
          onPressed: () => _showAddFactModal(context),
          icon: const Icon(Icons.add, size: 20),
          label: Text(
            'إضافة معلومة',
            style: GoogleFonts.tajawal(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            // 1. Header banner
            _buildHeaderCard(context, facts.length),

            const SizedBox(height: 16),

            // 2. Core Identity Cards (Name, Country, Currency)
            _buildCoreFactsRow(context, data),

            const SizedBox(height: 20),

            // 3. AI Learning Tip Banner
            _buildLearningTipBanner(),

            const SizedBox(height: 20),

            // 4. Categorized Facts List
            if (facts.isEmpty)
              _buildEmptyFactsState(context)
            else
              ..._buildCategorizedSections(context, data, facts),

            const SizedBox(height: 80), // spacing for FAB
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, int totalFacts) {
    return SketchCard(
      backgroundColor: AppColors.surfaceCard,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.brandWash,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child: const Text('🧠', style: TextStyle(fontSize: 26)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'دوّنلي يعرف عنك',
                          style: GoogleFonts.lemonada(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.brand,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.ink, width: 1.2),
                        ),
                        child: Text(
                          '$totalFacts معلومة',
                          style: GoogleFonts.tajawal(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الذاكرة الدائمة لمساعدك الذكي، يعرف تفاصيلك تلقائياً ليقدم لك إجابات دقيقة ومخصصة.',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      color: AppColors.inkMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoreFactsRow(BuildContext context, DataProvider data) {
    final name = data.userName;
    final country = data.userCountry;
    final currency = data.userCurrency;

    return Row(
      children: [
        Expanded(
          child: _buildCoreCard(
            context,
            emoji: '👤',
            title: 'الاسم',
            value: name,
            onTap: () => _showEditCoreFactDialog(
              context,
              title: 'تعديل اسم المستخدم',
              keyName: 'الاسم',
              currentValue: name,
              category: 'هوية',
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildCoreCard(
            context,
            emoji: '🌍',
            title: 'البلد',
            value: country,
            onTap: () => _showEditCoreFactDialog(
              context,
              title: 'تعديل البلد / الجنسية',
              keyName: 'البلد',
              currentValue: country,
              category: 'هوية',
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildCoreCard(
            context,
            emoji: '💱',
            title: 'العملة',
            value: currency,
            onTap: () => _showEditCoreFactDialog(
              context,
              title: 'تعديل العملة الأساسية',
              keyName: 'العملة',
              currentValue: currency,
              category: 'تفضيلات',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCoreCard(
    BuildContext context, {
    required String emoji,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.ink, width: 1.8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A34302A),
              offset: Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  title,
                  style: GoogleFonts.tajawal(
                    fontSize: 11,
                    color: AppColors.inkMuted,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.tajawal(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: AppColors.brandDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningTipBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4A373), width: 1.5),
      ),
      child: Row(
        children: [
          const Text('💡', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'كلما دوّنت يومياتك أو تحدثت مع دوّنلي في الشات، يتعلم تفاصيلك ويحدّث هذه الذاكرة تلقائياً.',
              style: GoogleFonts.tajawal(
                fontSize: 11.5,
                color: AppColors.ink,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCategorizedSections(
    BuildContext context,
    DataProvider data,
    List<ProfileFact> facts,
  ) {
    final widgets = <Widget>[];

    for (final catMeta in ProfileFact.categories.values) {
      final catFacts = facts.where((f) => f.category == catMeta.key).toList();
      if (catFacts.isEmpty) continue;

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(catMeta.emoji, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Text(
                    catMeta.label,
                    style: GoogleFonts.lemonada(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.brandWash,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.inkFaint, width: 1),
                    ),
                    child: Text(
                      '${catFacts.length}',
                      style: GoogleFonts.tajawal(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandDeep,
                      ),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => _showAddFactModal(context, defaultCategory: catMeta.key),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, size: 14, color: AppColors.brandDeep),
                      Text(
                        'إضافة',
                        style: GoogleFonts.tajawal(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandDeep,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      widgets.add(
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: catFacts.map((fact) => _buildFactChip(context, data, fact)).toList(),
        ),
      );
    }

    return widgets;
  }

  Widget _buildFactChip(BuildContext context, DataProvider data, ProfileFact fact) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.ink, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A34302A),
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RichText(
            text: TextSpan(
              style: GoogleFonts.tajawal(fontSize: 12.5, color: AppColors.ink),
              children: [
                TextSpan(
                  text: '${fact.key}: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: fact.value,
                  style: const TextStyle(color: AppColors.brandDeep),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              data.deleteProfileFact(fact.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'تم حذف "${fact.key}" من الذاكرة 🗑️',
                    style: GoogleFonts.tajawal(),
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            borderRadius: BorderRadius.circular(99),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red.shade300, width: 1),
              ),
              child: Icon(
                Icons.close,
                size: 13,
                color: Colors.red.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFactsState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.brandWash,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child: const Text('📝', style: TextStyle(fontSize: 34)),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد معلومات مسجلة بعد',
              style: GoogleFonts.lemonada(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'تحدث مع دوّنلي في الشات وأخبره عن نفسك، أو اضغط الزر بالأسفل لإضافة معلومة يدوياً.',
              textAlign: TextAlign.center,
              style: GoogleFonts.tajawal(
                fontSize: 12.5,
                color: AppColors.inkMuted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
