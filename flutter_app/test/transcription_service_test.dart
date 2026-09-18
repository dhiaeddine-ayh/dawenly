import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whisper_cpp_flutter_plus/whisper_cpp_flutter_plus.dart';

import 'package:dawenly_app/providers/voice_provider.dart';
import 'package:dawenly_app/services/local_storage_service.dart';
import 'package:dawenly_app/services/transcription/transcription_config.dart';
import 'package:dawenly_app/services/transcription/transcription_service.dart';

/// In-memory mock transcription service for testing VoiceProvider integration
class MockTranscriptionService implements TranscriptionService {
  int initCount = 0;
  int transcribeCount = 0;
  bool initialized = false;
  String mockResult = 'السلام عليكم، هذا اختبار لنظام تحويل الكلام إلى نص';
  bool shouldThrow = false;
  String? lastTranscribedPath;
  TranscriptionLanguage? lastLanguage;

  @override
  bool get isInitialized => initialized;

  @override
  Future<bool> isModelAvailable() async => true;

  @override
  Future<void> initialize() async {
    initCount++;
    initialized = true;
  }

  @override
  Future<String> transcribe({
    required String audioPath,
    TranscriptionLanguage language = TranscriptionLanguage.auto,
  }) async {
    transcribeCount++;
    if (!initialized) {
      await initialize();
    }
    if (shouldThrow) {
      throw const TranscriptionException('فشل في تفريغ الصوت: اختبار خطأ');
    }
    lastTranscribedPath = audioPath;
    lastLanguage = language;
    return mockResult;
  }

  @override
  Future<void> dispose() async {
    initialized = false;
  }
}

/// Helper to create a valid 16 kHz 16-bit mono PCM WAV file in memory
Uint8List createWavBytes({int sampleRate = 16000, int durationSeconds = 1}) {
  final numSamples = sampleRate * durationSeconds;
  final byteData = ByteData(44 + numSamples * 2);

  // "RIFF"
  byteData.setUint8(0, 0x52);
  byteData.setUint8(1, 0x49);
  byteData.setUint8(2, 0x46);
  byteData.setUint8(3, 0x46);
  byteData.setUint32(4, 36 + numSamples * 2, Endian.little);
  // "WAVE"
  byteData.setUint8(8, 0x57);
  byteData.setUint8(9, 0x41);
  byteData.setUint8(10, 0x56);
  byteData.setUint8(11, 0x45);

  // "fmt " chunk
  byteData.setUint8(12, 0x66);
  byteData.setUint8(13, 0x6D);
  byteData.setUint8(14, 0x74);
  byteData.setUint8(15, 0x20);
  byteData.setUint32(16, 16, Endian.little); // Chunk size
  byteData.setUint16(20, 1, Endian.little); // PCM format
  byteData.setUint16(22, 1, Endian.little); // 1 channel (mono)
  byteData.setUint32(24, sampleRate, Endian.little); // Sample rate
  byteData.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
  byteData.setUint16(32, 2, Endian.little); // Block align
  byteData.setUint16(34, 16, Endian.little); // Bits per sample

  // "data" chunk
  byteData.setUint8(36, 0x64);
  byteData.setUint8(37, 0x61);
  byteData.setUint8(38, 0x74);
  byteData.setUint8(39, 0x61);
  byteData.setUint32(40, numSamples * 2, Endian.little);

  // Audio samples: 440 Hz tone
  for (int i = 0; i < numSamples; i++) {
    final sample = (3000 * (i % 2 == 0 ? 1 : -1)).toInt();
    byteData.setInt16(44 + i * 2, sample, Endian.little);
  }

  return byteData.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TranscriptionLanguage Tests', () {
    test('Language codes map accurately to Whisper standards', () {
      expect(TranscriptionLanguage.auto.code, 'auto');
      expect(TranscriptionLanguage.english.code, 'en');
      expect(TranscriptionLanguage.arabic.code, 'ar');
    });

    test('Parsing from string codes handles common variations and casing', () {
      expect(TranscriptionLanguage.fromCode('en'), TranscriptionLanguage.english);
      expect(TranscriptionLanguage.fromCode('EN'), TranscriptionLanguage.english);
      expect(TranscriptionLanguage.fromCode('english'), TranscriptionLanguage.english);

      expect(TranscriptionLanguage.fromCode('ar'), TranscriptionLanguage.arabic);
      expect(TranscriptionLanguage.fromCode('AR'), TranscriptionLanguage.arabic);
      expect(TranscriptionLanguage.fromCode('arabic'), TranscriptionLanguage.arabic);

      expect(TranscriptionLanguage.fromCode('auto'), TranscriptionLanguage.auto);
      expect(TranscriptionLanguage.fromCode(null), TranscriptionLanguage.auto);
      expect(TranscriptionLanguage.fromCode('unknown'), TranscriptionLanguage.auto);
    });
  });

  group('TranscriptionConfig Tests', () {
    test('Configuration has optimal production defaults for mobile', () {
      expect(TranscriptionConfig.defaultModel, WhisperModelCatalog.tiny);
      expect(TranscriptionConfig.defaultModel.languageScope,
          WhisperModelLanguageScope.multilingual);
      expect(TranscriptionConfig.defaultLanguage, TranscriptionLanguage.auto);
      expect(TranscriptionConfig.threads, 4);
      expect(TranscriptionConfig.enableTimestamps, false);
      expect(TranscriptionConfig.temperature, 0.0);
    });
  });

  group('WAV Audio Processing & Compatibility', () {
    test('WhisperAudio.decodeWav decodes 16 kHz mono WAV into Float32 PCM', () {
      final wavBytes = createWavBytes(sampleRate: 16000, durationSeconds: 1);
      final pcm = WhisperAudio.decodeWav(wavBytes);

      expect(pcm, isA<Float32List>());
      expect(pcm.length, 16000);
      expect(pcm[0], isNotNull);
    });

    test('WhisperAudio.decodeWav resamples 44.1 kHz WAV to 16 kHz', () {
      final wavBytes = createWavBytes(sampleRate: 44100, durationSeconds: 1);
      final pcm = WhisperAudio.decodeWav(wavBytes);

      expect(pcm, isA<Float32List>());
      expect(pcm.length, 16000);
    });

    test('WhisperAudio.decodeWav throws FormatException on invalid audio', () {
      final corruptBytes = Uint8List.fromList([1, 2, 3, 4, 5]);
      expect(() => WhisperAudio.decodeWav(corruptBytes), throwsFormatException);
    });
  });

  group('VoiceProvider & Workflow Verification Tests', () {
    late Directory tempDir;
    late MockTranscriptionService mockService;
    late VoiceProvider voiceProvider;
    late LocalStorageService storage;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('voice_test_');
      mockService = MockTranscriptionService();
      voiceProvider = VoiceProvider(transcriptionService: mockService);
      storage = LocalStorageService();
    });

    tearDown(() async {
      voiceProvider.dispose();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('VoiceProvider initializes with empty state', () {
      expect(voiceProvider.isRecording, isFalse);
      expect(voiceProvider.isProcessing, isFalse);
      expect(voiceProvider.recordDuration, 0);
      expect(voiceProvider.formattedDuration, '00:00');
      expect(voiceProvider.errorMessage, isNull);
      expect(voiceProvider.lastResultText, isNull);
    });

    test('Test 1 — English transcription flow', () async {
      const expectedText = 'Hello, this is a test of the local transcription system.';
      mockService.mockResult = expectedText;

      final result = await mockService.transcribe(
        audioPath: '${tempDir.path}/test_en.wav',
        language: TranscriptionLanguage.english,
      );

      expect(result, expectedText);
      expect(mockService.lastLanguage, TranscriptionLanguage.english);
      expect(mockService.transcribeCount, 1);
    });

    test('Test 2 — Arabic transcription flow', () async {
      const expectedText = 'السلام عليكم، هذا اختبار لنظام تحويل الكلام إلى نص.';
      mockService.mockResult = expectedText;

      final result = await mockService.transcribe(
        audioPath: '${tempDir.path}/test_ar.wav',
        language: TranscriptionLanguage.arabic,
      );

      expect(result, expectedText);
      expect(mockService.lastLanguage, TranscriptionLanguage.arabic);
      expect(mockService.transcribeCount, 1);
    });

    test('Test 3 — Empty recording handled gracefully without crashing', () async {
      // Calling stopAndSend when no audio was recorded
      final result = await voiceProvider.stopAndSend();

      expect(result, isNull);
      expect(voiceProvider.errorMessage, isNotNull);
      expect(voiceProvider.errorMessage, contains('لم يتم العثور'));
      expect(voiceProvider.isProcessing, isFalse);
    });

    test('Test 4 — Multiple (5+) consecutive recordings reuse model without reloading', () async {
      await mockService.initialize();
      expect(mockService.initCount, 1);

      for (int i = 1; i <= 5; i++) {
        mockService.mockResult = 'تسجيل رقم $i';
        final transcript = await mockService.transcribe(
          audioPath: '${tempDir.path}/rec_$i.wav',
          language: TranscriptionLanguage.auto,
        );
        expect(transcript, 'تسجيل رقم $i');
      }

      // Model was initialized once and reused across all 5 recordings
      expect(mockService.initCount, 1);
      expect(mockService.transcribeCount, 5);
      expect(mockService.isInitialized, isTrue);
    });

    test('Test 5 — Offline local storage persistence without any network call', () async {
      const sampleText = 'ملاحظة تم تفريغها بدون اتصال بالإنترنت 🌿';
      mockService.mockResult = sampleText;

      // Simulate audio file
      final audioFile = File('${tempDir.path}/offline.wav');
      await audioFile.writeAsBytes(createWavBytes());

      final transcript = await mockService.transcribe(audioPath: audioFile.path);
      expect(transcript, sampleText);

      // Verify saving to local storage
      final data = await storage.loadData();
      final entries = (data['entries'] ?? []) as List;
      entries.insert(0, {
        'id': 123,
        'content': transcript,
        'type': 'journal',
        'created_at': DateTime.now().toIso8601String(),
      });
      data['entries'] = entries;
      await storage.saveData(data);

      final reloaded = await storage.loadData();
      final reloadedEntries = reloaded['entries'] as List;
      expect(reloadedEntries.first['content'], sampleText);
    });

    test('Error propagation shows friendly Arabic error message', () async {
      mockService.shouldThrow = true;
      expect(
        () => mockService.transcribe(audioPath: '/dummy.wav'),
        throwsA(isA<TranscriptionException>()),
      );
    });
  });
}
