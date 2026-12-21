import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../state/gamification.dart';
import '../state/mock_results.dart';
import '../state/practice_store.dart';
import '../widgets/glass_button.dart';
import '../widgets/glass_checkbox.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];

/// Full timed mock interview: 10 questions, 90 seconds each, self-rated 1-5.
/// Pick Mixed (all sections) or one section on the setup view.
class FullMockInterviewScreen extends StatefulWidget {
  const FullMockInterviewScreen(
      {super.key, this.companyName, this.companyQuestionIds});

  /// Company-wise mock: when set, the pool is that company's curated
  /// questions and the header shows the company name.
  final String? companyName;
  final List<String>? companyQuestionIds;

  bool get isCompanyMock => companyName != null && companyQuestionIds != null;

  @override
  State<FullMockInterviewScreen> createState() =>
      _FullMockInterviewScreenState();
}

/// Question pool for a mock: company set when [companyQuestionIds] is
/// given, else Mixed (all) or one section. Pure, so it is unit-testable.
List<PlacementQuestion> mockQuestionPool({
  required int selectedSection,
  List<String>? companyQuestionIds,
}) {
  if (companyQuestionIds != null) {
    final byId = {for (final q in placementQuestions) q.id: q};
    return companyQuestionIds
        .map((id) => byId[id])
        .whereType<PlacementQuestion>()
        .toList();
  }
  return selectedSection == -1
      ? placementQuestions.toList()
      : placementQuestions
          .where((q) => int.parse(q.section) == selectedSection)
          .toList();
}

enum _Phase { setup, running, done }

class _FullMockInterviewScreenState extends State<FullMockInterviewScreen> {
  static const _questionCount = 10;
  static const _secondsPerQuestion = 90;

  _Phase _phase = _Phase.setup;
  int _selectedSection =
      -1; // -1 = Mixed, otherwise an index into placementSections.
  late final List<int> _sectionCounts;

  List<PlacementQuestion> _questions = const [];
  List<int?> _ratings = const [];
  int _index = 0;
  bool _showAnswer = false;
  bool _hinglish = false;
  int _remaining = _secondsPerQuestion;
  Timer? _timer;
  String _modeLabel = 'Mixed';
  double _average = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _sectionCounts = List<int>.generate(
      placementSections.length,
      (i) => placementQuestions.where((q) => int.parse(q.section) == i).length,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _poolCount => widget.isCompanyMock
      ? widget.companyQuestionIds!.length
      : _selectedSection == -1
          ? placementQuestions.length
          : _sectionCounts[_selectedSection];

  int get _sessionCount => min(_questionCount, _poolCount);

  @override
  Widget build(BuildContext context) {
    switch (_phase) {
      case _Phase.setup:
        return _buildSetup(context);
      case _Phase.running:
        return _buildQuestion(context);
      case _Phase.done:
        return _buildScorecard(context);
    }
  }

  // ---- Setup ----

  Widget _buildSetup(BuildContext context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
            title: Text(widget.isCompanyMock
                ? '${widget.companyName} mock'
                : 'Full mock interview'),
            backgroundColor: _background),
        body: SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _border)),
                  child: Row(children: [
                    Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                            color: _raised,
                            borderRadius: BorderRadius.circular(13)),
                        child:
                            const Icon(Icons.timer_outlined, color: _silver)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '$_sessionCount questions · $_secondsPerQuestion seconds each',
                                style: const TextStyle(
                                    color: _white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            const Text(
                                'Answer out loud, then rate yourself 1-5.',
                                style: TextStyle(color: _muted, fontSize: 11)),
                          ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 24),
                const Text('CHOOSE YOUR FOCUS',
                    style: TextStyle(
                        color: _muted,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                if (widget.isCompanyMock)
                  _ChoiceRow(
                    icon: Icons.business_rounded,
                    title: widget.companyName!,
                    subtitle:
                        'Curated questions for ${widget.companyName} interviews',
                    count: widget.companyQuestionIds!.length,
                    selected: true,
                    onTap: () {},
                  )
                else ...[
                  _ChoiceRow(
                    icon: Icons.shuffle_rounded,
                    title: 'Mixed',
                    subtitle:
                        'Random questions from all ${placementSections.length} sections',
                    count: placementQuestions.length,
                    selected: _selectedSection == -1,
                    onTap: () => setState(() => _selectedSection = -1),
                  ),
                  const SizedBox(height: 9),
                  ...List.generate(
                    placementSections.length,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: _ChoiceRow(
                        icon: placementSections[i].icon,
                        title: placementSections[i].name,
                        subtitle: placementSections[i].description,
                        count: _sectionCounts[i],
                        selected: _selectedSection == i,
                        onTap: () => setState(() => _selectedSection = i),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  height: 49,
                  child: GlassButton(
                    onPressed: _start,
                    style: FilledButton.styleFrom(
                        backgroundColor: _silver,
                        foregroundColor: _background,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14))),
                    child: const Text('Start mock interview',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
        ),
      );

  void _start() {
    final pool = mockQuestionPool(
      selectedSection: _selectedSection,
      companyQuestionIds: widget.companyQuestionIds,
    );
    pool.shuffle(Random());
    final questions = pool.take(min(_questionCount, pool.length)).toList();
    _modeLabel = widget.isCompanyMock
        ? widget.companyName!
        : _selectedSection == -1
            ? 'Mixed'
            : placementSections[_selectedSection].name;
    setState(() {
      _questions = questions;
      _ratings = List<int?>.filled(questions.length, null);
      _index = 0;
      _showAnswer = false;
      _hinglish = false;
      _phase = _Phase.running;
    });
    _startTimer();
  }

  // ---- Question view ----

  void _startTimer() {
    _timer?.cancel();
    _remaining = _secondsPerQuestion;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remaining > 1) {
        setState(() => _remaining--);
      } else {
        // Time up: mark this question unrated and move on.
        _advance(null);
      }
    });
  }

  void _advance(int? rating) {
    _ratings[_index] = rating;
    if (_index + 1 == _questions.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _showAnswer = false;
      _hinglish = false;
    });
    _startTimer();
  }

  Future<void> _finish() async {
    if (_finished) return; // Rating/Skip stay tappable during the save.
    _finished = true;
    _timer?.cancel();
    final rated = _ratings.whereType<int>().toList();
    final average = rated.isEmpty
        ? 0.0
        : rated.fold<int>(0, (sum, value) => sum + value) / rated.length;
    // XP/badge only when at least half the questions were actually rated.
    final counted = Gamification.countsForXp(rated.length, _questions.length);
    await MockResults.recordResult(
        average: average,
        total: _questions.length,
        mode: _modeLabel,
        counted: counted);
    // Weak (rated 1-2), skipped, or timed-out questions join the
    // revision queue, due tomorrow.
    for (var i = 0; i < _questions.length; i++) {
      final rating = _ratings[i];
      if (rating == null || rating <= 2) {
        await PracticeStore.instance.enqueueRevision(_questions[i].id);
      }
    }
    if (!mounted) return;
    setState(() {
      _average = average;
      _phase = _Phase.done;
    });
  }

  Widget _buildQuestion(BuildContext context) {
    final question = _questions[_index];
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
          title: Text(widget.isCompanyMock
              ? '${widget.companyName} mock'
              : 'Full mock interview'),
          backgroundColor: _background),
      body: SafeArea(
        child: ListView(
            padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
            children: [
              Row(children: [
                Expanded(
                    child: Text(
                        'QUESTION ${_index + 1} OF ${_questions.length}',
                        style: const TextStyle(
                            color: _muted,
                            fontSize: 10,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w700))),
                const Icon(Icons.timer_outlined, color: _silver, size: 14),
                const SizedBox(width: 4),
                Text(_formatSeconds(_remaining),
                    style: const TextStyle(
                        color: _silver,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: _remaining / _secondsPerQuestion,
                    minHeight: 4,
                    backgroundColor: _raised,
                    valueColor: const AlwaysStoppedAnimation<Color>(_silver)),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                      value: (_index + 1) / _questions.length,
                      minHeight: 4,
                      backgroundColor: _raised,
                      valueColor: const AlwaysStoppedAnimation<Color>(_green))),
              const SizedBox(height: 29),
              AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: Text(question.question,
                      key: ValueKey(question.id),
                      style: const TextStyle(
                          color: _white,
                          fontSize: 23,
                          height: 1.3,
                          fontWeight: FontWeight.w600))),
              const SizedBox(height: 13),
              Text(
                  '${placementSections[int.parse(question.section)].name}  ·  ${question.difficulty.toUpperCase()}',
                  style: const TextStyle(
                      color: _muted, fontSize: 10, letterSpacing: .4)),
              const SizedBox(height: 27),
              if (!_showAnswer)
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showAnswer = true),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Reveal sample answer'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: _white,
                      side: const BorderSide(color: _border),
                      minimumSize: const Size.fromHeight(49),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                )
              else ...[
                Row(children: [
                  const Expanded(
                      child: Text('SAMPLE ANSWER',
                          style: TextStyle(
                              color: _muted,
                              fontSize: 10,
                              letterSpacing: 1.3,
                              fontWeight: FontWeight.w700))),
                  _LanguageMini(
                      label: 'EN',
                      active: !_hinglish,
                      onTap: () => setState(() => _hinglish = false)),
                  const SizedBox(width: 6),
                  _LanguageMini(
                      label: 'HI',
                      active: _hinglish,
                      onTap: () => setState(() => _hinglish = true)),
                ]),
                const SizedBox(height: 10),
                Container(
                  key: ValueKey(_hinglish),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: _border)),
                  child: Text(
                      _hinglish
                          ? question.answerHinglish
                          : question.answerEnglish,
                      style: const TextStyle(
                          color: _silver, fontSize: 13, height: 1.6)),
                ),
                const SizedBox(height: 24),
                const Text('RATE YOUR ANSWER',
                    style: TextStyle(
                        color: _muted,
                        fontSize: 10,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 11),
                Row(
                    children: List.generate(
                        5,
                        (i) => Expanded(
                            child: Padding(
                                padding: EdgeInsets.only(right: i == 4 ? 0 : 8),
                                child: _RatingButton(
                                    value: i + 1, onTap: _advance))))),
                const SizedBox(height: 8),
                const Text('1 = needs work     ·     5 = interview ready',
                    style: TextStyle(color: _muted, fontSize: 10)),
              ],
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: () => _advance(null),
                    child: const Text('Skip question',
                        style: TextStyle(color: _muted, fontSize: 12))),
              ),
            ]),
      ),
    );
  }

  // ---- Scorecard ----

  Widget _buildScorecard(BuildContext context) {
    final answered = _ratings.whereType<int>().length;
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(title: const Text('Mock scorecard')),
      body: ListView(padding: const EdgeInsets.all(21), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_raised, _surface]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border)),
          child: Column(children: [
            const Icon(Icons.auto_graph_rounded, color: _silver, size: 26),
            const SizedBox(height: 12),
            Text(_average.toStringAsFixed(1),
                style: const TextStyle(
                    color: _white, fontSize: 42, fontWeight: FontWeight.w600)),
            const Text('AVERAGE SELF-RATING / 5',
                style:
                    TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.5)),
            const SizedBox(height: 8),
            Text('$_modeLabel  ·  $answered of ${_questions.length} answered',
                style: const TextStyle(color: _silver, fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 24),
        const Text('SESSION REVIEW',
            style: TextStyle(
                color: _muted,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ...List.generate(
          _questions.length,
          (i) => Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border)),
            child: Row(children: [
              Expanded(
                  child: Text(_questions[i].question,
                      style: const TextStyle(
                          color: _white, fontSize: 12.5, height: 1.35))),
              const SizedBox(width: 10),
              Text(
                _ratings[i] == null ? 'Skipped' : '${_ratings[i]}/5',
                style: TextStyle(
                    color: _ratings[i] == null ? _muted : _silver,
                    fontSize: 13,
                    fontWeight: FontWeight.w700),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        const Text('RECENT MOCKS',
            style: TextStyle(
                color: _muted,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: MockResults.lastResults(),
          builder: (context, snapshot) {
            final results = snapshot.data ?? const <Map<String, dynamic>>[];
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                      child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: _silver))));
            }
            if (results.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border)),
                child: const Text(
                    'No past mocks yet. Finish another one to track your progress.',
                    style: TextStyle(color: _muted, fontSize: 12, height: 1.4)),
              );
            }
            return Column(
              children: results
                  .map(
                    (result) => Container(
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _border)),
                      child: Row(children: [
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${result['mode'] ?? 'Mock'}',
                                    style: const TextStyle(
                                        color: _white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 3),
                                Text(
                                    '${_formatDate('${result['date'] ?? ''}')}  ·  ${result['total'] ?? 0} questions',
                                    style: const TextStyle(
                                        color: _muted, fontSize: 11)),
                              ]),
                        ),
                        Text(
                            '${(result['average'] as num? ?? 0).toDouble().toStringAsFixed(1)}/5',
                            style: const TextStyle(
                                color: _silver,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 49,
          child: GlassButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            style: FilledButton.styleFrom(
                backgroundColor: _silver,
                foregroundColor: _background,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14))),
            child: const Text('Back to home'),
          ),
        ),
      ]),
    );
  }

  static String _formatSeconds(int total) {
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  static String _formatDate(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final ampm = date.hour < 12 ? 'AM' : 'PM';
    return '${date.day} ${_monthNames[date.month - 1]} ${date.year}, $hour:${date.minute.toString().padLeft(2, '0')} $ampm';
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.count,
      required this.selected,
      required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? _raised : _surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                border: Border.all(color: selected ? _silver : _border),
                borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Icon(icon, color: _silver, size: 19),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: _white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: const TextStyle(
                              color: _muted, fontSize: 11, height: 1.3)),
                    ]),
              ),
              const SizedBox(width: 8),
              Text('$count',
                  style: const TextStyle(color: _muted, fontSize: 11)),
              const SizedBox(width: 8),
              GlassCheckbox(checked: selected, size: 22, circle: true),
            ]),
          ),
        ),
      );
}

class _LanguageMini extends StatelessWidget {
  const _LanguageMini(
      {required this.label, required this.active, required this.onTap});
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
            decoration: BoxDecoration(
                color: active ? _raised : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: active ? _muted : _border)),
            child: Text(label,
                style: TextStyle(
                    color: active ? _white : _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600))),
      );
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({required this.value, required this.onTap});
  final int value;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 45,
        child: OutlinedButton(
          onPressed: () => onTap(value),
          style: OutlinedButton.styleFrom(
              foregroundColor: _silver,
              side: const BorderSide(color: _border),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: Text('$value',
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ),
      );
}
