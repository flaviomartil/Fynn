import 'package:flutter/material.dart';

import '../data/experiences.dart';
import '../data/question_bank.dart';
import 'question_bank_screen.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

/// Company-wise interview process guides: how each company's fresher
/// hiring usually works, round by round, with the bank questions to prepare.
class ExperiencesScreen extends StatelessWidget {
  const ExperiencesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
          title: const Text('Interview experiences', style: TextStyle(color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
          children: [
            const Text(
              'How the process usually works — round by round, with the questions to prepare.',
              style: TextStyle(color: _muted, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 6),
            const Text(
              'Rounds can vary by hiring drive and role. These are guides, not guarantees.',
              style: TextStyle(color: _muted, fontSize: 11, height: 1.45),
            ),
            const SizedBox(height: 18),
            ...companyExperiences.map((company) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _CompanyCard(
                    company: company,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'experience_detail'), builder: (_) => _CompanyDetailScreen(company: company))),
                  ),
                )),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
              child: const Row(
                children: [
                  Icon(Icons.mail_outline_rounded, color: _silver, size: 19),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Apna interview experience bhejo — Rishabh use yahan add kar dega.',
                      style: TextStyle(color: _silver, fontSize: 12.5, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.company, required this.onTap});
  final CompanyExperience company;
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
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(13), border: Border.all(color: _border)),
                  child: Text(
                    company.companyName.characters.first,
                    style: const TextStyle(color: _white, fontSize: 19, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(company.companyName, style: const TextStyle(color: _white, fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      Text(company.role, style: const TextStyle(color: _muted, fontSize: 11)),
                    ],
                  ),
                ),
                Text('${company.rounds.length} rounds', style: const TextStyle(color: _silver, fontSize: 11, fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded, color: _muted, size: 19),
              ],
            ),
          ),
        ),
      );
}

class _CompanyDetailScreen extends StatelessWidget {
  const _CompanyDetailScreen({required this.company});
  final CompanyExperience company;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
          title: Text(company.companyName, style: const TextStyle(color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
          children: [
            Text(company.role, style: const TextStyle(color: _muted, fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              '${company.rounds.length} rounds · how it usually goes',
              style: const TextStyle(color: _silver, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            ...company.rounds.asMap().entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RoundCard(round: entry.value, step: entry.key + 1),
                )),
            const SizedBox(height: 8),
            const Text(
              'Process order and round count can change from one drive to the next — treat this as the usual flow.',
              style: TextStyle(color: _muted, fontSize: 11, height: 1.45),
            ),
          ],
        ),
      );
}

class _RoundCard extends StatelessWidget {
  const _RoundCard({required this.round, required this.step});
  final InterviewRound round;
  final int step;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: _border)),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.fromLTRB(14, 6, 12, 6),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: _raised, shape: BoxShape.circle),
              child: Text('$step', style: const TextStyle(color: _white, fontSize: 13, fontWeight: FontWeight.w700)),
            ),
            title: Text(round.name, style: const TextStyle(color: _white, fontSize: 14, fontWeight: FontWeight.w600)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text('${round.questionIds.length} questions to prepare', style: const TextStyle(color: _muted, fontSize: 11)),
            ),
            iconColor: _silver,
            collapsedIconColor: _muted,
            children: [
              Text(round.description, style: const TextStyle(color: _silver, fontSize: 12.5, height: 1.55)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(12), border: Border.all(color: _border)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: _green, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Tip: ${round.tips}', style: const TextStyle(color: _silver, fontSize: 12, height: 1.5)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text('QUESTIONS TO PREPARE', style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
              const SizedBox(height: 9),
              ...round.questionIds.map((id) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _LinkedQuestionRow(questionId: id),
                  )),
            ],
          ),
        ),
      );
}

class _LinkedQuestionRow extends StatelessWidget {
  const _LinkedQuestionRow({required this.questionId});
  final String questionId;

  @override
  Widget build(BuildContext context) {
    final question = _questionById[questionId];
    if (question == null) return const SizedBox.shrink();
    return Material(
      color: _raised,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'question_detail'), builder: (_) => QuestionDetailScreen(question: question))),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), border: Border.all(color: _border)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(question.question, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _white, fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    Text(question.difficulty.toUpperCase(), style: const TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: _muted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

final _questionById = <String, PlacementQuestion>{for (final question in placementQuestions) question.id: question};
