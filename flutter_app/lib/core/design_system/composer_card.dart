import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import 'sketch_card.dart';
import 'sketch_button.dart';
import 'dynamic_animations.dart';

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
    if (r.startsWith('💰')) return AppColors.financesWash;
    if (r.startsWith('🩺') || r.startsWith('🧠') || r.startsWith('🍽️') || r.startsWith('🩹')) {
      return AppColors.healthWash;
    }
    if (r.startsWith('✅') || r.startsWith('🔁') || r.startsWith('🚭') || r.contains('عادة')) {
      return AppColors.habitsWash;
    }
    if (r.startsWith('📅') || r.startsWith('🎯') || r.startsWith('☑️')) {
      return AppColors.goalsWash;
    }
    return AppColors.brandWash;
  }

  Color _chipTextColor(String r) {
    if (r.startsWith('💰')) return AppColors.financesDeep;
    if (r.startsWith('🩺') || r.startsWith('🧠') || r.startsWith('🍽️') || r.startsWith('🩹')) {
      return AppColors.healthDeep;
    }
    if (r.startsWith('✅') || r.startsWith('🔁') || r.startsWith('🚭') || r.contains('عادة')) {
      return AppColors.habitsDeep;
    }
    if (r.startsWith('📅') || r.startsWith('🎯') || r.startsWith('☑️')) {
      return AppColors.goalsDeep;
    }
    return AppColors.brandDeep;
  }

  Widget _buildReceiptChip(String receipt) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _chipBgColor(receipt),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: AppColors.hairlineStrong, width: 0.8),
      ),
      child: Text(
        receipt,
        style: GoogleFonts.tajawal(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: _chipTextColor(receipt),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final receipts = (_lastResult?['receipts'] is List)
        ? (_lastResult!['receipts'] as List).map((e) => e.toString()).toList()
        : <String>[];
    final reply = _lastResult?['reply']?.toString();

    return SketchCard(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // شريط علوي صغير للذكاء الاصطناعي
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brandWash,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('✨', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 5),
                    Text(
                      'المساعد الذكي لتدوين يومك',
                      style: GoogleFonts.tajawal(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandDeep,
                      ),
                    ),
                  ],
                ),
              ),
              DynamicPressable(
                onTap: _handleRecordVoice,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.brand,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.mic, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // حقل الإدخال النصي
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.brandSubtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.hairline, width: 1.0),
            ),
            child: TextField(
              controller: _controller,
              maxLines: 3,
              minLines: 2,
              style: GoogleFonts.tajawal(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.ink,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText: 'احكيلي واش درت اليوم، واش صرفت، ولا عاداتك...',
                hintStyle: GoogleFonts.tajawal(
                  fontSize: 14,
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

          const SizedBox(height: 14),

          // أزرار التحكم
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'اكتب أو سجّل صوتك 🎙️',
                style: GoogleFonts.tajawal(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.inkFaint,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SketchButton.secondary(
                    text: 'صوت 🎙️',
                    isSmall: true,
                    onPressed: _handleRecordVoice,
                  ),
                  const SizedBox(width: 8),
                  SketchButton.primary(
                    text: 'رتّبهالي ✨',
                    isSmall: true,
                    isLoading: _isSubmitting,
                    onPressed: _handleSubmit,
                  ),
                ],
              ),
            ],
          ),

          // نتائج المعالجة الذكية السابقة إن وُجدت
          if (_lastResult != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.brandWash,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.hairlineStrong, width: 0.8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (reply != null && reply.isNotEmpty) ...[
                    Text(
                      reply,
                      style: GoogleFonts.tajawal(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandDeep,
                        height: 1.4,
                      ),
                    ),
                    if (receipts.isNotEmpty) const SizedBox(height: 10),
                  ],
                  if (receipts.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: receipts.map(_buildReceiptChip).toList(),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
