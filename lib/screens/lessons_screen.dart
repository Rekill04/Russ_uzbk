import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:russian_uzbek/screens/create_collection_screen.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/custom_collection.dart';
import '../models/section.dart';
import '../presentation/providers/app_providers.dart';
import 'lesson_mode_screen.dart';
import 'profile_screen.dart';
import 'section_lessons_screen.dart';

const _kSectionColors = [
  Color(0xFF10B981),
  Color(0xFF3B82F6),
  Color(0xFFF59E0B),
  Color(0xFF06B6D4),
  Color(0xFF8B5CF6),
  Color(0xFFEF4444),
  Color(0xFF6366F1),
  Color(0xFF14B8A6),
  Color(0xFFF97316),
  Color(0xFFEC4899),
];

const _kSectionImages = [
  'assets/images/sections/s1_starter.jpg',
  'assets/images/sections/s2_communication.jpg',
  'assets/images/sections/s3_home.jpg',
  'assets/images/sections/s4_food.jpg',
  'assets/images/sections/s5_city.jpg',
  'assets/images/sections/s6_work.jpg',
  'assets/images/sections/s7_study.jpg',
  'assets/images/sections/s8_health.jpg',
  'assets/images/sections/s9_verbs.jpg',
  'assets/images/sections/s10_phrases.jpg',
];

Color _colorFor(int i) => _kSectionColors[i % _kSectionColors.length];
String _imageFor(int i) => _kSectionImages[i % _kSectionImages.length];

class LessonsScreen extends ConsumerWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final sections = ref.watch(sectionsProvider);
    final collections = ref.watch(customCollectionsProvider);
    final progress = ref.watch(lessonProgressProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 12,
        leading: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 0, 8),
          child: Image.asset('assets/icons/logo_1024.png', fit: BoxFit.contain),
        ),
        title: Text(
          l10n.appTitle,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              ),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                child: const Icon(
                  Icons.settings_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // ── Разделы ───────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Text(
                l10n.lessonsTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: _SectionCard(section: sections[i], index: i),
              ),
              childCount: sections.length,
            ),
          ),

          // ── Мои подборки ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 8, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.myCollections,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateCollectionScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (collections.isEmpty)
            const SliverToBoxAdapter(child: _EmptyCollectionsHint()),
          if (collections.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final c = collections[i];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: _CustomCollectionCard(
                    collection: c,
                    completedModes: progress[c.id] ?? {},
                  ),
                );
              }, childCount: collections.length),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ── Карточка раздела ──────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.index});

  final Section section;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = _colorFor(index);
    final imagePath = _imageFor(index);
    final completed = section.completedCount;
    final total = section.lessons.length;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SectionLessonsScreen(section: section, color: color),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            children: [
              // ── Шапка с фотографией ────────────────────────────────
              SizedBox(
                height: 190,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Фотография
                    Image.asset(imagePath, fit: BoxFit.cover),
                    // Тёмный градиент сверху для читаемости бейджей
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [
                            Colors.black.withValues(alpha: 0.45),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    // Бейджи сверху
                    Positioned(
                      top: 14,
                      left: 14,
                      right: 14,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Badge(l10n.sectionLabel(index + 1)),
                          _Badge(l10n.lessonsCountLabel(total)),
                        ],
                      ),
                    ),
                    // Заголовок в нижней части шапки
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 40, 16, 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              color.withValues(alpha: 0.75),
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              section.titleUz,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              section.titleRu,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // ── Прогресс-футер ──────────────────────────────────────
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: section.progress,
                              minHeight: 8,
                              backgroundColor: AppColors.borderLight,
                              valueColor: AlwaysStoppedAnimation(color),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            completed == 0
                                ? l10n.notStartedYet
                                : l10n.lessonsCompletedOf(completed, total),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: color,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ── Карточка пользовательской подборки ───────────────────────────────────────

class _CustomCollectionCard extends ConsumerWidget {
  const _CustomCollectionCard({
    required this.collection,
    required this.completedModes,
  });

  final CustomCollection collection;
  final Set<String> completedModes;

  static const _purple = Color(0xFF7C3AED);
  static const _purpleDark = Color(0xFF5B21B6);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final completedStages = completedModes
        .where((m) => m != 'test')
        .length
        .clamp(0, 3);
    final progress = completedStages / 3.0;
    final testPassed = completedModes.contains('test');
    final allStagesDone = completedStages >= 3;
    final lesson = collection.toLesson(completedModes: completedModes);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_purple, _purpleDark],
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.collections_bookmark_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        collection.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        l10n.wordsCountLabel(collection.words.length),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (v) {
                    if (v == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CreateCollectionScreen(existing: collection),
                        ),
                      );
                    } else {
                      _confirmDelete(context, ref);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(l10n.editLabel)),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        l10n.deleteLabel,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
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
                          valueColor: const AlwaysStoppedAnimation(_purple),
                        ),
                      ),
                      if (testPassed) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.check_circle, color: _purple, size: 13),
                            const SizedBox(width: 4),
                            Text(
                              l10n.stageCompleted,
                              style: const TextStyle(
                                fontSize: 12,
                                color: _purple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ] else if (allStagesDone) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.assignment_outlined,
                              color: Color(0xFFF59E0B),
                              size: 13,
                            ),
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
                    backgroundColor: _purple,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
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

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return AlertDialog(
          title: Text(l10n.deleteCollectionTitle),
          content: Text(l10n.deleteCollectionConfirm(collection.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.feedbackCancel),
            ),
            TextButton(
              onPressed: () {
                ref
                    .read(customCollectionsProvider.notifier)
                    .delete(collection.id);
                Navigator.pop(ctx);
              },
              child: Text(
                l10n.deleteLabel,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Заглушка пустых подборок ──────────────────────────────────────────────────

class _EmptyCollectionsHint extends StatelessWidget {
  const _EmptyCollectionsHint();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.collections_bookmark_outlined,
              size: 40,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noCollections,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.noCollectionsHint,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
