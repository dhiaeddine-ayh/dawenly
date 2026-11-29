import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/design_system/sketch_button.dart';
import '../providers/voice_provider.dart';
import '../providers/data_provider.dart';

class VoiceModal extends StatefulWidget {
  final bool transcribeOnly;

  const VoiceModal({super.key, this.transcribeOnly = false});

  static Future<Map<String, dynamic>?> show(
    BuildContext context, {
    bool transcribeOnly = false,
  }) {
    return showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VoiceModal(transcribeOnly: transcribeOnly),
    );
  }

  @override
  State<VoiceModal> createState() => _VoiceModalState();
}

class _VoiceModalState extends State<VoiceModal> with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VoiceProvider>().startRecording();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveAndSend(BuildContext context, VoiceProvider voice) async {
    if (voice.isProcessing) return;

    final dataProvider = widget.transcribeOnly ? null : context.read<DataProvider>();
    final result = await voice.stopAndSend(
      dataProvider: dataProvider,
      skipAgent: widget.transcribeOnly,
    );
    if (!context.mounted) return;

    Navigator.pop(context, result);

    if (!widget.transcribeOnly) {
      if (result != null) {
        context.read<DataProvider>().loadAll();
        final reply = result['reply']?.toString() ??
            voice.lastResultText ??
            'ترتبت وتسجلت معلوماتك بنجاح ✅';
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
      } else if (voice.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              voice.errorMessage!,
              style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
            ),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceProvider>();

    return PopScope(
      canPop: !voice.isProcessing,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && voice.isRecording) {
          voice.cancelRecording();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: AppColors.hairline, width: 1.0)),
          boxShadow: [
            BoxShadow(
              color: Color(0x141A281F),
              blurRadius: 32,
              offset: Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.hairlineStrong,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  voice.isProcessing
                      ? (widget.transcribeOnly
                          ? 'جاري تفريغ صوتك محلياً…'
                          : 'جاري التفريغ والترتيب بالذكاء الاصطناعي…')
                      : 'احكيلي نهارك، مصاريفك، أو عاداتك… 🎙️',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  voice.isProcessing
                      ? (widget.transcribeOnly
                          ? 'لحظات فقط ونضع النص في الخانة ✍️'
                          : 'لحظات فقط لترتيب وتسجيل كل ما ذكرته 🌿')
                      : 'تحدث بطبيعتك، ودوّنلي يتكفل بالباقي 🌿',
                  style: GoogleFonts.tajawal(
                    fontSize: 12.5,
                    color: AppColors.inkMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                // Pulsing Voice Indicator with soft glowing halo
                AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) {
                    final ampBoost = voice.isRecording ? voice.amplitude * 0.18 : 0.0;
                    final scale = voice.isRecording
                        ? 1.0 + (_animController.value * 0.08) + ampBoost
                        : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: GestureDetector(
                        onTap: () => _handleSaveAndSend(context, voice),
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: voice.isProcessing
                                ? AppColors.habits
                                : AppColors.brand,
                            boxShadow: [
                              BoxShadow(
                                color: (voice.isProcessing ? AppColors.habits : AppColors.brand)
                                    .withOpacity(0.35 + (_animController.value * 0.2)),
                                blurRadius: 28,
                                spreadRadius: 6,
                              ),
                            ],
                          ),
                          child: Center(
                            child: voice.isProcessing
                                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
                                : const Icon(Icons.mic, size: 44, color: Colors.white),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // Live waveform equalizer bars while recording
                if (voice.isRecording) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(7, (index) {
                      final weights = [0.4, 0.7, 1.0, 1.3, 1.0, 0.7, 0.4];
                      final barHeight = (5.0 + (voice.amplitude * 24.0 * weights[index]))
                          .clamp(5.0, 32.0);
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 90),
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        width: 4,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: AppColors.brand,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ],

                const SizedBox(height: 12),
                Text(
                  voice.isProcessing
                      ? 'جاري المعالجة الذكية…'
                      : 'انقر على الميكروفون عند الانتهاء',
                  style: GoogleFonts.tajawal(
                    fontSize: 11.5,
                    color: AppColors.inkMuted,
                  ),
                ),

                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.brandSubtle,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: AppColors.hairline, width: 1.0),
                  ),
                  child: Text(
                    voice.formattedDuration,
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: AppColors.brand,
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // Controls: Cancel & Done
              if (!voice.isProcessing)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SketchButton.ghost(
                      text: '✕ إلغاء',
                      onPressed: () async {
                        await voice.cancelRecording();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    const SizedBox(width: 16),
                    SketchButton.primary(
                      text: widget.transcribeOnly ? '✓ حطهالي فالخانة ✍️' : '✓ حفظ وترتيب',
                      onPressed: () => _handleSaveAndSend(context, voice),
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
}
