import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:whisper_cpp_flutter_plus/whisper_cpp_flutter_plus.dart';
import 'transcription_config.dart';
import 'transcription_service.dart';

/// Local offline Whisper speech-to-text service implementation.
///
/// Wraps `whisper.cpp` via `whisper_cpp_flutter_plus`, managing model lifecycle,
/// verification, offline caching, and isolated background inference.
class WhisperTranscriptionService implements TranscriptionService {
  static final WhisperTranscriptionService _instance =
      WhisperTranscriptionService._internal();

  factory WhisperTranscriptionService({WhisperModelDescriptor? modelDescriptor}) {
    if (modelDescriptor != null) {
      _instance._modelDescriptor = modelDescriptor;
    }
    return _instance;
  }

  WhisperTranscriptionService._internal()
      : _modelDescriptor = TranscriptionConfig.defaultModel,
        _modelManager = WhisperModelManager();

  WhisperModelDescriptor _modelDescriptor;
  final WhisperModelManager _modelManager;

  WhisperEngine? _engine;
  Completer<void>? _initCompleter;
  bool _isDisposed = false;
  bool _isTranscribing = false;

  /// Returns the configured model descriptor.
  WhisperModelDescriptor get modelDescriptor => _modelDescriptor;

  @override
  bool get isInitialized => _engine != null && !_isDisposed;

  @override
  Future<bool> isModelAvailable() async {
    try {
      final file = await _modelManager.find(_modelDescriptor.fileName);
      return file != null && await file.exists();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> initialize() async {
    if (isInitialized) return;

    if (_initCompleter != null) {
      return _initCompleter!.future;
    }

    _initCompleter = Completer<void>();
    _isDisposed = false;

    try {
      File? modelFile;

      // Check if model file already exists and matches hash
      try {
        modelFile = await _modelManager.findCatalogModel(_modelDescriptor);
      } on FormatException catch (e) {
        debugPrint('Cached model corrupted, deleting: $e');
        try {
          await _modelManager.delete(_modelDescriptor.fileName);
        } catch (_) {}
      }

      // If missing, download it
      if (modelFile == null) {
        debugPrint(
            'Whisper model ${_modelDescriptor.fileName} not found locally. Downloading...');
        try {
          await for (final progress
              in _modelManager.downloadCatalogModel(_modelDescriptor)) {
            if (progress.fraction != null) {
              final pct = (progress.fraction! * 100).toStringAsFixed(1);
              debugPrint('Model download progress: $pct%');
            }
          }
          modelFile = await _modelManager.findCatalogModel(_modelDescriptor);
        } on SocketException catch (netErr) {
          debugPrint('Network error downloading Whisper model: $netErr');
          throw const TranscriptionException(
              'تعذر تحميل نموذج التعرف على الصوت. يرجى الاتصال بالإنترنت لأول مرة فقط.');
        } on HttpException catch (httpErr) {
          debugPrint('HTTP error downloading Whisper model: $httpErr');
          throw const TranscriptionException(
              'فشل تحميل نموذج التعرف على الصوت من الخادم. يرجى المحاولة لاحقاً.');
        } catch (e) {
          debugPrint('Generic download error: $e');
          throw TranscriptionException(
              'تعذر تجهيز نموذج الصوت: $e');
        }
      }

      if (modelFile == null || !await modelFile.exists()) {
        throw const TranscriptionException('ملف نموذج Whisper غير متوفر على الجهاز');
      }

      debugPrint('Loading Whisper model into native engine: ${modelFile.path}');
      _engine = await WhisperEngine.load(modelFile.path);
      debugPrint('WhisperEngine loaded successfully! Version: ${WhisperEngine.version}');
      _initCompleter!.complete();
    } catch (e, st) {
      debugPrint('Whisper initialization failed: $e\n$st');
      _initCompleter!.completeError(e, st);
      _initCompleter = null;
      rethrow;
    } finally {
      _initCompleter = null;
    }
  }

  @override
  Future<String> transcribe({
    required String audioPath,
    TranscriptionLanguage language = TranscriptionLanguage.auto,
  }) async {
    final audioFile = File(audioPath);
    if (!await audioFile.exists()) {
      throw const TranscriptionException('ملف التسجيل الصوتي غير موجود');
    }

    final fileSize = await audioFile.length();
    if (fileSize < 100) {
      throw const TranscriptionException('التسجيل الصوتي قصير جداً أو فارغ');
    }

    if (!isInitialized) {
      await initialize();
    }

    if (_engine == null) {
      throw const TranscriptionException('محرك Whisper غير مهيأ');
    }

    if (_isTranscribing) {
      throw const TranscriptionException('يوجد تفريغ صوتي قيد المعالجة حالياً');
    }

    _isTranscribing = true;

    try {
      debugPrint('🎙️ [WhisperTranscriptionService] Loading WAV: ${audioFile.path} ($fileSize bytes)');
      // Decode audio to mono 16 kHz Float32List PCM
      final pcm = await WhisperAudio.readWav(audioFile);
      debugPrint('🎙️ [WhisperTranscriptionService] Decoded PCM length: ${pcm.length} samples (~${(pcm.length / 16000).toStringAsFixed(2)}s)');

      if (pcm.isEmpty || pcm.length < 3200) {
        // Less than 0.2 seconds of audio (16,000 * 0.2 = 3200 samples)
        throw const TranscriptionException('التسجيل الصوتي فارغ أو قصير للغاية');
      }

      final langCode = language.code;
      debugPrint('🎙️ [WhisperTranscriptionService] Transcribing PCM with Whisper (threads: ${TranscriptionConfig.threads}, language: $langCode)...');
      final options = TranscribeOptions(
        threads: TranscriptionConfig.threads,
        language: langCode,
        detectLanguage: false,
        translate: false,
        noTimestamps: !TranscriptionConfig.enableTimestamps,
        temperature: TranscriptionConfig.temperature,
      );

      final task = _engine!.transcribe(pcm, options: options);
      final result = await task.result;
      debugPrint('🎙️ [WhisperTranscriptionService] Transcribed text: "${result.text}" (segments: ${result.segments.length})');
      return result.text.trim();
    } on FormatException catch (fErr) {
      debugPrint('WAV format error: $fErr');
      throw const TranscriptionException('صيغة الملف الصوتي غير مدعومة (يجب أن تكون WAV)');
    } catch (e) {
      debugPrint('Whisper transcription error: $e');
      if (e is TranscriptionException) rethrow;
      throw TranscriptionException('فشل في تفريغ الصوت: $e');
    } finally {
      _isTranscribing = false;
    }
  }

  @override
  Future<void> dispose() async {
    _isDisposed = true;
    try {
      _engine?.dispose();
    } catch (_) {}
    _engine = null;
    _modelManager.close();
  }
}
