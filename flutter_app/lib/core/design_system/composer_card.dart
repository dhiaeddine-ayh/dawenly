import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import 'sketch_card.dart';
import 'sketch_button.dart';

class ComposerCard extends StatefulWidget {
  final Future<dynamic> Function(String text)? onSubmit;
  final Future<String?> Function()? onRecordVoice;
  final TextEditingController? controller;

  const ComposerCard({
    super.key,
    this.onSubmit,
    this.onRecordVoice,
    this.controller,
  });

  @override
  State<ComposerCard> createState() => _ComposerCardState();
}

class _ComposerCardState extends State<ComposerCard> {
  late TextEditingController _controller;
  bool _isExternalController = false;
  bool _isSubmitting = false;
  Map<String, dynamic>? _lastResult;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _isExternalController = true;
    } else {
      _controller = TextEditingController();
      _isExternalController = false;
    }
    _controller.addListener(_handleTextChange);
  }

  void _handleTextChange() {
    if (_lastResult != null && _controller.text.trim().isNotEmpty) {
      setState(() {
        _lastResult = null;
      });
    }
  }

  @override
  void didUpdateWidget(covariant ComposerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleTextChange);
      if (!_isExternalController) {
        _controller.dispose();
      }
      if (widget.controller != null) {
        _controller = widget.controller!;
        _isExternalController = true;
      } else {
        _controller = TextEditingController();
        _isExternalController = false;
      }
      _controller.addListener(_handleTextChange);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChange);
    if (!_isExternalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRecordVoice() async {
    if (widget.onRecordVoice != null) {
      final text = await widget.onRecordVoice!();
      if (text != null && text.trim().isNotEmpty && mounted) {
        setState(() {
          final current = _controller.text.trim();
          if (current.isEmpty) {
            _controller.text = text.trim();
          } else {
            _controller.text = '$current ${text.trim()}';
          }
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        });
      }
    }
  }

  Future<void> _handleSubmit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      dynamic res;
      if (widget.onSubmit != null) {
        res = await widget.onSubmit!(text);
      }
      _controller.removeListener(_handleTextChange);
      _controller.clear();
      _controller.addListener(_handleTextChange);
      if (res is Map<String, dynamic> && mounted) {
        setState(() => _lastResult = res);
      }
      if (mounted) {
        FocusScope.of(context).unfocus();
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Color _chipBgColor(String r) {
    if (r.startsWith('💰')) return AppColors.finances.withOpacity(0.16);
    if (r.startsWith('🩺') || r.startsWith('🧠') || r.startsWith('🍽️') || r.startsWith('🩹')) {
      return AppColors.health.withOpacity(0.16);
    }
    if (r.startsWith('✅') || r.startsWith('🔁') || r.startsWith('🚭') || r.contains('عادة')) {
      return AppColors.habits.withOpacity(0.16);
    }
    if (r.startsWith('📅') || r.startsWith('🎯') || r.startsWith('☑️')) {
      return AppColors.goals.withOpacity(0.16);
    }
    return AppColors.brand.withOpacity(0.14);
  }

  Color _chipBorderColor(String r) {
    if (r.startsWith('💰')) return AppColors.finances.withOpacity(0.45);
    if (r.startsWith('🩺') || r.startsWith('🧠') || r.startsWith('🍽️') || r.startsWith('🩹')) {
      return AppColors.health.withOpacity(0.45);
    }
    if (r.startsWith('✅') || r.startsWith('🔁') || r.startsWith('🚭') || r.contains('عادة')) {
      return AppColors.habits.withOpacity(0.45);
    }
    if (r.startsWith('📅') || r.startsWith('🎯') || r.startsWith('☑️')) {
      return AppColors.goals.withOpacity(0.45);
    }
    return AppColors.brand.withOpacity(0.4);
  }

  Widget _buildReceiptChip(String receipt) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: _chipBgColor(receipt),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _chipBorderColor(receipt), width: 1.2),
      ),
      child: Text(
        receipt,
        style: GoogleFonts.tajawal(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.ink,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SketchCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // رأس الكومبوزر: حقل الإدخال مع أيقونة القلم
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLines: 3,
                  minLines: 2,
                  style: GoogleFonts.tajawal(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.ink,
                    height: 1.6,
                  ),
                  decoration: InputDecoration(
                    hintText: 'احكيلي واش درت اليوم...',
                    hintStyle: GoogleFonts.tajawal(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.inkFaint,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Text(
                  '✏️',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // تلميح سفلي بالدارجة الجزائرية
          Text(
            'اكتب واش صرا فنهارك، ولا سجّل صوتك منا 🎙️ وأنا نرتبهالك',
            style: GoogleFonts.tajawal(
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: AppColors.inkFaint,
            ),
          ),

          const SizedBox(height: 14),

          // زراير الإجراءات: سجّل صوت ورتّبهالي
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 6,
            children: [
              // زر سجّل صوت
              SketchButton.secondary(
                text: 'سجّل صوت 🎙️',
                isSmall: true,
                onPressed: _handleRecordVoice,
              ),

              // زر رتّبهالي
              SketchButton.primary(
                text: 'رتّبهالي ✎',
                isSmall: true,
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
              ),
            ],
          ),

          // فقاعة النتائج التفاعلية مع الإيصالات الملونة (مطابقة لـ comp-reply و comp-chips)
          if (_lastResult != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.brand.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.brand.withOpacity(0.35), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 6, top: 1),
                        child: Text('🌿', style: TextStyle(fontSize: 15)),
                      ),
                      Expanded(
                        child: Text(
                          _lastResult!['reply']?.toString() ?? 'رتبتهالك وسجلتها كامل بنجاح ✅',
                          style: GoogleFonts.tajawal(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                            height: 1.45,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() => _lastResult = null),
                        borderRadius: BorderRadius.circular(12),
                        child: const Padding(
                          padding: EdgeInsets.all(3),
                          child: Icon(Icons.close, size: 16, color: AppColors.inkMuted),
                        ),
                      ),
                    ],
                  ),
                  if (_lastResult!['receipts'] != null && (_lastResult!['receipts'] as List).isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: (_lastResult!['receipts'] as List)
                          .map((r) => _buildReceiptChip(r.toString()))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

