import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson.dart';
import '../models/section.dart';
import '../presentation/providers/app_providers.dart';
import 'lesson_mode_screen.dart';

class SectionLessonsScreen extends ConsumerWidget {
  const SectionLessonsScreen({
    super.key,
    required this.section,
    required this.color,
  });

  final Section section;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch progress so cards update when user returns from a lesson
    final progress = ref.watch(lessonProgressProvider);
    final lessons = section.lessons.map((l) {
      l.completedModes = Set.from(progress[l.id] ?? {});
      return l;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              section.titleUz,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              section.titleRu,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        itemCount: lessons.length,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _LessonCard(lesson: lessons[i], accentColor: color),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.lesson, required this.accentColor});

  final Lesson lesson;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final completedStages = lesson.completedStageCount;
    final progress = completedStages / 3.0;
    final testPassed = lesson.testPassed;
    final allStagesDone = lesson.allStagesDone;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [accentColor, Color.lerp(accentColor, Colors.black, 0.2)!],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        lesson.subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  l10n.wordsCountLabel(lesson.totalCards),
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.stagesProgressLabel(completedStages),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: AppColors.borderLight,
                          valueColor: AlwaysStoppedAnimation(accentColor),
                        ),
                      ),
                      if (testPassed) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.check_circle,
                                color: accentColor, size: 13),
                            const SizedBox(width: 4),
                            Text(
                              l10n.stageCompleted,
                              style: TextStyle(
                                fontSize: 12,
                                color: accentColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ] else if (allStagesDone) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.assignment_outlined,
                                color: Color(0xFFF59E0B), size: 13),
                            const SizedBox(width: 4),
                            Text(
                              l10n.testingRequired,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFF59E0B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonModeScreen(lesson: lesson),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                  ),
                  child: Text(l10n.lessonStart),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
