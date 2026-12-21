import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../features/resume_viva.dart';
import '../widgets/glass_button.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

/// Resume-based viva practice. Fully offline and honest about it: skills and
/// projects are found by keyword matching, questions come from templates
/// plus the built-in question bank — no cloud AI, nothing leaves the phone.
class ResumeVivaScreen extends StatefulWidget {
  const ResumeVivaScreen({super.key});

  @override
  State<ResumeVivaScreen> createState() => _ResumeVivaScreenState();
}

class _ResumeVivaScreenState extends State<ResumeVivaScreen> {
  final _controller = TextEditingController();
  List<String> _skills = const [];
  List<String> _projects = const [];
  List<VivaItem> _items = const [];
  final Set<int> _openHints = {};
  bool _built = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _build() {
    final text = _controller.text;
    final parsed = parseResume(text);
    setState(() {
      _skills = parsed.skills;
      _projects = parsed.projects;
      _items = buildVivaSet(text, placementQuestions);
      _openHints.clear();
      _built = true;
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: _silver),
        title: const Text(
          'Resume viva',
          style: TextStyle(
            color: _white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
          children: [
            const Text(
              'Paste your resume text. Fynn finds your skills and projects '
              'on this phone and builds viva questions from templates plus '
              'the question bank — fully offline, no cloud AI, nothing is '
              'uploaded.',
              style: TextStyle(color: _muted, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              minLines: 6,
              maxLines: 12,
              style: const TextStyle(color: _white, fontSize: 13, height: 1.45),
              cursorColor: _silver,
              decoration: InputDecoration(
                hintText: 'Paste resume text here…\n\n'
                    'Tip: keep your Skills and Projects headings — '
                    'project names are picked up from under Projects.',
                hintStyle:
                    const TextStyle(color: _muted, fontSize: 12, height: 1.5),
                filled: true,
                fillColor: _surface,
                contentPadding: const EdgeInsets.all(14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: _silver),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: GlassButton(
                onPressed: _build,
                style: FilledButton.styleFrom(
                  backgroundColor: _white,
                  foregroundColor: _background,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Build my viva set',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            if (_built) ...[
              const SizedBox(height: 22),
              if (_items.isEmpty)
                const _EmptyState()
              else ...[
                if (_skills.isNotEmpty) ...[
                  const _SectionLabel('SKILLS FOUND IN YOUR RESUME'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final skill in _skills) _Chip(skill)],
                  ),
                  const SizedBox(height: 18),
                ],
                if (_projects.isNotEmpty) ...[
                  const _SectionLabel('PROJECTS FOUND'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final project in _projects) _Chip(project)],
                  ),
                  const SizedBox(height: 18),
                ],
                _SectionLabel('YOUR VIVA SET · ${_items.length} QUESTIONS'),
                const SizedBox(height: 10),
                for (var i = 0; i < _items.length; i++)
                  _VivaCard(
                    item: _items[i],
                    number: i + 1,
                    hintOpen: _openHints.contains(i),
                    onToggleHint: () => setState(() {
                      _openHints.contains(i)
                          ? _openHints.remove(i)
                          : _openHints.add(i);
                    }),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: _muted,
        fontSize: 10,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: _raised,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _silver,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _border),
      ),
      child: const Text(
        'Nothing detected yet. Paste a bit more of your resume — include '
        'your Skills line (Java, React, SQL…) and a Projects section with '
        'project names, then build again.',
        style: TextStyle(color: _muted, fontSize: 12, height: 1.55),
      ),
    );
  }
}

class _VivaCard extends StatelessWidget {
  const _VivaCard({
    required this.item,
    required this.number,
    required this.hintOpen,
    required this.onToggleHint,
  });

  final VivaItem item;
  final int number;
  final bool hintOpen;
  final VoidCallback onToggleHint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onToggleHint,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$number',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.question,
                        style: const TextStyle(
                          color: _white,
                          fontSize: 13,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _Chip(item.source),
                    const Spacer(),
                    Text(
                      hintOpen ? 'Hide hint' : 'Show hint',
                      style: const TextStyle(
                        color: _silver,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      hintOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: _silver,
                      size: 16,
                    ),
                  ],
                ),
                if (hintOpen && item.hint.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _raised,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      item.hint,
                      style: const TextStyle(
                        color: _silver,
                        fontSize: 12,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
