import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson.dart';
import '../models/word.dart';
import '../presentation/providers/app_providers.dart';
import 'lesson_flow_screen.dart';
import 'test_flow_screen.dart';

class LessonModeScreen extends ConsumerWidget {
  final Lesson lesson;

  const LessonModeScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final progress = ref.watch(lessonProgressProvider);
    final mistakesState = ref.watch(lessonMistakesProvider);
    final done = progress[lesson.id] ?? {};
    final viewDone = done.contains('view');
    final learnDone = done.contains('learn');
    final practiceDone = done.contains('practice');
    final allStagesDone = viewDone && learnDone && practiceDone;
    final testPassed = done.contains('test');

    final wordIndex = {for (final w in lesson.words) w.russian: w};
    List<Word> mistakeWordsFor(String modeName) {
      final russians = mistakesState[lesson.id]?[modeName] ?? [];
      return russians.map((r) => wordIndex[r]).whereType<Word>().toList();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context, l10n),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildLessonCard(context, l10n),
            ),
            const SizedBox(height: 16),
            if (allStagesDone && !testPassed)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF59E0B)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.assignment_outlined,
                        color: Color(0xFFF59E0B),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.testingRequiredNote,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _ModeOptionTile(
                      mode: LessonMode.view,
                      lesson: lesson,
                      isDone: viewDone,
                      isLocked: false,
                      mistakeWords: mistakeWordsFor('view'),
                    ),
                    const SizedBox(height: 12),
                    _ModeOptionTile(
                      mode: LessonMode.learn,
                      lesson: lesson,
                      isDone: learnDone,
                      isLocked: false,
                      mistakeWords: mistakeWordsFor('learn'),
                    ),
                    const SizedBox(height: 12),
                    _ModeOptionTile(
                      mode: LessonMode.practice,
                      lesson: lesson,
                      isDone: practiceDone,
                      isLocked: false,
                      mistakeWords: mistakeWordsFor('practice'),
                    ),
                    const SizedBox(height: 12),
                    _ModeOptionTile(
                      mode: LessonMode.test,
                      lesson: lesson,
                      isDone: testPassed,
                      isLocked: !allStagesDone,
                      mistakeWords: mistakeWordsFor('test'),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              l10n.selectMode,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildLessonCard(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lesson.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lesson.subtitle,
            style: const TextStyle(fontSize: 15, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.wordsInLesson(lesson.totalCards),
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// ── Mode tile ─────────────────────────────────────────────────────────────────

class _ModeOptionTile extends StatelessWidget {
  final LessonMode mode;
  final Lesson lesson;
  final bool isDone;
  final bool isLocked;
  final List<Word> mistakeWords;

  const _ModeOptionTile({
    required this.mode,
    required this.lesson,
    required this.isDone,
    required this.isLocked,
    required this.mistakeWords,
  });

  bool get _hasMistakes => mistakeWords.isNotEmpty;

  void _handleTap(BuildContext context) {
    if (isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.testLockedMessage),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    if (_hasMistakes) {
      _showMistakesSheet(context);
    } else {
      _navigateDirect(context);
    }
  }

  void _navigateDirect(BuildContext context, {List<Word>? wrongOnly}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => mode == LessonMode.test
            ? TestFlowScreen(lesson: lesson, initialWrongWords: wrongOnly)
            : LessonFlowScreen(
                lesson: lesson,
                mode: mode,
                initialWrongWords: wrongOnly,
              ),
      ),
    );
  }

  void _showMistakesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _MistakesSheet(
        lesson: lesson,
        mode: mode,
        mistakeWords: mistakeWords,
        onRetryMistakes: mode == LessonMode.test
            ? null
            : () {
                Navigator.pop(ctx);
                _navigateDirect(context, wrongOnly: mistakeWords);
              },
        onStartFresh: () {
          Navigator.pop(ctx);
          _navigateDirect(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cfg = _config(l10n);
    return GestureDetector(
      onTap: () => _handleTap(context),
      child: Opacity(
        opacity: isLocked ? 0.5 : 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: _hasMistakes && !isLocked
                ? Border.all(
                    color: AppColors.error.withValues(alpha: 0.4),
                    width: 1.5,
                  )
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: cfg.iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(cfg.icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            cfg.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_hasMistakes && !isLocked) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              l10n.mistakesCountBadge(mistakeWords.length),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cfg.subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cfg.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textDisabled,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDone && !_hasMistakes)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 22,
                )
              else if (isDone && _hasMistakes)
                const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                  size: 22,
                )
              else if (isLocked)
                const Icon(
                  Icons.lock_outline,
                  color: AppColors.textDisabled,
                  size: 22,
                )
              else if (_hasMistakes)
                const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                  size: 22,
                )
              else
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppColors.textDisabled,
                ),
            ],
          ),
        ),
      ),
    );
  }

  _ModeConfig _config(AppLocalizations l10n) {
    switch (mode) {
      case LessonMode.view:
        return _ModeConfig(
          icon: Icons.remove_red_eye_outlined,
          iconBg: const Color(0xFF3B82F6),
          title: l10n.modeViewTitle,
          subtitle: l10n.modeViewSubtitle,
          description: l10n.modeViewDescription,
        );
      case LessonMode.learn:
        return _ModeConfig(
          icon: Icons.psychology_outlined,
          iconBg: AppColors.primary,
          title: l10n.modeLearnTitle,
          subtitle: l10n.modeLearnSubtitle,
          description: l10n.modeLearnDescription,
        );
      case LessonMode.practice:
        return _ModeConfig(
          icon: Icons.edit_outlined,
          iconBg: const Color(0xFF8B5CF6),
          title: l10n.modePracticeTitle,
          subtitle: l10n.modePracticeSubtitle,
          description: l10n.modePracticeDescription,
        );
      case LessonMode.test:
        return _ModeConfig(
          icon: Icons.assignment_outlined,
          iconBg: const Color(0xFFEF4444),
          title: l10n.modeTestTitle,
          subtitle: l10n.modeTestSubtitle,
          description: l10n.modeTestDescription,
        );
    }
  }
}

// ── Bottom sheet ──────────────────────────────────────────────────────────────

class _MistakesSheet extends StatelessWidget {
  final Lesson lesson;
  final LessonMode mode;
  final List<Word> mistakeWords;
  final VoidCallback? onRetryMistakes;
  final VoidCallback onStartFresh;

  const _MistakesSheet({
    required this.lesson,
    required this.mode,
    required this.mistakeWords,
    this.onRetryMistakes,
    required this.onStartFresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.errorLight,
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: const Icon(
                        Icons.error_outline,
                        color: AppColors.error,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.lastTimeMistakesTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (mode != .test)
                  Text(
                    l10n.lastTimeMistakesSubtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (onRetryMistakes != null) ...[
            const SizedBox(height: 16),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: mistakeWords.length,
                separatorBuilder: (context, i) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final w = mistakeWords[i];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.russian,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (w.transcription != null)
                                Text(
                                  w.transcription!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          w.uzbek,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Column(
              children: [
                if (onRetryMistakes != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onRetryMistakes,
                      child: Text(l10n.retryMistakes),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: onRetryMistakes != null
                      ? OutlinedButton(
                          onPressed: onStartFresh,
                          child: Text(l10n.startFresh),
                        )
                      : ElevatedButton(
                          onPressed: onStartFresh,
                          child: Text(l10n.startFresh),
                        ),
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

// ── Config ────────────────────────────────────────────────────────────────────

class _ModeConfig {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String description;

  const _ModeConfig({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.description,
  });
}
