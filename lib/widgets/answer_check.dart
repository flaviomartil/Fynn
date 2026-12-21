import 'dart:async';

import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import 'scroll_reveal.dart';

const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);
const _primaryContainer = Color(0xFF4B8EFF);
const _secondary = Color(0xFF47E266);
const _tertiary = Color(0xFFFFB595);

BoxDecoration _pill({bool active = false}) => BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: active
            ? [_primaryContainer, _primaryContainer.withValues(alpha: 0.85)]
            : [
                Colors.white.withValues(alpha: 0.20),
                Colors.white.withValues(alpha: 0.08),
              ],
      ),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
    );

/// Honest keyword/concept scoring: key concepts are pulled from BOTH
/// the English and Hinglish answers, so a reply typed in either
/// language can match. This is a keyword-match score, not AI grading.
class AnswerScore {
  const AnswerScore(this.percent, this.matched, this.missing);
  final int percent;
  final List<String> matched;
  final List<String> missing;
}

const _stopwords = {
  // English
  'the', 'and', 'for', 'with', 'that', 'this', 'from', 'your', 'you',
  'are', 'was', 'were', 'will', 'would', 'can', 'could', 'should',
  'have', 'has', 'had', 'not', 'but', 'when', 'what', 'which', 'where',
  'then', 'than', 'into', 'over', 'under', 'about', 'because', 'also',
  'just', 'like', 'more', 'most', 'other', 'some', 'such', 'only',
  'very', 'each', 'every', 'example', 'interview', 'line', 'answer',
  'question', 'means', 'mean', 'using', 'used', 'use', 'one', 'two',
  // Hinglish
  'hai', 'hain', 'hota', 'hoti', 'hote', 'karta', 'karti', 'karte',
  'karke', 'karna', 'mein', 'me', 'ko', 'ka', 'ki', 'ke', 'se', 'aur',
  'ya', 'jo', 'ye', 'yeh', 'wo', 'woh', 'is', 'us', 'ek', 'bhi',
  'nahi', 'nhi', 'matlab', 'jaise', 'agar', 'toh', 'phir', 'jab',
  'tab', 'kyunki', 'isliye', 'wala', 'wali', 'wale', 'apna', 'apne',
  'hoga', 'hogi', 'raha', 'rahi', 'gaya', 'gayi', 'deta', 'deti',
  'leta', 'leti', 'chahiye', 'sakta', 'sakti', 'sakte',
};

List<String> _tokens(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
    .split(RegExp(r'\s+'))
    .where((w) => w.length >= 3 && !_stopwords.contains(w))
    .toList();

/// Top key concepts from both language answers (frequency-ranked).
List<String> answerKeywords(PlacementQuestion question, {int limit = 12}) {
  final freq = <String, int>{};
  for (final w in [
    ..._tokens(question.answerEnglish),
    ..._tokens(question.answerHinglish),
  ]) {
    if (w.length >= 4) freq[w] = (freq[w] ?? 0) + 1;
  }
  final sorted = freq.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.take(limit).map((e) => e.key).toList(growable: false);
}

AnswerScore scoreAnswer(PlacementQuestion question, String userAnswer) {
  final keywords = answerKeywords(question);
  if (keywords.isEmpty) return const AnswerScore(0, [], []);
  final userTokens = _tokens(userAnswer).toSet();
  final matched = <String>[];
  final missing = <String>[];
  for (final k in keywords) {
    // Prefix match so plurals/verb forms still count (e.g. trees~tree).
    final hit = userTokens.any((t) =>
        t == k ||
        (t.length >= 4 && k.startsWith(t)) ||
        (k.length >= 4 && t.startsWith(k)));
    (hit ? matched : missing).add(k);
  }
  final percent = (matched.length * 100 / keywords.length).round();
  return AnswerScore(percent, matched, missing);
}

/// Teacher-style answer check used by Question of the Day and Quick
/// mock: timer option, type-your-answer box, submit -> keyword score,
/// reveal answer anytime, correct answer with English/Hinglish toggle.
class TypedAnswerCheck extends StatefulWidget {
  const TypedAnswerCheck({
    super.key,
    required this.question,
    this.onScored,
  });
  final PlacementQuestion question;

  /// Called once with the score percent when the answer is submitted
  /// (or revealed without submitting, percent = -1).
  final ValueChanged<int>? onScored;

  @override
  State<TypedAnswerCheck> createState() => _TypedAnswerCheckState();
}

class _TypedAnswerCheckState extends State<TypedAnswerCheck> {
  final _controller = TextEditingController();
  Timer? _timer;
  int? _timerSeconds; // selected option
  int _remaining = 0;
  bool _revealed = false;
  bool _hinglish = false;
  AnswerScore? _score;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _pickTimer(int? seconds) {
    _timer?.cancel();
    setState(() {
      _timerSeconds = seconds;
      _remaining = seconds ?? 0;
    });
    if (seconds == null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        _reveal(submitted: _controller.text.trim().isNotEmpty);
      }
    });
  }

  void _reveal({required bool submitted}) {
    if (_revealed) return;
    _timer?.cancel();
    setState(() {
      _revealed = true;
      if (submitted) {
        _score = scoreAnswer(widget.question, _controller.text);
      }
    });
    widget.onScored?.call(submitted ? (_score?.percent ?? 0) : -1);
  }

  Widget _chip(String label, bool active, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          decoration: _pill(active: active),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(label,
              style: TextStyle(
                  color: active ? Colors.white : _onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (!_revealed) ...[
        const Row(children: [
          Icon(Icons.school_rounded, color: _primary, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
                'Think first, then type your answer — English or Hinglish, both work.',
                style: TextStyle(color: _variant, fontSize: 12, height: 1.5)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.timer_outlined, color: _variant, size: 16),
          const SizedBox(width: 6),
          const Text('Timer',
              style: TextStyle(color: _variant, fontSize: 12)),
          const SizedBox(width: 8),
          for (final (label, seconds) in [
            ('Off', null),
            ('60s', 60),
            ('90s', 90),
            ('120s', 120),
          ]) ...[
            if (label != 'Off') const SizedBox(width: 6),
            _chip(label, _timerSeconds == seconds, () => _pickTimer(seconds)),
          ],
          if (_timerSeconds != null) ...[
            const Spacer(),
            Text('${_remaining}s',
                style: TextStyle(
                    color: _remaining <= 10 ? _tertiary : _secondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()])),
          ],
        ]),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: TextField(
            controller: _controller,
            maxLines: 4,
            minLines: 3,
            style: const TextStyle(color: _onSurface, fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Type your answer here...',
              hintStyle: TextStyle(color: _variant, fontSize: 14),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => _reveal(submitted: false),
              child: Container(
                decoration: _pill(),
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                child: const Text('Reveal answer',
                    style: TextStyle(
                        color: _onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () =>
                  _reveal(submitted: _controller.text.trim().isNotEmpty),
              child: Container(
                decoration: _pill(active: true),
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                child: const Text('Submit answer',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ]),
      ] else ...[
        if (_score != null) ...[
          Row(children: [
            Icon(
                _score!.percent >= 50
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: _score!.percent >= 50 ? _secondary : _tertiary,
                size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                  'Score ${_score!.percent}% — keyword match '
                  '(${_score!.matched.length} of '
                  '${_score!.matched.length + _score!.missing.length} key points)',
                  style: const TextStyle(
                      color: _onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
          if (_score!.matched.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Covered: ${_score!.matched.join(', ')}',
                style: const TextStyle(color: _secondary, fontSize: 12)),
          ],
          if (_score!.missing.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Missing: ${_score!.missing.take(6).join(', ')}',
                style: const TextStyle(color: _tertiary, fontSize: 12)),
          ],
          const SizedBox(height: 16),
        ],
        Row(children: [
          _chip('English', !_hinglish, () => setState(() => _hinglish = false)),
          const SizedBox(width: 8),
          _chip('Hinglish', _hinglish, () => setState(() => _hinglish = true)),
        ]),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: SingleChildScrollView(
            physics: const SmoothScrollPhysics(),
            child: Text(
                _hinglish ? q.answerHinglish : q.answerEnglish,
                style: const TextStyle(
                    color: _variant, fontSize: 12, height: 1.5)),
          ),
        ),
      ],
    ]);
  }
}
