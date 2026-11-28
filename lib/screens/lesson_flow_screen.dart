import 'dart:math';

import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson.dart';
import '../models/word.dart';
import '../presentation/providers/app_providers.dart';

enum LessonMode { view, learn, practice, test }

class LessonFlowScreen extends ConsumerStatefulWidget {
  final Lesson lesson;
  final LessonMode mode;
  final List<Word>? initialWrongWords;

  const LessonFlowScreen({
    super.key,
    required this.lesson,
    required this.mode,
    this.initialWrongWords,
  });

  @override
  ConsumerState<LessonFlowScreen> createState() => _LessonFlowScreenState();
}

class _LessonFlowScreenState extends ConsumerState<LessonFlowScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isComplete = false;

  // View mode
  bool _showAnswer = false;
  bool _showAllWords = false;

  // Learn / Test mode
  String? _selectedAnswer;
  List<String> _quizOptions = [];

  // Practice mode
  final _practiceController = TextEditingController();
  bool _practiceChecked = false;
  bool _practiceCorrect = false;

  // Stats
  int _correctCount = 0;
  int _wrongCount = 0;

  // Wrong-retry tracking
  late List<Word> _activeWords;
  List<Word> _wrongWords = [];
  bool _wasAlreadyComplete = false;
  bool _markedCompleteNow = false;

  late final ConfettiController _confettiController;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  static const _cardBg = Color(0xFFEEEFF8);

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _fadeController.forward();

    _activeWords = widget.initialWrongWords != null
        ? List.from(widget.initialWrongWords!)
        : List.from(widget.lesson.words);
    _wasAlreadyComplete = ref.read(lessonProgressProvider)[widget.lesson.id]
            ?.contains(_modeKey()) ??
        false;

    if (_usesQuiz) _quizOptions = _buildOptions();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _fadeController.dispose();
    _practiceController.dispose();
    super.dispose();
  }

  List<Word> get _words => _activeWords;

  String _modeKey() {
    switch (widget.mode) {
      case LessonMode.view:
        return 'view';
      case LessonMode.learn:
        return 'learn';
      case LessonMode.practice:
        return 'practice';
      case LessonMode.test:
        return 'test';
    }
  }
  Word get _currentWord => _words[_currentIndex];
  int get _totalWords => _words.length;
  int get _remainingCount => _totalWords - _currentIndex;
  bool get _usesQuiz => widget.mode == LessonMode.learn;

  String _localizedModeName(AppLocalizations l10n) {
    switch (widget.mode) {
      case LessonMode.view:
        return l10n.modeViewTitle;
      case LessonMode.learn:
        return l10n.modeLearnTitle;
      case LessonMode.practice:
        return l10n.modePracticeTitle;
      case LessonMode.test:
        return l10n.modeTestTitle;
    }
  }

  List<String> _buildOptions() {
    final correct = _currentWord.uzbek;
    final pool = _words
        .where((w) => w.uzbek != correct)
        .map((w) => w.uzbek)
        .toList()
      ..shuffle();
    final options = [correct];
    for (final o in pool) {
      if (options.length >= 4) break;
      options.add(o);
    }
    options.shuffle();
    return options;
  }

  void _transition(VoidCallback action) {
    _fadeController.reverse().then((_) {
      if (!mounted) return;
      setState(action);
      _fadeController.forward();
    });
  }

  void _completeSession() {
    final hasWrong = _wrongWords.isNotEmpty;
    final shouldMark = !_wasAlreadyComplete && !hasWrong;
    if (shouldMark) {
      ref
          .read(lessonProgressProvider.notifier)
          .markModeComplete(widget.lesson.id, _modeKey());
    }
    final mistakes = ref.read(lessonMistakesProvider.notifier);
    if (hasWrong) {
      mistakes.saveMistakes(
          widget.lesson.id, _modeKey(), _wrongWords.map((w) => w.russian).toList());
    } else {
      mistakes.clearMistakes(widget.lesson.id, _modeKey());
    }
    _fadeController.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _isComplete = true;
        if (shouldMark) _markedCompleteNow = true;
      });
      _fadeController.forward();
      if (shouldMark || (_wasAlreadyComplete && !hasWrong)) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) _confettiController.play();
        });
      }
    });
  }

  void _goNext() {
    if (_currentIndex < _totalWords - 1) {
      _transition(() {
        _currentIndex++;
        _showAnswer = false;
      });
    } else {
      _completeSession();
    }
  }

  void _handleQuizAnswer(String answer) {
    if (_selectedAnswer != null) return;
    final isCorrect = answer == _currentWord.uzbek;
    setState(() {
      _selectedAnswer = answer;
      if (isCorrect) {
        _correctCount++;
      } else {
        _wrongCount++;
        _wrongWords.add(_currentWord);
      }
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      if (_currentIndex < _totalWords - 1) {
        _transition(() {
          _currentIndex++;
          _selectedAnswer = null;
          _quizOptions = _buildOptions();
        });
      } else {
        _completeSession();
      }
    });
  }

  void _handlePracticeCheck() {
    final input = _practiceController.text.trim().toLowerCase();
    final correct = _currentWord.russian.toLowerCase();
    final isCorrect = input == correct;
    setState(() {
      _practiceChecked = true;
      _practiceCorrect = isCorrect;
      if (isCorrect) {
        _correctCount++;
      } else {
        _wrongCount++;
        _wrongWords.add(_currentWord);
      }
    });
  }

  void _handlePracticeNext() {
    _practiceController.clear();
    if (_currentIndex < _totalWords - 1) {
      _transition(() {
        _currentIndex++;
        _practiceChecked = false;
        _practiceCorrect = false;
      });
    } else {
      _completeSession();
    }
  }

  void _restart({bool wrongOnly = false}) {
    _practiceController.clear();
    final newWords = wrongOnly && _wrongWords.isNotEmpty
        ? List<Word>.from(_wrongWords)
        : List<Word>.from(widget.lesson.words);
    _transition(() {
      if (_markedCompleteNow) _wasAlreadyComplete = true;
      _activeWords = newWords;
      _currentIndex = 0;
      _isComplete = false;
      _showAnswer = false;
      _showAllWords = false;
      _selectedAnswer = null;
      _practiceChecked = false;
      _practiceCorrect = false;
      _wrongWords = [];
      _markedCompleteNow = false;
      _correctCount = 0;
      _wrongCount = 0;
      if (_usesQuiz) _quizOptions = _buildOptions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _isComplete
                  ? _buildComplete()
                  : Column(
                      children: [
                        _buildHeader(),
                        _buildProgressBar(),
                        Expanded(child: _buildContent()),
                      ],
                    ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primary,
                Color(0xFFFBBF24),
                Color(0xFF3B82F6),
                AppColors.error,
                Color(0xFF8B5CF6),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          _CircleButton(
            icon: Icons.close,
            onTap: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  _localizedModeName(l10n),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${_currentIndex + 1} / $_totalWords',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          _CircleButton(icon: Icons.refresh, onTap: () => _restart()),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_currentIndex + 1) / _totalWords;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        builder: (_, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 4,
          backgroundColor: AppColors.border,
          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (widget.mode) {
      case LessonMode.view:
        return _buildView();
      case LessonMode.learn:
        return _buildQuiz();
      case LessonMode.test:
        return _buildQuiz();
      case LessonMode.practice:
        return _buildPractice();
    }
  }

  // ── View mode ─────────────────────────────────────────────────────────────

  Widget _buildView() {
    if (_showAllWords) return _buildAllWordsList();
    return _buildViewCard();
  }

  Widget _buildAllWordsList() {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            itemCount: widget.lesson.words.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final word = widget.lesson.words[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            word.russian,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (word.transcription != null)
                            Text(
                              word.transcription!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      word.uzbek,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => _showAllWords = false),
              child: Text(l10n.backToCard),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildViewCard() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _showAnswer = !_showAnswer),
              child: _FlipCard(
                key: ValueKey(_currentIndex),
                isFlipped: _showAnswer,
                front: _buildViewFront(l10n),
                back: _buildViewBack(l10n),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => setState(() => _showAllWords = true),
              child: Text(l10n.showAll),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _goNext,
              child: Text(
                _currentIndex < _totalWords - 1
                    ? l10n.buttonNext
                    : l10n.buttonFinish,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewFront(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _AudioButton(word: _currentWord.russian),
          const SizedBox(height: 20),
          Text(
            _currentWord.russian,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          if (_currentWord.transcription != null) ...[
            const SizedBox(height: 8),
            Text(
              _currentWord.transcription!,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 28),
          Text(
            l10n.tapToSeeTranslation,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textDisabled,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.textDisabled,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewBack(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _currentWord.uzbek,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
            textAlign: TextAlign.center,
          ),
          if (_currentWord.example != null) ...[
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    l10n.exampleLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _currentWord.example!,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_currentWord.exampleUzbek != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _currentWord.exampleUzbek!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Learn mode ────────────────────────────────────────────────────────────

  Widget _buildQuiz() {
    final l10n = AppLocalizations.of(context)!;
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
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                _AudioButton(word: _currentWord.russian),
                const SizedBox(height: 16),
                Text(
                  _currentWord.russian,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _currentWord.transcription ?? '[транскрипция]',
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(
            _quizOptions.length,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _QuizOption(
                option: _quizOptions[i],
                correctAnswer: _currentWord.uzbek,
                selectedAnswer: _selectedAnswer,
                onTap: () => _handleQuizAnswer(_quizOptions[i]),
              ),
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CounterBadge(
                count: _remainingCount,
                color: const Color(0xFF3B82F6),
              ),
              const SizedBox(width: 16),
              _CounterBadge(
                count: _wrongCount,
                color: const Color(0xFFFBBF24),
              ),
              const SizedBox(width: 16),
              _CounterBadge(count: _correctCount, color: AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }

  // ── Practice mode ─────────────────────────────────────────────────────────

  Widget _buildPractice() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        children: [
          Text(
            l10n.writeTranslationInRussian,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                _AudioButton(word: _currentWord.uzbek, language: 'uz-UZ'),
                const SizedBox(height: 16),
                Text(
                  _currentWord.uzbek,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _practiceController,
            enabled: !_practiceChecked,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.enterTranslationHint,
              hintStyle: const TextStyle(color: AppColors.textDisabled),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
            ),
          ),
          if (_practiceChecked) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _practiceCorrect
                    ? AppColors.primaryLight
                    : AppColors.errorLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _practiceCorrect
                    ? l10n.answerCorrect
                    : l10n.answerWrong(_currentWord.russian),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _practiceCorrect ? AppColors.primary : AppColors.error,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  _practiceChecked ? _handlePracticeNext : _handlePracticeCheck,
              child: Text(
                _practiceChecked
                    ? (_currentIndex < _totalWords - 1
                        ? l10n.buttonNext
                        : l10n.buttonFinish)
                    : l10n.buttonCheck,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Complete screen ────────────────────────────────────────────────────────

  Widget _buildComplete() {
    final hasMistakes = _wrongWords.isNotEmpty && widget.mode != LessonMode.view;
    if (!hasMistakes) return _buildCleanComplete();
    if (!_wasAlreadyComplete) return _buildFirstMistakesComplete();
    return _buildReplayMistakesComplete();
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
              color: _markedCompleteNow ? AppColors.primary : AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: _markedCompleteNow
                  ? const Text('🎉', style: TextStyle(fontSize: 44))
                  : const Icon(Icons.check_circle, color: AppColors.primary, size: 52),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.sessionComplete,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.modeCompleted(_localizedModeName(l10n)),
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

  Widget _buildFirstMistakesComplete() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.mistakesTitle,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.mistakeReviewNote,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: _wrongWords.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final w = _wrongWords[i];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (w.transcription != null)
                              Text(
                                w.transcription!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        w.uzbek,
                        style: const TextStyle(
                          fontSize: 15,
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
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _restart(wrongOnly: true),
              child: Text(l10n.retryMistakes),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _restart(),
              child: Text(l10n.buttonRepeat),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.buttonAnotherMode),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: GestureDetector(
              onTap: () {
                int count = 0;
                Navigator.of(context).popUntil((_) => count++ >= 2);
              },
              child: Text(
                l10n.buttonBackToLessons,
                style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplayMistakesComplete() {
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
          const SizedBox(height: 24),
          Text(
            l10n.wrongCountNote(_wrongWords.length, _activeWords.length),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _restart(wrongOnly: true),
              child: Text(l10n.retryMistakes),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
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

// ── Shared widgets ─────────────────────────────────────────────────────────

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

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

class _AudioButton extends ConsumerStatefulWidget {
  final String word;
  final String language;

  const _AudioButton({required this.word, this.language = 'ru-RU'});

  @override
  ConsumerState<_AudioButton> createState() => _AudioButtonState();
}

class _AudioButtonState extends ConsumerState<_AudioButton> {
  bool _isPlaying = false;
  static const _color = Color(0xFF6B7AE8);

  Future<void> _onTap() async {
    if (_isPlaying) return;
    if (!ref.read(settingsProvider).soundEffects) return;

    setState(() => _isPlaying = true);
    try {
      await ref.read(ttsServiceProvider).speak(
        widget.word,
        language: widget.language,
      );
    } finally {
      if (mounted) setState(() => _isPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: _isPlaying ? _color : Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.volume_up,
          color: _isPlaying ? Colors.white : _color,
          size: 24,
        ),
      ),
    );
  }
}

class _QuizOption extends StatelessWidget {
  final String option;
  final String correctAnswer;
  final String? selectedAnswer;
  final VoidCallback onTap;

  const _QuizOption({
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
    Color border;
    Color text;

    if (!hasSelected) {
      bg = AppColors.surface;
      border = Colors.transparent;
      text = AppColors.textPrimary;
    } else if (isSelected && isCorrect) {
      bg = AppColors.primary;
      border = AppColors.primary;
      text = Colors.white;
    } else if (isSelected && !isCorrect) {
      bg = AppColors.error;
      border = AppColors.error;
      text = Colors.white;
    } else if (!isSelected && isCorrect) {
      bg = AppColors.primaryLight;
      border = AppColors.primary;
      text = AppColors.textPrimary;
    } else {
      bg = AppColors.surface;
      border = Colors.transparent;
      text = AppColors.textDisabled;
    }

    return GestureDetector(
      onTap: hasSelected ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: bg,
          border: border == Colors.transparent
              ? null
              : Border.all(color: border, width: 2),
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

class _CounterBadge extends StatelessWidget {
  final int count;
  final Color color;

  const _CounterBadge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$count',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}

// ── Flip card ─────────────────────────────────────────────────────────────────

class _FlipCard extends StatefulWidget {
  final bool isFlipped;
  final Widget front;
  final Widget back;

  const _FlipCard({
    super.key,
    required this.isFlipped,
    required this.front,
    required this.back,
  });

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didUpdateWidget(_FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlipped != oldWidget.isFlipped) {
      if (widget.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final angle = _animation.value * pi;
        final showFront = _animation.value < 0.5;
        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          alignment: Alignment.center,
          child: showFront
              ? widget.front
              : Transform(
                  transform: Matrix4.identity()..rotateY(pi),
                  alignment: Alignment.center,
                  child: widget.back,
                ),
        );
      },
    );
  }
}
