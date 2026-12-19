import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/diagrams.dart';
import '../data/question_bank.dart';
import '../features/question_packs.dart';
import '../state/practice_store.dart';
import '../share/question_card.dart';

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
    return mergeQuestions(placementQuestions, QuestionPackStore.instance.questions).where((question) {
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
        title: Text(widget.title, style: const TextStyle(color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
        actions: [
          AnimatedBuilder(
            animation: _store,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Center(
                child: Text(_showSectionsBlock ? '${placementSections.length} SECTIONS' : '${_questions.length} QUESTIONS', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.2)),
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
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      style: const TextStyle(color: _white, fontSize: 14),
                      cursorColor: _silver,
                      decoration: InputDecoration(
                        hintText: 'Search questions',
                        hintStyle: const TextStyle(color: _muted),
                        prefixIcon: const Icon(Icons.search_rounded, color: _muted),
                        suffixIcon: _searchController.text.isEmpty ? null : IconButton(icon: const Icon(Icons.close_rounded), onPressed: _searchController.clear),
                        filled: true,
                        fillColor: _surface,
                        contentPadding: const EdgeInsets.symmetric(vertical: 13),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _border)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _silverMuted)),
                      ),
                    ),
                    if (!_showSectionsBlock) ...[
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          _FilterChip(label: 'All levels', value: 'all', selected: _difficulty, onSelected: _selectDifficulty),
                          _FilterChip(label: 'Easy', value: 'easy', selected: _difficulty, onSelected: _selectDifficulty),
                          _FilterChip(label: 'Medium', value: 'medium', selected: _difficulty, onSelected: _selectDifficulty),
                          _FilterChip(label: 'Hard', value: 'hard', selected: _difficulty, onSelected: _selectDifficulty),
                        ]),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: _showSectionsBlock
                    ? _SectionsBlock(onSelect: _openSection)
                    : _questions.isEmpty
                        ? const _EmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
                            itemCount: _questions.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final question = _questions[index];
                              return _QuestionTile(
                                question: question,
                                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'question_detail'), builder: (_) => QuestionDetailScreen(question: question))),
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

  void _selectDifficulty(String value) => setState(() => _difficulty = value);

  void _openSection(String id) => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'question_bank'), builder: (_) => QuestionBankScreen(sectionId: id, title: placementSections[int.parse(id)].name)));
}

class _SectionsBlock extends StatelessWidget {
  const _SectionsBlock({required this.onSelect});
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Row(children: [
            const Expanded(child: Text('Explore sections', style: TextStyle(color: _white, fontSize: 18, fontWeight: FontWeight.w600))),
            Text('${placementSections.length} SECTIONS', style: const TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.35, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: placementSections.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 11, mainAxisSpacing: 11, childAspectRatio: 1.2),
            itemBuilder: (context, index) => _SectionCard(section: placementSections[index], index: index, onTap: () => onSelect('$index')),
          ),
        ],
      );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.index, required this.onTap});
  final PlacementSection section;
  final int index;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final count = placementQuestions.where((q) => q.section == '$index').length;
    return Material(color: _surface, borderRadius: BorderRadius.circular(18), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: _border)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Container(width: 37, height: 37, decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(12), border: Border.all(color: _border)), child: Icon(section.icon, color: _silver, size: 19)),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(section.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _white, fontSize: 12.5, height: 1.18, fontWeight: FontWeight.w600)), const SizedBox(height: 5), Row(children: [Text('$count questions', style: const TextStyle(color: _muted, fontSize: 10)), const Spacer(), const Icon(Icons.arrow_outward_rounded, color: _muted, size: 14)])]),
    ]))));
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.value, required this.selected, required this.onSelected});
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final active = selected == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => onSelected(value),
        showCheckmark: false,
        backgroundColor: _surface,
        selectedColor: _raised,
        side: BorderSide(color: active ? _silverMuted : _border),
        labelStyle: TextStyle(color: active ? _white : _muted, fontSize: 12, fontWeight: active ? FontWeight.w600 : FontWeight.w400),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        visualDensity: VisualDensity.compact,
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
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.fromLTRB(15, 14, 10, 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: _border)),
          child: Row(
            children: [
              Container(width: 4, height: 43, decoration: BoxDecoration(color: _levelColor, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 13),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(question.question, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _white, fontSize: 13, height: 1.38, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 9),
                  Text(question.difficulty.toUpperCase(), style: TextStyle(color: _levelColor, fontSize: 9, letterSpacing: 1.25, fontWeight: FontWeight.w700)),
                ]),
              ),
              const SizedBox(width: 4),
              AnimatedBuilder(
                animation: store,
                builder: (_, __) => Icon(store.done.contains(question.id) ? Icons.check_circle_rounded : Icons.chevron_right_rounded, color: store.done.contains(question.id) ? _silver : _muted, size: 20),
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
          padding: EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.inbox_outlined, color: _muted, size: 34),
            SizedBox(height: 13),
            Text('Nothing here yet', style: TextStyle(color: _white, fontSize: 16, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Text('Try another filter or save a question for later.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 13)),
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
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.of(context).maybePop()),
        actions: [
          IconButton(
            tooltip: 'Share question',
            icon: const Icon(Icons.share_rounded, color: _silver),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'share_question'), builder: (_) => ShareQuestionScreen(question: question))),
          ),
          AnimatedBuilder(
            animation: _store,
            builder: (_, __) => IconButton(
              tooltip: _store.bookmarks.contains(question.id) ? 'Remove bookmark' : 'Bookmark',
              icon: Icon(_store.bookmarks.contains(question.id) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: _silver),
              onPressed: () => _store.toggleBookmark(question.id),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 34),
            children: [
              Text('QUESTION ${question.id.replaceFirst('q', '')}', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.8, fontWeight: FontWeight.w700)),
              const SizedBox(height: 13),
              Text(question.question, style: const TextStyle(color: _white, fontSize: 23, height: 1.28, fontWeight: FontWeight.w600, letterSpacing: -0.35)),
              const SizedBox(height: 17),
              Wrap(spacing: 8, children: [
                _Tag(text: question.difficulty.toUpperCase()),
                _Tag(text: placementSections[int.parse(question.section)].name),
              ]),
              const SizedBox(height: 27),
              if (!_answerVisible)
                SizedBox(
                  height: 51,
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _answerVisible = true),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Reveal answer'),
                    style: OutlinedButton.styleFrom(foregroundColor: _white, side: const BorderSide(color: _border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  ),
                )
              else ...[
                Row(children: [
                  const Expanded(child: Text('SAMPLE ANSWER', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.55, fontWeight: FontWeight.w700))),
                  _LanguageButton(label: 'English', selected: !_hinglish, onTap: () => setState(() => _hinglish = false)),
                  const SizedBox(width: 6),
                  _LanguageButton(label: 'Hinglish', selected: _hinglish, onTap: () => setState(() => _hinglish = true)),
                ]),
                const SizedBox(height: 11),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    key: ValueKey(_hinglish),
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: _border)),
                    child: Text(_hinglish ? question.answerHinglish : question.answerEnglish, style: const TextStyle(color: _silver, fontSize: 14, height: 1.65)),
                  ),
                ),
                if (questionDiagrams.containsKey(question.id)) ...[
                  const SizedBox(height: 16),
                  const Text('DIAGRAM', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.55, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 11),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: _border)),
                    child: SizedBox(
                      width: double.infinity,
                      height: 230,
                      child: SvgPicture.string(questionDiagrams[question.id]!, fit: BoxFit.contain),
                    ),
                  ),
                ],
                if (question.section == '0' || question.section == '1' || question.section == '13') ...[
                  const SizedBox(height: 12),
                  const Text('Use this as a structure. Adapt sample answers to your own real experience.', style: TextStyle(color: _muted, fontSize: 11, height: 1.45)),
                ],
              ],
              const SizedBox(height: 26),
              Row(children: [
                Expanded(
                  child: _ActionCard(
                    icon: _store.done.contains(question.id) ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                    label: _store.done.contains(question.id) ? 'Completed' : 'Mark complete',
                    active: _store.done.contains(question.id),
                    onTap: () => _store.toggleDone(question.id),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionCard(
                    icon: _store.revise.contains(question.id) ? Icons.bookmark_added_rounded : Icons.replay_rounded,
                    label: _store.revise.contains(question.id) ? 'In revise' : 'Revise later',
                    active: _store.revise.contains(question.id),
                    onTap: () => _store.toggleRevise(question.id),
                  ),
                ),
              ]),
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
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(30), border: Border.all(color: _border)), child: Text(text, style: const TextStyle(color: _silver, fontSize: 9, letterSpacing: 0.6, fontWeight: FontWeight.w600)));
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7), decoration: BoxDecoration(color: selected ? _raised : Colors.transparent, border: Border.all(color: selected ? _silverMuted : _border), borderRadius: BorderRadius.circular(9)), child: Text(label, style: TextStyle(color: selected ? _white : _muted, fontSize: 10, fontWeight: selected ? FontWeight.w600 : FontWeight.w400))));
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.label, required this.active, required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: _surface, borderRadius: BorderRadius.circular(15), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15), child: Container(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10), decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: active ? _silverMuted : _border)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: _silver, size: 17), const SizedBox(width: 8), Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _silver, fontSize: 11, fontWeight: FontWeight.w500)))]))));
}

const _silverMuted = Color(0xFFB0B0B5);
