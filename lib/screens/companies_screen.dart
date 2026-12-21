import 'package:flutter/material.dart';

import '../data/companies.dart';
import '../data/question_bank.dart';
import 'mock_interview_screen.dart';
import 'question_bank_screen.dart';
import '../widgets/glass_button.dart';

const _bg = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

/// Company-wise prep: a card per company, tap to open its curated set.
class CompaniesScreen extends StatelessWidget {
  const CompaniesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          surfaceTintColor: Colors.transparent,
          title: const Text('Prepare by company',
              style: TextStyle(
                  color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Center(
                  child: Text('${companyPreps.length} COMPANIES',
                      style: const TextStyle(
                          color: _muted, fontSize: 10, letterSpacing: 1.2))),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              const Text(
                  'Questions picked for how each company actually interviews freshers.',
                  style: TextStyle(color: _muted, fontSize: 13, height: 1.5)),
              const SizedBox(height: 18),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: companyPreps.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 11,
                    mainAxisSpacing: 11,
                    childAspectRatio: 0.85),
                itemBuilder: (context, index) => _CompanyCard(
                  company: companyPreps[index],
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          settings:
                              const RouteSettings(name: 'company_questions'),
                          builder: (_) => CompanyQuestionsScreen(
                              company: companyPreps[index]))),
                ),
              ),
            ],
          ),
        ),
      );
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.company, required this.onTap});
  final CompanyPrep company;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                      color: _raised,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _border)),
                  child: const Icon(Icons.business_rounded,
                      color: _silver, size: 19),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(company.name,
                        style: const TextStyle(
                            color: _white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    Text(company.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: _muted, fontSize: 11, height: 1.4)),
                    const SizedBox(height: 9),
                    Row(children: [
                      Text('${company.questionIds.length} questions',
                          style: const TextStyle(
                              color: _green,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                      const Spacer(),
                      const Icon(Icons.arrow_outward_rounded,
                          color: _muted, size: 14),
                    ]),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}

class CompanyQuestionsScreen extends StatelessWidget {
  const CompanyQuestionsScreen({required this.company});
  final CompanyPrep company;

  List<PlacementQuestion> get _questions {
    final byId = {for (final q in placementQuestions) q.id: q};
    return company.questionIds
        .map((id) => byId[id])
        .whereType<PlacementQuestion>()
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: Colors.transparent,
        title: Text(company.name,
            style: const TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(
                child: Text('${questions.length} QUESTIONS',
                    style: const TextStyle(
                        color: _muted, fontSize: 10, letterSpacing: 1.2))),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: SizedBox(
                height: 49,
                width: double.infinity,
                child: GlassButton.icon(
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(
                    settings: const RouteSettings(name: 'company_mock'),
                    builder: (_) => FullMockInterviewScreen(
                      companyName: company.name,
                      companyQuestionIds: company.questionIds,
                    ),
                  )),
                  icon: const Icon(Icons.timer_outlined, size: 18),
                  label: Text('Start ${company.name} mock',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  style: FilledButton.styleFrom(
                      backgroundColor: _silver,
                      foregroundColor: _bg,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                itemCount: questions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final question = questions[index];
                  return _CompanyQuestionTile(
                    question: question,
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            settings:
                                const RouteSettings(name: 'question_detail'),
                            builder: (_) =>
                                QuestionDetailScreen(question: question))),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompanyQuestionTile extends StatelessWidget {
  const _CompanyQuestionTile({required this.question, required this.onTap});
  final PlacementQuestion question;
  final VoidCallback onTap;

  Color get _levelColor => switch (question.difficulty) {
        'easy' => const Color(0xFFA8ADA7),
        'hard' => const Color(0xFFC38F8F),
        _ => _silver,
      };

  @override
  Widget build(BuildContext context) => Material(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Container(
            padding: const EdgeInsets.fromLTRB(15, 14, 10, 14),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: _border)),
            child: Row(children: [
              Container(
                  width: 4,
                  height: 43,
                  decoration: BoxDecoration(
                      color: _levelColor,
                      borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(question.question,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: _white,
                              fontSize: 13,
                              height: 1.38,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 9),
                      Text(
                          '${placementSections[int.parse(question.section)].name.toUpperCase()}  ·  ${question.difficulty.toUpperCase()}',
                          style: TextStyle(
                              color: _levelColor,
                              fontSize: 9,
                              letterSpacing: 1.25,
                              fontWeight: FontWeight.w700)),
                    ]),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: _muted, size: 20),
            ]),
          ),
        ),
      );
}
