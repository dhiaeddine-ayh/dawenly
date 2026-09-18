/// Exception thrown during speech-to-text initialization or transcription.
class TranscriptionException implements Exception {
  final String message;
  const TranscriptionException(this.message);

  @override
  String toString() => message;
}

/// Supported transcription languages for speech-to-text.
enum TranscriptionLanguage {
  auto,
  english,
  arabic;

  /// ISO 639-1 language code used by Whisper.
  String get code {
    switch (this) {
      case TranscriptionLanguage.auto:
        return 'auto';
      case TranscriptionLanguage.english:
        return 'en';
      case TranscriptionLanguage.arabic:
        return 'ar';
    }
  }

  /// Parses a language string/code into a [TranscriptionLanguage].
  static TranscriptionLanguage fromCode(String? code) {
    if (code == null) return TranscriptionLanguage.auto;
    switch (code.toLowerCase().trim()) {
      case 'en':
      case 'english':
        return TranscriptionLanguage.english;
      case 'ar':
      case 'arabic':
        return TranscriptionLanguage.arabic;
      default:
        return TranscriptionLanguage.auto;
    }
  }
}

/// Abstract contract for speech-to-text transcription.
///
/// Decouples the application UI and controllers from the underlying
/// Whisper implementation, allowing replacement with alternative local
/// models or cloud providers in the future without modifying application logic.
abstract class TranscriptionService {
  /// Initializes the transcription service and prepares the model.
  Future<void> initialize();

  /// Transcribes the given audio file at [audioPath] into text.
  ///
  /// [language] optionally dictates the language of the speech (defaults to [TranscriptionLanguage.auto]).
  Future<String> transcribe({
    required String audioPath,
    TranscriptionLanguage language = TranscriptionLanguage.auto,
  });

  /// Releases native and memory resources.
  Future<void> dispose();

  /// Indicates whether the transcription engine is initialized and ready for inference.
  bool get isInitialized;

  /// Checks if the model file is cached and available on local storage.
  Future<bool> isModelAvailable();
}
