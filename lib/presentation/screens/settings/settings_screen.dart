import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../app.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';

/// Settings screen for app configuration
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  bool _obscureApiKey = true;

  @override
  void initState() {
    super.initState();
    _loadApiKey();
  }

  void _loadApiKey() {
    final box = Hive.box(AppConstants.settingsBox);
    final savedKey = box.get(AppConstants.keyApiKey, defaultValue: '');
    _apiKeyController.text = savedKey;
  }

  Future<void> _saveApiKey() async {
    final box = Hive.box(AppConstants.settingsBox);
    await box.put(AppConstants.keyApiKey, _apiKeyController.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('API anahtarı kaydedildi'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        children: [
          // Appearance section
          Text(
            'Görünüm',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.dark_mode),
                  title: const Text('Tema'),
                  subtitle: Text(_getThemeModeText(themeMode)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showThemeDialog(context, ref),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstants.paddingL),

          // AI section
          Text(
            'Yapay Zeka',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.key, size: 20),
                      const SizedBox(width: AppConstants.paddingS),
                      Text(
                        'Gemini API Anahtarı',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Text(
                    'Quiz, flashcard ve özet oluşturma gibi AI özelliklerini kullanmak için Google Gemini API anahtarı gereklidir.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                  ),
                  const SizedBox(height: AppConstants.paddingM),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: _obscureApiKey,
                    decoration: InputDecoration(
                      hintText: 'API anahtarınızı girin',
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              _obscureApiKey ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() => _obscureApiKey = !_obscureApiKey);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.save),
                            onPressed: _saveApiKey,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingM),
                  // API key nasıl alınır açıklaması
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingM),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.help_outline,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: AppConstants.paddingS),
                            Text(
                              'API Anahtarı Nasıl Alınır?',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.paddingS),
                        Text(
                          '1. aistudio.google.com adresine gidin\n'
                          '2. Google hesabınızla giriş yapın\n'
                          '3. Sol menüden "Get API Key" seçeneğine tıklayın\n'
                          '4. "Create API Key" butonuna tıklayın\n'
                          '5. Oluşturulan anahtarı kopyalayıp yukarıdaki alana yapıştırın',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                height: 1.6,
                              ),
                        ),
                        const SizedBox(height: AppConstants.paddingS),
                        Text(
                          'Not: API anahtarı ücretsizdir ve günlük belirli bir kullanım limiti vardır.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppConstants.paddingS),

          // Daily limit info
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(AppConstants.paddingS),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                child: const Icon(Icons.info_outline, color: AppColors.warning),
              ),
              title: const Text('Günlük AI Limiti'),
              subtitle: Text(
                'Ücretsiz: ${AppConstants.dailyFreeAILimit} işlem/gün\nKendi API anahtarınızla sınırsız',
              ),
            ),
          ),

          const SizedBox(height: AppConstants.paddingL),

          // Pomodoro section
          Text(
            'Pomodoro',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.timer),
                  title: const Text('Çalışma Süresi'),
                  subtitle: const Text('25 dakika'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: Implement custom duration
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Yakında eklenecek')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.coffee),
                  title: const Text('Kısa Mola'),
                  subtitle: const Text('5 dakika'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Yakında eklenecek')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.self_improvement),
                  title: const Text('Uzun Mola'),
                  subtitle: const Text('15 dakika'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Yakında eklenecek')),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstants.paddingL),

          // About section
          Text(
            'Hakkında',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Versiyon'),
                  subtitle: const Text(AppConstants.appVersion),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.school),
                  title: const Text(AppConstants.appName),
                  subtitle: const Text('Akıllı Öğrenci Asistanı'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstants.paddingXL),

          // Danger zone
          Text(
            'Tehlikeli Bölge',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.error,
                ),
          ),
          const SizedBox(height: AppConstants.paddingS),

          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: AppColors.error),
              title: const Text(
                'Tüm Verileri Sil',
                style: TextStyle(color: AppColors.error),
              ),
              subtitle: const Text('Bu işlem geri alınamaz'),
              onTap: () => _confirmDeleteAllData(context),
            ),
          ),
        ],
      ),
    );
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Sistem';
      case ThemeMode.light:
        return 'Açık';
      case ThemeMode.dark:
        return 'Koyu';
    }
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tema Seç'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              value: ThemeMode.system,
              groupValue: ref.read(themeModeProvider),
              onChanged: (value) {
                ref.read(themeModeProvider.notifier).state = value!;
                Navigator.pop(context);
              },
              title: const Text('Sistem'),
            ),
            RadioListTile<ThemeMode>(
              value: ThemeMode.light,
              groupValue: ref.read(themeModeProvider),
              onChanged: (value) {
                ref.read(themeModeProvider.notifier).state = value!;
                Navigator.pop(context);
              },
              title: const Text('Açık'),
            ),
            RadioListTile<ThemeMode>(
              value: ThemeMode.dark,
              groupValue: ref.read(themeModeProvider),
              onChanged: (value) {
                ref.read(themeModeProvider.notifier).state = value!;
                Navigator.pop(context);
              },
              title: const Text('Koyu'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteAllData(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tüm Verileri Sil'),
        content: const Text(
          'Tüm dönemler, dersler, quizler ve istatistikler silinecek. Bu işlem geri alınamaz!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () async {
              // Delete all boxes
              await Hive.box(AppConstants.periodsBox).clear();
              await Hive.box(AppConstants.examsBox).clear();
              await Hive.box(AppConstants.documentsBox).clear();
              await Hive.box(AppConstants.quizzesBox).clear();
              await Hive.box(AppConstants.flashcardsBox).clear();
              await Hive.box(AppConstants.sessionsBox).clear();
              await Hive.box(AppConstants.statsBox).clear();
              await Hive.box(AppConstants.badgesBox).clear();

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tüm veriler silindi'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}
