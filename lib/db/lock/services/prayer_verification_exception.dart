/// User-facing verification failure (Gemini, network, config).
class PrayerVerificationException implements Exception {
  PrayerVerificationException(this.message);

  final String message;

  @override
  String toString() => message;
}

String friendlyVerificationError(Object error) {
  if (error is PrayerVerificationException) return error.message;
  if (error is StateError) return error.message;

  final text = error.toString();
  if (text.contains('GEMINI_API_KEY')) {
    return 'AI verification is not set up. Add GEMINI_API_KEY to your .env file.';
  }
  if (text.contains('PostgrestException') || text.contains('SocketException')) {
    return 'Could not reach the server. Check your internet and try again.';
  }
  if (text.contains('FormatException')) {
    return 'Could not read the verification result. Try another photo.';
  }
  if (text.contains('TimeoutException')) {
    return 'Verification timed out. Try again on Wi‑Fi.';
  }
  if (text.contains('Gemini API')) {
    return _shortGeminiError(text);
  }
  return 'Verification failed. Please try again.';
}

String _shortGeminiError(String raw) {
  final match = RegExp(r'"message"\s*:\s*"([^"]+)"').firstMatch(raw);
  if (match != null) {
    final msg = match.group(1)!;
    if (msg.contains('API key')) return 'Invalid Gemini API key in .env';
    if (msg.contains('not found') || msg.contains('NOT_FOUND')) {
      return 'AI model unavailable. Update the app or GEMINI_MODEL in .env.';
    }
    return msg.length > 120 ? '${msg.substring(0, 120)}…' : msg;
  }
  return 'AI verification error. Check GEMINI_API_KEY in .env.';
}
