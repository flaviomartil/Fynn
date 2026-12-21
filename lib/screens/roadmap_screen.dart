import 'package:flutter/material.dart';

import '../state/user_data.dart';
import '../widgets/notifications_sheet.dart';
import '../widgets/perf_glass.dart';
import '../widgets/scroll_reveal.dart';
import 'home_screen.dart' show HomeAmbientBackground;
import 'profile_screen.dart';

// Roadmap tab from Rishabh's Roadmap_Screen.zip (Fynn Roadmap —
// LiquidGlass): floating glass pill header, Roadmaps title + steps
// badge, search pill, category chips, 2-column glass card grid.
//
// Card interiors are intentionally EMPTY for now (his order
// 2026-12-21): structure/design matches the zip, content and real
// progress wiring come later when he says so. Tapping a card shows
// a "Coming soon" toast. Track metadata below exists only so
// search/category filtering shows the right number of cards.
//
// Perf: lazy SliverGrid.builder, glassCard (gradient + border, no
// BackdropFilter on scrolling cards), precomputed lowercase search
// haystacks, leaf ValueListenableBuilder for search typing.
const _bg = Color(0xFF0B0E14);
const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primaryContainer = Color(0xFF4B8EFF);
const _secondary = Color(0xFF47E266);
const _outlineVariant = Color(0xFF414755);
const _surfaceHighest = Color(0xFF33353A);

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

// Zip track metadata (title / category / subtitle) — filter/search
// only; nothing of this renders inside the cards yet.
const _tracks = <(String, String, String)>[
  (
    'DSA Roadmap',
    'dev',
    'Arrays & Hashing to Trees, Graphs & Dynamic Programming'
  ),
  (
    'CSE 4-Year Roadmap',
    'core',
    'Semester 1 to 8: foundation, internships & placements'
  ),
  ('System Design', 'core', 'Structured HLD & LLD architecture from scratch'),
  ('DBMS & SQL', 'core', 'ER modeling, normalization, joins, indexing & ACID'),
  (
    'Computer Networks',
    'core',
    'OSI model, TCP/IP, HTTP, DNS & socket internals'
  ),
  (
    'AI / ML Roadmap',
    'ai',
    'Math foundations, classical ML, deep learning & PyTorch'
  ),
  ('AI Engineer', 'ai', 'LLMs, prompting, RAG, vector DBs, agents & evals'),
  (
    'Full Stack + AI',
    'dev',
    'Modern web apps powered by streaming AI & vector search'
  ),
  (
    'Backend Roadmap',
    'dev',
    'APIs, databases, auth, caching, queues & production scaling'
  ),
  (
    'Operating Systems',
    'core',
    'Processes, threads, scheduling, deadlocks & virtual memory'
  ),
  (
    'Frontend Roadmap',
    'dev',
    'HTML/CSS, JS/TS, React, state, performance & testing'
  ),
  ('DevOps & Cloud', 'dev', 'Linux, Docker, Kubernetes, CI/CD & AWS/GCP cloud'),
];

const _filters = <(String, String)>[
  ('all', 'All (12)'),
  ('core', 'Core CS'),
  ('dev', 'DSA & Dev'),
  ('ai', 'AI & ML'),
];

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key, this.onSettings});
  final VoidCallback? onSettings;

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  final _search = TextEditingController();
  String _filter = 'all';
  bool _notifUnread = true;

  // Precomputed lowercase haystacks: search never lowercases the
  // track data per keystroke.
  static final _haystacks = [
    for (final (title, category, subtitle) in _tracks)
      '$title\n$category\n$subtitle'.toLowerCase()
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<int> get _visible {
    final q = _search.text.trim().toLowerCase();
    return [
      for (var i = 0; i < _tracks.length; i++)
        if ((_filter == 'all' || _tracks[i].$2 == _filter) &&
            (q.isEmpty || _haystacks[i].contains(q)))
          i
    ];
  }

  void _comingSoon() => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.route_rounded, color: _secondary, size: 18),
        SizedBox(width: 8),
        Flexible(
            child: Text('Coming soon',
                style: TextStyle(color: _onSurface, fontSize: 12))),
      ]),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xE62A2E38),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      margin: const EdgeInsets.fromLTRB(48, 0, 48, 96),
      duration: const Duration(milliseconds: 2200),
    ));

  @override
  Widget build(BuildContext context) {
    final bottomPad = 104 + MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: _bg,
      body: HomeAmbientBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            key: const PageStorageKey('roadmap-scroll'),
            physics: const SmoothScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RepaintBoundary(child: _header()),
                        const SizedBox(height: 12),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Roadmaps',
                                          style: TextStyle(
                                              color: _onSurface,
                                              fontSize: 22,
                                              height: 28 / 22,
                                              letterSpacing: -0.3,
                                              fontWeight: FontWeight.w600)),
                                      SizedBox(height: 2),
                                      Text(
                                          '12 structured tracks · tap any to track steps',
                                          style: TextStyle(
                                              color: _variant,
                                              fontSize: 12,
                                              height: 16 / 12)),
                                    ]),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                decoration: _pill(),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                child: const Text('0 / 86 steps',
                                    style: TextStyle(
                                        color: _secondary,
                                        fontSize: 12,
                                        height: 16 / 12,
                                        fontWeight: FontWeight.w500,
                                        fontFeatures: [
                                          FontFeature.tabularFigures()
                                        ])),
                              ),
                            ]),
                        const SizedBox(height: 12),
                        _searchPill(),
                        const SizedBox(height: 12),
                        _chips(),
                        const SizedBox(height: 12),
                      ]),
                ),
              ),
              // Search typing rebuilds only the grid sliver
              // (leaf ValueListenableBuilder inside _grid).
              _grid(bottomPad),
            ],
          ),
        ),
      ),
    );
  }

  // Grid as its own sliver; rebuilt on filter change via setState
  // and on search typing via the controller listener below.
  Widget _grid(double bottomPad) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
      sliver: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _search,
        builder: (_, __, ___) {
          final visible = _visible;
          if (visible.isEmpty) {
            return SliverToBoxAdapter(child: _emptyState());
          }
          return SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              // Zip card height: padding 24 + icon 36 + gaps +
              // label/title/subtitle/progress rows = 180.
              mainAxisExtent: 180,
            ),
            itemCount: visible.length,
            itemBuilder: (_, index) => RepaintBoundary(child: _card()),
          );
        },
      ),
    );
  }

  // Empty glass card: zip structure/design, no content inside yet.
  Widget _card() => glassCard(
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _comingSoon,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: _glass(),
              padding: const EdgeInsets.all(12),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        24,
      );

  Widget _emptyState() => glassCard(
        Container(
          decoration: _glass(),
          padding: const EdgeInsets.all(20),
          child: const Column(children: [
            Icon(Icons.map_rounded, color: _variant, size: 22),
            SizedBox(height: 8),
            Text('No matching roadmap',
                style: TextStyle(
                    color: _onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            SizedBox(height: 4),
            Text('Try searching DSA, System Design, DBMS, or AI.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _variant, fontSize: 12)),
          ]),
        ),
        24,
      );

  Widget _searchPill() => glassCard(
        Container(
          decoration: _pill(),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            const Icon(Icons.search_rounded, color: _variant, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: _onSurface, fontSize: 14),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  hintText: 'Search DSA, Backend, OS, Frontend, DevOps...',
                  hintStyle: TextStyle(color: _variant, fontSize: 14),
                ),
              ),
            ),
          ]),
        ),
        999,
      );

  Widget _chips() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final (value, label) in _filters) ...[
            if (value != 'all') const SizedBox(width: 4),
            InkWell(
              onTap: () => setState(() => _filter = value),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                decoration: _filter == value ? _cta() : _pill(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(label,
                    style: TextStyle(
                        color: _filter == value ? Colors.white : _variant,
                        fontSize: 12,
                        height: 16 / 12,
                        letterSpacing: 0.1,
                        fontWeight: FontWeight.w500)),
              ),
            ),
          ],
        ]),
      );

  // ---- Header: floating glass pill, profile corner + bell + tune
  // (same shell element as Home/Companies/Tools).
  Widget _header() => glassCard(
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
              onTap: () {
                setState(() => _notifUnread = false);
                showNotificationsSheet(context);
              },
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
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _surfaceHighest.withValues(alpha: 0.55),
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
}
