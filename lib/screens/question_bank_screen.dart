import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/companies.dart';
import '../data/diagrams.dart';
import '../data/question_bank.dart';
import '../features/question_packs.dart';
import '../state/practice_store.dart';
import '../share/question_card.dart';
import '../widgets/glass_button.dart';
import '../widgets/glass_popover.dart';
import '../widgets/glass_search.dart';
import 'companies_screen.dart';

const _bg = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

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
  });

  final String? sectionId;
  final String title;
  final bool onlyBookmarks;
  final bool onlyRevise;
  final String initialSearch;
  final bool showBackButton;
  final bool showSections;

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  late final TextEditingController _searchController;
  String _difficulty = 'all';
  SearchScope _scope = SearchScope.questions;
  final _store = PracticeStore.instance;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearch);
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PlacementQuestion> get _questions {
    final query = _searchController.text.trim().toLowerCase();
    // Built-in bank + any downloaded question pack (append-only).
    return mergeQuestions(
            placementQuestions, QuestionPackStore.instance.questions)
        .where((question) {
      if (widget.sectionId != null && question.section != widget.sectionId) {
        return false;
      }
      if (_difficulty != 'all' && question.difficulty != _difficulty) {
        return false;
      }
      if (widget.onlyBookmarks && !_store.bookmarks.contains(question.id)) {
        return false;
      }
      if (widget.onlyRevise && !_store.revise.contains(question.id)) {
        return false;
      }
      return query.isEmpty || question.question.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  // Explore sections grid shows at the top of the Questions tab until a
  // section is picked or the user starts searching.
  bool get _showSectionsBlock =>
      widget.showSections &&
      widget.sectionId == null &&
      _searchController.text.trim().isEmpty &&
      _difficulty == 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: widget.showBackButton,
        leading: widget.showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null,
        title: Text(widget.title,
            style: const TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
        actions: [
          AnimatedBuilder(
            animation: _store,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                    _showSectionsBlock
                        ? '${placementSections.length} SECTIONS'
                        : '${_questions.length} QUESTIONS',
                    style: const TextStyle(
                        color: _muted, fontSize: 10, letterSpacing: 1.2)),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: [
                    GlassSearch(
                      controller: _searchController,
                      scope: _scope,
                      onScopeChanged: (scope) => setState(() => _scope = scope),
                    ),
                    if (!_showSectionsBlock &&
                        _scope == SearchScope.questions) ...[
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          _FilterChip(
                              label: 'All levels',
                              value: 'all',
                              selected: _difficulty,
                              onSelected: _selectDifficulty),
                          _FilterChip(
                              label: 'Easy',
                              value: 'easy',
                              selected: _difficulty,
                              onSelected: _selectDifficulty),
                          _FilterChip(
                              label: 'Medium',
                              value: 'medium',
                              selected: _difficulty,
                              onSelected: _selectDifficulty),
                          _FilterChip(
                              label: 'Hard',
                              value: 'hard',
                              selected: _difficulty,
                              onSelected: _selectDifficulty),
                        ]),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: _searchController.text.trim().isNotEmpty &&
                        _scope == SearchScope.sections
                    ? _sectionResults()
                    : _searchController.text.trim().isNotEmpty &&
                            _scope == SearchScope.companies
                        ? _companyResults()
                        : _showSectionsBlock
                            ? _SectionsBlock(onSelect: _openSection)
                            : _questions.isEmpty
                                ? const _EmptyState()
                                : ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 0, 16, 24),
                                    itemCount: _questions.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final question = _questions[index];
                                      final tile = _QuestionTile(
                                        question: question,
                                        onTap: () => Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                                settings: const RouteSettings(
                                                    name: 'question_detail'),
                                                builder: (_) =>
                                                    QuestionDetailScreen(
                                                        question: question))),
                                      );
                                      if (index == 0 &&
                                          _searchController.text
                                              .trim()
                                              .isNotEmpty) {
                                        return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text('BEST MATCH',
                                                  style: TextStyle(
                                                      color: _muted,
                                                      fontSize: 10,
                                                      letterSpacing: 1.55,
                                                      fontWeight:
                                                          FontWeight.w700)),
                                              const SizedBox(height: 8),
                                              tile,
                                            ]);
                                      }
                                      return tile;
                                    },
                                  ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultTile(
          {required IconData icon,
          required String title,
          required String subtitle,
          required VoidCallback onTap}) =>
      Material(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border)),
            child: Row(children: [
              Icon(icon, color: _silver, size: 19),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: const TextStyle(
                            color: _white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _muted, fontSize: 11.5)),
                  ])),
              const Icon(Icons.chevron_right_rounded, color: _muted, size: 18),
            ]),
          ),
        ),
      );

  Widget _sectionResults() {
    final query = _searchController.text.trim().toLowerCase();
    final matches = [
      for (var i = 0; i < placementSections.length; i++)
        if (placementSections[i].name.toLowerCase().contains(query) ||
            placementSections[i].description.toLowerCase().contains(query))
          i
    ];
    if (matches.isEmpty) return const _EmptyState();
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: matches.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final i = matches[index];
        final section = placementSections[i];
        final count = placementQuestions.where((q) => q.section == '$i').length;
        return _resultTile(
            icon: section.icon,
            title: section.name,
            subtitle: '$count questions',
            onTap: () => _openSection('$i'));
      },
    );
  }

  Widget _companyResults() {
    final query = _searchController.text.trim().toLowerCase();
    final matches = companyPreps
        .where((c) =>
            c.name.toLowerCase().contains(query) ||
            c.tagline.toLowerCase().contains(query))
        .toList();
    if (matches.isEmpty) return const _EmptyState();
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: matches.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final company = matches[index];
        return _resultTile(
            icon: Icons.business_rounded,
            title: company.name,
            subtitle: '${company.questionIds.length} questions',
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                settings: const RouteSettings(name: 'company_questions'),
                builder: (_) => CompanyQuestionsScreen(company: company))));
      },
    );
  }

  void _selectDifficulty(String value) => setState(() => _difficulty = value);

  void _openSection(String id) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'question_bank'),
          builder: (_) => QuestionBankScreen(
              sectionId: id, title: placementSections[int.parse(id)].name)));
}

class _SectionsBlock extends StatelessWidget {
  const _SectionsBlock({required this.onSelect});
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const Text('Explore sections',
              style: TextStyle(
                  color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: placementSections.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2),
            itemBuilder: (context, index) => _SectionCard(
                section: placementSections[index],
                index: index,
                onTap: () => onSelect('$index')),
          ),
        ],
      );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(
      {required this.section, required this.index, required this.onTap});
  final PlacementSection section;
  final int index;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final count = placementQuestions.where((q) => q.section == '$index').length;
    return Material(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                              color: _raised,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _border)),
                          child: Icon(section.icon, color: _silver, size: 19)),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(section.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: _white,
                                    fontSize: 12.5,
                                    height: 1.18,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Row(children: [
                              Text('$count questions',
                                  style: const TextStyle(
                                      color: _muted, fontSize: 10)),
                              const Spacer(),
                              const Icon(Icons.arrow_outward_rounded,
                                  color: _muted, size: 14)
                            ])
                          ]),
                    ]))));
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label,
      required this.value,
      required this.selected,
      required this.onSelected});
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final active = selected == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        height: 40,
        child: ChoiceChip(
          label: Text(label),
          selected: active,
          onSelected: (_) => onSelected(value),
          showCheckmark: false,
          backgroundColor: _surface,
          selectedColor: const Color(0xFF17171A),
          side: BorderSide(
              color: active ? Colors.white.withValues(alpha: 0.28) : _border),
          labelStyle: TextStyle(
              color: active ? _white : _muted,
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({required this.question, required this.onTap});
  final PlacementQuestion question;
  final VoidCallback onTap;

  Color get _levelColor => switch (question.difficulty) {
        'easy' => const Color(0xFFA8ADA7),
        'hard' => const Color(0xFFC38F8F),
        _ => _silver,
      };

  @override
  Widget build(BuildContext context) {
    final store = PracticeStore.instance;
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _border)),
          child: Row(
            children: [
              Container(
                  width: 4,
                  height: 43,
                  decoration: BoxDecoration(
                      color: _levelColor,
                      borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 12),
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
                      const SizedBox(height: 8),
                      Text(question.difficulty.toUpperCase(),
                          style: TextStyle(
                              color: _levelColor,
                              fontSize: 9,
                              letterSpacing: 1.25,
                              fontWeight: FontWeight.w700)),
                    ]),
              ),
              const SizedBox(width: 8),
              AnimatedBuilder(
                animation: store,
                builder: (_, __) => Icon(
                    store.done.contains(question.id)
                        ? Icons.check_circle_rounded
                        : Icons.chevron_right_rounded,
                    color: store.done.contains(question.id) ? _silver : _muted,
                    size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.inbox_outlined, color: _muted, size: 34),
            SizedBox(height: 12),
            Text('Nothing here yet',
                style: TextStyle(
                    color: _white, fontSize: 16, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('Try another filter or save a question for later.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted, fontSize: 13)),
          ]),
        ),
      );
}

class QuestionDetailScreen extends StatefulWidget {
  const QuestionDetailScreen({super.key, required this.question});
  final PlacementQuestion question;

  @override
  State<QuestionDetailScreen> createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  bool _answerVisible = false;
  bool _hinglish = false;
  final _store = PracticeStore.instance;

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).maybePop()),
        actions: [
          IconButton(
            tooltip: 'Share question',
            icon: const Icon(Icons.share_rounded, color: _silver),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                settings: const RouteSettings(name: 'share_question'),
                builder: (_) => ShareQuestionScreen(question: question))),
          ),
          AnimatedBuilder(
            animation: _store,
            builder: (_, __) => IconButton(
              tooltip: _store.bookmarks.contains(question.id)
                  ? 'Remove bookmark'
                  : 'Bookmark',
              icon: Icon(
                  _store.bookmarks.contains(question.id)
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: _silver),
              onPressed: () => _store.toggleBookmark(question.id),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Text('QUESTION ${question.id.replaceFirst('q', '')}',
                  style: const TextStyle(
                      color: _muted,
                      fontSize: 10,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text(question.question,
                  style: const TextStyle(
                      color: _white,
                      fontSize: 23,
                      height: 1.28,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.35)),
              const SizedBox(height: 16),
              Wrap(spacing: 8, children: [
                _Tag(text: question.difficulty.toUpperCase()),
                _Tag(text: placementSections[int.parse(question.section)].name),
              ]),
              const SizedBox(height: 24),
              if (!_answerVisible)
                GlassButton.icon(
                  height: 48,
                  onPressed: () => setState(() => _answerVisible = true),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Reveal answer'),
                )
              else ...[
                Row(children: [
                  const Expanded(
                      child: Text('SAMPLE ANSWER',
                          style: TextStyle(
                              color: _muted,
                              fontSize: 10,
                              letterSpacing: 1.55,
                              fontWeight: FontWeight.w700))),
                  _LanguageButton(
                      label: 'English',
                      selected: !_hinglish,
                      onTap: () => setState(() => _hinglish = false)),
                  const SizedBox(width: 8),
                  _LanguageButton(
                      label: 'Hinglish',
                      selected: _hinglish,
                      onTap: () => setState(() => _hinglish = true)),
                ]),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    key: ValueKey(_hinglish),
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border)),
                    child: Text(
                        _hinglish
                            ? question.answerHinglish
                            : question.answerEnglish,
                        style: const TextStyle(
                            color: _silver, fontSize: 14, height: 1.65)),
                  ),
                ),
                if (questionDiagrams.containsKey(question.id)) ...[
                  const SizedBox(height: 16),
                  const Text('DIAGRAM',
                      style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          letterSpacing: 1.55,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border)),
                    child: SizedBox(
                      width: double.infinity,
                      height: 230,
                      child: SvgPicture.string(questionDiagrams[question.id]!,
                          fit: BoxFit.contain),
                    ),
                  ),
                ],
                if (question.section == '0' ||
                    question.section == '1' ||
                    question.section == '13') ...[
                  const SizedBox(height: 12),
                  const Text(
                      'Use this as a structure. Adapt sample answers to your own real experience.',
                      style:
                          TextStyle(color: _muted, fontSize: 11, height: 1.45)),
                ],
              ],
              const SizedBox(height: 24),
              Row(children: [
                Expanded(
                  child: _ActionCard(
                    icon: _store.done.contains(question.id)
                        ? Icons.check_circle_rounded
                        : Icons.check_circle_outline_rounded,
                    label: _store.done.contains(question.id)
                        ? 'Completed'
                        : 'Mark complete',
                    active: _store.done.contains(question.id),
                    onTap: () => _store.toggleDone(question.id),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionCard(
                    icon: _store.revise.contains(question.id)
                        ? Icons.bookmark_added_rounded
                        : Icons.replay_rounded,
                    label: _store.revise.contains(question.id)
                        ? 'In revise'
                        : 'Revise later',
                    active: _store.revise.contains(question.id),
                    onTap: () => _store.toggleRevise(question.id),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              RemindMePopover(
                  questionId: question.id, questionText: question.question),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: _raised,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: _border)),
      child: Text(text,
          style: const TextStyle(
              color: _silver,
              fontSize: 9,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600)));
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: Container(
          height: 32,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              color: selected ? const Color(0xFF17171A) : Colors.transparent,
              border: Border.all(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.28)
                      : _border),
              borderRadius: BorderRadius.circular(16)),
          child: Text(label,
              style: TextStyle(
                  color: selected ? _white : _muted,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400))));
}

class _ActionCard extends StatelessWidget {
  const _ActionCard(
      {required this.icon,
      required this.label,
      required this.active,
      required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
      color: _surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
              height: 48,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: active ? _silverMuted : _border)),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, color: _silver, size: 17),
                const SizedBox(width: 8),
                Flexible(
                    child: Text(label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: _silver,
                            fontSize: 11,
                            fontWeight: FontWeight.w500)))
              ]))));
}

const _silverMuted = Color(0xFFB0B0B5);
