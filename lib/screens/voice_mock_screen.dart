import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../data/question_bank.dart';
import '../features/voice_feedback.dart';

// Voice_Mock_screen.zip palette.
const _background = Color(0xFF111318);
const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);
const _secondary = Color(0xFF47E266);
const _tertiary = Color(0xFFFFB595);
const _outlineVariant = Color(0xFF414755);
const _surfaceHighest = Color(0xFF33353A);
const _amber = Color(0xFFFFB595);

BoxDecoration _zipSubtle({double radius = 999}) => BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [
          Colors.white.withValues(alpha: 0.09),
          Colors.white.withValues(alpha: 0.03),
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x42000000), blurRadius: 20, offset: Offset(0, 8)),
      ],
    );

BoxDecoration _zipCard() => BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0.025),
        ],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _primary.withValues(alpha: 0.18)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x52000000), blurRadius: 32, offset: Offset(0, 14)),
      ],
    );

/// Voice mock: answer one random question out loud, get speed /
/// filler / key-point feedback against the model answer.
///
/// Speech recognition is the one optional online feature in Fynn —
/// Android's recogniser usually needs internet. Everything else in
/// the app works offline, and the screen says so up front.
class VoiceMockScreen extends StatefulWidget {
  const VoiceMockScreen({super.key, this.initialQuestion});

  /// Preview/testing only: start on a specific question instead of a
  /// random one.
  final PlacementQuestion? initialQuestion;

  @override
  State<VoiceMockScreen> createState() => _VoiceMockScreenState();
}

class _VoiceMockScreenState extends State<VoiceMockScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));
  final _speech = SpeechToText();
  final _random = Random();

  late PlacementQuestion _question;
  bool _available = false;
  bool _initialising = false;
  bool _listening = false;
  bool _showAnswer = false;
  bool _hinglish = false;
  String _transcript = '';
  String? _error;
  VoiceFeedback? _feedback;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  DateTime? _startedAt;

  @override
  void initState() {
    super.initState();
    _question = widget.initialQuestion ?? _randomQuestion();
    // Settings > Voice mock language preference.
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(
            () => _hinglish = prefs.getBool('fynn_voice_hinglish_v1') ?? false);
      }
    });
  }

  @override
  void dispose() {
    _wave.dispose();
    _timer?.cancel();
    _speech.cancel();
    super.dispose();
  }

  PlacementQuestion _randomQuestion() =>
      placementQuestions[_random.nextInt(placementQuestions.length)];

  void _newQuestion() {
    if (_listening) return;
    setState(() {
      _question = _randomQuestion();
      _transcript = '';
      _feedback = null;
      _error = null;
      _showAnswer = false;
      _elapsed = Duration.zero;
    });
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _stopAndScore();
      return;
    }
    setState(() {
      _error = null;
      _feedback = null;
      _transcript = '';
      _elapsed = Duration.zero;
    });

    if (!_available) {
      setState(() => _initialising = true);
      try {
        _available = await _speech.initialize(
          onError: (error) {
            if (!mounted) return;
            // A no-speech timeout mid-answer is normal; only surface
            // errors that stop the user from recording at all.
            if (error.errorMsg.contains('permission') ||
                error.errorMsg.contains('not_available') ||
                error.permanent) {
              setState(() => _error =
                  'Speech recognition is not available on this device, '
                      'or mic permission was denied. Check app permissions, '
                      'or practise this question by reading it aloud.');
            }
          },
          onStatus: (status) {
            // Recogniser stopped on its own (silence timeout): score
            // whatever was captured instead of hanging.
            if ((status == 'done' || status == 'notListening') && _listening) {
              _stopAndScore();
            }
          },
        );
      } catch (_) {
        _available = false;
      }
      if (!mounted) return;
      setState(() => _initialising = false);
      if (!_available) {
        setState(() =>
            _error ??= 'Speech recognition is not available on this device, '
                'or mic permission was denied. Check app permissions, '
                'or practise this question by reading it aloud.');
        return;
      }
    }

    try {
      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;
          setState(() => _transcript = result.recognizedWords);
        },
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(minutes: 3),
          pauseFor: const Duration(seconds: 6),
          localeId: 'en_IN',
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() =>
          _error = 'Could not start the microphone. Check mic permission and '
              'try again.');
      return;
    }
    if (!mounted) return;
    _startedAt = DateTime.now();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted || _startedAt == null) return;
      setState(() => _elapsed = DateTime.now().difference(_startedAt!));
    });
    _wave.repeat();
    setState(() => _listening = true);
  }

  Future<void> _stopAndScore() async {
    if (!_listening) return;
    _timer?.cancel();
    final duration =
        _startedAt == null ? _elapsed : DateTime.now().difference(_startedAt!);
    _wave.stop();
    setState(() {
      _listening = false;
      _elapsed = duration;
    });
    try {
      await _speech.stop();
    } catch (_) {
      // Scoring the captured transcript matters more than a clean stop.
    }
    if (!mounted) return;
    setState(() {
      _feedback = analyzeAnswer(
        transcript: _transcript,
        duration: duration,
        modelAnswer: _question.answerEnglish,
      );
    });
  }

  String get _sectionName {
    final index = int.tryParse(_question.section) ?? -1;
    return index >= 0 && index < placementSections.length
        ? placementSections[index].name
        : 'Placement';
  }

  String get _timerLabel {
    final seconds = _elapsed.inSeconds;
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss / 01:30';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: DecoratedBox(
        // Zip .ambient-canvas.
        decoration: const BoxDecoration(
          color: _background,
          gradient: RadialGradient(
            center: Alignment(0, -1),
            radius: 1.0,
            colors: [Color(0x29007AFF), Colors.transparent],
            stops: [0, 0.6],
          ),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, 0.24),
              radius: 0.85,
              colors: [Color(0x1F4B8EFF), Colors.transparent],
              stops: [0, 0.48],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 16),
                        _onlineNote(),
                        const SizedBox(height: 16),
                        _questionCard(),
                        // Zip stage is flex-1 centred; size it to the
                        // leftover viewport height (scrolls when the
                        // transcript/feedback/answer cards appear).
                        _stage(
                            (constraints.maxHeight - 368).clamp(300.0, 560.0)),
                        if (_error != null) ...[
                          _errorCard(_error!),
                          const SizedBox(height: 12),
                        ],
                        if (_transcript.isNotEmpty || _listening) ...[
                          _transcriptCard(),
                          const SizedBox(height: 12),
                        ],
                        if (_feedback != null) ...[
                          _feedbackCard(_feedback!),
                          const SizedBox(height: 12),
                        ],
                        _answerSection(),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback? onTap, String label) =>
      Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 40,
            height: 40,
            decoration: _zipSubtle(),
            child: Icon(icon, color: _onSurface, size: 15),
          ),
        ),
      );

  Widget _header() => Row(children: [
        _roundButton(Icons.arrow_back_rounded,
            () => Navigator.of(context).maybePop(), 'Go back'),
        const SizedBox(width: 8),
        const Expanded(
          child: Text('Voice mock',
              style: TextStyle(
                  color: _onSurface,
                  fontSize: 15,
                  height: 20 / 15,
                  letterSpacing: -0.1,
                  fontWeight: FontWeight.w600)),
        ),
        _roundButton(Icons.refresh_rounded, _listening ? null : _newQuestion,
            'Load next question'),
      ]);

  Widget _onlineNote() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: _zipSubtle(radius: 24),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.cloud_rounded, color: _primary, size: 15),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Optional online feature — speech recognition may need '
                'internet. Everything else in Fynn works offline.',
                style:
                    TextStyle(color: _variant, fontSize: 12, height: 16 / 12),
              ),
            ),
          ],
        ),
      );

  Widget _questionCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: _zipCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(_sectionName,
                    style: const TextStyle(
                        color: _variant,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _surfaceHighest.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(999),
                  border:
                      Border.all(color: _outlineVariant.withValues(alpha: 0.5)),
                ),
                child: Text(_question.difficulty,
                    style: TextStyle(
                        color: _question.difficulty == 'easy'
                            ? _secondary
                            : _tertiary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
              ),
            ]),
            const SizedBox(height: 8),
            Text(
              _question.question,
              style: const TextStyle(
                  color: _onSurface,
                  fontSize: 22,
                  height: 28 / 22,
                  letterSpacing: -0.3,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );

  Widget _stage(double height) => SizedBox(
        height: height,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: _zipSubtle(),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _listening ? _tertiary : _primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(_timerLabel,
                  style: const TextStyle(
                      color: _onSurface,
                      fontSize: 12,
                      fontWeight: FontWeight.w500)),
            ]),
          ),
          const SizedBox(height: 12),
          Stack(alignment: Alignment.center, children: [
            CustomPaint(
                size: const Size(144, 144),
                painter: _RingPainter(dashed: true)),
            CustomPaint(
                size: const Size(112, 112),
                painter: _RingPainter(dashed: false)),
            Semantics(
              button: true,
              label:
                  _listening ? 'Stop voice recording' : 'Start voice recording',
              child: InkWell(
                onTap: _initialising ? null : _toggleListening,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: _listening
                          ? const [Color(0xEBDC2626), Color(0xFA991B1B)]
                          : const [Color(0xEB0066E0), Color(0xFA004493)],
                    ),
                    border: Border.all(
                        color: _listening
                            ? const Color(0xFFFECACA).withValues(alpha: 0.58)
                            : _primary.withValues(alpha: 0.55)),
                    boxShadow: [
                      BoxShadow(
                          color: (_listening
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF007AFF))
                              .withValues(alpha: 0.38),
                          blurRadius: 32,
                          offset: const Offset(0, 12)),
                    ],
                  ),
                  child: Icon(
                      _listening ? Icons.stop_rounded : Icons.mic_rounded,
                      color: Colors.white,
                      size: 34),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          _waveform(),
          const SizedBox(height: 12),
          Text(
            _listening
                ? 'Listening... tap again to finish'
                : _initialising
                    ? 'Starting microphone…'
                    : 'Tap the mic and answer out loud (aim: 60–90 sec)',
            textAlign: TextAlign.center,
            style:
                const TextStyle(color: _variant, fontSize: 12, height: 16 / 12),
          ),
          const SizedBox(height: 24),
        ]),
      );

  Widget _waveform() {
    const heights = [10.0, 16.0, 12.0, 20.0, 24.0, 20.0, 12.0, 16.0, 10.0];
    const alphas = [0.5, 0.7, 0.6, 1.0, 1.0, 1.0, 0.6, 0.7, 0.5];
    const delays = [0.0, 0.1, 0.2, 0.3, 0.15, 0.25, 0.35, 0.12, 0.28];
    return SizedBox(
      height: 24,
      child: AnimatedBuilder(
        animation: _wave,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < heights.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Transform.scale(
                scaleY: _listening
                    ? 0.35 +
                        0.65 *
                            (0.5 +
                                0.5 *
                                    sin((_wave.value - delays[i] / 0.9) *
                                        2 *
                                        pi))
                    : 1,
                child: Container(
                  width: 4,
                  height: heights[i],
                  decoration: BoxDecoration(
                    color: _primary.withValues(alpha: alphas[i]),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _errorCard(String message) => Container(
        padding: const EdgeInsets.all(12),
        decoration: _zipSubtle(radius: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.mic_off_rounded, color: _amber, size: 15),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style: const TextStyle(
                      color: _variant, fontSize: 12, height: 16 / 12)),
            ),
          ],
        ),
      );

  Widget _transcriptCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: _zipCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('YOU SAID',
                style: TextStyle(
                    color: _variant,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.6)),
            const SizedBox(height: 8),
            Text(_transcript.isEmpty ? '…' : _transcript,
                style: const TextStyle(
                    color: _onSurface, fontSize: 14, height: 1.5)),
          ],
        ),
      );

  Widget _feedbackCard(VoiceFeedback feedback) {
    final wpm = feedback.wordsPerMinute.round();
    final speedLabel = feedback.wordCount == 0
        ? '—'
        : wpm < 90
            ? '$wpm wpm · slow'
            : wpm > 170
                ? '$wpm wpm · fast'
                : '$wpm wpm · good';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _zipCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('FEEDBACK',
              style: TextStyle(
                  color: _variant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.6)),
          const SizedBox(height: 12),
          Row(children: [
            _stat('Speed', speedLabel),
            _stat('Words', '${feedback.wordCount}'),
            _stat('Fillers', '${feedback.fillerCount}'),
            _stat('Key points',
                '${feedback.keyPointsCovered.length}/${feedback.keyPointTotal}'),
          ]),
          if (feedback.fillerWords.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Filler words: ${feedback.fillerWords.map((w) => '$w ×${feedback.fillerCounts[w]}').join(', ')}',
              style: const TextStyle(color: _amber, fontSize: 12),
            ),
          ],
          if (feedback.keyPointsMissed.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Missed points: ${feedback.keyPointsMissed.join(', ')}',
                style: const TextStyle(
                    color: _variant, fontSize: 12, height: 16 / 12)),
          ],
          if (feedback.keyPointsCovered.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Covered: ${feedback.keyPointsCovered.join(', ')}',
                style: const TextStyle(
                    color: _secondary, fontSize: 12, height: 16 / 12)),
          ],
          const SizedBox(height: 12),
          Text(feedback.verdict,
              style: const TextStyle(
                  color: _onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 20 / 15)),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: _variant, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    color: _onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );

  Widget _answerSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _showAnswer = !_showAnswer),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: _zipSubtle(radius: 24),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(
                    _showAnswer
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: _primary,
                    size: 15),
                const SizedBox(width: 4),
                Text(_showAnswer ? 'Hide model answer' : 'Reveal model answer',
                    style: const TextStyle(
                        color: _onSurface,
                        fontSize: 15,
                        height: 20 / 15,
                        letterSpacing: -0.1,
                        fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          if (_showAnswer) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _zipCard(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.auto_awesome_rounded,
                        color: _secondary, size: 14),
                    const SizedBox(width: 4),
                    const Expanded(
                      child: Text('MODEL ANSWER',
                          style: TextStyle(
                              color: _secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.6)),
                    ),
                    _languageChip('English', !_hinglish),
                    const SizedBox(width: 8),
                    _languageChip('Hinglish', _hinglish),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    _hinglish
                        ? _question.answerHinglish
                        : _question.answerEnglish,
                    style: const TextStyle(
                        color: _onSurface, fontSize: 14, height: 1.6),
                  ),
                ],
              ),
            ),
          ],
        ],
      );

  Widget _languageChip(String label, bool selected) => InkWell(
        onTap: () {
          setState(() => _hinglish = label == 'Hinglish');
          SharedPreferences.getInstance()
              .then((p) => p.setBool('fynn_voice_hinglish_v1', _hinglish));
        },
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: selected
              ? BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xEB0058BC), Color(0xFA004493)],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _primary.withValues(alpha: 0.5)),
                )
              : _zipSubtle(),
          child: Text(label,
              style: TextStyle(
                  color: selected ? Colors.white : _variant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500)),
        ),
      );
}

/// Zip acoustic rings around the mic: outer dashed, inner solid.
class _RingPainter extends CustomPainter {
  const _RingPainter({required this.dashed});
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _primary.withValues(alpha: dashed ? 0.24 : 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rect = Offset.zero & size;
    if (!dashed) {
      canvas.drawOval(rect, paint);
      return;
    }
    const dash = 6.0;
    const gap = 5.0;
    final circumference = pi * size.width;
    var start = 0.0;
    while (start < circumference) {
      canvas.drawArc(rect, start / (size.width / 2), dash / (size.width / 2),
          false, paint);
      start += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.dashed != dashed;
}
