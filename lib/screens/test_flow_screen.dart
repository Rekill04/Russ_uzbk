import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson.dart';
import '../models/word.dart';
import '../presentation/providers/app_providers.dart';

// ─── Task model ────────────────────────────────────────────────────────────

enum _TaskType { mcq, dropdown, pairCheck, typeInput }

class _Task {
  final _TaskType type;
  final List<Word> words;
  final List<String> mcqOptions; // MCQ: 4 Uzbek choices
  final List<String> pairUzbek; // pairCheck: shuffled uzbek assignments

  _Task({
    required this.type,
    required this.words,
    this.mcqOptions = const [],
    this.pairUzbek = const [],
  });
}

// ─── Screen ────────────────────────────────────────────────────────────────

class TestFlowScreen extends ConsumerStatefulWidget {
  final Lesson lesson;
  final List<Word>? initialWrongWords;

  const TestFlowScreen({
    super.key,
    required this.lesson,
    this.initialWrongWords,
  });

  @override
  ConsumerState<TestFlowScreen> createState() => _TestFlowScreenState();
}

class _TestFlowScreenState extends ConsumerState<TestFlowScreen>
    with SingleTickerProviderStateMixin {
  late List<_Task> _tasks;
  int _taskIdx = 0;
  bool _isComplete = false;
  int _score = 0; // tasks answered fully correct

  // MCQ state
  String? _mcqSelected;

  // Dropdown state
  Map<int, String?> _dropdownAnswers = {};
  bool _dropdownSubmitted = false;
  Map<int, bool>? _dropdownResults;

  // PairCheck state
  Map<int, int> _pairMatches = {}; // leftIdx -> rightIdx
  int? _pairLeftSelected;
  bool _pairSubmitted = false;
  Map<int, bool>? _pairResults;

  // TypeInput state
  List<TextEditingController> _typeCtrl = [];
  bool _typeSubmitted = false;
  Map<int, bool>? _typeResults;

  late final ConfettiController _confettiCtrl;
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  // Wrong-retry tracking
  Set<Word> _wrongWords = {};
  bool _wasAlreadyComplete = false;
  bool _markedCompleteNow = false;

  static const _cardBg = Color(0xFFEEEFF8);

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeInOut);
    _fadeCtrl.forward();
    _wasAlreadyComplete =
        ref.read(lessonProgressProvider)[widget.lesson.id]?.contains('test') ??
        false;
    _tasks = _generateTasks(widget.initialWrongWords ?? widget.lesson.words);
    _initTask();
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _fadeCtrl.dispose();
    for (final c in _typeCtrl) {
      c.dispose();
    }
    super.dispose();
  }

  // ─── Task generation ────────────────────────────────────────────────────

  List<_Task> _generateTasks(List<Word> source) {
    final words = List<Word>.from(source)..shuffle();
    final n = words.length;
    final batch = min(4, n);
    final tasks = <_Task>[];

    // MCQ tasks — first min(4, n) words, one per word
    final mcqCount = n >= 7 ? 4 : min(n, 2);
    for (var i = 0; i < mcqCount; i++) {
      final w = words[i];
      final opts = [w.uzbek];
      final pool =
          words.where((x) => x.uzbek != w.uzbek).map((x) => x.uzbek).toList()
            ..shuffle();
      for (final o in pool) {
        if (opts.length >= 4) break;
        opts.add(o);
      }
      opts.shuffle();
      tasks.add(_Task(type: _TaskType.mcq, words: [w], mcqOptions: opts));
    }

    // Dropdown — next batch of words
    final dropWords = words.skip(mcqCount).take(batch).toList();
    if (dropWords.length >= 2) {
      tasks.add(_Task(type: _TaskType.dropdown, words: dropWords));
    }

    // PairCheck — last batch (may overlap with dropdown)
    final pairStart = max(0, n - batch);
    final pairWords = words.skip(pairStart).take(batch).toList();
    if (pairWords.length >= 2) {
      final pairUzbek = pairWords.map((w) => w.uzbek).toList()..shuffle();
      tasks.add(
        _Task(
          type: _TaskType.pairCheck,
          words: pairWords,
          pairUzbek: pairUzbek,
        ),
      );
    }

    // TypeInput — last batch (same as pairCheck for thorough testing)
    if (pairWords.length >= 2) {
      tasks.add(_Task(type: _TaskType.typeInput, words: pairWords));
    }

    return tasks;
  }

  // ─── Task lifecycle ────────────────────────────────────────────────────

  _Task get _currentTask => _tasks[_taskIdx];

  void _initTask() {
    _mcqSelected = null;
    _dropdownAnswers = {};
    _dropdownSubmitted = false;
    _dropdownResults = null;
    _pairMatches = {};
    _pairLeftSelected = null;
    _pairSubmitted = false;
    _pairResults = null;
    for (final c in _typeCtrl) {
      c.dispose();
    }
    _typeCtrl = [];
    _typeSubmitted = false;
    _typeResults = null;

    if (_currentTask.type == _TaskType.typeInput) {
      _typeCtrl = List.generate(
        _currentTask.words.length,
        (_) => TextEditingController(),
      );
    }
  }

  void _transition(VoidCallback action) {
    _fadeCtrl.reverse().then((_) {
      if (!mounted) return;
      setState(action);
      _fadeCtrl.forward();
    });
  }

  void _nextTask() {
    if (_taskIdx < _tasks.length - 1) {
      _transition(() {
        _taskIdx++;
        _initTask();
      });
    } else {
      final hasWrong = _wrongWords.isNotEmpty;
      final shouldMark = !_wasAlreadyComplete && !hasWrong;
      if (shouldMark) {
        ref
            .read(lessonProgressProvider.notifier)
            .markModeComplete(widget.lesson.id, 'test');
      }
      final mistakes = ref.read(lessonMistakesProvider.notifier);
      if (hasWrong) {
        mistakes.saveMistakes(
          widget.lesson.id,
          'test',
          _wrongWords.map((w) => w.russian).toList(),
        );
      } else {
        mistakes.clearMistakes(widget.lesson.id, 'test');
      }
      _fadeCtrl.reverse().then((_) {
        if (!mounted) return;
        setState(() {
          _isComplete = true;
          if (shouldMark) _markedCompleteNow = true;
        });
        _fadeCtrl.forward();
        if (shouldMark || (_wasAlreadyComplete && !hasWrong)) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) _confettiCtrl.play();
          });
        }
      });
    }
  }

  void _restart() {
    _transition(() {
      if (_markedCompleteNow) _wasAlreadyComplete = true;
      _tasks = _generateTasks(widget.lesson.words);
      _taskIdx = 0;
      _isComplete = false;
      _score = 0;
      _wrongWords = {};
      _markedCompleteNow = false;
      _initTask();
    });
  }

  // ─── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: _isComplete ? _buildComplete() : _buildTask(),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiCtrl,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primary,
                Color(0xFFFBBF24),
                Color(0xFF3B82F6),
                AppColors.error,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTask() {
    final progress = (_taskIdx + 1) / _tasks.length;
    return Column(
      children: [
        _buildHeader(),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            builder: (_, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 4,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            AppLocalizations.of(
              context,
            )!.taskCounter(_taskIdx + 1, _tasks.length),
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ),
        Expanded(child: _buildTaskContent()),
      ],
    );
  }

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          _CircleBtn(icon: Icons.close, onTap: () => Navigator.pop(context)),
          Expanded(
            child: Text(
              l10n.testTitle,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          _CircleBtn(icon: Icons.refresh, onTap: () => _restart()),
        ],
      ),
    );
  }

  Widget _buildTaskContent() {
    switch (_currentTask.type) {
      case _TaskType.mcq:
        return _buildMcq();
      case _TaskType.dropdown:
        return _buildDropdown();
      case _TaskType.pairCheck:
        return _buildPairCheck();
      case _TaskType.typeInput:
        return _buildTypeInput();
    }
  }

  // ─── MCQ ───────────────────────────────────────────────────────────────

  Widget _buildMcq() {
    final l10n = AppLocalizations.of(context)!;
    final word = _currentTask.words.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        children: [
          Text(
            l10n.chooseCorrectTranslation,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const _AudioBtn(),
                const SizedBox(height: 16),
                Text(
                  word.russian,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  word.transcription ?? '[транскрипция]',
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(_currentTask.mcqOptions.length, (i) {
            final opt = _currentTask.mcqOptions[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _McqOption(
                option: opt,
                correctAnswer: word.uzbek,
                selectedAnswer: _mcqSelected,
                onTap: () {
                  if (_mcqSelected != null) return;
                  final correct = opt == word.uzbek;
                  setState(() {
                    _mcqSelected = opt;
                    if (correct) {
                      _score++;
                    } else {
                      _wrongWords.add(word);
                    }
                  });
                  Future.delayed(const Duration(milliseconds: 1000), () {
                    if (mounted) _nextTask();
                  });
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Dropdown ──────────────────────────────────────────────────────────

  void _showOptionPicker(int wordIndex, List<String> options) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ...options.map((opt) {
              final isSelected = _dropdownAnswers[wordIndex] == opt;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () {
                      setState(() => _dropdownAnswers[wordIndex] = opt);
                      Navigator.pop(ctx);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 18,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              opt,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.primary,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 24, endIndent: 24),
                ],
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    final l10n = AppLocalizations.of(context)!;
    final task = _currentTask;
    final allUzbek = task.words.map((w) => w.uzbek).toList();
    final allFilled = task.words.asMap().keys.every(
      (i) => _dropdownAnswers[i] != null,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.matchWordsTask,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: List.generate(task.words.length, (i) {
                  final word = task.words[i];
                  final selected = _dropdownAnswers[i];
                  final isCorrect = _dropdownResults?[i];

                  Color cardBg = AppColors.surface;
                  Color? cardBorderColor;
                  if (isCorrect != null) {
                    cardBg = isCorrect
                        ? AppColors.primaryLight
                        : AppColors.errorLight;
                    cardBorderColor = isCorrect
                        ? AppColors.primary
                        : AppColors.error;
                  }

                  Color selectorBorder = selected != null
                      ? AppColors.primary
                      : AppColors.borderLight;
                  Color selectorBg = selected != null
                      ? AppColors.primaryLight
                      : Colors.white;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: cardBorderColor != null
                            ? Border.all(color: cardBorderColor, width: 2)
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  word.russian,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (isCorrect != null)
                                Icon(
                                  isCorrect ? Icons.check_circle : Icons.cancel,
                                  color: isCorrect
                                      ? AppColors.primary
                                      : AppColors.error,
                                  size: 24,
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: _dropdownSubmitted
                                ? null
                                : () => _showOptionPicker(i, allUzbek),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: _dropdownSubmitted
                                    ? Colors.transparent
                                    : selectorBg,
                                borderRadius: BorderRadius.circular(12),
                                border: _dropdownSubmitted
                                    ? null
                                    : Border.all(
                                        color: selectorBorder,
                                        width: 1.5,
                                      ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      selected ?? l10n.selectHint,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: selected != null
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: selected != null
                                            ? AppColors.primary
                                            : AppColors.textDisabled,
                                      ),
                                    ),
                                  ),
                                  if (!_dropdownSubmitted)
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: selected != null
                                          ? AppColors.primary
                                          : AppColors.textDisabled,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          _TestButton(
            label: _dropdownSubmitted ? l10n.buttonNext : l10n.buttonContinue,
            enabled: allFilled,
            onPressed: () {
              if (_dropdownSubmitted) {
                _nextTask();
                return;
              }
              final results = <int, bool>{};
              bool allCorrect = true;
              for (var i = 0; i < task.words.length; i++) {
                final correct = _dropdownAnswers[i] == task.words[i].uzbek;
                results[i] = correct;
                if (!correct) {
                  allCorrect = false;
                  _wrongWords.add(task.words[i]);
                }
              }
              setState(() {
                _dropdownResults = results;
                _dropdownSubmitted = true;
                if (allCorrect) _score++;
              });
            },
          ),
        ],
      ),
    );
  }

  // ─── PairCheck ─────────────────────────────────────────────────────────

  Widget _buildPairCheck() {
    final l10n = AppLocalizations.of(context)!;
    final task = _currentTask;
    final n = task.words.length;
    final allMatched = _pairMatches.length == n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.matchWordsTask,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left column – Russian words
                Expanded(
                  child: Column(
                    children: List.generate(n, (i) {
                      final isSelected =
                          !_pairSubmitted && _pairLeftSelected == i;
                      final matchedRight = _pairMatches[i];
                      final isMatched = matchedRight != null;
                      final result = _pairResults?[i];

                      Color bgColor = AppColors.surface;
                      Color borderColor = Colors.transparent;
                      Color subtitleColor = AppColors.primary;

                      if (_pairSubmitted && result != null) {
                        bgColor = result
                            ? AppColors.primaryLight
                            : AppColors.errorLight;
                        borderColor =
                            result ? AppColors.primary : AppColors.error;
                        subtitleColor =
                            result ? AppColors.primary : AppColors.error;
                      } else if (isSelected) {
                        bgColor = AppColors.primaryLight;
                        borderColor = AppColors.primary;
                      } else if (isMatched) {
                        borderColor = AppColors.primary;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: _pairSubmitted
                              ? null
                              : () => setState(() {
                                    if (_pairLeftSelected == i) {
                                      _pairLeftSelected = null;
                                    } else if (isMatched) {
                                      _pairMatches.remove(i);
                                      _pairLeftSelected = i;
                                    } else {
                                      _pairLeftSelected = i;
                                    }
                                  }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 76),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(16),
                              border: borderColor == Colors.transparent
                                  ? null
                                  : Border.all(color: borderColor, width: 2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  task.words[i].russian,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                if (isMatched)
                                  Text(
                                    task.pairUzbek[matchedRight],
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: subtitleColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  )
                                else
                                  Text(
                                    '·  ·  ·',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.textDisabled,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                // Right column – Uzbek words (shuffled pool)
                Expanded(
                  child: Column(
                    children: List.generate(n, (j) {
                      final matchedLeftIdx = _pairMatches.entries
                          .where((e) => e.value == j)
                          .map((e) => e.key)
                          .firstOrNull;
                      final isMatched = matchedLeftIdx != null;
                      final bool? result;
                      if (isMatched) {
                        result = _pairResults?[matchedLeftIdx];
                      } else {
                        result = null;
                      }
                      final hasActiveLeft =
                          !_pairSubmitted && _pairLeftSelected != null;

                      Color bgColor = AppColors.surface;
                      Color borderColor = Colors.transparent;

                      if (_pairSubmitted && isMatched && result != null) {
                        bgColor = result
                            ? AppColors.primaryLight
                            : AppColors.errorLight;
                        borderColor =
                            result ? AppColors.primary : AppColors.error;
                      } else if (isMatched) {
                        bgColor = AppColors.primaryLight;
                        borderColor = AppColors.primary;
                      } else if (hasActiveLeft) {
                        borderColor = AppColors.borderLight;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: (_pairSubmitted || _pairLeftSelected == null)
                              ? null
                              : () => setState(() {
                                    final leftIdx = _pairLeftSelected!;
                                    _pairMatches.removeWhere((k, v) => v == j);
                                    _pairMatches[leftIdx] = j;
                                    _pairLeftSelected = null;
                                  }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 76),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(16),
                              border: borderColor == Colors.transparent
                                  ? null
                                  : Border.all(color: borderColor, width: 2),
                            ),
                            child: Center(
                              child: Opacity(
                                opacity:
                                    isMatched && !_pairSubmitted ? 0.45 : 1.0,
                                child: Text(
                                  task.pairUzbek[j],
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: isMatched && !_pairSubmitted
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          _TestButton(
            label: _pairSubmitted ? l10n.buttonNext : l10n.buttonContinue,
            enabled: _pairSubmitted || allMatched,
            onPressed: () {
              if (_pairSubmitted) {
                _nextTask();
                return;
              }
              final results = <int, bool>{};
              bool allCorrect = true;
              for (var i = 0; i < n; i++) {
                final rightIdx = _pairMatches[i];
                final correct = rightIdx != null &&
                    task.words[i].uzbek == task.pairUzbek[rightIdx];
                results[i] = correct;
                if (!correct) {
                  allCorrect = false;
                  _wrongWords.add(task.words[i]);
                }
              }
              setState(() {
                _pairResults = results;
                _pairSubmitted = true;
                if (allCorrect) _score++;
              });
            },
          ),
        ],
      ),
    );
  }

  // ─── TypeInput ─────────────────────────────────────────────────────────

  Widget _buildTypeInput() {
    final l10n = AppLocalizations.of(context)!;
    final task = _currentTask;
    final allFilled = _typeCtrl.every((c) => c.text.trim().isNotEmpty);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        children: [
          Text(
            l10n.typeTranslationTask,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: List.generate(task.words.length, (i) {
                  final word = task.words[i];
                  final result = _typeResults?[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: AppColors.textPrimary,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              word.russian,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _typeCtrl[i],
                          enabled: !_typeSubmitted,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: l10n.typeTranslationHint,
                            hintStyle: const TextStyle(
                              color: AppColors.textDisabled,
                            ),
                            filled: true,
                            fillColor: result == null
                                ? AppColors.surface
                                : (result
                                      ? AppColors.primaryLight
                                      : AppColors.errorLight),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: result == null
                                  ? BorderSide.none
                                  : BorderSide(
                                      color: result
                                          ? AppColors.primary
                                          : AppColors.error,
                                      width: 2,
                                    ),
                            ),
                            disabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: result == null
                                  ? BorderSide.none
                                  : BorderSide(
                                      color: result
                                          ? AppColors.primary
                                          : AppColors.error,
                                      width: 2,
                                    ),
                            ),
                            suffixIcon: result == null
                                ? null
                                : Icon(
                                    result ? Icons.check_circle : Icons.cancel,
                                    color: result
                                        ? AppColors.primary
                                        : AppColors.error,
                                  ),
                          ),
                        ),
                        if (_typeSubmitted && result == false)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 4),
                            child: Text(
                              l10n.correctAnswerHint(word.uzbek),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          _TestButton(
            label: _typeSubmitted ? l10n.buttonNext : l10n.buttonContinue,
            enabled: _typeSubmitted || allFilled,
            onPressed: () {
              if (_typeSubmitted) {
                _nextTask();
                return;
              }
              final results = <int, bool>{};
              bool allCorrect = true;
              for (var i = 0; i < task.words.length; i++) {
                final input = _typeCtrl[i].text.trim().toLowerCase();
                final correct = task.words[i].uzbek.toLowerCase();
                final ok = input == correct;
                results[i] = ok;
                if (!ok) {
                  allCorrect = false;
                  _wrongWords.add(task.words[i]);
                }
              }
              setState(() {
                _typeResults = results;
                _typeSubmitted = true;
                if (allCorrect) _score++;
              });
            },
          ),
        ],
      ),
    );
  }

  // ─── Complete ──────────────────────────────────────────────────────────

  Widget _buildComplete() {
    if (_wrongWords.isEmpty) return _buildCleanComplete();
    return _buildMistakesComplete();
  }

  Widget _buildCleanComplete() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: _markedCompleteNow
                  ? AppColors.primary
                  : AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: _markedCompleteNow
                  ? const Text('🎉', style: TextStyle(fontSize: 44))
                  : const Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                      size: 52,
                    ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.testComplete,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.testScore(_score, _tasks.length),
            style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _restart(),
              child: Text(l10n.buttonRepeat),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.buttonAnotherMode),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              int count = 0;
              Navigator.of(context).popUntil((_) => count++ >= 2);
            },
            child: Text(
              l10n.buttonBackToLessons,
              style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMistakesComplete() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: AppColors.errorLight,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.close_rounded, color: AppColors.error, size: 52),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.mistakesTitle,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.mistakeReviewNote,
            style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _restart(),
              child: Text(l10n.buttonRepeat),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.buttonAnotherMode),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              int count = 0;
              Navigator.of(context).popUntil((_) => count++ >= 2);
            },
            child: Text(
              l10n.buttonBackToLessons,
              style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared widgets ────────────────────────────────────────────────────────

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: AppColors.surfaceAlt,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}

class _AudioBtn extends StatelessWidget {
  const _AudioBtn();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.volume_up, color: Color(0xFF6B7AE8), size: 24),
    );
  }
}

class _McqOption extends StatelessWidget {
  final String option;
  final String correctAnswer;
  final String? selectedAnswer;
  final VoidCallback onTap;

  const _McqOption({
    required this.option,
    required this.correctAnswer,
    required this.selectedAnswer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasSelected = selectedAnswer != null;
    final isSelected = selectedAnswer == option;
    final isCorrect = option == correctAnswer;

    Color bg;
    Color? borderColor;
    Color text;

    if (!hasSelected) {
      bg = AppColors.surface;
      borderColor = null;
      text = AppColors.textPrimary;
    } else if (isSelected && isCorrect) {
      bg = AppColors.primary;
      borderColor = null;
      text = Colors.white;
    } else if (isSelected && !isCorrect) {
      bg = AppColors.error;
      borderColor = null;
      text = Colors.white;
    } else if (!isSelected && isCorrect) {
      bg = AppColors.primaryLight;
      borderColor = AppColors.primary;
      text = AppColors.textPrimary;
    } else {
      bg = AppColors.surface;
      borderColor = null;
      text = AppColors.textDisabled;
    }

    return GestureDetector(
      onTap: hasSelected ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: bg,
          border: borderColor != null
              ? Border.all(color: borderColor, width: 2)
              : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          option,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: text,
          ),
        ),
      ),
    );
  }
}

class _TestButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback? onPressed;

  const _TestButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bg = !enabled ? const Color(0xFFFFB3B3) : AppColors.primary;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          disabledBackgroundColor: const Color(0xFFFFB3B3),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}
