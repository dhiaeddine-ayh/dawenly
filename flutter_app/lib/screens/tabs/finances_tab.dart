import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/design_system/sketch_card.dart';
import '../../core/design_system/sketch_button.dart';
import '../../models/finance_item.dart';
import '../../providers/data_provider.dart';

const List<String> _arMonths = [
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
  'ديسمبر'
];

const Map<String, String> _catIconsExtended = {
  'طعام': '🍔',
  'أكل': '🍔',
  'مواصلات': '🚗',
  'سكن': '🏠',
  'بيت': '🏠',
  'فواتير': '💡',
  'صحة': '💊',
  'تسوق': '🛍️',
  'ترفيه': '🎮',
  'تعليم': '📚',
  'استثمار': '📈',
  'هدية': '🎁',
  'راتب': '💼',
  'شغل': '💼',
  'فريلانس': '💻',
  'عمل حر': '💻',
  'أخرى': '📦',
};

String _getCategoryIcon(String cat) {
  return _catIconsExtended[cat] ?? AppConstants.catIcons[cat] ?? '📦';
}

String _normalizeCurrency(String? cur) {
  if (cur == null || cur.isEmpty) return 'دينار';
  final c = cur.toUpperCase();
  if (c == 'DZD' || c == 'دينار' || c == 'د.ج' || c == 'دج' || c == 'EGP' || c == 'جنيه' || c == 'ج.م') {
    return 'دينار';
  }
  if (c == 'EUR' || cur == 'يورو' || cur.contains('يورو')) return 'يورو';
  if (c == 'USD' || cur == 'دولار' || cur.contains('دولار')) return 'دولار';
  if (c == 'CAD' || cur == 'كندي' || cur.contains('كندي')) return 'دولار كندي';
  if (c == 'GBP' || cur == 'إسترليني' || cur.contains('إسترليني')) return 'إسترليني';
  return 'دينار';
}

String _normalizeCategory(String? cat) {
  if (cat == null || cat.isEmpty) return 'أخرى';
  if (_catIconsExtended.containsKey(cat)) return cat;
  return 'أخرى';
}

class FinancesTab extends StatefulWidget {
  const FinancesTab({super.key});

  @override
  State<FinancesTab> createState() => _FinancesTabState();
}

class _FinancesTabState extends State<FinancesTab> {
  // Budget Form
  final TextEditingController _budgetCtrl = TextEditingController();
  final TextEditingController _goalCtrl = TextEditingController();
  bool _budgetInputsInitialized = false;

  // Quick Add Form
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  String _newDirection = 'expense';
  String _newCurrency = 'دينار';
  String _newCategory = 'أكل';

  // Filters
  String _filterDir = 'all'; // all, expense, income
  String _filterCat = 'all'; // all or specific category
  String _filterRange = 'all'; // all, lt1000, 1000-3000, 3000-5000, gt5000
  String _filterQuery = '';
  int _displayLimit = 20;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _listSectionKey = GlobalKey();

  @override
  void dispose() {
    _budgetCtrl.dispose();
    _goalCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  double _currencyRate(String? cur, DataProvider data) {
    if (cur == null || cur == 'دينار' || cur == 'DZD' || cur == 'د.ج' || cur == 'دج' || cur == 'EGP' || cur == 'جنيه') return 1.0;
    if (cur == 'يورو' || cur == 'EUR') return 240.0;
    if (cur == 'دولار' || cur == 'USD') return data.usdRate;
    if (cur == 'دولار كندي' || cur == 'CAD') return 155.0;
    if (cur == 'إسترليني' || cur == 'GBP') return 275.0;
    return 1.0;
  }

  double _finToDzd(FinanceItemModel f, DataProvider data) {
    return f.amount * _currencyRate(f.currency, data);
  }

  bool _isDZD(FinanceItemModel f) {
    if (f.currency == null) return true;
    final c = f.currency!.toUpperCase();
    return c == 'DZD' || c == 'دينار' || c == 'د.ج' || c == 'دج' || c == 'EGP' || c == 'جنيه';
  }

  String _formatAmount(double amt) {
    if (amt >= 1000000) {
      return '${(amt / 1000000).toStringAsFixed(1)}M';
    } else if (amt >= 1000) {
      return amt.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          );
    }
    return amt.toStringAsFixed(0);
  }

  void _filterToCategory(String cat) {
    setState(() {
      _filterCat = cat;
      _filterDir = 'expense';
      _displayLimit = 30;
    });

    // Scroll down to the transaction list smoothly
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_listSectionKey.currentContext != null) {
        Scrollable.ensureVisible(
          _listSectionKey.currentContext!,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _showEditFinanceModal(BuildContext context, FinanceItemModel item) {
    final editAmountCtrl = TextEditingController(text: item.amount.toStringAsFixed(0));
    final editNoteCtrl = TextEditingController(text: item.note ?? '');
    String editType = item.type;
    String editCat = _normalizeCategory(item.category);
    String editCur = _normalizeCurrency(item.currency);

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
            color: AppColors.paper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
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
                      'تعديل العملية ✏️',
                      style: GoogleFonts.lemonada(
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
                // Direction selector
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setModalState(() => editType = 'expense'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: editType == 'expense' ? AppColors.healthWash : AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: editType == 'expense' ? AppColors.health : AppColors.hairline,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'صرف ➖',
                            style: GoogleFonts.tajawal(
                              fontWeight: FontWeight.w700,
                              color: editType == 'expense' ? AppColors.healthDeep : AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => setModalState(() => editType = 'income'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: editType == 'income' ? AppColors.financesWash : AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: editType == 'income' ? AppColors.finances : AppColors.hairline,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'دخل ➕',
                            style: GoogleFonts.tajawal(
                              fontWeight: FontWeight.w700,
                              color: editType == 'income' ? AppColors.financesDeep : AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: TextField(
                        controller: editAmountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'المبلغ',
                          hintText: '١٥٠',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        isDense: true,
                        value: editCur,
                        decoration: const InputDecoration(
                          labelText: 'العملة',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'دينار',
                            child: Text('دينار (د.ج)', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                          DropdownMenuItem(
                            value: 'يورو',
                            child: Text('يورو €', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                          DropdownMenuItem(
                            value: 'دولار',
                            child: Text('دولار \$', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                          DropdownMenuItem(
                            value: 'دولار كندي',
                            child: Text('كندي \$', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                          DropdownMenuItem(
                            value: 'إسترليني',
                            child: Text('إسترليني £', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setModalState(() => editCur = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  isDense: true,
                  value: _catIconsExtended.containsKey(editCat) ? editCat : 'أخرى',
                  decoration: const InputDecoration(
                    labelText: 'التصنيف',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  items: _catIconsExtended.entries.map((e) {
                    return DropdownMenuItem(
                      value: e.key,
                      child: Text('${e.value} ${e.key}', overflow: TextOverflow.ellipsis, maxLines: 1),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setModalState(() => editCat = val);
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: editNoteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظة',
                    hintText: 'تفاصيل العملية…',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 20),
                SketchButton.primary(
                  text: 'حفظ التعديلات ✨',
                  onPressed: () async {
                    final amt = double.tryParse(editAmountCtrl.text.trim()) ?? 0.0;
                    if (amt <= 0) return;
                    await context.read<DataProvider>().updateFinance(
                          id: item.id,
                          amount: amt,
                          category: editCat,
                          type: editType,
                          note: editNoteCtrl.text.trim().isNotEmpty ? editNoteCtrl.text.trim() : null,
                          currency: editCur,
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

  void _showAddFinanceModal(BuildContext context) {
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
            color: AppColors.paper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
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
                      'عملية جديدة 💰',
                      style: GoogleFonts.lemonada(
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
                // Direction selector
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setModalState(() => _newDirection = 'expense'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _newDirection == 'expense' ? AppColors.healthWash : AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _newDirection == 'expense' ? AppColors.health : AppColors.hairline,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'صرف ➖',
                            style: GoogleFonts.tajawal(
                              fontWeight: FontWeight.w700,
                              color: _newDirection == 'expense' ? AppColors.healthDeep : AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => setModalState(() => _newDirection = 'income'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _newDirection == 'income' ? AppColors.financesWash : AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _newDirection == 'income' ? AppColors.finances : AppColors.hairline,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'دخل ➕',
                            style: GoogleFonts.tajawal(
                              fontWeight: FontWeight.w700,
                              color: _newDirection == 'income' ? AppColors.financesDeep : AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'المبلغ',
                          hintText: 'مثال: ١٥٠',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        isDense: true,
                        value: _normalizeCurrency(_newCurrency),
                        decoration: const InputDecoration(
                          labelText: 'العملة',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'دينار',
                            child: Text('دينار (د.ج)', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                          DropdownMenuItem(
                            value: 'يورو',
                            child: Text('يورو €', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                          DropdownMenuItem(
                            value: 'دولار',
                            child: Text('دولار \$', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                          DropdownMenuItem(
                            value: 'دولار كندي',
                            child: Text('كندي \$', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                          DropdownMenuItem(
                            value: 'إسترليني',
                            child: Text('إسترليني £', overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setModalState(() => _newCurrency = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  isDense: true,
                  value: _normalizeCategory(_newCategory),
                  decoration: const InputDecoration(
                    labelText: 'التصنيف',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  items: _catIconsExtended.entries.map((e) {
                    return DropdownMenuItem(
                      value: e.key,
                      child: Text('${e.value} ${e.key}', overflow: TextOverflow.ellipsis, maxLines: 1),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setModalState(() => _newCategory = val);
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظة (اختياري)',
                    hintText: 'تفاصيل العملية…',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 20),
                SketchButton.primary(
                  text: 'إضافة العملية ✨',
                  onPressed: () async {
                    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
                    if (amt <= 0) return;
                    final success = await context.read<DataProvider>().addFinance(
                          amount: amt,
                          category: _newCategory,
                          type: _newDirection,
                          note: _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
                          currency: _newCurrency,
                        );
                    if (success) {
                      _amountCtrl.clear();
                      _noteCtrl.clear();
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
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final finances = data.finances;

    // Date references
    final now = DateTime.now();
    final todayStr = now.toIso8601String().substring(0, 10);
    final curMonthKey = todayStr.substring(0, 7);
    final monthStart = '$curMonthKey-01';

    // Saturday-based start of the current week (matching public/app.js)
    final daysSinceSaturday = (now.weekday == DateTime.saturday) ? 0 : (now.weekday % 7 + 1);
    final weekStartDate = now.subtract(Duration(days: daysSinceSaturday));
    final weekStartStr = weekStartDate.toIso8601String().substring(0, 10);

    // Filtered expenses & calculations
    final weekExpense = finances
        .where((f) => f.type == 'expense' && f.date.compareTo(weekStartStr) >= 0 && _isDZD(f))
        .fold(0.0, (sum, f) => sum + f.amount);

    final mExpense = finances
        .where((f) => f.type == 'expense' && f.date.compareTo(monthStart) >= 0 && _isDZD(f))
        .fold(0.0, (sum, f) => sum + f.amount);

    final dayOfMonth = now.day;
    final avgDay = (mExpense / (dayOfMonth > 0 ? dayOfMonth : 1)).round();

    // Income breakdown by month (converted to DZD)
    final Map<String, double> incomeByMonth = {};
    final Map<String, double> curMonthIncByCurrency = {};

    for (final f in finances.where((f) => f.type == 'income')) {
      final mk = f.date.length >= 7 ? f.date.substring(0, 7) : '';
      if (mk.isNotEmpty) {
        final inDzd = _finToDzd(f, data);
        incomeByMonth[mk] = (incomeByMonth[mk] ?? 0.0) + inDzd;
      }
      if (mk == curMonthKey) {
        final cur = (f.currency == null || f.currency == 'DZD' || f.currency == 'دينار' || f.currency == 'د.ج' || f.currency == 'دج' || f.currency == 'EGP' || f.currency == 'جنيه') ? 'د.ج' : f.currency!;
        curMonthIncByCurrency[cur] = (curMonthIncByCurrency[cur] ?? 0.0) + f.amount;
      }
    }

    final monthIncome = (incomeByMonth[curMonthKey] ?? 0.0).round();
    final incCurStr = curMonthIncByCurrency.entries
        .map((e) => '${_formatAmount(e.value)} ${e.key}')
        .join(' · ');

    // Initialize budget inputs from DataProvider if not set
    if (!_budgetInputsInitialized && data.finBudget != null) {
      final b = data.finBudget!;
      if (b['budget'] != null) _budgetCtrl.text = b['budget'].toString();
      if (b['goal'] != null) _goalCtrl.text = b['goal'].toString();
      _budgetInputsInitialized = true;
    }

    // "الفلوس بتروح فين" - Monthly expenses by category
    final Map<String, double> byCatMonth = {};
    for (final f in finances.where((f) => f.type == 'expense' && f.date.compareTo(monthStart) >= 0 && _isDZD(f))) {
      final cat = f.category.isNotEmpty ? f.category : 'أخرى';
      byCatMonth[cat] = (byCatMonth[cat] ?? 0.0) + f.amount;
    }
    final catRows = byCatMonth.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final catTotal = catRows.fold(0.0, (sum, e) => sum + e.value);

    // "مصاريف الأسبوع" - Daily expenses for the 7 days
    final List<Map<String, dynamic>> weekBarsData = [];
    final arDayNames = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
    for (int i = 0; i < 7; i++) {
      final dayDate = weekStartDate.add(Duration(days: i));
      final dayIso = dayDate.toIso8601String().substring(0, 10);
      final daySum = finances
          .where((f) => f.type == 'expense' && f.date == dayIso && _isDZD(f))
          .fold(0.0, (sum, f) => sum + f.amount);
      weekBarsData.add({
        'day': arDayNames[i],
        'date': dayIso,
        'amount': daySum,
        'isToday': dayIso == todayStr,
      });
    }
    final maxWeekDayExpense = weekBarsData.fold(0.0, (max, item) => (item['amount'] as double) > max ? item['amount'] as double : max);

    // "على ماذا تُنفق" - Last 30 days breakdown
    final thirtyDaysAgoStr = now.subtract(const Duration(days: 30)).toIso8601String().substring(0, 10);
    final Map<String, double> last30ByCat = {};
    for (final f in finances.where((f) => f.type == 'expense' && f.date.compareTo(thirtyDaysAgoStr) >= 0 && _isDZD(f))) {
      final cat = f.category.isNotEmpty ? f.category : 'أخرى';
      last30ByCat[cat] = (last30ByCat[cat] ?? 0.0) + f.amount;
    }
    final top30Cats = last30ByCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top30Total = top30Cats.fold(0.0, (sum, e) => sum + e.value);

    // Filter All Transactions List
    final allCategories = finances.map((f) => f.category).toSet().toList()..sort();

    final filteredList = finances.where((f) {
      if (_filterDir != 'all' && f.type != _filterDir) return false;
      if (_filterCat != 'all' && f.category != _filterCat) return false;
      if (_filterQuery.trim().isNotEmpty) {
        final q = _filterQuery.trim().toLowerCase();
        final matchesNote = (f.note ?? '').toLowerCase().contains(q);
        final matchesCat = f.category.toLowerCase().contains(q);
        if (!matchesNote && !matchesCat) return false;
      }
      if (_filterRange != 'all') {
        final a = f.amount;
        if (_filterRange == 'lt1000' && a >= 1000) return false;
        if (_filterRange == '1000-3000' && (a < 1000 || a > 3000)) return false;
        if (_filterRange == '3000-5000' && (a < 3000 || a > 5000)) return false;
        if (_filterRange == 'gt5000' && a <= 5000) return false;
      }
      return true;
    }).toList();

    final filteredExpensesTotal = filteredList.where((f) => f.type == 'expense').fold(0.0, (s, f) => s + f.amount);
    final filteredIncomeTotal = filteredList.where((f) => f.type == 'income').fold(0.0, (s, f) => s + f.amount);
    final visibleList = filteredList.take(_displayLimit).toList();

    return RefreshIndicator(
      onRefresh: () => data.loadAll(),
      color: AppColors.finances,
      backgroundColor: AppColors.surfaceCard,
      child: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 120),
        children: [
          // 1. رأس الصفحة: عالم الفلوس (page-head)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.financesWash,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(color: AppColors.financesTint),
                      ),
                      child: Text(
                        'عالم الفلوس',
                        style: GoogleFonts.tajawal(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.financesDeep,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'نبتتك راهي تكبر 🌱',
                      style: GoogleFonts.lemonada(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SketchButton.secondary(
                text: 'عملية جديدة ＋',
                isSmall: true,
                onPressed: () => _showAddFinanceModal(context),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 2. شبكة الكروت الإحصائية الأربعة (#finStats)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.25,
            children: [
              _buildStatCard(
                icon: '💰',
                label: 'دخل الشهر',
                value: _formatAmount(monthIncome.toDouble()),
                unit: 'د.ج',
                delta: incCurStr.isNotEmpty ? incCurStr : 'ماكانش مدخول لحد الآن',
                isPositive: true,
              ),
              _buildStatCard(
                icon: '💸',
                label: 'مصاريف الأسبوع',
                value: _formatAmount(weekExpense),
                unit: 'د.ج',
                delta: 'من أول الأسبوع (السبت)',
              ),
              _buildStatCard(
                icon: '🧾',
                label: 'مصاريف الشهر',
                value: _formatAmount(mExpense),
                unit: 'د.ج',
                delta: 'من يوم ١ في الشهر',
              ),
              _buildStatCard(
                icon: '📊',
                label: 'متوسط اليوم',
                value: _formatAmount(avgDay.toDouble()),
                unit: 'د.ج',
                delta: 'في المتوسط',
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 3. كارت: دخلك شهرياً (#finIncome)
          SketchCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '💰 دخلك شهريًا',
                      style: GoogleFonts.lemonada(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        'محوّل للدينار بسعر اليوم',
                        style: GoogleFonts.tajawal(
                          fontSize: 11,
                          color: AppColors.inkMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      '${_formatAmount(monthIncome.toDouble())} د.ج',
                      style: GoogleFonts.lemonada(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.financesDeep,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'دخل شهر ${_arMonths[now.month - 1]}',
                      style: GoogleFonts.tajawal(
                        fontSize: 12,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _build6MonthIncomeBars(incomeByMonth, now),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 4. كارت: الفلوس بتروح فين (#finCatBoxes)
          SketchCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '🧭 وين راهي تروح الدراهم',
                        style: GoogleFonts.lemonada(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'هاد الشهر · مجموع ${_formatAmount(catTotal)} د.ج',
                      style: GoogleFonts.tajawal(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (catRows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Text(
                        'ماكانش مصاريف فهاد الشهر لحد الآن.',
                        style: GoogleFonts.tajawal(color: AppColors.inkFaint, fontSize: 13),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.45,
                    ),
                    itemCount: catRows.length,
                    itemBuilder: (ctx, idx) {
                      final item = catRows[idx];
                      final pct = catTotal > 0 ? (item.value / catTotal * 100).round() : 0;
                      final isSelected = _filterCat == item.key;

                      return InkWell(
                        onTap: () => _filterToCategory(item.key),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.financesTint : AppColors.financesWash,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppColors.financesDeep : AppColors.financesTint,
                              width: isSelected ? 2.0 : 1.2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(_getCategoryIcon(item.key), style: const TextStyle(fontSize: 18)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      item.key,
                                      style: GoogleFonts.tajawal(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.inkMuted,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${_formatAmount(item.value)} د.ج',
                                style: GoogleFonts.lemonada(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.financesDeep,
                                ),
                              ),
                              Text(
                                '$pct٪ من الصرف',
                                style: GoogleFonts.tajawal(
                                  fontSize: 10,
                                  color: AppColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 5. كارت: ميزانية وهدف الشهر (budget-card)
          _buildBudgetCard(context, data, mExpense, monthIncome, now),

          const SizedBox(height: 18),

          // 6. كارت: مصاريف الأسبوع (أعمدة الأيام)
          SketchCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'مصاريف الأسبوع',
                      style: GoogleFonts.lemonada(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'السبت – الجمعة',
                      style: GoogleFonts.tajawal(
                        fontSize: 11,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildWeekBars(weekBarsData, maxWeekDayExpense),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 7. كارت: على ماذا تُنفق (آخر ٣٠ يوم)
          SketchCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'على ماذا تُنفق',
                      style: GoogleFonts.lemonada(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'آخر ٣٠ يومًا',
                      style: GoogleFonts.tajawal(
                        fontSize: 11,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (top30Cats.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'قل لدوّنلي «صرفت ٢٠٠ على الطعام» وسيُصنّف هنا تلقائيًا.',
                      style: GoogleFonts.tajawal(color: AppColors.inkFaint, fontSize: 12.5),
                    ),
                  )
                else
                  ...top30Cats.take(7).map((entry) {
                    final pct = top30Total > 0 ? (entry.value / top30Total * 100).round() : 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_getCategoryIcon(entry.key)} ${entry.key}',
                                style: GoogleFonts.tajawal(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                '${_formatAmount(entry.value)} د.ج · $pct٪',
                                style: GoogleFonts.tajawal(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: (pct / 100.0).clamp(0.0, 1.0),
                              minHeight: 7,
                              backgroundColor: AppColors.hairline.withOpacity(0.5),
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.finances),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 8. بانر الرسم الأصلي: مدّخراتك تنمو
          SketchCard(
            isAlt: true,
            backgroundColor: AppColors.financesWash,
            borderColor: AppColors.finances,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              children: [
                SvgPicture.asset(
                  'assets/illustrations/world-finances.svg',
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 8),
                Text(
                  'مدّخراتك تنمو 🌱',
                  style: GoogleFonts.lemonada(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.financesDeep,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 9. كارت: إضافة عملية جديدة مباشرة
          SketchCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'عملية جديدة',
                  style: GoogleFonts.lemonada(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _newDirection = 'expense'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _newDirection == 'expense' ? AppColors.healthWash : AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _newDirection == 'expense' ? AppColors.health : AppColors.hairline,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'صرف ➖',
                            style: GoogleFonts.tajawal(
                              fontWeight: FontWeight.w700,
                              color: _newDirection == 'expense' ? AppColors.healthDeep : AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _newDirection = 'income'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _newDirection == 'income' ? AppColors.financesWash : AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _newDirection == 'income' ? AppColors.finances : AppColors.hairline,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'دخل ➕',
                            style: GoogleFonts.tajawal(
                              fontWeight: FontWeight.w700,
                              color: _newDirection == 'income' ? AppColors.financesDeep : AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          hintText: 'المبلغ',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: _normalizeCurrency(_newCurrency),
                        isDense: true,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'دينار', child: Text('دينار (د.ج)', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: 'يورو', child: Text('يورو €', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: 'دولار', child: Text('دولار \$', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: 'دولار كندي', child: Text('كندي \$', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: 'إسترليني', child: Text('إسترليني £', overflow: TextOverflow.ellipsis, maxLines: 1)),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _newCurrency = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: _normalizeCategory(_newCategory),
                  isDense: true,
                  decoration: const InputDecoration(labelText: 'التصنيف', isDense: true),
                  items: _catIconsExtended.entries.map((e) {
                    return DropdownMenuItem(
                      value: e.key,
                      child: Text('${e.value} ${e.key}', overflow: TextOverflow.ellipsis, maxLines: 1),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _newCategory = val);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(
                    hintText: 'ملاحظة (اختياري)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 14),
                SketchButton.primary(
                  text: '＋ إضافة',
                  isSmall: true,
                  onPressed: () async {
                    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
                    if (amt <= 0) return;
                    await data.addFinance(
                      amount: amt,
                      category: _newCategory,
                      type: _newDirection,
                      note: _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
                      currency: _newCurrency,
                    );
                    _amountCtrl.clear();
                    _noteCtrl.clear();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 10. كارت: كل العمليات (مع فلاتر وبحث وتحميل المزيد)
          Container(key: _listSectionKey),
          SketchCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'كل العمليات',
                      style: GoogleFonts.lemonada(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    if (_filterCat != 'all' || _filterDir != 'all' || _filterRange != 'all' || _filterQuery.isNotEmpty)
                      InkWell(
                        onTap: () {
                          setState(() {
                            _filterCat = 'all';
                            _filterDir = 'all';
                            _filterRange = 'all';
                            _filterQuery = '';
                          });
                        },
                        child: Text(
                          'إعادة ضبط ↺',
                          style: GoogleFonts.tajawal(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dangerDeep,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // شريط الفلاتر
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: _filterDir,
                        isDense: true,
                        decoration: const InputDecoration(
                          labelText: 'النوع',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('صرف ودخل', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: 'expense', child: Text('صرف ➖', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: 'income', child: Text('دخل ➕', overflow: TextOverflow.ellipsis, maxLines: 1)),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _filterDir = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: (_filterCat == 'all' || allCategories.contains(_filterCat)) ? _filterCat : 'all',
                        isDense: true,
                        decoration: const InputDecoration(
                          labelText: 'البند',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem(value: 'all', child: Text('كل البنود', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          ...allCategories.map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text('${_getCategoryIcon(c)} $c', overflow: TextOverflow.ellipsis, maxLines: 1),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _filterCat = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: _filterRange,
                        isDense: true,
                        decoration: const InputDecoration(
                          labelText: 'المبلغ',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('كل المبالغ', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: 'lt1000', child: Text('أقل من ١٠٠٠', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: '1000-3000', child: Text('١٠٠٠ – ٣٠٠٠', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: '3000-5000', child: Text('٣٠٠٠ – ٥٠٠٠', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          DropdownMenuItem(value: 'gt5000', child: Text('أكثر من ٥٠٠٠', overflow: TextOverflow.ellipsis, maxLines: 1)),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _filterRange = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'بحث في الملاحظات أو البنود…',
                    prefixIcon: Icon(Icons.search, size: 20),
                    isDense: true,
                  ),
                  onChanged: (val) => setState(() => _filterQuery = val),
                ),

                const SizedBox(height: 12),

                // ملخص الفلترة (#finFilterMeta)
                if (filteredList.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.financesWash,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${filteredList.length} عملية · صرف ${_formatAmount(filteredExpensesTotal)} د.ج${filteredIncomeTotal > 0 ? ' · دخل ${_formatAmount(filteredIncomeTotal)} د.ج' : ''}',
                      style: GoogleFonts.tajawal(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.financesDeep,
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                // قائمة العمليات
                if (visibleList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Column(
                        children: [
                          const Text('💳', style: TextStyle(fontSize: 32)),
                          const SizedBox(height: 6),
                          Text(
                            'ما كاين حتى عملية بهاد الفلاتر.',
                            style: GoogleFonts.tajawal(color: AppColors.inkFaint, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...visibleList.map((item) {
                    final isExpense = item.type == 'expense';
                    final icon = _getCategoryIcon(item.category);
                    final curLabel = (item.currency == null || item.currency == 'DZD' || item.currency == 'دينار' || item.currency == 'د.ج' || item.currency == 'دج' || item.currency == 'EGP' || item.currency == 'جنيه') ? 'د.ج' : item.currency!;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isExpense ? AppColors.healthWash : AppColors.financesWash,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(icon, style: const TextStyle(fontSize: 18)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      isExpense ? '➖ صرف' : '➕ دخل',
                                      style: GoogleFonts.tajawal(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                        color: isExpense ? AppColors.dangerDeep : AppColors.financesDeep,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        '· ${item.category} · ${item.date}',
                                        style: GoogleFonts.tajawal(
                                          fontSize: 11,
                                          color: AppColors.inkFaint,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.note?.isNotEmpty == true ? item.note! : '—',
                                  style: GoogleFonts.tajawal(
                                    fontSize: 13,
                                    color: AppColors.ink,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 120),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${isExpense ? "-" : "+"}${_formatAmount(item.amount)} $curLabel',
                                  style: GoogleFonts.lemonada(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                    color: isExpense ? AppColors.dangerDeep : AppColors.financesDeep,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 16),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                                      color: AppColors.inkMuted,
                                      onPressed: () => _showEditFinanceModal(context, item),
                                    ),
                                    const SizedBox(width: 6),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 16),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                                      color: AppColors.dangerDeep,
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (dCtx) => AlertDialog(
                                            title: Text('حذف العملية؟', style: GoogleFonts.lemonada(fontSize: 14)),
                                            content: Text('هل أنت متأكد من حذف هذه الحركة المالية؟', style: GoogleFonts.tajawal()),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(dCtx),
                                                child: const Text('إلغاء'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  data.deleteFinance(item.id);
                                                  Navigator.pop(dCtx);
                                                },
                                                child: const Text('حذف', style: TextStyle(color: AppColors.dangerDeep)),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                if (filteredList.length > visibleList.length)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Center(
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _displayLimit += 25;
                          });
                        },
                        child: Text(
                          'تحميل المزيد (${filteredList.length - visibleList.length} متبقي)',
                          style: GoogleFonts.tajawal(
                            fontWeight: FontWeight.bold,
                            color: AppColors.financesDeep,
                          ),
                        ),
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

  Widget _buildStatCard({
    required String icon,
    required String label,
    required String value,
    required String unit,
    required String delta,
    bool isPositive = false,
  }) {
    return SketchCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.financesWash,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(icon, style: const TextStyle(fontSize: 14)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.tajawal(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: GoogleFonts.lemonada(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: GoogleFonts.tajawal(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
          Text(
            delta,
            style: GoogleFonts.tajawal(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isPositive ? AppColors.financesDeep : AppColors.inkFaint,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _build6MonthIncomeBars(Map<String, double> incomeByMonth, DateTime now) {
    // Generate the last 6 months keys
    final List<String> monthKeys = [];
    int y = now.year;
    int m = now.month;
    for (int i = 0; i < 6; i++) {
      monthKeys.insert(0, '$y-${m.toString().padLeft(2, '0')}');
      m--;
      if (m < 1) {
        m = 12;
        y--;
      }
    }

    final vals = monthKeys.map((k) => (incomeByMonth[k] ?? 0.0).round()).toList();
    final maxVal = vals.fold(1, (prev, v) => v > prev ? v : prev);

    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(monthKeys.length, (i) {
          final k = monthKeys[i];
          final val = vals[i];
          final monthIndex = int.tryParse(k.split('-')[1]) ?? 1;
          final monthName = _arMonths[(monthIndex - 1) % 12];
          final isCurrent = i == monthKeys.length - 1;
          final pct = (val / maxVal).clamp(0.05, 1.0);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    val > 0 ? _formatAmount(val.toDouble()) : '—',
                    style: GoogleFonts.tajawal(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: isCurrent ? AppColors.financesDeep : AppColors.inkFaint,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: pct,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isCurrent ? AppColors.financesDeep : AppColors.financesTint,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    monthName,
                    style: GoogleFonts.tajawal(
                      fontSize: 10,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                      color: isCurrent ? AppColors.ink : AppColors.inkMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWeekBars(List<Map<String, dynamic>> weekData, double maxVal) {
    final effectiveMax = maxVal > 0 ? maxVal : 1.0;

    return SizedBox(
      height: 110,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weekData.map((item) {
          final amt = item['amount'] as double;
          final day = item['day'] as String;
          final isToday = item['isToday'] as bool;
          final pct = (amt / effectiveMax).clamp(0.04, 1.0);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    amt > 0 ? _formatAmount(amt) : '—',
                    style: GoogleFonts.tajawal(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: isToday ? AppColors.dangerDeep : AppColors.inkFaint,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: pct,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isToday ? AppColors.healthDeep : AppColors.healthTint,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day,
                    style: GoogleFonts.tajawal(
                      fontSize: 10,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                      color: isToday ? AppColors.ink : AppColors.inkMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBudgetCard(
    BuildContext context,
    DataProvider data,
    double spent,
    int income,
    DateTime now,
  ) {
    final b = data.finBudget ?? {};
    final budgetLimit = (b['budget'] is num) ? (b['budget'] as num).toDouble() : null;
    final incomeGoal = (b['goal'] is num) ? (b['goal'] as num).toDouble() : null;

    final monthLabel = '${_arMonths[now.month - 1]} ${now.year}';

    return SketchCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🎯 ميزانية وهدف الشهر',
                style: GoogleFonts.lemonada(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              Text(
                monthLabel,
                style: GoogleFonts.tajawal(
                  fontSize: 11.5,
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Spending vs Budget Progress
          if (budgetLimit != null && budgetLimit > 0) ...[
            Builder(builder: (ctx) {
              final pct = (spent / budgetLimit * 100).round();
              Color barColor = AppColors.finances;
              if (pct >= 100) {
                barColor = AppColors.dangerDeep;
              } else if (pct >= 80) {
                barColor = AppColors.warning;
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '💸 الصرف مقابل الميزانية',
                          style: GoogleFonts.tajawal(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_formatAmount(spent)} / ${_formatAmount(budgetLimit)} د.ج · $pct٪',
                        style: GoogleFonts.tajawal(fontSize: 11.5, fontWeight: FontWeight.bold, color: barColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (spent / budgetLimit).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppColors.hairline.withOpacity(0.5),
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  ),
                  if (pct >= 100) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.healthWash,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '🚨 تخطّيت ميزانية الشهر بـ ${_formatAmount(spent - budgetLimit)} د.ج!',
                        style: GoogleFonts.tajawal(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.dangerDeep),
                      ),
                    ),
                  ] else if (pct >= 80) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.habitsWash,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '⚠️ قرّبت من حد الميزانية — فاضل ${_formatAmount(budgetLimit - spent)} د.ج',
                        style: GoogleFonts.tajawal(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.habitsDeep),
                      ),
                    ),
                  ],
                ],
              );
            }),
            const SizedBox(height: 14),
          ],

          // Income vs Goal Progress
          if (incomeGoal != null && incomeGoal > 0) ...[
            Builder(builder: (ctx) {
              final pct = (income / incomeGoal * 100).round();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '🎯 الدخل مقابل هدف الشهر',
                          style: GoogleFonts.tajawal(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_formatAmount(income.toDouble())} / ${_formatAmount(incomeGoal)} د.ج · $pct٪',
                        style: GoogleFonts.tajawal(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.financesDeep),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (income / incomeGoal).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppColors.hairline.withOpacity(0.5),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.financesDeep),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 14),
          ],

          if ((budgetLimit == null || budgetLimit <= 0) && (incomeGoal == null || incomeGoal <= 0))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'حدّد حد صرف شهري وهدف للشهر تحت — ودوّنلي يتابعهم وينبّهك لو قرّبت من الميزانية.',
                style: GoogleFonts.tajawal(fontSize: 12, color: AppColors.inkFaint),
              ),
            ),

          // Form to set or update budget
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _budgetCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    hintText: 'حد الصرف الشهري 💸',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _goalCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    hintText: 'هدف الدخل للشهر 🎯',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SketchButton.primary(
                text: '💾 حفظ',
                isSmall: true,
                onPressed: () async {
                  final bVal = double.tryParse(_budgetCtrl.text.trim());
                  final gVal = double.tryParse(_goalCtrl.text.trim());
                  await data.saveFinanceBudget(budget: bVal, goal: gVal);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم حفظ ميزانية وهدف الشهر بنجاح ✨', style: GoogleFonts.tajawal()),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
