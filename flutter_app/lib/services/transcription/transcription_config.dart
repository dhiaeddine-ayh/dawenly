import 'package:whisper_cpp_flutter_plus/whisper_cpp_flutter_plus.dart';
import 'transcription_service.dart';

/// Centralized configuration for Whisper speech-to-text inference.
class TranscriptionConfig {
  /// Default Whisper model descriptor.
  ///
  /// `WhisperModelCatalog.tiny` (~77 MB, multilingual) is selected for optimal
  /// balance between RAM footprint (<150 MB), processing speed, and English/Arabic accuracy.
  /// To change to the base model (~147 MB), switch to `WhisperModelCatalog.base`.
  static const WhisperModelDescriptor defaultModel = WhisperModelCatalog.tiny;

  /// Default transcription language.
  static const TranscriptionLanguage defaultLanguage = TranscriptionLanguage.auto;

  /// Number of CPU threads dedicated to Whisper inference.
  static const int threads = 4;

  /// Whether to include timestamps in the output text.
  static const bool enableTimestamps = false;

  /// Temperature for greedy decoding.
  static const double temperature = 0.0;
}
