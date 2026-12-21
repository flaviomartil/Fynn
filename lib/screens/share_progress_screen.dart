import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/question_bank.dart';
import '../share/progress_card.dart';
import '../state/practice_store.dart';
import '../widgets/glass_button.dart';

// Same palette as lib/app.dart — copied so the screen matches the app
// without importing its private constants.
const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

/// Live preview of the shareable progress card + a Share button.
///
/// Flow: the card is wrapped in a [RepaintBoundary]; on share it is
/// captured at 3x as a PNG, written to the temp directory as
/// `fynn-progress.png`, and handed to the native share sheet via
/// [Share.shareXFiles].
class ShareProgressScreen extends StatefulWidget {
  const ShareProgressScreen({super.key});

  @override
  State<ShareProgressScreen> createState() => _ShareProgressScreenState();
}

class _ShareProgressScreenState extends State<ShareProgressScreen> {
  final _boundaryKey = GlobalKey();
  final _store = PracticeStore.instance;
  bool _sharing = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(title: const Text('Share your progress'), backgroundColor: _background),
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _store,
            builder: (context, _) {
              final now = DateTime.now();
              final daysThisMonth = _store.openedCountInMonth(now.year, now.month);
              return ListView(
                padding: const EdgeInsets.fromLTRB(21, 16, 21, 28),
                children: [
                  const Text('Your progress, ready to share.', style: TextStyle(color: _white, fontSize: 21, fontWeight: FontWeight.w600, height: 1.2)),
                  const SizedBox(height: 8),
                  const Text('This is exactly what your friends will see.', style: TextStyle(color: _muted, fontSize: 13, height: 1.4)),
                  const SizedBox(height: 20),
                  Center(
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: ProgressShareCard(
                        completed: _store.done.length,
                        total: placementQuestions.length,
                        streak: _store.currentStreak,
                        daysThisMonth: daysThisMonth,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 52,
                    child: GlassButton.icon(
                      onPressed: _sharing ? null : _share,
                      icon: _sharing
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: _background))
                          : const Icon(Icons.share_rounded, size: 19),
                      label: Text(_sharing ? 'Preparing image…' : 'Share progress'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _silver,
                        foregroundColor: _background,
                        disabledBackgroundColor: _surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Share card is not on screen yet.');
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Could not encode the share card as a PNG.');
      }
      final bytes = byteData.buffer.asUint8List();
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/fynn-progress.png');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'My Fynn placement prep progress — join me!',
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
