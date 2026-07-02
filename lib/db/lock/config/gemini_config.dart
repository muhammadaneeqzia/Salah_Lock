import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class GeminiConfig {
  static String get apiKey => dotenv.env['GEMINI_API_KEY']?.trim() ?? '';

  static String get model =>
      dotenv.env['GEMINI_MODEL']?.trim().isNotEmpty == true
          ? dotenv.env['GEMINI_MODEL']!.trim()
          : 'gemini-2.0-flash';

  /// Tried in order if the primary model returns 404.
  static List<String> get modelFallbacks {
    final primary = model;
    const defaults = [
      'gemini-2.0-flash',
      'gemini-2.5-flash',
      'gemini-1.5-flash',
      'gemini-1.5-flash-8b',
    ];
    return [primary, ...defaults.where((m) => m != primary)];
  }

  static bool get isConfigured => apiKey.isNotEmpty;
}
