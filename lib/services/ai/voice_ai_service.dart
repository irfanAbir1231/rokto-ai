import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart';
import '../../config/app_config.dart';
import '../../config/logger.dart';

class VoiceAiException implements Exception {
  const VoiceAiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class VoiceAiService {
  final SpeechToText _stt = SpeechToText();
  bool _isInitialized = false;

  static const _groqChatUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static const _systemPrompt =
      'You are Rokto AI, a blood donation assistant for Bangladesh. '
      'Answer concisely and helpfully in 2-3 sentences. '
      'You help donors find requests, patients find donors, and hospitals manage blood supply.';

  Future<bool> initialize() async {
    _isInitialized = await _stt.initialize(
      onError: (error) => AppLogger.error('STT error: $error', tag: 'VoiceAI'),
    );
    return _isInitialized;
  }

  bool get isListening => _stt.isListening;
  bool get isAvailable => _isInitialized;

  Future<void> startListening({
    required void Function(String partial) onPartialResult,
    required void Function(String final_) onFinalResult,
  }) async {
    if (!_isInitialized) {
      final ok = await initialize();
      if (!ok) throw Exception('Speech recognition not available');
    }
    await _stt.listen(
      onResult: (result) {
        if (result.finalResult) {
          onFinalResult(result.recognizedWords);
        } else {
          onPartialResult(result.recognizedWords);
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: 'en_US',
    );
  }

  Future<void> stopListening() async {
    await _stt.stop();
  }

  Future<void> cancelListening() async {
    await _stt.cancel();
  }

  Future<String> sendToAi(String userMessage) async {
    final apiKey = AppConfig.groqApiKey;
    if (apiKey.isEmpty) {
      throw const VoiceAiException('GROQ_API_KEY not configured');
    }

    final model = AppConfig.groqModel;
    AppLogger.info(
      'Groq request model=$model key=${_apiKeyFingerprint(apiKey)}',
      tag: 'VoiceAI',
    );
    final response = await http
        .post(
          Uri.parse(_groqChatUrl),
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': model,
            'messages': [
              {
                'role': 'system',
                'content': _systemPrompt,
              },
              {
                'role': 'user',
                'content': userMessage,
              },
            ],
            'temperature': 0.7,
            'max_completion_tokens': 256,
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>? ?? [];
      if (choices.isEmpty) {
        throw const VoiceAiException('Groq returned no choices');
      }

      final message = choices[0]['message'] as Map<String, dynamic>?;
      final content = message?['content'] as String?;
      if (content == null || content.trim().isEmpty) {
        throw const VoiceAiException('Groq returned an empty response');
      }

      return content.trim();
    }

    final message = _friendlyGroqError(response);
    AppLogger.error(
      'Groq ${response.statusCode}: ${response.body}',
      tag: 'VoiceAI',
    );
    throw VoiceAiException(message);
  }

  String _friendlyGroqError(http.Response response) {
    if (response.statusCode == 429) {
      final retryDelay = _retryDelayFromBody(response.body);
      return retryDelay == null
          ? 'Groq rate limit reached. Wait a moment or use another key.'
          : 'Groq rate limit reached. Try again in $retryDelay.';
    }

    if (response.statusCode == 400 || response.statusCode == 404) {
      return 'Groq model unavailable. Check GROQ_MODEL.';
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      return 'Groq API key is invalid or not allowed.';
    }

    return 'Groq API error ${response.statusCode}';
  }

  String? _retryDelayFromBody(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      final error = data['error'];
      if (error is! Map<String, dynamic>) return null;

      final details = error['details'];
      if (details is! List<dynamic>) return null;

      for (final detail in details) {
        if (detail is! Map<String, dynamic>) continue;
        final retryDelay = detail['retryDelay'] as String?;
        if (retryDelay != null && retryDelay.isNotEmpty) return retryDelay;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  String _apiKeyFingerprint(String apiKey) {
    if (apiKey.length <= 10) return 'configured';
    return '${apiKey.substring(0, 6)}...${apiKey.substring(apiKey.length - 4)}';
  }
}
