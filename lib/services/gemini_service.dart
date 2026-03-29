import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'GEMINI_BACKEND_URL',
    defaultValue: '',
  );
  static const Duration _requestTimeout = Duration(seconds: 90);

  static final http.Client _client = http.Client();

  static String get _baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:8787';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8787';
      case TargetPlatform.iOS:
        return 'http://127.0.0.1:8787';
      default:
        return 'http://127.0.0.1:8787';
    }
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl$path'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(_requestTimeout);

      final body = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body['error']?.toString() ??
              'Backend request failed with status ${response.statusCode}.',
        );
      }

      return body;
    } on TimeoutException {
      throw Exception('The AI request timed out. Please try again.');
    } on FormatException {
      throw Exception('The AI backend returned an invalid response.');
    } on http.ClientException catch (e) {
      throw Exception(
        'Could not reach the AI backend at $_baseUrl. ${e.message}',
      );
    }
  }

  static Future<({String title, String content})> generateStory({
    required String genre,
    required List<Map<String, String>> characters,
    required String style,
    required String tone,
    required String length,
    String? customPrompt,
  }) async {
    final response = await _post('/api/gemini/story/generate', {
      'genre': genre,
      'characters': characters,
      'style': style,
      'tone': tone,
      'length': length,
      'customPrompt': customPrompt,
    });

    return (
      title: response['title']?.toString() ?? '$genre Story',
      content: response['content']?.toString() ?? '',
    );
  }

  static Future<String> continueStory({
    required String existingContent,
    required String genre,
    required String style,
    required String tone,
    String? direction,
  }) async {
    final response = await _post('/api/gemini/story/continue', {
      'existingContent': existingContent,
      'genre': genre,
      'style': style,
      'tone': tone,
      'direction': direction,
    });

    return response['text']?.toString() ?? '';
  }

  static Future<String> enhanceText({
    required String text,
    required String action,
  }) async {
    final response = await _post('/api/gemini/text/enhance', {
      'text': text,
      'action': action,
    });

    return response['text']?.toString() ?? '';
  }

  static Future<String> sendChatMessage(
    List<Map<String, String>> history,
  ) async {
    final response = await _post('/api/gemini/chat', {
      'history': history,
    });

    return response['text']?.toString() ?? '';
  }

  static List<Map<String, String>> getInitialChatHistory() {
    return const [
      {
        'role': 'user',
        'text':
            'You are an AI assistant in a story writing app called StoryAI. Help the user brainstorm ideas, give feedback on their stories, and act as a creative co-author. Keep responses concise and helpful.',
      },
      {
        'role': 'model',
        'text':
            'Hello! I am your AI co-author. How can I help you with your story today?',
      },
    ];
  }
}
