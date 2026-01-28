import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../providers/gamification_provider.dart';

/// Pomodoro phase
enum PomodoroPhase { idle, working, shortBreak, longBreak }

/// Pomodoro state
class PomodoroState {
  final PomodoroPhase phase;
  final int remainingSeconds;
  final int currentRound; // 1-4 rounds per session
  final int completedSessionsToday; // A session = 4 rounds completed
  final int totalStudySecondsToday;
  final bool isRunning;
  final bool isPaused;
  final String? lastStudyDate;

  PomodoroState({
    this.phase = PomodoroPhase.idle,
    this.remainingSeconds = AppConstants.defaultWorkDuration * 60,
    this.currentRound = 0,
    this.completedSessionsToday = 0,
    this.totalStudySecondsToday = 0,
    this.isRunning = false,
    this.isPaused = false,
    this.lastStudyDate,
  });

  PomodoroState copyWith({
    PomodoroPhase? phase,
    int? remainingSeconds,
    int? currentRound,
    int? completedSessionsToday,
    int? totalStudySecondsToday,
    bool? isRunning,
    bool? isPaused,
    String? lastStudyDate,
  }) {
    return PomodoroState(
      phase: phase ?? this.phase,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      currentRound: currentRound ?? this.currentRound,
      completedSessionsToday: completedSessionsToday ?? this.completedSessionsToday,
      totalStudySecondsToday: totalStudySecondsToday ?? this.totalStudySecondsToday,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
    );
  }

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedTotalStudyTime {
    final total = totalStudySecondsToday + currentWorkingSeconds;
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}s ${minutes}dk';
    }
    return '${minutes}dk';
  }

  /// Get current working seconds (time spent in current work phase)
  int get currentWorkingSeconds {
    if (phase == PomodoroPhase.working) {
      final totalWorkSeconds = AppConstants.defaultWorkDuration * 60;
      return totalWorkSeconds - remainingSeconds;
    }
    return 0;
  }

  double get progress {
    int totalSeconds;
    switch (phase) {
      case PomodoroPhase.idle:
      case PomodoroPhase.working:
        totalSeconds = AppConstants.defaultWorkDuration * 60;
        break;
      case PomodoroPhase.shortBreak:
        totalSeconds = AppConstants.defaultShortBreak * 60;
        break;
      case PomodoroPhase.longBreak:
        totalSeconds = AppConstants.defaultLongBreak * 60;
        break;
    }
    return 1 - (remainingSeconds / totalSeconds);
  }

  String get phaseText {
    switch (phase) {
      case PomodoroPhase.idle:
        return 'Hazir';
      case PomodoroPhase.working:
        return 'Çalışma';
      case PomodoroPhase.shortBreak:
        return 'Kisa Mola';
      case PomodoroPhase.longBreak:
        return 'Uzun Mola';
    }
  }
}

/// Pomodoro notifier
class PomodoroNotifier extends StateNotifier<PomodoroState> {
  Timer? _timer;
  final Box _settingsBox;

  PomodoroNotifier(this._settingsBox) : super(PomodoroState()) {
    _loadTodayData();
  }

  void _loadTodayData() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastDate = _settingsBox.get('pomodoro_date', defaultValue: '') as String;

    if (lastDate == today) {
      final sessions = _settingsBox.get('pomodoro_sessions', defaultValue: 0) as int;
      final studySeconds = _settingsBox.get('pomodoro_study_seconds', defaultValue: 0) as int;
      final currentRound = _settingsBox.get('pomodoro_current_round', defaultValue: 0) as int;
      state = state.copyWith(
        completedSessionsToday: sessions,
        totalStudySecondsToday: studySeconds,
        currentRound: currentRound,
        lastStudyDate: today,
      );
    } else {
      // New day, reset
      _settingsBox.put('pomodoro_date', today);
      _settingsBox.put('pomodoro_sessions', 0);
      _settingsBox.put('pomodoro_study_seconds', 0);
      _settingsBox.put('pomodoro_current_round', 0);
      state = state.copyWith(
        completedSessionsToday: 0,
        totalStudySecondsToday: 0,
        currentRound: 0,
        lastStudyDate: today,
      );
    }
  }

  void start() {
    if (state.isRunning) return;

    // If idle, start working phase
    if (state.phase == PomodoroPhase.idle) {
      state = state.copyWith(
        phase: PomodoroPhase.working,
        remainingSeconds: AppConstants.defaultWorkDuration * 60,
        isRunning: true,
        isPaused: false,
      );
    } else {
      // Resume from pause
      state = state.copyWith(isRunning: true, isPaused: false);
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void pause() {
    if (!state.isRunning) return;
    _timer?.cancel();
    state = state.copyWith(isRunning: false, isPaused: true);
  }

  void _tick() {
    if (state.remainingSeconds > 0) {
      state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
    } else {
      _onPhaseComplete();
    }
  }

  void _onPhaseComplete() {
    _timer?.cancel();

    if (state.phase == PomodoroPhase.working) {
      // Work phase completed
      final newRound = state.currentRound + 1;
      final newStudySeconds = state.totalStudySecondsToday + (AppConstants.defaultWorkDuration * 60);

      // Save study time
      _settingsBox.put('pomodoro_study_seconds', newStudySeconds);
      _settingsBox.put('pomodoro_current_round', newRound);

      if (newRound >= AppConstants.sessionsBeforeLongBreak) {
        // 4 rounds complete = 1 session, go to long break
        final newSessions = state.completedSessionsToday + 1;
        _settingsBox.put('pomodoro_sessions', newSessions);
        _settingsBox.put('pomodoro_current_round', 0);

        state = state.copyWith(
          phase: PomodoroPhase.longBreak,
          remainingSeconds: AppConstants.defaultLongBreak * 60,
          currentRound: 0,
          completedSessionsToday: newSessions,
          totalStudySecondsToday: newStudySeconds,
          isRunning: false,
          isPaused: false,
        );
      } else {
        // Go to short break
        state = state.copyWith(
          phase: PomodoroPhase.shortBreak,
          remainingSeconds: AppConstants.defaultShortBreak * 60,
          currentRound: newRound,
          totalStudySecondsToday: newStudySeconds,
          isRunning: false,
          isPaused: false,
        );
      }
    } else {
      // Break completed, ready for next work phase
      state = state.copyWith(
        phase: PomodoroPhase.working,
        remainingSeconds: AppConstants.defaultWorkDuration * 60,
        isRunning: false,
        isPaused: false,
      );
    }
  }

  void skip() {
    _timer?.cancel();
    _onPhaseComplete();
  }

  void reset() {
    _timer?.cancel();
    state = state.copyWith(
      phase: PomodoroPhase.idle,
      remainingSeconds: AppConstants.defaultWorkDuration * 60,
      isRunning: false,
      isPaused: false,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Provider for pomodoro
final pomodoroProvider = StateNotifierProvider<PomodoroNotifier, PomodoroState>((ref) {
  final box = Hive.box(AppConstants.settingsBox);
  return PomodoroNotifier(box);
});

/// Pomodoro screen
class PomodoroScreen extends ConsumerWidget {
  final String? examId;

  const PomodoroScreen({super.key, this.examId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pomodoroState = ref.watch(pomodoroProvider);
    final notifier = ref.read(pomodoroProvider.notifier);

    Color phaseColor;
    IconData phaseIcon;

    switch (pomodoroState.phase) {
      case PomodoroPhase.idle:
        phaseColor = AppColors.primary;
        phaseIcon = Icons.play_circle_outline;
        break;
      case PomodoroPhase.working:
        phaseColor = AppColors.success;
        phaseIcon = Icons.work;
        break;
      case PomodoroPhase.shortBreak:
        phaseColor = AppColors.warning;
        phaseIcon = Icons.coffee;
        break;
      case PomodoroPhase.longBreak:
        phaseColor = AppColors.secondary;
        phaseIcon = Icons.self_improvement;
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pomodoro'),
        actions: [
          if (pomodoroState.phase != PomodoroPhase.idle)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => notifier.reset(),
              tooltip: 'Sifirla',
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Phase indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingM,
                  vertical: AppConstants.paddingS,
                ),
                decoration: BoxDecoration(
                  color: phaseColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(phaseIcon, color: phaseColor, size: 20),
                    const SizedBox(width: AppConstants.paddingS),
                    Text(
                      pomodoroState.phaseText,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: phaseColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.paddingXL),

              // Timer circle
              SizedBox(
                width: 280,
                height: 280,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      height: 280,
                      child: CircularProgressIndicator(
                        value: pomodoroState.progress,
                        strokeWidth: 12,
                        backgroundColor: phaseColor.withValues(alpha: 0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(phaseColor),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          pomodoroState.formattedTime,
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontWeight: FontWeight.w300,
                                letterSpacing: 4,
                              ),
                        ),
                        const SizedBox(height: AppConstants.paddingS),
                        Text(
                          'Tur ${pomodoroState.currentRound}/${AppConstants.sessionsBeforeLongBreak}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.paddingXL),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Skip button (during breaks, not running)
                  if (!pomodoroState.isRunning &&
                      (pomodoroState.phase == PomodoroPhase.shortBreak ||
                          pomodoroState.phase == PomodoroPhase.longBreak)) ...[
                    OutlinedButton.icon(
                      onPressed: () => notifier.skip(),
                      icon: const Icon(Icons.skip_next),
                      label: const Text('Molayi Atla'),
                    ),
                    const SizedBox(width: AppConstants.paddingM),
                  ],

                  // Stop button (when paused during work)
                  if (pomodoroState.isPaused && pomodoroState.phase == PomodoroPhase.working) ...[
                    OutlinedButton.icon(
                      onPressed: () => notifier.reset(),
                      icon: const Icon(Icons.stop),
                      label: const Text('Bitir'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingM),
                  ],

                  // Main button
                  FilledButton.icon(
                    onPressed: () {
                      if (pomodoroState.isRunning) {
                        notifier.pause();
                      } else {
                        notifier.start();
                      }
                    },
                    icon: Icon(pomodoroState.isRunning
                        ? Icons.pause
                        : Icons.play_arrow),
                    label: Text(pomodoroState.isRunning
                        ? 'Duraklat'
                        : pomodoroState.isPaused
                            ? 'Devam Et'
                            : 'Basla'),
                    style: FilledButton.styleFrom(
                      backgroundColor: pomodoroState.isRunning
                          ? AppColors.warning
                          : phaseColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingXL,
                        vertical: AppConstants.paddingM,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.paddingXL),

              // Round indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  AppConstants.sessionsBeforeLongBreak,
                  (index) => Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index < pomodoroState.currentRound
                          ? AppColors.success
                          : AppColors.success.withValues(alpha: 0.2),
                      border: index == pomodoroState.currentRound &&
                              pomodoroState.phase == PomodoroPhase.working
                          ? Border.all(color: AppColors.success, width: 2)
                          : null,
                    ),
                    child: index < pomodoroState.currentRound
                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: AppConstants.paddingS),

              Text(
                '4 tur = 1 seans',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),

              const SizedBox(height: AppConstants.paddingXL),

              // Today's stats
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  child: Column(
                    children: [
                      Text(
                        'Bugunun Özeti',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: AppConstants.paddingM),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatColumn(
                            icon: Icons.timer,
                            value: pomodoroState.formattedTotalStudyTime,
                            label: 'Toplam Çalışma',
                          ),
                          _StatColumn(
                            icon: Icons.emoji_events,
                            value: '${pomodoroState.completedSessionsToday}',
                            label: 'Seans',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppConstants.paddingM),

              Text(
                'Her gün sifirlanir',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatColumn({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: AppConstants.paddingXS),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
