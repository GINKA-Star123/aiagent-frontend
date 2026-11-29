/// Product feature switches.
///
/// These entries stay in the codebase so they can be restored without
/// rebuilding the surrounding UI. Override at build time when needed:
///   flutter build apk --dart-define=ASR_ENABLED=true
///   flutter build apk --dart-define=REALTIME_VOICE_ENABLED=true
class AppFeatures {
  const AppFeatures._();

  /// Microphone recording + server-side ASR transcription.
  static const bool asrEnabled = bool.fromEnvironment(
    'ASR_ENABLED',
    defaultValue: false,
  );

  /// Realtime voice call / streaming voice output.
  static const bool realtimeVoiceEnabled = bool.fromEnvironment(
    'REALTIME_VOICE_ENABLED',
    defaultValue: false,
  );
}
