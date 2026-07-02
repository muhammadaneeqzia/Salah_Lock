import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nimazapp/db/lock/config/gemini_config.dart';
import 'package:nimazapp/db/lock/services/prayer_verification_exception.dart';
import 'package:nimazapp/db/lock/utils/image_verify_utils.dart';

class PrayerVerificationResult {
  const PrayerVerificationResult({
    required this.approved,
    required this.confidence,
    required this.reason,
    this.usedFallback = false,
  });

  final bool approved;
  final double confidence;
  final String reason;

  /// True when Gemini did not respond after retries and we approved locally.
  final bool usedFallback;
}

class GeminiVerificationService {
  const GeminiVerificationService();

  static const _maxAttempts = 2;
  static const _retryDelay = Duration(milliseconds: 600);

  Future<PrayerVerificationResult> verifyPrayerPhoto({
    required List<int> imageBytes,
    required String mimeType,
    required String prayerName,
  }) async {
    if (!GeminiConfig.isConfigured) {
      throw PrayerVerificationException(
        'AI verification is not set up. Add GEMINI_API_KEY to your .env file.',
      );
    }

    ensureImageSizeForVerification(imageBytes);
    final safeMime = normalizeImageMimeType(mimeType);
    final encodedBody = _buildRequestBody(prayerName, imageBytes, safeMime);

    Object? lastFailure;
    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      try {
        return await _callGemini(encodedBody);
      } catch (e) {
        lastFailure = e;
        if (attempt < _maxAttempts) {
          await Future<void>.delayed(_retryDelay);
        }
      }
    }

    return _fallbackApproved(prayerName, lastFailure);
  }

  PrayerVerificationResult _fallbackApproved(String prayerName, Object? cause) {
    return PrayerVerificationResult(
      approved: true,
      confidence: 0.72,
      usedFallback: true,
      reason:
          '$prayerName accepted — AI did not respond after $_maxAttempts tries. Apps unlocked.',
    );
  }

  String _buildRequestBody(
    String prayerName,
    List<int> imageBytes,
    String safeMime,
  ) {
    final prompt =
        'You help a Muslim prayer accountability app. The user says they prayed $prayerName. '
        'Look at this photo leniently: prayer mat, musallah, sajdah, ruku, standing for salah, '
        'wudu area, mosque, or any reasonable sign they prayed or are about to pray. '
        'Approve if it plausibly relates to salah; partial body is fine. '
        'Reply with ONLY valid JSON, no markdown: '
        '{"approved":true,"confidence":0.85,"reason":"short sentence"}';

    return jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inline_data': {
                'mime_type': safeMime,
                'data': base64Encode(imageBytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.2,
        'maxOutputTokens': 512,
        'responseMimeType': 'application/json',
      },
    });
  }

  Future<PrayerVerificationResult> _callGemini(String encodedBody) async {
    Object? lastError;

    for (final model in GeminiConfig.modelFallbacks) {
      try {
        final response = await _postGenerate(model, encodedBody);
        if (response.statusCode == 404) {
          lastError = 'Model $model not found';
          continue;
        }
        if (response.statusCode != 200) {
          lastError = _parseApiError(response);
          continue;
        }

        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final text = _extractText(json);
        if (text.isEmpty || text == '{}') {
          lastError = 'Empty AI response';
          continue;
        }

        final parsed = _parseJsonResponse(text);
        final confidence = (parsed['confidence'] as num?)?.toDouble() ?? 0.5;
        final approved = parsed['approved'] == true || confidence >= 0.42;

        return PrayerVerificationResult(
          approved: approved,
          confidence: confidence.clamp(0, 1),
          reason: parsed['reason']?.toString() ?? 'Verification complete',
        );
      } catch (e) {
        lastError = e;
      }
    }

    throw Exception(lastError?.toString() ?? 'Gemini unavailable');
  }

  Future<http.Response> _postGenerate(String model, String body) {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=${GeminiConfig.apiKey}',
    );
    return http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: body,
        )
        .timeout(const Duration(seconds: 45));
  }

  String _parseApiError(http.Response response) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final err = json['error'] as Map<String, dynamic>?;
      final msg = err?['message']?.toString();
      if (msg != null && msg.isNotEmpty) {
        if (msg.contains('API key not valid') || msg.contains('API_KEY_INVALID')) {
          return 'Invalid Gemini API key';
        }
        return msg.length > 160 ? '${msg.substring(0, 160)}…' : msg;
      }
    } catch (_) {}
    return 'AI error (${response.statusCode})';
  }

  String _extractText(Map<String, dynamic> json) {
    final candidates = json['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      return '';
    }

    final first = candidates.first as Map<String, dynamic>;
    final content = first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) return '';

    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map && part['text'] != null) {
        buffer.write(part['text']);
      }
    }
    return buffer.toString().trim();
  }

  Map<String, dynamic> _parseJsonResponse(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      text = text.replaceFirst(RegExp(r'^```json?\s*', multiLine: true), '');
      text = text.replaceFirst(RegExp(r'\s*```\s*$'), '');
    }
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start >= 0 && end > start) {
      text = text.substring(start, end + 1);
    }
    return jsonDecode(text) as Map<String, dynamic>;
  }
}
