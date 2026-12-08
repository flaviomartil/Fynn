import 'package:flutter/material.dart';

import '../data/test_patterns.dart';

const _bg = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

const _disclaimer = 'Typical pattern — it changes by drive and role, check the official test invite.';

/// Company written-test patterns: what each fresher online test usually
/// looks like, section by section. All figures are approximate.
class TestPatternsScreen extends StatelessWidget {
  const TestPatternsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          surfaceTintColor: Colors.transparent,
          title: const Text('Test patterns', style: TextStyle(color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Center(child: Text('${companyTestPatterns.length} COMPANIES', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.2))),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              const Text('How each company\'s written test is usually structured — sections, rough length, and what to focus on.', style: TextStyle(color: _muted, fontSize: 13, height: 1.5)),
              const SizedBox(height: 18),
              ...companyTestPatterns.map((pattern) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PatternTile(
                      pattern: pattern,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'test_pattern_detail'), builder: (_) => _PatternDetailScreen(pattern: pattern))),
                    ),
                  )),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: _border)),
                child: Row(children: [const Icon(Icons.info_outline_rounded, color: _silver, size: 19), const SizedBox(width: 10), const Expanded(child: Text(_disclaimer, style: TextStyle(color: _muted, fontSize: 11, height: 1.4)))]),
              ),
            ],
          ),
        ),
      );
}

class _PatternTile extends StatelessWidget {
  const _PatternTile({required this.pattern, required this.onTap});
  final CompanyTestPattern pattern;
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
              Container(width: 40, height: 40, decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(13), border: Border.all(color: _border)), child: const Icon(Icons.assignment_outlined, color: _silver, size: 19)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(pattern.companyName, style: const TextStyle(color: _white, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('${pattern.sections.length} sections · written test', style: const TextStyle(color: _muted, fontSize: 11)),
                ]),
              ),
              const Icon(Icons.arrow_forward_rounded, color: _silver, size: 17),
            ]),
          ),
        ),
      );
}

class _PatternDetailScreen extends StatelessWidget {
  const _PatternDetailScreen({required this.pattern});
  final CompanyTestPattern pattern;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          surfaceTintColor: Colors.transparent,
          title: Text(pattern.companyName, style: const TextStyle(color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Center(child: Text('${pattern.sections.length} SECTIONS', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.2))),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              const Text('Sections in test order. Counts and timings are approximate.', style: TextStyle(color: _muted, fontSize: 13, height: 1.5)),
              const SizedBox(height: 18),
              ...List.generate(pattern.sections.length, (i) {
                final section = pattern.sections[i];
                final isLast = i == pattern.sections.length - 1;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: _raised, shape: BoxShape.circle, border: Border.all(color: _border)),
                        child: Text('${i + 1}', style: const TextStyle(color: _white, fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                      if (!isLast) Container(width: 2, height: 52, color: _border),
                    ]),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(section.name, style: const TextStyle(color: _white, fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 5),
                          Text('${section.approxQuestions} · ${section.approxMinutes}', style: const TextStyle(color: _green, fontSize: 11, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 7),
                          Text(section.focus, style: const TextStyle(color: _muted, fontSize: 12, height: 1.45)),
                        ]),
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('HOW TO APPROACH IT', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 9),
                  Text(pattern.tips, style: const TextStyle(color: _silver, fontSize: 13, height: 1.5)),
                ]),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: _border)),
                child: Row(children: [const Icon(Icons.info_outline_rounded, color: _silver, size: 19), const SizedBox(width: 10), const Expanded(child: Text(_disclaimer, style: TextStyle(color: _muted, fontSize: 11, height: 1.4)))]),
              ),
            ],
          ),
        ),
      );
}
