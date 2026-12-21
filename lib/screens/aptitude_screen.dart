import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/aptitude_bank.dart';
import '../state/gamification.dart';
import '../state/practice_store.dart';
import '../widgets/glass_button.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);
const _red = Color(0xFFE5484D);

const _bestKey = 'fynn_aptitude_best_v1';
const _quizLength = 10;
const _questionSeconds = 60;

class _CategoryMeta {
  const _CategoryMeta({required this.id, required this.title, required this.blurb, required this.icon});
  final String id;
  final String title;
  final String blurb;
  final IconData icon;
}

const _categories = <_CategoryMeta>[
  _CategoryMeta(id: 'quants', title: 'Quants', blurb: 'Numbers, percentages, time & work.', icon: Icons.calculate_outlined),
  _CategoryMeta(id: 'logical', title: 'Logical Reasoning', blurb: 'Patterns, series, puzzles & logic.', icon: Icons.psychology_outlined),
  _CategoryMeta(id: 'verbal', title: 'Verbal', blurb: 'Vocabulary, grammar & comprehension.', icon: Icons.menu_book_outlined),
];

/// Category picker for the timed aptitude quiz.
///
/// Entry point used by Home: `AptitudeScreen()`. Pushes the quiz screen,
/// which pushes the score screen; both pop back here.
class AptitudeScreen extends StatefulWidget {
  const AptitudeScreen({super.key});

  @override
  State<AptitudeScreen> createState() => _AptitudeScreenState();
}

class _AptitudeScreenState extends State<AptitudeScreen> {
  Map<String, int> _best = {};

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _best = _parseBest(prefs.getStringList(_bestKey) ?? const []));
  }

  static Map<String, int> _parseBest(List<String> entries) {
    final best = <String, int>{};
    for (final entry in entries) {
      final parts = entry.split(':');
      if (parts.length != 2) continue;
      final score = int.tryParse(parts[1]);
      if (score != null) best[parts[0]] = score;
    }
    return best;
  }

  int _countFor(String category) => aptitudeQuestions.where((q) => q.category == category).length;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(title: const Text('Aptitude quiz'), backgroundColor: _background),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
            children: [
              const Text('Timed practice.\nReal placement rounds.', style: TextStyle(color: _white, fontSize: 23, height: 1.25, fontWeight: FontWeight.w600, letterSpacing: -.5)),
              const SizedBox(height: 9),
              const Text('10 questions · 60 seconds each · best score is saved on this device.', style: TextStyle(color: _muted, fontSize: 12, height: 1.5)),
              const SizedBox(height: 24),
              ..._categories.map((category) => Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: _CategoryCard(
                      category: category,
                      count: _countFor(category.id),
                      best: _best[category.id],
                      onTap: () async {
                        await Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'aptitude_quiz'), builder: (_) => _AptitudeQuizScreen(category: category)));
                        _loadBest();
                      },
                    ),
                  )),
            ],
          ),
        ),
      );
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.count, required this.best, required this.onTap});
  final _CategoryMeta category;
  final int count;
  final int? best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: _border)),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(13)), child: Icon(category.icon, color: _silver)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(category.title, style: const TextStyle(color: _white, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(category.blurb, style: const TextStyle(color: _muted, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text(best == null ? '$count questions · Not attempted yet' : '$count questions · Best $best/$_quizLength', style: const TextStyle(color: _silver, fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
              ),
              const Icon(Icons.arrow_forward_rounded, color: _silver, size: 17),
            ]),
          ),
        ),
      );
}

class _AptitudeQuizScreen extends StatefulWidget {
  const _AptitudeQuizScreen({required this.category});
  final _CategoryMeta category;

  @override
  State<_AptitudeQuizScreen> createState() => _AptitudeQuizScreenState();
}

class _AptitudeQuizScreenState extends State<_AptitudeQuizScreen> {
  late final List<AptitudeQuestion> _questions;
  final List<int> _answers = [];
  int _index = 0;
  int? _selectedIndex;
  bool _timedOut = false;
  bool _answered = false;
  bool _hinglish = false;
  bool _finished = false;
  int _secondsLeft = _questionSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final pool = aptitudeQuestions.where((q) => q.category == widget.category.id).toList()..shuffle(Random());
    _questions = pool.take(min(_quizLength, pool.length)).toList();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _questionSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _answered) return;
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
          _timedOut = true;
          _answered = true;
          _answers.add(-1);
        });
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  void _selectOption(int optionIndex) {
    if (_answered) return;
    _timer?.cancel();
    setState(() {
      _selectedIndex = optionIndex;
      _answered = true;
      _answers.add(optionIndex);
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _selectedIndex = null;
      _timedOut = false;
      _answered = false;
      _hinglish = false;
    });
    _startTimer();
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) {
        score++;
      } else {
        // Wrong or timed out: into the revision queue, due tomorrow.
        await PracticeStore.instance.enqueueRevision(_questions[i].id);
      }
    }
    await _saveBest(score);
    // Quiz XP only when at least half the answers were right.
    if (Gamification.countsForXp(score, _questions.length)) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('fynn_quiz_done_v1', (prefs.getInt('fynn_quiz_done_v1') ?? 0) + 1);
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'aptitude_score'),
      builder: (_) => _AptitudeScoreScreen(category: widget.category, questions: _questions, answers: _answers, score: score),
    ));
  }

  Future<void> _saveBest(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList(_bestKey) ?? <String>[];
    final best = _AptitudeScreenState._parseBest(entries);
    if (score <= (best[widget.category.id] ?? -1)) return;
    best[widget.category.id] = score;
    await prefs.setStringList(_bestKey, best.entries.map((e) => '${e.key}:${e.value}').toList());
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_index];
    final isLast = _index + 1 == _questions.length;
    final lowTime = _secondsLeft <= 10 && !_answered;
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(title: Text(widget.category.title), backgroundColor: _background),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
          children: [
            Row(children: [
              Expanded(child: Text('QUESTION ${_index + 1} OF ${_questions.length}', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700))),
              Icon(Icons.timer_outlined, color: lowTime ? _red : _muted, size: 15),
              const SizedBox(width: 4),
              Text('$_secondsLeft s', style: TextStyle(color: lowTime ? _red : _silver, fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: (_index + 1) / _questions.length, minHeight: 4, backgroundColor: _raised, valueColor: const AlwaysStoppedAnimation<Color>(_silver))),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: _secondsLeft / _questionSeconds, minHeight: 3, backgroundColor: _raised, valueColor: AlwaysStoppedAnimation<Color>(lowTime ? _red : _silver))),
            const SizedBox(height: 29),
            AnimatedSwitcher(duration: const Duration(milliseconds: 240), child: Text(question.question, key: ValueKey(question.id), style: const TextStyle(color: _white, fontSize: 23, height: 1.3, fontWeight: FontWeight.w600))),
            const SizedBox(height: 13),
            Text('${widget.category.title.toUpperCase()}  ·  ${question.difficulty.toUpperCase()}', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: .4)),
            const SizedBox(height: 27),
            ...List.generate(question.options.length, (i) {
              final isCorrect = i == question.correctIndex;
              final isPicked = i == _selectedIndex;
              return Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _OptionTile(
                  letter: String.fromCharCode(65 + i),
                  text: question.options[i],
                  state: !_answered
                      ? _OptionState.idle
                      : isCorrect
                          ? _OptionState.correct
                          : isPicked
                              ? _OptionState.wrong
                              : _OptionState.dimmed,
                  onTap: () => _selectOption(i),
                ),
              );
            }),
            if (_answered) ...[
              const SizedBox(height: 15),
              Row(children: [
                Expanded(child: Text(_timedOut ? 'TIME UP — EXPLANATION' : 'EXPLANATION', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w700))),
                _LanguageToggle(label: 'EN', active: !_hinglish, onTap: () => setState(() => _hinglish = false)),
                const SizedBox(width: 6),
                _LanguageToggle(label: 'HI', active: _hinglish, onTap: () => setState(() => _hinglish = true)),
              ]),
              const SizedBox(height: 10),
              Container(
                key: ValueKey(_hinglish),
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: _border)),
                child: Text(_hinglish ? question.explanationHinglish : question.explanationEnglish, style: const TextStyle(color: _silver, fontSize: 13, height: 1.6)),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 49,
                child: GlassButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(backgroundColor: _silver, foregroundColor: _background, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: Text(isLast ? 'See score' : 'Next question'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.letter, required this.text, required this.state, required this.onTap});
  final String letter;
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (state) {
      _OptionState.correct => _green,
      _OptionState.wrong => _red,
      _OptionState.dimmed => _border,
      _OptionState.idle => _border,
    };
    final background = switch (state) {
      _OptionState.correct => _green.withValues(alpha: .14),
      _OptionState.wrong => _red.withValues(alpha: .12),
      _OptionState.dimmed => _surface,
      _OptionState.idle => _surface,
    };
    final textColor = state == _OptionState.dimmed ? _muted : _white;
    final trailing = switch (state) {
      _OptionState.correct => const Icon(Icons.check_circle_rounded, color: _green, size: 20),
      _OptionState.wrong => const Icon(Icons.cancel_rounded, color: _red, size: 20),
      _OptionState.dimmed => const SizedBox.shrink(),
      _OptionState.idle => const SizedBox.shrink(),
    };
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: state == _OptionState.idle ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Row(children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(9)),
              child: Text(letter, style: TextStyle(color: state == _OptionState.dimmed ? _muted : _silver, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: TextStyle(color: textColor, fontSize: 13.5, height: 1.4, fontWeight: FontWeight.w500))),
            const SizedBox(width: 8),
            trailing,
          ]),
        ),
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: active ? _raised : Colors.transparent, borderRadius: BorderRadius.circular(8), border: Border.all(color: active ? _muted : _border)),
          child: Text(label, style: TextStyle(color: active ? _white : _muted, fontSize: 10, fontWeight: FontWeight.w600)),
        ),
      );
}

class _AptitudeScoreScreen extends StatelessWidget {
  const _AptitudeScoreScreen({required this.category, required this.questions, required this.answers, required this.score});
  final _CategoryMeta category;
  final List<AptitudeQuestion> questions;
  final List<int> answers;
  final int score;

  String get _message {
    if (score >= 8) return 'Interview ready. Keep this level up.';
    if (score >= 5) return 'Getting there — revise the ones you missed below.';
    return 'Keep practising — read the explanations and retry.';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(title: Text('${category.title} score'), backgroundColor: _background),
        body: ListView(
          padding: const EdgeInsets.all(21),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [_raised, _surface]), borderRadius: BorderRadius.circular(20), border: Border.all(color: _border)),
              child: Column(children: [
                const Icon(Icons.auto_graph_rounded, color: _silver, size: 26),
                const SizedBox(height: 12),
                Text('$score/${questions.length}', style: const TextStyle(color: _white, fontSize: 42, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${category.title.toUpperCase()} · BEST SCORE SAVED', style: const TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.5)),
                const SizedBox(height: 10),
                Text(_message, style: const TextStyle(color: _silver, fontSize: 12, height: 1.5), textAlign: TextAlign.center),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('REVIEW', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ...List.generate(questions.length, (i) {
              final question = questions[i];
              final picked = answers[i];
              final correct = picked == question.correctIndex;
              return Container(
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(question.question, style: const TextStyle(color: _white, fontSize: 12.5, height: 1.35))),
                    const SizedBox(width: 10),
                    Icon(correct ? Icons.check_circle_rounded : Icons.cancel_rounded, color: correct ? _green : _red, size: 20),
                  ]),
                  const SizedBox(height: 8),
                  Text(picked == -1 ? 'Your answer: Timed out — no answer' : 'Your answer: ${question.options[picked]}', style: TextStyle(color: correct ? _muted : _red, fontSize: 11.5, height: 1.4)),
                  if (!correct) ...[
                    const SizedBox(height: 3),
                    Text('Correct: ${question.options[question.correctIndex]}', style: const TextStyle(color: _green, fontSize: 11.5, height: 1.4)),
                  ],
                ]),
              );
            }),
            const SizedBox(height: 12),
            SizedBox(
              height: 49,
              child: GlassButton(
                onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(settings: const RouteSettings(name: 'aptitude_quiz'), builder: (_) => _AptitudeQuizScreen(category: category))),
                style: FilledButton.styleFrom(backgroundColor: _silver, foregroundColor: _background, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Retry quiz'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 49,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(foregroundColor: _silver, side: const BorderSide(color: _border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Back to categories'),
              ),
            ),
          ],
        ),
      );
}
