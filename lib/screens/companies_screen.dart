import 'package:flutter/material.dart';

import '../widgets/perf_glass.dart';

import '../data/companies.dart';
import '../data/experiences.dart';
import '../data/question_bank.dart';
import '../state/user_data.dart';
import 'home_screen.dart' show HomeAmbientBackground;
import 'mock_interview_screen.dart';
import 'profile_screen.dart';
import 'question_bank_screen.dart';
import '../widgets/glass_button.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/notifications_sheet.dart';

// Exact recreation of Rishabh's Company_screen.zip (Fynn Company —
// LiquidGlass): floating glass pill header, "Prepare by company" /
// 20 COMPANIES title, glass search pill, 2-column glass company cards
// (apartment icon chip, name, summary, green question count,
// north-east arrow), tap opens the zip company modal (count, name,
// summary, INTERVIEW ROUNDS box, blue Practice CTA). Real 20
// companies wired; Practice opens the existing questions + mock flow.
// Nothing added beyond the design.
const _bg = Color(0xFF0B0E14);
const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);
const _primaryContainer = Color(0xFF4B8EFF);
const _secondary = Color(0xFF47E266);
const _tertiary = Color(0xFFFFB595);
const _outlineVariant = Color(0xFF414755);
// Legacy palette for the existing company questions screen below.
const _surface = Color(0xFF111113);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

// Icon-chip colour cycle from the zip cards.
const _chipColors = [_primary, _secondary, _tertiary];

BoxDecoration _glass({double radius = 24}) => BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [
          Colors.white.withValues(alpha: 0.13),
          Colors.white.withValues(alpha: 0.04),
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x5C000000), blurRadius: 36, offset: Offset(0, 16)),
      ],
    );

BoxDecoration _pill() => BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.20),
          Colors.white.withValues(alpha: 0.08),
        ],
      ),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x42000000), blurRadius: 18, offset: Offset(0, 6)),
      ],
    );

/// Company tab: search + 2-column glass cards for the real 20
/// companies, tap opens the company modal from the zip.
class CompaniesScreen extends StatefulWidget {
  const CompaniesScreen({super.key, this.onSettings});
  final VoidCallback? onSettings;

  @override
  State<CompaniesScreen> createState() => _CompaniesScreenState();
}

class _CompaniesScreenState extends State<CompaniesScreen> {
  bool _notifUnread = true;
  String _query = '';

  // Precomputed lowercase names: search never lowercases per keystroke.
  static final _nameLower = [
    for (final c in companyPreps) c.name.toLowerCase()
  ];

  List<CompanyPrep> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return companyPreps;
    return [
      for (var i = 0; i < companyPreps.length; i++)
        if (_nameLower[i].contains(q)) companyPreps[i]
    ];
  }

  void _push(String name, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
          settings: RouteSettings(name: name), builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final companies = _filtered;
    final bottomPad = 104 + MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: _bg,
      body: HomeAmbientBackground(
        child: SafeArea(
          bottom: false,
          // Lazy sliver rows: only visible company rows build.
          child: CustomScrollView(
            key: const PageStorageKey('companies-scroll'),
            physics: const SmoothScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(children: [
                    RepaintBoundary(child: _header()),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            const Expanded(
                              child: Text('Prepare by company',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: _onSurface,
                                      fontSize: 22,
                                      height: 28 / 22,
                                      letterSpacing: -0.3,
                                      fontWeight: FontWeight.w600)),
                            ),
                            Text('${companyPreps.length} COMPANIES',
                                style: const TextStyle(
                                    color: _variant,
                                    fontSize: 12,
                                    letterSpacing: 0.8,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ])),
                          ]),
                    ),
                    const SizedBox(height: 16),
                    _searchPill(),
                    const SizedBox(height: 16),
                  ]),
                ),
              ),
              if (companies.isEmpty)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
                  sliver: SliverToBoxAdapter(child: _emptyState()),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
                  sliver: SliverList.separated(
                    itemCount: (companies.length + 1) ~/ 2,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, rowIndex) {
                      final i = rowIndex * 2;
                      return IntrinsicHeight(
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                  child: RevealOnScroll(
                                      child: _companyCard(companies[i]))),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: i + 1 < companies.length
                                      ? RevealOnScroll(
                                          delayMs: 50,
                                          child: _companyCard(companies[i + 1]))
                                      : const SizedBox.shrink()),
                            ]),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Header: floating glass pill, profile corner + bell + tune.
  Widget _header() => glassCard(
        Container(
          decoration: _pill(),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _push('profile', const ProfileScreen()),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(children: [
                    _avatar(),
                    const SizedBox(width: 8),
                    Flexible(
                      child: ValueListenableBuilder<String?>(
                        valueListenable: UserProfile.username,
                        builder: (_, name, __) => Text(
                          (name == null || name.isEmpty) ? 'Rishabh' : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: _onSurface,
                              fontSize: 15,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            _headerIcon(
              icon: Icons.notifications_rounded,
              dot: _notifUnread,
              onTap: _showNotificationsSheet,
            ),
            const SizedBox(width: 4),
            _headerIcon(icon: Icons.tune_rounded, onTap: widget.onSettings),
          ]),
        ),
        999,
      );

  Widget _avatar() => Stack(children: [
        ValueListenableBuilder<String?>(
          valueListenable: UserProfile.photoBase64,
          builder: (_, photo, __) => ValueListenableBuilder<String?>(
            valueListenable: UserProfile.avatar,
            builder: (_, avatar, ___) => Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    Border.all(color: _outlineVariant.withValues(alpha: 0.6)),
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: avatarProvider(photo, avatar, 36),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _secondary,
              shape: BoxShape.circle,
              border: Border.all(color: _bg, width: 2),
            ),
          ),
        ),
      ]);

  Widget _headerIcon(
          {required IconData icon, bool dot = false, VoidCallback? onTap}) =>
      InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.08),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Stack(alignment: Alignment.center, children: [
            Icon(icon, color: _onSurface, size: 20),
            if (dot)
              Positioned(
                right: 9,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: _primaryContainer, shape: BoxShape.circle),
                ),
              ),
          ]),
        ),
      );

  void _showNotificationsSheet() {
    setState(() => _notifUnread = false);
    showNotificationsSheet(context);
  }

  // ---- Search: liquid-glass-subtle pill from the zip.
  Widget _searchPill() => glassCard(
        Container(
          decoration: _pill(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(children: [
            const Icon(Icons.search_rounded, color: _variant, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                style: const TextStyle(color: _onSurface, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Search companies...',
                  hintStyle: TextStyle(color: _variant, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ]),
        ),
        999,
      );

  Widget _emptyState() => glassCard(
        Container(
          decoration: _glass(),
          padding: const EdgeInsets.all(24),
          child: const Column(children: [
            Icon(Icons.search_off_rounded, color: _variant, size: 28),
            SizedBox(height: 8),
            Text('No matching companies',
                style: TextStyle(
                    color: _onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            SizedBox(height: 4),
            Text('Try another company name or clear the search.',
                textAlign: TextAlign.center,
                style:
                    TextStyle(color: _variant, fontSize: 12, height: 16 / 12)),
          ]),
        ),
        24,
      );

  // ---- Company card: glass, apartment chip, name, summary, count.
  Widget _companyCard(CompanyPrep company) {
    final color =
        _chipColors[companyPreps.indexOf(company) % _chipColors.length];
    return glassCard(
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showCompanyModal(company),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: _glass(),
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withValues(alpha: 0.25)),
                    ),
                    child:
                        Icon(Icons.apartment_rounded, color: color, size: 20),
                  ),
                  const SizedBox(height: 16),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(company.name,
                            style: const TextStyle(
                                color: _onSurface,
                                fontSize: 15,
                                height: 20 / 15,
                                letterSpacing: -0.1,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(company.tagline,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: _variant,
                                fontSize: 12,
                                height: 16 / 12)),
                        const SizedBox(height: 8),
                        Row(children: [
                          Flexible(
                            child: Text(
                                '${company.questionIds.length} questions',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: _secondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ])),
                          ),
                          const Spacer(),
                          const Icon(Icons.north_east_rounded,
                              color: _variant, size: 16),
                        ]),
                      ]),
                ]),
          ),
        ),
      ),
      24,
    );
  }

  // ---- Company modal from the zip: count, name, summary, rounds,
  // blue Practice CTA into the existing questions + mock flow.
  void _showCompanyModal(CompanyPrep company) {
    final experience =
        companyExperiences.where((e) => e.companyId == company.id).firstOrNull;
    final rounds = experience?.rounds.map((r) => r.name).join(' + ');
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: fynnSheetAnimation,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => blurredSheet(
        Container(
          margin: const EdgeInsets.all(16),
          decoration: _glass(),
          padding: const EdgeInsets.all(24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text('${company.questionIds.length} questions',
                        style: const TextStyle(
                            color: _secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            fontFeatures: [FontFeature.tabularFigures()])),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => Navigator.of(sheetContext).pop(),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child:
                          Icon(Icons.close_rounded, color: _variant, size: 20),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                Text(company.name,
                    style: const TextStyle(
                        color: _onSurface,
                        fontSize: 17,
                        height: 22 / 17,
                        letterSpacing: -0.2,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(company.tagline,
                    style: const TextStyle(
                        color: _variant, fontSize: 14, height: 20 / 14)),
                if (rounds != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('INTERVIEW ROUNDS',
                              style: TextStyle(
                                  color: _primary,
                                  fontSize: 12,
                                  letterSpacing: 0.8,
                                  fontWeight: FontWeight.w500)),
                          const SizedBox(height: 4),
                          Text(rounds,
                              style: const TextStyle(
                                  color: _onSurface,
                                  fontSize: 12,
                                  height: 16 / 12)),
                        ]),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _push('company_questions',
                          CompanyQuestionsScreen(company: company));
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _primaryContainer,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999)),
                    ),
                    child: Text(
                        'Practice ${company.questionIds.length} questions',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
        ),
        24,
      ),
    );
  }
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
