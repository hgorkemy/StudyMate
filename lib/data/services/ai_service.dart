import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive/hive.dart';
import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../models/question.dart';

/// Rate limiter for AI requests
class RateLimiter {
  static const String _dailyCountKey = 'ai_daily_count';
  static const String _lastDateKey = 'ai_last_date';
  static const int _maxDailyRequests = 5; // Free tier limit

  final Box _settingsBox;

  RateLimiter(this._settingsBox);

  /// Check if we can make a request
  bool canMakeRequest() {
    _resetIfNewDay();
    final count = _settingsBox.get(_dailyCountKey, defaultValue: 0) as int;
    return count < _maxDailyRequests;
  }

  /// Get remaining requests
  int get remainingRequests {
    _resetIfNewDay();
    final count = _settingsBox.get(_dailyCountKey, defaultValue: 0) as int;
    return _maxDailyRequests - count;
  }

  /// Increment the request count
  Future<void> incrementCount() async {
    _resetIfNewDay();
    final count = _settingsBox.get(_dailyCountKey, defaultValue: 0) as int;
    await _settingsBox.put(_dailyCountKey, count + 1);
  }

  /// Reset count if it's a new day
  void _resetIfNewDay() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastDate = _settingsBox.get(_lastDateKey, defaultValue: '') as String;

    if (lastDate != today) {
      _settingsBox.put(_dailyCountKey, 0);
      _settingsBox.put(_lastDateKey, today);
    }
  }

  /// Check if user has custom API key
  bool hasCustomApiKey() {
    final customKey = _settingsBox.get('gemini_api_key', defaultValue: '') as String;
    return customKey.isNotEmpty;
  }

  /// Get API key (custom or default)
  String? getApiKey() {
    final customKey = _settingsBox.get('gemini_api_key', defaultValue: '') as String;
    if (customKey.isNotEmpty) {
      return customKey;
    }
    return dotenv.env['GEMINI_API_KEY'];
  }
}

/// AI Service for generating quizzes, summaries, and flashcards
class AIService {
  final RateLimiter _rateLimiter;
  GenerativeModel? _model;
  String? _currentApiKey;

  AIService(this._rateLimiter);

  /// Initialize the AI model
  void _initModel() {
    final apiKey = _rateLimiter.getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw AIException('API anahtarı bulunamadı. Ayarlardan API anahtarı ekleyebilirsiniz.');
    }

    // Reinitialize model if API key changed
    if (_model == null || _currentApiKey != apiKey) {
      _currentApiKey = apiKey;
      _model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: apiKey,
      );
    }
  }

  /// Check if API key is available
  bool get hasApiKey {
    final apiKey = _rateLimiter.getApiKey();
    return apiKey != null && apiKey.isNotEmpty;
  }

  /// Get remaining AI requests
  int get remainingRequests => _rateLimiter.remainingRequests;

  /// Generate quiz questions from text content
  Future<List<Question>> generateQuiz({
    required String content,
    required int questionCount,
    String? subjectName,
  }) async {
    // Check rate limit (only if no custom API key)
    if (!_rateLimiter.hasCustomApiKey() && !_rateLimiter.canMakeRequest()) {
      throw AIException(
        'Günlük AI kullanım limitinize ulaştınız (${_rateLimiter.remainingRequests}/$_maxDailyRequests). '
        'Ayarlardan kendi API anahtarınizi ekleyerek sınırsız kullanabilirsiniz.',
      );
    }

    _initModel();

    final prompt = '''
Sen bir eğitim asistanısın. Aşağıdaki içerikten $questionCount adet çoktan seçmeli soru oluştur.

Konu: ${subjectName ?? 'Genel'}

İçerik:
$content

Kuralları:
1. Her soru 4 seçenek içersin (A, B, C, D)
2. Sadece 1 doğru cevap olsun
3. Sorular içeriği anlamaya yönelik olsun
4. Zorluk orta seviyede olsun
5. JSON formatında cevap ver

Cevap formatı (strict JSON):
{
  "questions": [
    {
      "question": "Soru metni?",
      "options": ["A seçeneği", "B seçeneği", "C seçeneği", "D seçeneği"],
      "correctIndex": 0,
      "explanation": "Doğru cevap açıklaması"
    }
  ]
}

Sadece JSON dön, başka bir şey yazma.
''';

    try {
      final response = await _model!.generateContent([Content.text(prompt)]);
      final text = response.text;

      if (text == null || text.isEmpty) {
        throw AIException('AI boş cevap döndürdü');
      }

      // Parse JSON response
      final questions = _parseQuizResponse(text);

      // Increment rate limit counter (only if no custom API key)
      if (!_rateLimiter.hasCustomApiKey()) {
        await _rateLimiter.incrementCount();
      }

      return questions;
    } catch (e) {
      if (e is AIException) rethrow;
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains('quota') || errorMsg.contains('limit') || errorMsg.contains('resource_exhausted')) {
        throw AIException('API kotası doldu. Lütfen birkaç dakika bekleyin veya yeni bir API anahtarı oluşturun: https://aistudio.google.com/app/apikey');
      }
      if (errorMsg.contains('not found') || errorMsg.contains('invalid') || errorMsg.contains('permission')) {
        throw AIException('API anahtarı geçersiz veya model bulunamadı. Lütfen geçerli bir Gemini API anahtarı girin.');
      }
      throw AIException('Quiz oluşturulurken hata: $e');
    }
  }

  /// Parse the AI response to extract questions
  List<Question> _parseQuizResponse(String response) {
    try {
      // Clean up the response - remove markdown code blocks if present
      String cleanResponse = response.trim();
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      } else if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      final json = jsonDecode(cleanResponse) as Map<String, dynamic>;
      final questionsJson = json['questions'] as List<dynamic>;

      return questionsJson.asMap().entries.map((entry) {
        final index = entry.key;
        final q = entry.value as Map<String, dynamic>;
        return Question(
          id: 'q_${DateTime.now().millisecondsSinceEpoch}_$index',
          questionText: q['question'] as String,
          options: (q['options'] as List<dynamic>).cast<String>(),
          correctAnswer: q['correctIndex'] as int,
          explanation: q['explanation'] as String?,
        );
      }).toList();
    } catch (e) {
      throw AIException('AI cevabı parse edilemedi: $e');
    }
  }

  /// Generate a summary and keywords from text content
  Future<Map<String, dynamic>> generateSummary({
    required String content,
    String? subjectName,
  }) async {
    if (!_rateLimiter.hasCustomApiKey() && !_rateLimiter.canMakeRequest()) {
      throw AIException(
        'Günlük AI kullanım limitinize ulaştınız.',
      );
    }

    _initModel();

    final prompt = '''
Sen bir eğitim asistanısın. Aşağıdaki içeriği öğrencilerin anlaması kolay olacak şekilde özetle ve anahtar kelimeleri çıkar.

Konu: ${subjectName ?? 'Genel'}

İçerik:
$content

Kuralları:
1. Önemli noktaları vurgula
2. Basit ve anlaşılır bir dil kullan
3. Madde işaretleri kullan
4. Özet maksimum 300 kelime olsun
5. 5-10 anahtar kelime belirle
6. JSON formatında cevap ver

Cevap formatı (strict JSON):
{
  "summary": "Özet metni buraya...",
  "keywords": ["anahtar1", "anahtar2", "anahtar3"]
}

Sadece JSON dön, başka bir şey yazma.
''';

    try {
      final response = await _model!.generateContent([Content.text(prompt)]);
      final text = response.text;

      if (text == null || text.isEmpty) {
        throw AIException('AI boş cevap döndürdü');
      }

      // Clean up the response
      String cleanResponse = text.trim();
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      } else if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      final json = jsonDecode(cleanResponse) as Map<String, dynamic>;

      if (!_rateLimiter.hasCustomApiKey()) {
        await _rateLimiter.incrementCount();
      }

      return {
        'summary': json['summary'] as String,
        'keywords': (json['keywords'] as List<dynamic>).cast<String>(),
      };
    } catch (e) {
      if (e is AIException) rethrow;
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains('quota') || errorMsg.contains('limit') || errorMsg.contains('resource_exhausted')) {
        throw AIException('API kotası doldu. Lütfen birkaç dakika bekleyin veya yeni bir API anahtarı oluşturun: https://aistudio.google.com/app/apikey');
      }
      if (errorMsg.contains('not found') || errorMsg.contains('invalid') || errorMsg.contains('permission')) {
        throw AIException('API anahtarı geçersiz veya model bulunamadı. Lütfen geçerli bir Gemini API anahtarı girin.');
      }
      throw AIException('Özet oluşturulurken hata: $e');
    }
  }

  /// Generate flashcards from text content
  Future<List<Map<String, String>>> generateFlashcards({
    required String content,
    required int cardCount,
    String? subjectName,
  }) async {
    if (!_rateLimiter.hasCustomApiKey() && !_rateLimiter.canMakeRequest()) {
      throw AIException(
        'Günlük AI kullanım limitinize ulaştınız.',
      );
    }

    _initModel();

    final prompt = '''
Sen bir eğitim asistanısın. Aşağıdaki içerikten $cardCount adet flashcard oluştur.

Konu: ${subjectName ?? 'Genel'}

İçerik:
$content

Kuralları:
1. Her kartın ön yüzü soru, arka yüzü cevap olsun
2. Sorular kısa ve net olsun
3. Cevaplar açıklayıcı ama özlü olsun
4. JSON formatında cevap ver

Cevap formatı (strict JSON):
{
  "flashcards": [
    {
      "front": "Soru veya kavram",
      "back": "Cevap veya açıklama"
    }
  ]
}

Sadece JSON dön, başka bir şey yazma.
''';

    try {
      final response = await _model!.generateContent([Content.text(prompt)]);
      final text = response.text;

      if (text == null || text.isEmpty) {
        throw AIException('AI boş cevap döndürdü');
      }

      // Clean up the response
      String cleanResponse = text.trim();
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      } else if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      final json = jsonDecode(cleanResponse) as Map<String, dynamic>;
      final flashcardsJson = json['flashcards'] as List<dynamic>;

      if (!_rateLimiter.hasCustomApiKey()) {
        await _rateLimiter.incrementCount();
      }

      return flashcardsJson.map((fc) {
        return {
          'front': fc['front'] as String,
          'back': fc['back'] as String,
        };
      }).toList();
    } catch (e) {
      if (e is AIException) rethrow;
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains('quota') || errorMsg.contains('limit') || errorMsg.contains('resource_exhausted')) {
        throw AIException('API kotası doldu. Lütfen birkaç dakika bekleyin veya yeni bir API anahtarı oluşturun: https://aistudio.google.com/app/apikey');
      }
      if (errorMsg.contains('not found') || errorMsg.contains('invalid') || errorMsg.contains('permission')) {
        throw AIException('API anahtarı geçersiz veya model bulunamadı. Lütfen geçerli bir Gemini API anahtarı girin.');
      }
      throw AIException('Flashcard oluşturulurken hata: $e');
    }
  }
}

const _maxDailyRequests = 5;

/// Custom exception for AI errors
class AIException implements Exception {
  final String message;

  AIException(this.message);

  @override
  String toString() => message;
}
