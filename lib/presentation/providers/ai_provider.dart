import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../../data/services/ai_service.dart';

/// Provider for the settings box (used by AI service)
final settingsBoxProvider = Provider<Box>((ref) {
  return Hive.box(AppConstants.settingsBox);
});

/// Provider for rate limiter
final rateLimiterProvider = Provider<RateLimiter>((ref) {
  final settingsBox = ref.watch(settingsBoxProvider);
  return RateLimiter(settingsBox);
});

/// Provider for AI service
final aiServiceProvider = Provider<AIService>((ref) {
  final rateLimiter = ref.watch(rateLimiterProvider);
  return AIService(rateLimiter);
});

/// Provider for remaining AI requests count
final remainingAIRequestsProvider = Provider<int>((ref) {
  final rateLimiter = ref.watch(rateLimiterProvider);
  return rateLimiter.remainingRequests;
});

/// Provider for checking if API key is available
final hasApiKeyProvider = Provider<bool>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return aiService.hasApiKey;
});
