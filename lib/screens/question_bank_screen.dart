import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/companies.dart';
import '../data/diagrams.dart';
import '../data/question_bank.dart';
import '../features/question_packs.dart';
import '../share/question_card.dart';
import '../state/practice_store.dart';
import '../state/question_of_day.dart';
import '../state/user_data.dart';
import '../widgets/glass_popover.dart';
import 'companies_screen.dart';
import 'profile_screen.dart';

// Exact recreation of Rishabh's Question_screen.zip (Fynn Questions —
// LiquidGlass) and All_question_screen.zip (Fynn Section Questions —
// LiquidGlass): ambient glow bg, floating glass pill header, glass
// search, EXPLORE SECTIONS 2-column glass section cards with the
// section preview sheet, then the section question list (difficulty
// chips, level-bar glass rows, empty state) with the answer sheet.
// Real app data wired into the design's elements only; existing
// search scopes / Hinglish / revise / Remind me / share / diagrams
// are mapped into the same glass elements (see notes in code).
const _bg = Color(0xFF0B0E14);
const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);
const _primaryContainer = Color(0xFF4B8EFF);
const _secondary = Color(0xFF47E266);
const _tertiary = Color(0xFFFFB595);
const _outlineVariant = Color(0xFF414755);
const _surfaceHighest = Color(0xFF33353A);

BoxDecoration _glass({double radius = 24, bool subtle = false}) =>
    BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [
          Colors.white.withValues(alpha: subtle ? 0.10 : 0.13),
          Colors.white.withValues(alpha: subtle ? 0.03 : 0.04),
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
          color: Colors.white.withValues(alpha: subtle ? 0.16 : 0.20)),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: subtle ? 0.28 : 0.36),
            blurRadius: subtle ? 24 : 36,
            offset: Offset(0, subtle ? 10 : 16)),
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

BoxDecoration _cta() => BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xEB0058BC), Color(0xF5004493)],
      ),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: const Color(0x73ADC6FF)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x73004493), blurRadius: 28, offset: Offset(0, 10)),
      ],
    );

Widget _blurred(Widget child, double radius) => ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: child,
      ),
    );

/// Ambient blue/sky/green glow background from the zips (same as Home).
Widget _ambient(Widget child) => DecoratedBox(
      decoration: const BoxDecoration(
        color: _bg,
        gradient: RadialGradient(
          center: Alignment(-0.7, -0.95),
          radius: 1.1,
          colors: [Color(0x47007AFF), Colors.transparent],
        ),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.85, -0.7),
            radius: 1.0,
            colors: [Color(0x2938BDF8), Colors.transparent],
          ),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, 1.05),
              radius: 1.1,
              colors: [Color(0x1F30D158), Colors.transparent],
            ),
          ),
          child: child,
        ),
      ),
    );

// Frosted toast from the zips (check_circle + label in a glass pill),
// shown with the same SnackBar pattern Home uses.
void _toast(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check_circle_rounded, color: _secondary, size: 18),
          const SizedBox(width: 8),
          Flexible(
              child: Text(message,
                  style: const TextStyle(color: _onSurface, fontSize: 12))),
        ]),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xE62A2E38),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        margin: const EdgeInsets.fromLTRB(48, 0, 48, 96),
        duration: const Duration(milliseconds: 2200),
      ));

// Section icons + accent cycle exactly as in Question_screen.zip.
const _sectionIcons = [
  Icons.person_rounded,
  Icons.folder_rounded,
  Icons.terminal_rounded,
  Icons.grid_view_rounded,
  Icons.account_tree_rounded,
  Icons.code_rounded,
  Icons.view_list_rounded,
  Icons.memory_rounded,
  Icons.hub_rounded,
  Icons.public_rounded,
  Icons.shield_rounded,
  Icons.schema_rounded,
  Icons.calculate_rounded,
  Icons.groups_rounded,
  Icons.forum_rounded,
  Icons.psychology_rounded,
];
const _sectionColors = [_primary, _secondary, _tertiary];

Color _levelBarColor(String difficulty) => switch (difficulty) {
      'easy' => _secondary.withValues(alpha: 0.8),
      'hard' => _tertiary.withValues(alpha: 0.85),
      _ => _primary.withValues(alpha: 0.8),
    };

// Row level label: easy is variant, medium primary, hard tertiary
// (All_question_screen.zip). The answer sheet level is accent-coloured.
Color _levelTextColor(String difficulty) => switch (difficulty) {
      'hard' => _tertiary,
      'medium' => _primary,
      _ => _variant,
    };

Color _sheetLevelColor(String difficulty) => switch (difficulty) {
      'hard' => _tertiary,
      'medium' => _primary,
      _ => _secondary,
    };

enum _Scope { sections, companies, questions }

class QuestionBankScreen extends StatefulWidget {
  const QuestionBankScreen({
    super.key,
    this.sectionId,
    this.title = 'All questions',
    this.onlyBookmarks = false,
    this.onlyRevise = false,
    this.initialSearch = '',
    this.showBackButton = true,
    this.showSections = false,
    this.onSettings,
  });

  final String? sectionId;
  final String title;
  final bool onlyBookmarks;
  final bool onlyRevise;
  final String initialSearch;
  final bool showBackButton;
  final bool showSections;

  /// Tune button in the Questions-tab header (same as Home's tune).
  final VoidCallback? onSettings;

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  late final TextEditingController _searchController;
  String _difficulty = 'all';
  late _Scope _scope;
  String? _internalSection;
  bool _notifUnread = true;
  final _store = PracticeStore.instance;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearch);
    _searchController.addListener(() => setState(() {}));
    // Zip search on the Questions tab filters section cards, so the
    // sections scope is the tab default; pushed search results keep
    // the existing questions scope.
    _scope = widget.showSections ? _Scope.sections : _Scope.questions;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _query => _searchController.text.trim().toLowerCase();
  String? get _sectionId => _internalSection ?? widget.sectionId;
  bool get _inTab => widget.showSections && _internalSection == null;

  // Built-in bank + any downloaded question pack (append-only).
  List<PlacementQuestion> get _all =>
      mergeQuestions(placementQuestions, QuestionPackStore.instance.questions);

  List<PlacementQuestion> get _baseQuestions => _all.where((question) {
        if (_sectionId != null && question.section != _sectionId) {
          return false;
        }
        if (widget.onlyBookmarks && !_store.bookmarks.contains(question.id)) {
          return false;
        }
        if (widget.onlyRevise && !_store.revise.contains(question.id)) {
          return false;
        }
        return true;
      }).toList(growable: false);

  List<PlacementQuestion> get _questions => _baseQuestions.where((question) {
        if (_difficulty != 'all' && question.difficulty != _difficulty) {
          return false;
        }
        return _query.isEmpty ||
            question.question.toLowerCase().contains(_query);
      }).toList(growable: false);

  List<int> get _matchingSections => [
        for (var i = 0; i < placementSections.length; i++)
          if (_query.isEmpty ||
              placementSections[i].name.toLowerCase().contains(_query) ||
              placementSections[i].description.toLowerCase().contains(_query))
            i
      ];

  List<CompanyPrep> get _matchingCompanies => companyPreps
      .where((c) =>
          c.name.toLowerCase().contains(_query) ||
          c.tagline.toLowerCase().contains(_query))
      .toList(growable: false);

  bool get _showSectionsGrid =>
      (_inTab && (_query.isEmpty || _scope == _Scope.sections)) ||
      (!_inTab && _query.isNotEmpty && _scope == _Scope.sections);
  bool get _showCompanies => _query.isNotEmpty && _scope == _Scope.companies;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: _ambient(
        SafeArea(
          bottom: false,
          child: AnimatedBuilder(
            animation: _store,
            builder: (context, _) => Column(children: [
              // Sticky floating glass pill header.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: _inTab ? _tabHeader() : _listHeader(),
              ),
              Expanded(child: _content()),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    final bottomPad = widget.showSections ? 112.0 : 24.0;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_inTab) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        const Expanded(
                          child: Text('Questions',
                              style: TextStyle(
                                  color: _onSurface,
                                  fontSize: 22,
                                  height: 28 / 22,
                                  letterSpacing: -0.3,
                                  fontWeight: FontWeight.w600)),
                        ),
                        Text(
                            _showSectionsGrid
                                ? '${placementSections.length} SECTIONS'
                                : _showCompanies
                                    ? '${_matchingCompanies.length} COMPANIES'
                                    : '${_questions.length} QUESTIONS',
                            style: const TextStyle(
                                color: _variant,
                                fontSize: 12,
                                height: 16 / 12,
                                letterSpacing: 0.6,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                _searchBar(),
                if (_query.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _scopeChips(),
                ],
                const SizedBox(height: 12),
                if (_showSectionsGrid)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(children: [
                      const Expanded(
                        child: Text('EXPLORE SECTIONS',
                            style: TextStyle(
                                color: _variant,
                                fontSize: 12,
                                height: 16 / 12,
                                letterSpacing: 0.6,
                                fontWeight: FontWeight.w500)),
                      ),
                      Text('${_matchingSections.length} shown',
                          style: const TextStyle(
                              color: _primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500)),
                    ]),
                  )
                else if (!_showCompanies)
                  _difficultyChips(),
                if (_showSectionsGrid || !_showCompanies)
                  const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        if (_showSectionsGrid)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
            sliver: SliverToBoxAdapter(child: _sectionsGrid()),
          )
        else if (_showCompanies)
          _companyList(bottomPad)
        else
          _questionList(bottomPad),
      ],
    );
  }

  // ---- Headers.
  Widget _tabHeader() => _blurred(
        Container(
          decoration: _pill(),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    settings: const RouteSettings(name: 'profile'),
                    builder: (_) => const ProfileScreen())),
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
            _headerIcon(
              icon: Icons.tune_rounded,
              onTap: widget.onSettings ??
                  () => _toast(context, 'Filter preferences'),
            ),
          ]),
        ),
        999,
      );

  Widget _listHeader() {
    final title = _sectionId != null
        ? placementSections[int.parse(_sectionId!)].name
        : widget.title;
    return _blurred(
      Container(
        decoration: _pill(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(children: [
          if (widget.showBackButton || _internalSection != null) ...[
            _headerIcon(icon: Icons.arrow_back_rounded, onTap: _back),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: _onSurface,
                    fontSize: 17,
                    height: 22 / 17,
                    letterSpacing: -0.2,
                    fontWeight: FontWeight.w600)),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text('${_baseQuestions.length} QUESTIONS',
                style: const TextStyle(
                    color: _onSurface,
                    fontSize: 12,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w500)),
          ),
        ]),
      ),
      999,
    );
  }

  void _back() {
    if (_internalSection != null) {
      setState(() {
        _internalSection = null;
        _difficulty = 'all';
        _scope = _Scope.sections;
        _searchController.clear();
      });
    } else {
      Navigator.of(context).maybePop();
    }
  }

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
                  image: photo != null
                      ? MemoryImage(base64Decode(photo))
                      : AssetImage(switch (avatar) {
                          'fox' => 'assets/profile-fox.jpg',
                          'owl' => 'assets/profile-owl.jpg',
                          _ => 'assets/profile-cat.jpg',
                        }) as ImageProvider,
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
          {required IconData icon,
          required VoidCallback onTap,
          bool dot = false}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _surfaceHighest.withValues(alpha: 0.55),
            shape: BoxShape.circle,
            border: Border.all(color: _outlineVariant.withValues(alpha: 0.45)),
          ),
          child: Stack(alignment: Alignment.center, children: [
            Icon(icon, color: _onSurface, size: 18),
            if (dot)
              const Positioned(
                top: 6,
                right: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: _primaryContainer, shape: BoxShape.circle),
                  child: SizedBox(width: 8, height: 8),
                ),
              ),
          ]),
        ),
      );

  // ---- Search pill (zip) + scope chips mapped into the zip chip style.
  Widget _searchBar() => _blurred(
        Container(
          decoration: _glass(radius: 999, subtle: true),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            const Icon(Icons.search_rounded, color: _variant, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: _onSurface, fontSize: 14),
                cursorColor: _primary,
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                  hintText: 'Search questions',
                  hintStyle: TextStyle(color: _variant, fontSize: 14),
                ),
              ),
            ),
          ]),
        ),
        999,
      );

  Widget _chip(String label, bool active, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          decoration: active ? _pill() : _glass(radius: 999, subtle: true),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(label,
              style: TextStyle(
                  color: active ? Colors.white : _variant,
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w500)),
        ),
      );

  Widget _scopeChips() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final (scope, label) in [
            (_Scope.sections, 'Sections'),
            (_Scope.companies, 'Companies'),
            (_Scope.questions, 'Questions'),
          ]) ...[
            if (scope != _Scope.sections) const SizedBox(width: 8),
            _chip(label, _scope == scope, () => setState(() => _scope = scope)),
          ],
        ]),
      );

  Widget _difficultyChips() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            for (final (value, label) in [
              ('all', 'All levels'),
              ('easy', 'Easy'),
              ('medium', 'Medium'),
              ('hard', 'Hard'),
            ]) ...[
              if (value != 'all') const SizedBox(width: 8),
              _chip(label, _difficulty == value,
                  () => setState(() => _difficulty = value)),
            ],
          ]),
        ),
      );

  // ---- Sections grid (Question_screen.zip).
  Widget _sectionsGrid() {
    final matches = _matchingSections;
    if (matches.isEmpty) {
      return const _EmptyState(
          title: 'No matching sections', body: 'Try clearing the search.');
    }
    return Column(children: [
      for (var row = 0; row < matches.length; row += 2) ...[
        if (row > 0) const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: _sectionCard(matches[row])),
            const SizedBox(width: 12),
            Expanded(
              child: row + 1 < matches.length
                  ? _sectionCard(matches[row + 1])
                  : const SizedBox.shrink(),
            ),
          ]),
        ),
      ],
    ]);
  }

  Widget _sectionCard(int index) {
    final section = placementSections[index];
    final count = _all.where((q) => q.section == '$index').length;
    return _blurred(
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showSectionSheet(index, count),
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
                    color: _surfaceHighest.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: _outlineVariant.withValues(alpha: 0.4)),
                  ),
                  child: Icon(_sectionIcons[index],
                      color: _sectionColors[index % 3], size: 15),
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(section.name,
                        style: const TextStyle(
                            color: _onSurface,
                            fontSize: 15,
                            height: 20 / 15,
                            letterSpacing: -0.1,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Expanded(
                        child: Text('$count questions',
                            style: const TextStyle(
                                color: _variant,
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                      ),
                      const Icon(Icons.north_east_rounded,
                          color: _variant, size: 14),
                    ]),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      24,
    );
  }

  // ---- Question / company lists (All_question_screen.zip rows).
  Widget _questionList(double bottomPad) {
    final questions = _questions;
    if (questions.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
        sliver: const SliverToBoxAdapter(
          child: _EmptyState(
              title: 'No matching questions',
              body: 'Try clearing the search or switching difficulty.'),
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
      sliver: SliverList.separated(
        itemCount: questions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, index) => _questionRow(questions[index]),
      ),
    );
  }

  Widget _questionRow(PlacementQuestion question) {
    final done = _store.done.contains(question.id);
    return _blurred(
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openQuestion(question),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: _glass(radius: 18),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              Expanded(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 4,
                        decoration: BoxDecoration(
                          color: _levelBarColor(question.difficulty),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(question.question,
                                style: const TextStyle(
                                    color: _onSurface,
                                    fontSize: 15,
                                    height: 20 / 15,
                                    letterSpacing: -0.1,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(question.difficulty.toUpperCase(),
                                style: TextStyle(
                                    color: _levelTextColor(question.difficulty),
                                    fontSize: 12,
                                    letterSpacing: 0.6,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Done state mapped into the row's chevron slot.
              Icon(
                  done
                      ? Icons.check_circle_rounded
                      : Icons.chevron_right_rounded,
                  color: done ? _secondary : _variant,
                  size: 15),
            ]),
          ),
        ),
      ),
      18,
    );
  }

  Widget _companyList(double bottomPad) {
    final companies = _matchingCompanies;
    if (companies.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
        sliver: const SliverToBoxAdapter(
          child: _EmptyState(
              title: 'No matching companies', body: 'Try clearing the search.'),
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
      sliver: SliverList.separated(
        itemCount: companies.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, index) {
          final company = companies[index];
          return _blurred(
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    settings: const RouteSettings(name: 'company_questions'),
                    builder: (_) => CompanyQuestionsScreen(company: company))),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  decoration: _glass(radius: 18),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(children: [
                    Expanded(
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: 4,
                              decoration: BoxDecoration(
                                color: _primary.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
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
                                  Text(
                                      '${company.questionIds.length} QUESTIONS',
                                      style: const TextStyle(
                                          color: _variant,
                                          fontSize: 12,
                                          letterSpacing: 0.6,
                                          fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.chevron_right_rounded,
                        color: _variant, size: 15),
                  ]),
                ),
              ),
            ),
            18,
          );
        },
      ),
    );
  }

  // ---- Sheets.
  Future<void> _sheet(Widget child) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.6),
        builder: (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      );

  Widget _sheetCard(Widget child) => _blurred(
        Container(
          decoration: _glass(),
          padding: const EdgeInsets.all(20),
          child: child,
        ),
        24,
      );

  void _showSectionSheet(int index, int count) {
    final section = placementSections[index];
    final sample = _all
        .where((q) => q.section == '$index')
        .map((q) => q.question)
        .firstOrNull;
    _sheet(_sheetCard(Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(
            child: Text('$count questions',
                style: const TextStyle(
                    color: _primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ),
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(Icons.close_rounded, color: _variant, size: 15),
          ),
        ]),
        const SizedBox(height: 12),
        Text(section.name,
            style: const TextStyle(
                color: _onSurface,
                fontSize: 17,
                height: 22 / 17,
                letterSpacing: -0.2,
                fontWeight: FontWeight.w600)),
        if (sample != null) ...[
          const SizedBox(height: 12),
          Text(sample,
              style: const TextStyle(
                  color: _variant, fontSize: 12, height: 16 / 12)),
        ],
        const SizedBox(height: 12),
        InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () {
            Navigator.of(context).pop();
            _openSection('$index');
          },
          child: Container(
            decoration: _cta(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            child: const Text('Start practicing',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    )));
  }

  void _openSection(String id) {
    if (widget.showSections) {
      // Stay inside the Questions tab so the floating tab bar remains,
      // exactly as both zips show it.
      setState(() {
        _internalSection = id;
        _difficulty = 'all';
        _scope = _Scope.questions;
        _searchController.clear();
      });
    } else {
      Navigator.of(context).push(MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'question_bank'),
          builder: (_) => QuestionBankScreen(
              sectionId: id, title: placementSections[int.parse(id)].name)));
    }
  }

  void _openQuestion(PlacementQuestion question) {
    _sheet(_QuestionAnswerCard(
      question: question,
      onClose: () => Navigator.of(context).pop(),
    ));
  }

  // Notifications sheet: same shell element + real data as Home's.
  void _showNotificationsSheet() {
    final question = questionOfTheDay();
    var unread = _notifUnread ? 2 : 0;
    _sheet(_sheetCard(StatefulBuilder(
      builder: (context, setSheetState) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            const Text('Notifications',
                style: TextStyle(
                    color: _onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _surfaceHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(unread > 0 ? '$unread new' : 'All read',
                  style: const TextStyle(color: _primary, fontSize: 12)),
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                setSheetState(() => unread = 0);
                setState(() => _notifUnread = false);
                _toast(context, 'All caught up');
              },
              child: const Text('Mark all read',
                  style: TextStyle(color: _primary, fontSize: 12)),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: const Icon(Icons.close_rounded, color: _variant, size: 18),
            ),
          ]),
          const SizedBox(height: 16),
          _notifItem(
            icon: Icons.campaign_rounded,
            color: _primary,
            title: 'Question of the Day',
            time: 'Today',
            body: question.question,
            unread: unread > 0,
            onTap: () =>
                setSheetState(() => unread = unread > 0 ? unread - 1 : 0),
          ),
          const SizedBox(height: 8),
          _notifItem(
            icon: Icons.local_fire_department_rounded,
            color: _secondary,
            title: 'Keep your streak alive',
            time: 'Today',
            body: 'Solve 1 Question of the Day to earn +25 XP.',
            unread: unread > 1,
            onTap: () =>
                setSheetState(() => unread = unread > 0 ? unread - 1 : 0),
          ),
          const SizedBox(height: 8),
          _notifItem(
            icon: Icons.quiz_rounded,
            color: _tertiary,
            title: 'Interview questions',
            time: 'Offline',
            body: '${placementQuestions.length} questions ready on your phone.',
            unread: false,
            onTap: () {},
          ),
        ],
      ),
    )));
  }

  Widget _notifItem(
          {required IconData icon,
          required Color color,
          required String title,
          required String time,
          required String body,
          required bool unread,
          required VoidCallback onTap}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: _glass(subtle: true),
          padding: const EdgeInsets.all(12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(title,
                            style: const TextStyle(
                                color: _onSurface,
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                      ),
                      Text(time,
                          style:
                              const TextStyle(color: _variant, fontSize: 12)),
                    ]),
                    const SizedBox(height: 2),
                    Text(body,
                        style: const TextStyle(color: _variant, fontSize: 12)),
                  ]),
            ),
            if (unread) ...[
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: _primaryContainer, shape: BoxShape.circle),
                  child: SizedBox(width: 8, height: 8),
                ),
              ),
            ],
          ]),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => _blurred(
        Container(
          decoration: _glass(subtle: true),
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            const Icon(Icons.search_off_rounded, color: _variant, size: 22),
            const SizedBox(height: 8),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: _onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(body,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _variant, fontSize: 12)),
          ]),
        ),
        24,
      );
}

/// Question detail: the All_question_screen.zip answer sheet. Used as
/// a modal sheet from question rows, and as a bottom-anchored card
/// when pushed as a screen from elsewhere (Company, QoD, experiences).
class QuestionDetailScreen extends StatelessWidget {
  const QuestionDetailScreen({super.key, required this.question});
  final PlacementQuestion question;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: _ambient(
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _QuestionAnswerCard(
                question: question,
                onClose: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionAnswerCard extends StatefulWidget {
  const _QuestionAnswerCard({required this.question, required this.onClose});
  final PlacementQuestion question;
  final VoidCallback onClose;

  @override
  State<_QuestionAnswerCard> createState() => _QuestionAnswerCardState();
}

class _QuestionAnswerCardState extends State<_QuestionAnswerCard> {
  bool _revealed = false;
  bool _hinglish = false;
  final _store = PracticeStore.instance;

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: _blurred(
        Container(
          decoration: _glass(),
          padding: const EdgeInsets.all(20),
          child: AnimatedBuilder(
            animation: _store,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(question.difficulty.toUpperCase(),
                        style: TextStyle(
                            color: _sheetLevelColor(question.difficulty),
                            fontSize: 12,
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w500)),
                  ),
                  // Share mapped into the sheet header row.
                  InkWell(
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            settings:
                                const RouteSettings(name: 'share_question'),
                            builder: (_) =>
                                ShareQuestionScreen(question: question))),
                    child: const Icon(Icons.share_rounded,
                        color: _variant, size: 15),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: widget.onClose,
                    child: const Icon(Icons.close_rounded,
                        color: _variant, size: 15),
                  ),
                ]),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(question.question,
                            style: const TextStyle(
                                color: _onSurface,
                                fontSize: 17,
                                height: 22 / 17,
                                letterSpacing: -0.2,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        _answerBox(question),
                        if (_revealed &&
                            (question.section == '0' ||
                                question.section == '1' ||
                                question.section == '13')) ...[
                          const SizedBox(height: 12),
                          const Text(
                              'Use this as a structure. Adapt sample answers to your own real experience.',
                              style: TextStyle(
                                  color: _variant, fontSize: 12, height: 1.45)),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _bookmarkButton(question)),
                  const SizedBox(width: 8),
                  Expanded(child: _doneButton(question)),
                ]),
                const SizedBox(height: 8),
                // Revise + Remind me mapped into a second pill row in
                // the same design language.
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: _reviseButton(question)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RemindMePopover(
                        questionId: question.id,
                        questionText: question.question),
                  ),
                ]),
              ],
            ),
          ),
        ),
        24,
      ),
    );
  }

  Widget _answerBox(PlacementQuestion question) => Container(
        width: double.infinity,
        decoration: _glass(radius: 18, subtle: true),
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(
              child: Text('ANSWER GUIDE',
                  style: TextStyle(
                      color: _primary,
                      fontSize: 12,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w500)),
            ),
            if (_revealed) ...[
              _langChip('English', !_hinglish,
                  () => setState(() => _hinglish = false)),
              const SizedBox(width: 8),
              _langChip('Hinglish', _hinglish,
                  () => setState(() => _hinglish = true)),
            ],
          ]),
          const SizedBox(height: 4),
          if (!_revealed)
            // Reveal mapped into the answer guide box; the zip shows
            // the answer straight away, the app keeps think-first.
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => setState(() => _revealed = true),
              child: Container(
                decoration: _pill(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.visibility_outlined, color: _onSurface, size: 15),
                  SizedBox(width: 4),
                  Text('Reveal answer',
                      style: TextStyle(
                          color: _onSurface,
                          fontSize: 15,
                          height: 20 / 15,
                          fontWeight: FontWeight.w600)),
                ]),
              ),
            )
          else ...[
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Text(
                _hinglish ? question.answerHinglish : question.answerEnglish,
                key: ValueKey(_hinglish),
                style: const TextStyle(
                    color: _variant, fontSize: 14, height: 20 / 14),
              ),
            ),
            if (questionDiagrams.containsKey(question.id)) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 230,
                child: SvgPicture.string(questionDiagrams[question.id]!,
                    fit: BoxFit.contain),
              ),
            ],
          ],
        ]),
      );

  Widget _langChip(String label, bool active, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          decoration: active ? _pill() : _glass(radius: 999, subtle: true),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(label,
              style: TextStyle(
                  color: active ? Colors.white : _variant,
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w500)),
        ),
      );

  Widget _sheetButton({
    required IconData icon,
    required String label,
    required bool cta,
    required VoidCallback onTap,
  }) =>
      InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          key: ValueKey('detail-button-$label'),
          height: 36,
          decoration: cta ? _cta() : _glass(radius: 999, subtle: true),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: cta ? Colors.white : _onSurface, size: 15),
            const SizedBox(width: 4),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: cta ? Colors.white : _onSurface,
                      fontSize: 15,
                      height: 20 / 15,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      );

  Widget _bookmarkButton(PlacementQuestion question) {
    final saved = _store.bookmarks.contains(question.id);
    return _sheetButton(
      icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
      label: saved ? 'Bookmarked' : 'Bookmark',
      cta: false,
      onTap: () async {
        await _store.toggleBookmark(question.id);
        if (mounted) {
          _toast(
              context, saved ? 'Removed from bookmarks' : 'Saved to bookmarks');
        }
      },
    );
  }

  Widget _doneButton(PlacementQuestion question) {
    final done = _store.done.contains(question.id);
    return _sheetButton(
      icon: Icons.check_circle_rounded,
      label: done ? 'Completed' : 'Mark done',
      cta: true,
      onTap: () async {
        await _store.toggleDone(question.id);
        if (!mounted) return;
        if (done) {
          _toast(context, 'Marked as not done');
        } else {
          // Zip: mark done closes the sheet with the +10 XP toast
          // (real XP rule: done x 10).
          widget.onClose();
          _toast(context, 'Marked as completed · +10 XP');
        }
      },
    );
  }

  Widget _reviseButton(PlacementQuestion question) {
    final saved = _store.revise.contains(question.id);
    return _sheetButton(
      icon: saved ? Icons.bookmark_added_rounded : Icons.replay_rounded,
      label: saved ? 'In revise' : 'Revise later',
      cta: false,
      onTap: () async {
        await _store.toggleRevise(question.id);
        if (mounted) {
          _toast(context, saved ? 'Removed from revise' : 'Saved to revise');
        }
      },
    );
  }
}
