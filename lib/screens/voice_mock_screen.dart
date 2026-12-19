import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../data/question_bank.dart';
import '../features/voice_feedback.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);
const _red = Color(0xFFF85149);
const _amber = Color(0xFFD29922);

/// Voice mock: answer one random question out loud, get speed /
/// filler / key-point feedback against the model answer.
///
/// Speech recognition is the one optional online feature in Fynn —
/// Android's recogniser usually needs internet. Everything else in
/// the app works offline, and the screen says so up front.
class VoiceMockScreen extends StatefulWidget {
  const VoiceMockScreen({super.key});

  @override
  State<VoiceMockScreen> createState() => _VoiceMockScreenState();
}

class _VoiceMockScreenState extends State<VoiceMockScreen> {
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
    _question = _randomQuestion();
  }

  @override
  void dispose() {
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
    setState(() => _listening = true);
  }

  Future<void> _stopAndScore() async {
    if (!_listening) return;
    _timer?.cancel();
    final duration =
        _startedAt == null ? _elapsed : DateTime.now().difference(_startedAt!);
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
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Voice mock'),
        backgroundColor: _background,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'New question',
            onPressed: _listening ? null : _newQuestion,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
          children: [
            _onlineNote(),
            const SizedBox(height: 16),
            _questionCard(),
            const SizedBox(height: 20),
            _micButton(),
            const SizedBox(height: 12),
            Center(
              child: Text(
                _listening
                    ? 'Listening… $_timerLabel — tap to stop'
                    : _initialising
                        ? 'Starting microphone…'
                        : 'Tap the mic and answer out loud (aim: 60-90 sec)',
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              _errorCard(_error!),
            ],
            if (_transcript.isNotEmpty || _listening) ...[
              const SizedBox(height: 16),
              _transcriptCard(),
            ],
            if (_feedback != null) ...[
              const SizedBox(height: 16),
              _feedbackCard(_feedback!),
            ],
            const SizedBox(height: 16),
            _answerSection(),
          ],
        ),
      ),
    );
  }

  Widget _onlineNote() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_outlined, color: _silver, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Optional online feature — speech recognition may need '
                'internet. Everything else in Fynn works offline.',
                style: TextStyle(color: _silver, fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      );

  Widget _questionCard() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$_sectionName · ${_question.difficulty}',
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _question.question,
              style: const TextStyle(
                color: _white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ],
        ),
      );

  Widget _micButton() => Center(
        child: GestureDetector(
          onTap: _initialising ? null : _toggleListening,
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _listening ? _red : _raised,
              border: Border.all(
                color: _listening ? _red : _border,
                width: 2,
              ),
            ),
            child: Icon(
              _listening ? Icons.stop_rounded : Icons.mic_rounded,
              color: _white,
              size: 38,
            ),
          ),
        ),
      );

  Widget _errorCard(String message) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: _amber),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.mic_off_rounded, color: _amber, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style:
                    const TextStyle(color: _silver, fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      );

  Widget _transcriptCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'YOU SAID',
              style: TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _transcript.isEmpty ? '…' : _transcript,
              style: const TextStyle(color: _silver, fontSize: 15, height: 1.5),
            ),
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
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FEEDBACK',
            style: TextStyle(
              color: _muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _stat('Speed', speedLabel),
              _stat('Words', '${feedback.wordCount}'),
              _stat('Fillers', '${feedback.fillerCount}'),
              _stat(
                'Key points',
                '${feedback.keyPointsCovered.length}/${feedback.keyPointTotal}',
              ),
            ],
          ),
          if (feedback.fillerWords.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Filler words: ${feedback.fillerWords.map((w) => '$w ×${feedback.fillerCounts[w]}').join(', ')}',
              style: const TextStyle(color: _amber, fontSize: 13),
            ),
          ],
          if (feedback.keyPointsMissed.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Missed points: ${feedback.keyPointsMissed.join(', ')}',
              style: const TextStyle(color: _silver, fontSize: 13, height: 1.4),
            ),
          ],
          if (feedback.keyPointsCovered.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Covered: ${feedback.keyPointsCovered.join(', ')}',
              style: const TextStyle(color: _green, fontSize: 13, height: 1.4),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            feedback.verdict,
            style: const TextStyle(
              color: _white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                color: _white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  Widget _answerSection() {
    if (!_showAnswer) {
      return OutlinedButton.icon(
        onPressed: () => setState(() => _showAnswer = true),
        icon: const Icon(Icons.visibility_outlined, color: _silver),
        label: const Text(
          'Reveal model answer',
          style: TextStyle(color: _silver),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: _border),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'MODEL ANSWER',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
              _languageChip('English', !_hinglish),
              const SizedBox(width: 8),
              _languageChip('Hinglish', _hinglish),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _hinglish ? _question.answerHinglish : _question.answerEnglish,
            style: const TextStyle(color: _silver, fontSize: 15, height: 1.55),
          ),
        ],
      ),
    );
  }

  Widget _languageChip(String label, bool selected) => GestureDetector(
        onTap: () => setState(() => _hinglish = label == 'Hinglish'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? _raised : _background,
            border: Border.all(color: selected ? _silver : _border),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? _white : _muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
}
