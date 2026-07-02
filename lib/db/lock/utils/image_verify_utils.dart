/// Normalizes image metadata before sending to Gemini.
String normalizeImageMimeType(String? mime) {
  if (mime == null || mime.isEmpty) return 'image/jpeg';
  final lower = mime.toLowerCase();
  if (lower == 'image/jpg') return 'image/jpeg';
  if (lower.startsWith('image/')) return lower;
  return 'image/jpeg';
}

/// Gemini inline image limit (~4MB); keep margin.
const int maxVerificationImageBytes = 3 * 1024 * 1024;

void ensureImageSizeForVerification(List<int> bytes) {
  if (bytes.length > maxVerificationImageBytes) {
    throw StateError(
      'Photo is too large (${(bytes.length / (1024 * 1024)).toStringAsFixed(1)} MB). '
      'Use a smaller image or take a new photo.',
    );
  }
  if (bytes.isEmpty) {
    throw StateError('Photo file is empty. Please choose another image.');
  }
}
