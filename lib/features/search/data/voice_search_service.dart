import 'package:speech_to_text/speech_to_text.dart';

/// Voice search (Stage 3, speech_to_text approved by name
/// 2026-12-12). Arabic first: ar_EG, then any ar_* locale the
/// device offers, then the device default. Every failure is a
/// typed result so the UI can show an honest message instead
/// of a dead mic button.
enum VoiceSearchStatus { listening, unavailable, denied, error }

class VoiceSearchService {
  VoiceSearchService([SpeechToText? speech])
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool _initialized = false;

  bool get isListening => _speech.isListening;

  /// Picks the best Arabic locale id from [available]
  /// (ar_EG > ar_* > null = device default). Pure for tests.
  static String? pickArabicLocale(List<String> available) {
    for (final id in available) {
      if (id.replaceAll('-', '_').toLowerCase() == 'ar_eg') return id;
    }
    for (final id in available) {
      if (id.toLowerCase().startsWith('ar')) return id;
    }
    return null;
  }

  Future<VoiceSearchStatus> start({
    required bool isArabic,
    required void Function(String words, bool isFinal) onWords,
    required void Function() onDone,
  }) async {
    try {
      if (!_initialized) {
        _initialized = await _speech.initialize(
          onError: (_) => onDone(),
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') onDone();
          },
        );
        if (!_initialized) {
          return await _speech.hasPermission
              ? VoiceSearchStatus.unavailable
              : VoiceSearchStatus.denied;
        }
      }
      if (!await _speech.hasPermission) return VoiceSearchStatus.denied;
      String? localeId;
      if (isArabic) {
        final locales = await _speech.locales();
        localeId = pickArabicLocale(
          locales.map((locale) => locale.localeId).toList(),
        );
      }
      await _speech.listen(
        onResult: (result) =>
            onWords(result.recognizedWords, result.finalResult),
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          partialResults: true,
          cancelOnError: true,
          listenFor: const Duration(seconds: 15),
          pauseFor: const Duration(seconds: 3),
        ),
      );
      return VoiceSearchStatus.listening;
    } catch (_) {
      return VoiceSearchStatus.error;
    }
  }

  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {
      // Stopping a dead session is a no-op for the user.
    }
  }
}
