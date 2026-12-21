import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/question_bank.dart';
import '../widgets/glass_button.dart';

// Same palette as lib/app.dart / progress_card.dart.
const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

/// Short teaser from the answer's first paragraph, cut at a word boundary.
String questionTeaser(String answer) {
  final first = answer.split('\n').first.trim();
  if (first.length <= 150) return first;
  final cut = first.lastIndexOf(' ', 150);
  return '${first.substring(0, cut > 0 ? cut : 150)}…';
}

/// Branded share card for one question. Pure widget, captured via
/// [RepaintBoundary] exactly like the progress card.
class QuestionShareCard extends StatelessWidget {
  const QuestionShareCard({super.key, required this.question});

  final PlacementQuestion question;

  @override
  Widget build(BuildContext context) {
    final section = placementSections[int.parse(question.section)].name;
    return Container(
      width: 340,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_raised, _surface],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: const Center(
                child: Text('F',
                    style: TextStyle(
                        color: _white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Fynn',
                style: TextStyle(
                    color: _white,
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1)),
            const Spacer(),
            const Text('PLACEMENT PREP',
                style: TextStyle(
                    color: _muted,
                    fontSize: 8,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 24),
          Text(
            '${section.toUpperCase()}  ·  ${question.difficulty.toUpperCase()}',
            style: const TextStyle(
                color: _green,
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            question.question,
            style: const TextStyle(
                color: _white,
                fontSize: 21,
                height: 1.3,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          Text(
            questionTeaser(question.answerEnglish),
            style: const TextStyle(color: _silver, fontSize: 13, height: 1.55),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pura answer app me hai — English + Hinglish, example ke saath.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 22),
          const Divider(color: _border, height: 1),
          const SizedBox(height: 14),
          const Text('fynn-vercal-app.pages.dev',
              style: TextStyle(
                  color: _silver, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Preview + share sheet for [QuestionShareCard], same capture route as
/// ShareProgressScreen (RepaintBoundary → PNG at 3x → share_plus).
class ShareQuestionScreen extends StatefulWidget {
  const ShareQuestionScreen({super.key, required this.question});

  final PlacementQuestion question;

  @override
  State<ShareQuestionScreen> createState() => _ShareQuestionScreenState();
}

class _ShareQuestionScreenState extends State<ShareQuestionScreen> {
  final _boundaryKey = GlobalKey();
  bool _sharing = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          title: const Text('Share question'),
          backgroundColor: _background,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(21, 16, 21, 28),
            children: [
              const Text('Ye card doston ko jayega.',
                  style: TextStyle(
                      color: _white,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      height: 1.2)),
              const SizedBox(height: 20),
              Center(
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: QuestionShareCard(question: widget.question),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: GlassButton.icon(
                  onPressed: _sharing ? null : _share,
                  icon: _sharing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: _background))
                      : const Icon(Icons.share_rounded, size: 19),
                  label: Text(_sharing ? 'Preparing image…' : 'Share question'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _silver,
                    foregroundColor: _background,
                    disabledBackgroundColor: _surface,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Share card is not on screen yet.');
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Could not encode the share card as a PNG.');
      }
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/fynn-question.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            '${widget.question.question}\nPura answer Fynn app me hai: https://fynn-vercal-app.pages.dev/',
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not share right now. $error')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}
