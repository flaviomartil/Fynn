import 'package:flutter/material.dart';

import '../widgets/perf_glass.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/companies.dart';
import '../data/diagrams.dart';
import '../data/question_bank.dart';
import '../features/question_packs.dart';
import '../share/question_card.dart';
import '../state/practice_store.dart';
import '../state/user_data.dart';
import '../state/notifications.dart';
import '../widgets/glass_menu.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/notifications_sheet.dart';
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

// Bookmark_screen.zip exact surfaces.
BoxDecoration _zipCapsule() => BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.03),
        ],
      ),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: _primary.withValues(alpha: 0.20)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x4D000000), blurRadius: 28, offset: Offset(0, 12)),
      ],
    );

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
      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x3D000000), blurRadius: 16, offset: Offset(0, 6)),
      ],
    );

BoxDecoration _zipCard() => BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [
          Colors.white.withValues(alpha: 0.07),
          Colors.white.withValues(alpha: 0.02),
        ],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _primary.withValues(alpha: 0.18)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x52000000), blurRadius: 36, offset: Offset(0, 16)),
      ],
    );

BoxDecoration _zipChipActive() => BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xEB0058BC), Color(0xFA004493)],
      ),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: _primary.withValues(alpha: 0.50)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x61004493), blurRadius: 18, offset: Offset(0, 6)),
      ],
    );

/// Bookmark zip .ambient-canvas: #111318, blue ellipse top, green
/// circle bottom-left.
Widget _bookmarkAmbient(Widget child) => DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFF111318),
        gradient: RadialGradient(
          center: Alignment(0, -1),
          radius: 1.0,
          colors: [Color(0x24007AFF), Colors.transparent],
          stops: [0, 0.6],
        ),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.6, 0.7),
            radius: 0.9,
            colors: [Color(0x1447E266), Colors.transparent],
            stops: [0, 0.5],
          ),
        ),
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
  // Merged list + lowercase search index + per-section counts are
  // cached and rebuilt only when the pack list identity changes —
  // never per keystroke or per build.
  List<PlacementQuestion>? _packCache;
  List<PlacementQuestion> _allCache = const [];
  List<String> _questionLower = const [];
  Map<String, int> _sectionCounts = const {};

  List<PlacementQuestion> get _all {
    final pack = QuestionPackStore.instance.questions;
    if (!identical(pack, _packCache)) {
      _packCache = pack;
      _allCache = mergeQuestions(placementQuestions, pack);
      _questionLower = [for (final q in _allCache) q.question.toLowerCase()];
      final counts = <String, int>{};
      for (final q in _allCache) {
        counts[q.section] = (counts[q.section] ?? 0) + 1;
      }
      _sectionCounts = counts;
    }
    return _allCache;
  }

  int _sectionCount(int index) {
    _all; // ensure caches are fresh
    return _sectionCounts['$index'] ?? 0;
  }

  int get _baseCount => _all
      .where((q) =>
          (_sectionId == null || q.section == _sectionId) &&
          (!widget.onlyBookmarks || _store.bookmarks.contains(q.id)) &&
          (!widget.onlyRevise || _store.revise.contains(q.id)))
      .length;

  List<PlacementQuestion> get _questions {
    final all = _all;
    final query = _query;
    return [
      for (var i = 0; i < all.length; i++)
        if ((_sectionId == null || all[i].section == _sectionId) &&
            (!widget.onlyBookmarks || _store.bookmarks.contains(all[i].id)) &&
            (!widget.onlyRevise || _store.revise.contains(all[i].id)) &&
            (_difficulty == 'all' || all[i].difficulty == _difficulty) &&
            (query.isEmpty || _questionLower[i].contains(query)))
          all[i]
    ];
  }

  // Precomputed lowercase haystacks (built once, not per keystroke).
  static final _sectionLower = [
    for (final section in placementSections)
      '${section.name}\n${section.description}'.toLowerCase()
  ];
  static final _companyLower = [
    for (final c in companyPreps) '${c.name}\n${c.tagline}'.toLowerCase()
  ];

  List<int> get _matchingSections => [
        for (var i = 0; i < placementSections.length; i++)
          if (_query.isEmpty || _sectionLower[i].contains(_query)) i
      ];

  List<CompanyPrep> get _matchingCompanies => [
        for (var i = 0; i < companyPreps.length; i++)
          if (_companyLower[i].contains(_query)) companyPreps[i]
      ];

  bool get _showSectionsGrid =>
      (_inTab && (_query.isEmpty || _scope == _Scope.sections)) ||
      (!_inTab && _query.isNotEmpty && _scope == _Scope.sections);
  bool get _showCompanies => _query.isNotEmpty && _scope == _Scope.companies;

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      bottom: false,
      child: AnimatedBuilder(
        animation: _store,
        builder: (context, _) => Column(children: [
          // Sticky floating glass pill header.
          Padding(
            padding: widget.onlyBookmarks
                ? const EdgeInsets.fromLTRB(16, 16, 16, 0)
                : const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child:
                RepaintBoundary(child: _inTab ? _tabHeader() : _listHeader()),
          ),
          // Search typing rebuilds only the content below, never
          // the scaffold/header (leaf ValueListenableBuilder).
          Expanded(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (_, __, ___) => _content(),
            ),
          ),
        ]),
      ),
    );
    return Scaffold(
      backgroundColor: widget.onlyBookmarks ? const Color(0xFF111318) : _bg,
      body: widget.onlyBookmarks ? _bookmarkAmbient(body) : _ambient(body),
    );
  }

  Widget _content() {
    final bottomPad = widget.showSections ? 112.0 : 24.0;
    return CustomScrollView(
      key: const PageStorageKey('questions-scroll'),
      physics: const SmoothScrollPhysics(),
      slivers: [
        SliverPadding(
          padding:
              EdgeInsets.fromLTRB(16, widget.onlyBookmarks ? 12 : 8, 16, 0),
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
                if (_query.isNotEmpty && !widget.onlyBookmarks) ...[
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
                  SizedBox(height: widget.onlyBookmarks ? 12 : 8),
              ],
            ),
          ),
        ),
        if (_showSectionsGrid)
          _sectionsGrid(bottomPad)
        else if (_showCompanies)
          _companyList(bottomPad)
        else
          _questionList(bottomPad),
      ],
    );
  }

  // ---- Headers.
  Widget _tabHeader() => glassCard(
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
    if (widget.onlyBookmarks) {
      // Bookmark_screen.zip floating capsule header.
      return glassCard(
        Container(
          decoration: _zipCapsule(),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(children: [
            InkWell(
              onTap: _back,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 36,
                height: 36,
                decoration: _zipSubtle(),
                child: const Icon(Icons.arrow_back_rounded,
                    color: _onSurface, size: 15),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Bookmarks',
                  style: TextStyle(
                      color: _onSurface,
                      fontSize: 15,
                      height: 20 / 15,
                      letterSpacing: -0.1,
                      fontWeight: FontWeight.w600)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _surfaceHighest.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(999),
                border:
                    Border.all(color: _outlineVariant.withValues(alpha: 0.4)),
              ),
              child: Text('$_baseCount QUESTIONS',
                  style: const TextStyle(
                      color: _variant,
                      fontSize: 12,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w500)),
            ),
          ]),
        ),
        999,
      );
    }
    final title = _sectionId != null
        ? placementSections[int.parse(_sectionId!)].name
        : widget.title;
    return glassCard(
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
            child: Text('${_baseCount} QUESTIONS',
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
  Widget _searchBar() => glassCard(
        Container(
          decoration: widget.onlyBookmarks
              ? _zipSubtle()
              : _glass(radius: 999, subtle: true),
          padding: EdgeInsets.symmetric(
              horizontal: 12, vertical: widget.onlyBookmarks ? 4 : 0),
          child: Row(children: [
            Icon(Icons.search_rounded,
                color: _variant, size: widget.onlyBookmarks ? 15 : 18),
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
            if (widget.onlyBookmarks && _query.isNotEmpty)
              InkWell(
                onTap: () => _searchController.clear(),
                borderRadius: BorderRadius.circular(999),
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: Icon(Icons.close_rounded, color: _variant, size: 14),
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
          decoration: widget.onlyBookmarks
              ? (active ? _zipChipActive() : _zipSubtle())
              : (active ? _pill() : _glass(radius: 999, subtle: true)),
          padding: EdgeInsets.symmetric(
              horizontal: 12, vertical: widget.onlyBookmarks ? 6 : 4),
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
          padding: EdgeInsets.symmetric(vertical: widget.onlyBookmarks ? 0 : 4),
          child: Row(children: [
            for (final (value, label) in [
              ('all', 'All levels'),
              ('easy', 'Easy'),
              ('medium', 'Medium'),
              ('hard', 'Hard'),
            ]) ...[
              if (value != 'all') SizedBox(width: widget.onlyBookmarks ? 4 : 8),
              _chip(label, _difficulty == value,
                  () => setState(() => _difficulty = value)),
            ],
          ]),
        ),
      );

  // ---- Sections grid (Question_screen.zip). Lazy sliver rows:
  // only visible rows build; IntrinsicHeight keeps paired cards
  // equal-height exactly as the eager Column did.
  Widget _sectionsGrid(double bottomPad) {
    final matches = _matchingSections;
    if (matches.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
        sliver: const SliverToBoxAdapter(
          child: _EmptyState(
              title: 'No matching sections', body: 'Try clearing the search.'),
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
      sliver: SliverList.separated(
        itemCount: (matches.length + 1) ~/ 2,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, rowIndex) {
          final row = rowIndex * 2;
          return IntrinsicHeight(
            child:
                Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                  child: RevealOnScroll(child: _sectionCard(matches[row]))),
              const SizedBox(width: 12),
              Expanded(
                child: row + 1 < matches.length
                    ? RevealOnScroll(
                        delayMs: 50, child: _sectionCard(matches[row + 1]))
                    : const SizedBox.shrink(),
              ),
            ]),
          );
        },
      ),
    );
  }

  Widget _sectionCard(int index) {
    final section = placementSections[index];
    final count = _sectionCount(index);
    return glassCard(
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
      if (widget.onlyBookmarks) {
        // Bookmark zip empty state, vertically centred.
        return SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Center(child: _bookmarkEmptyCard()),
          ),
        );
      }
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

  Widget _bookmarkEmptyCard() => glassCard(
        Container(
          decoration: _zipCard(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 64,
              height: 64,
              decoration: _zipSubtle(),
              child: const Icon(Icons.search_off_rounded,
                  color: _primary, size: 22),
            ),
            const SizedBox(height: 12),
            const Text('No matching questions',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: _onSurface,
                    fontSize: 15,
                    height: 20 / 15,
                    letterSpacing: -0.1,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text('Try clearing the search or switching difficulty.',
                textAlign: TextAlign.center,
                style:
                    TextStyle(color: _variant, fontSize: 12, height: 16 / 12)),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                InkWell(
                  onTap: () => setState(() {
                    _searchController.clear();
                    _difficulty = 'all';
                  }),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    decoration: _zipSubtle(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.refresh_rounded, color: _primary, size: 14),
                      SizedBox(width: 6),
                      Text('Reset filters',
                          style: TextStyle(
                              color: _onSurface,
                              fontSize: 12,
                              fontWeight: FontWeight.w500)),
                    ]),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          settings: const RouteSettings(name: 'question_bank'),
                          builder: (_) => const QuestionBankScreen())),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    decoration: _zipChipActive(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.explore_rounded,
                          color: Colors.white, size: 14),
                      SizedBox(width: 6),
                      Text('Browse questions',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500)),
                    ]),
                  ),
                ),
              ],
            ),
          ]),
        ),
        24,
      );

  Widget _questionRow(PlacementQuestion question) {
    final done = _store.done.contains(question.id);
    return glassCard(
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
          return glassCard(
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
        sheetAnimationStyle: fynnSheetAnimation,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.6),
        builder: (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      );

  Widget _sheetCard(Widget child) => blurredSheet(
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
    setState(() => _notifUnread = false);
    showNotificationsSheet(context);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => glassCard(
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
      child: blurredSheet(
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
                  // All actions live in the 3-dots GlassMenu.
                  GlassMenuButton(items: _menuItems(question)),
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

  List<GlassMenuItem> _menuItems(PlacementQuestion question) {
    final saved = _store.bookmarks.contains(question.id);
    final done = _store.done.contains(question.id);
    final revise = _store.revise.contains(question.id);
    return [
      GlassMenuItem(
        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        saved ? 'Bookmarked' : 'Bookmark',
        () async {
          await _store.toggleBookmark(question.id);
          if (mounted) {
            _toast(context,
                saved ? 'Removed from bookmarks' : 'Saved to bookmarks');
          }
        },
      ),
      GlassMenuItem(
        Icons.check_circle_rounded,
        done ? 'Completed' : 'Mark done',
        () async {
          await _store.toggleDone(question.id);
          if (!mounted) return;
          if (done) {
            _toast(context, 'Marked as not done');
          } else {
            widget.onClose();
            _toast(context, 'Marked as completed · +10 XP');
          }
        },
      ),
      GlassMenuItem(
        revise ? Icons.bookmark_added_rounded : Icons.replay_rounded,
        revise ? 'In revise' : 'Revise later',
        () async {
          await _store.toggleRevise(question.id);
          if (mounted) {
            _toast(context, revise ? 'Removed from revise' : 'Saved to revise');
          }
        },
      ),
      GlassMenuItem(
        Icons.alarm_rounded,
        'Remind me',
        () => _remindDialog(question),
      ),
      GlassMenuItem(
        Icons.share_rounded,
        'Share',
        () => Navigator.of(context).push(MaterialPageRoute<void>(
            settings: const RouteSettings(name: 'share_question'),
            builder: (_) => ShareQuestionScreen(question: question))),
      ),
    ];
  }

  void _remindDialog(PlacementQuestion question) {
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: fynnSheetAnimation,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: blurredSheet(
          Container(
            decoration: _glass(),
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Remind me',
                    style: TextStyle(
                        color: _onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 12),
              for (final (choice, label, icon) in [
                (RemindChoice.inAnHour, 'In an hour', Icons.alarm_rounded),
                (RemindChoice.tonight, 'Tonight at 8', Icons.nightlight_round),
                (
                  RemindChoice.tomorrowMorning,
                  'Tomorrow morning',
                  Icons.wb_sunny_outlined
                ),
              ])
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final ok = await scheduleQuestionReminder(
                      questionId: question.id,
                      questionText: question.question,
                      choice: choice,
                    );
                    if (!sheetContext.mounted) return;
                    Navigator.of(sheetContext).pop();
                    _toast(
                        context,
                        ok
                            ? 'Reminder set: $label'
                            : 'Notifications are off. Turn them on in Settings first.');
                  },
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(children: [
                      Icon(icon, color: _onSurface, size: 18),
                      const SizedBox(width: 12),
                      Text(label,
                          style:
                              const TextStyle(color: _onSurface, fontSize: 15)),
                    ]),
                  ),
                ),
            ]),
          ),
          24,
        ),
      ),
    );
  }
}
