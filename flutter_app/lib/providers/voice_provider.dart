import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../services/local_storage_service.dart';
import 'data_provider.dart';
import '../services/transcription/transcription_service.dart';
import '../services/transcription/whisper_transcription_service.dart';

class VoiceProvider extends ChangeNotifier {
  VoiceProvider({TranscriptionService? transcriptionService})
      : _transcriptionService =
            transcriptionService ?? WhisperTranscriptionService();

  AudioRecorder _audioRecorder = AudioRecorder();
  final LocalStorageService _storage = LocalStorageService();
  final TranscriptionService _transcriptionService;

  bool _isRecording = false;
  bool _isProcessing = false;
  int _recordDuration = 0;
  double _amplitude = 0.0;
  Timer? _timer;
  StreamSubscription<Amplitude>? _amplitudeSub;
  String? _lastResultText;
  String? _errorMessage;
  String? _recordedPath;

  bool get isRecording => _isRecording;
  bool get isProcessing => _isProcessing;
  int get recordDuration => _recordDuration;
  double get amplitude => _amplitude;
  String? get lastResultText => _lastResultText;
  String? get errorMessage => _errorMessage;

  String get formattedDuration {
    final minutes = (_recordDuration ~/ 60).toString().padLeft(2, '0');
    final seconds = (_recordDuration % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _resetRecorder() async {
    try {
      if (await _audioRecorder.isRecording()) {
        await _audioRecorder.stop();
      }
    } catch (_) {}
    try {
      await _audioRecorder.dispose();
    } catch (_) {}
    _audioRecorder = AudioRecorder();
  }

  Future<bool> startRecording() async {
    _errorMessage = null;
    _lastResultText = null;
    _isProcessing = false;
    _recordDuration = 0;
    _amplitude = 0.0;

    await _resetRecorder();

    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        _recordedPath = '${dir.path}/dawenly_voice_$timestamp.wav';

        // Native 16 kHz 16-bit mono WAV required by Whisper
        const config = RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        );

        debugPrint('🎙️ [VoiceProvider] Starting audio recording: $_recordedPath');
        await _audioRecorder.start(config, path: _recordedPath!);
        _isRecording = true;
        _recordDuration = 0;
        _amplitude = 0.0;
        _startTimer();

        _amplitudeSub?.cancel();
        _amplitudeSub = _audioRecorder
            .onAmplitudeChanged(const Duration(milliseconds: 100))
            .listen((amp) {
          final db = amp.current.clamp(-50.0, 0.0);
          _amplitude = ((db + 50.0) / 50.0).clamp(0.0, 1.0);
          notifyListeners();
        });

        notifyListeners();
        return true;
      } else {
        debugPrint('🎙️ [VoiceProvider] Microphone permission denied');
        _errorMessage = 'لم يتم منح إذن استخدام الميكروفون';
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint('🎙️ [VoiceProvider] Failed to start recording: $e');
      _errorMessage = 'تعذر بدء التسجيل: $e';
      _isRecording = false;
      _isProcessing = false;
      await _resetRecorder();
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> stopAndSend({
    TranscriptionLanguage language = TranscriptionLanguage.auto,
    DataProvider? dataProvider,
    bool skipAgent = false,
  }) async {
    _stopTimer();
    _amplitudeSub?.cancel();
    _amplitudeSub = null;
    _amplitude = 0.0;
    final durationSec = _recordDuration;
    _isRecording = false;
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? path;
      try {
        path = await _audioRecorder.stop();
      } catch (stopErr) {
        debugPrint('🎙️ [VoiceProvider] AudioRecorder stop error: $stopErr');
      }
      final audioPath = path ?? _recordedPath;
      debugPrint('🎙️ [VoiceProvider] Audio recording stopped. Path: $audioPath, duration: ${durationSec}s');

      await _resetRecorder();

      if (audioPath == null || !await File(audioPath).exists()) {
        debugPrint('🎙️ [VoiceProvider] Audio file not found at $audioPath');
        _errorMessage = 'لم يتم العثور على ملف التسجيل الصوتي';
        _isProcessing = false;
        notifyListeners();
        return null;
      }

      final file = File(audioPath);
      final fileSize = await file.length();
      debugPrint('🎙️ [VoiceProvider] Audio file size: $fileSize bytes');

      // Guard against immediate taps or empty files (< 0.5s or empty WAV data)
      if (durationSec < 1 || fileSize < 1000) {
        debugPrint('🎙️ [VoiceProvider] Recording too short (<1s or <1000 bytes)');
        try {
          if (await file.exists()) await file.delete();
        } catch (_) {}
        _errorMessage = 'التسجيل قصير جداً، يرجى التحدث بوضوح وإعادة المحاولة';
        _isProcessing = false;
        notifyListeners();
        return null;
      }

      // Local offline Whisper speech-to-text inference
      debugPrint('🎙️ [VoiceProvider] Sending audio to local Whisper engine (language: ${language.code})...');
      String transcript;
      try {
        transcript = await _transcriptionService.transcribe(
          audioPath: audioPath,
          language: language,
        );
        debugPrint('🎙️ [VoiceProvider] Whisper transcription succeeded: "$transcript"');
      } on TranscriptionException catch (wErr) {
        debugPrint('🎙️ [VoiceProvider] TranscriptionException: ${wErr.message}');
        _errorMessage = wErr.message;
        _isProcessing = false;
        notifyListeners();
        return null;
      } catch (err) {
        debugPrint('🎙️ [VoiceProvider] Whisper transcription unhandled error: $err');
        _errorMessage = 'تعذر تفريغ الصوت محلياً: $err';
        _isProcessing = false;
        notifyListeners();
        return null;
      }

      if (transcript.trim().isEmpty) {
        debugPrint('🎙️ [VoiceProvider] Transcription returned empty text');
        _errorMessage = 'لم يتم التعرف على أي كلام في التسجيل الصوتي';
        _isProcessing = false;
        notifyListeners();
        return null;
      }

      // Clean up temporary audio file after successful transcription
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}

      // Pass transcript to AI Agent for dialect cleaning, speech reformulation & multi-tool extraction
      Map<String, dynamic>? agentResult;
      if (!skipAgent && dataProvider != null) {
        debugPrint('🎙️ [VoiceProvider] Passing transcript to AI Agent for reformulation & classification...');
        try {
          agentResult = await dataProvider.runAgentLog(transcript);
          debugPrint('🎙️ [VoiceProvider] AI Agent completed: $agentResult');
        } catch (agentErr) {
          debugPrint('🎙️ [VoiceProvider] AI Agent execution error: $agentErr');
        }
      }

      // Fallback: If no dataProvider was passed or agent failed (and NOT skipAgent), save directly to local storage
      if (!skipAgent && agentResult == null) {
        try {
          final data = await _storage.loadData();
          final entriesList = (data['entries'] ?? []) as List;
          final newId = DateTime.now().millisecondsSinceEpoch % 1000000;
          entriesList.insert(0, {
            'id': newId,
            'content': transcript,
            'type': 'journal',
            'created_at': DateTime.now().toIso8601String(),
          });
          data['entries'] = entriesList;
          await _storage.saveData(data);
          debugPrint('🎙️ [VoiceProvider] Fallback saved raw entry #$newId to local journal');
        } catch (saveErr) {
          debugPrint('🎙️ [VoiceProvider] Failed to auto-save fallback entry: $saveErr');
        }
      }

      final cleanText = agentResult?['clean_text']?.toString() ?? transcript;
      final reply = agentResult?['reply']?.toString() ??
          'تم تفريغ وتسجيل ملاحظتك بنجاح 🎙️✅\n"$cleanText"';
      final receipts = (agentResult?['receipts'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [];

      _lastResultText = reply;
      _isProcessing = false;
      notifyListeners();

      return {
        'ok': true,
        'reply': reply,
        'transcript': transcript,
        'clean_text': cleanText,
        'receipts': receipts,
      };
    } catch (e) {
      debugPrint('🎙️ [VoiceProvider] Unexpected error in stopAndSend: $e');
      _errorMessage = 'حدث خطأ أثناء إنهاء التسجيل: $e';
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> cancelRecording() async {
    debugPrint('🎙️ [VoiceProvider] cancelRecording() called');
    _stopTimer();
    _amplitudeSub?.cancel();
    _amplitudeSub = null;
    _amplitude = 0.0;
    await _resetRecorder();
    try {
      if (_recordedPath != null) {
        final file = File(_recordedPath!);
        if (await file.exists()) await file.delete();
      }
    } catch (_) {}
    _isRecording = false;
    _isProcessing = false;
    _recordDuration = 0;
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordDuration++;
      notifyListeners();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopTimer();
    _amplitudeSub?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }
}
