import 'dart:math';

import 'package:flutter/material.dart';

import 'data/question_bank.dart';
import 'screens/companies_screen.dart';
import 'screens/gamification_screen.dart';
import 'screens/question_bank_screen.dart';
import 'screens/revision_screen.dart';
import 'screens/tools_screen.dart';
import 'state/gamification.dart';
import 'features/question_packs.dart';
import 'state/notifications.dart';
import 'state/practice_store.dart';
import 'state/question_of_day.dart';
import 'widgets/question_of_day_card.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

class PlacementPrepApp extends StatelessWidget {
  const PlacementPrepApp({super.key, this.analyticsObserver});

  /// Firebase screen-tracking observer. Null when analytics is off
  /// (local builds, tests, or no config) — never required.
  final NavigatorObserver? analyticsObserver;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Fynn',
        debugShowCheckedModeBanner: false,
        navigatorObservers: [
          if (analyticsObserver != null) analyticsObserver!,
        ],
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: _background,
          colorScheme: const ColorScheme.dark(primary: _silver, secondary: _muted, surface: _surface, onSurface: _white),
          appBarTheme: const AppBarTheme(foregroundColor: _white, backgroundColor: _background),
          fontFamily: 'Roboto',
        ),
        home: const _FynnExperience(),
      );
}

class _FynnExperience extends StatefulWidget {
  const _FynnExperience();
  @override
  State<_FynnExperience> createState() => _FynnExperienceState();
}

class _FynnExperienceState extends State<_FynnExperience> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  }

  // Android may keep the process alive in recents overnight, so main()
  // does not rerun the next day. Record the open on every resume too,
  // otherwise today never lands in activityDays and the streak stalls.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      PracticeStore.instance.recordAppOpen();
      scheduleQuestionOfDayNotifications();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(fit: StackFit.expand, children: [
          FadeTransition(
            opacity: CurvedAnimation(parent: _controller, curve: const Interval(.82, 1, curve: Curves.easeOut)),
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .035), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: const Interval(.82, 1, curve: Curves.easeOutCubic))),
              child: const _MainShell(),
            ),
          ),
        IgnorePointer(
          child: FadeTransition(
              opacity: Tween<double>(begin: 1, end: 0).animate(CurvedAnimation(parent: _controller, curve: const Interval(.78, .98, curve: Curves.easeInOut))),
              child: _SplashScreen(controller: _controller),
            ),
          ),
        ]),
      );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final mark = CurvedAnimation(parent: controller, curve: const Interval(.12, .61, curve: Curves.easeInOutCubic));
    final word = CurvedAnimation(parent: controller, curve: const Interval(.53, .74, curve: Curves.easeOut));
    return Container(
      color: _background,
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 132, height: 132, child: AnimatedBuilder(animation: mark, builder: (_, __) => CustomPaint(painter: _FynnMarkPainter(mark.value)))),
          const SizedBox(height: 17),
          FadeTransition(opacity: word, child: const Text('Fynn', style: TextStyle(color: _white, fontSize: 27, letterSpacing: 4, fontWeight: FontWeight.w500))),
        ]),
      ),
    );
  }
}

class _FynnMarkPainter extends CustomPainter {
  const _FynnMarkPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paths = <Path>[
      Path()..moveTo(size.width * .30, size.height * .82)..lineTo(size.width * .30, size.height * .18)..lineTo(size.width * .75, size.height * .18),
      Path()..moveTo(size.width * .30, size.height * .47)..lineTo(size.width * .59, size.height * .47),
      Path()..moveTo(size.width * .36, size.height * .72)..lineTo(size.width * .71, size.height * .37),
      Path()..moveTo(size.width * .56, size.height * .37)..lineTo(size.width * .71, size.height * .37)..lineTo(size.width * .71, size.height * .52),
    ];
    final metrics = paths.expand((path) => path.computeMetrics()).toList();
    var remaining = metrics.fold<double>(0, (sum, metric) => sum + metric.length) * progress.clamp(0.0, 1.0).toDouble();
    final glow = Paint()..style = PaintingStyle.stroke..strokeWidth = size.width * .075..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = _silver.withOpacity(.17)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13);
    final stroke = Paint()..style = PaintingStyle.stroke..strokeWidth = size.width * .046..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..shader = const LinearGradient(colors: [Colors.white, Color(0xFFBEBEC3), Color(0xFF77777D)]).createShader(Offset.zero & size);
    for (final metric in metrics) {
      final length = remaining.clamp(0.0, metric.length).toDouble();
      if (length > 0) {
        final segment = metric.extractPath(0, length);
        canvas.drawPath(segment, glow);
        canvas.drawPath(segment, stroke);
      }
      remaining -= length;
    }
    if (progress > .86) {
      final fade = ((progress - .86) / .14).clamp(0.0, 1.0).toDouble();
      final point = Offset(size.width * .71, size.height * .37);
      canvas.drawCircle(point, size.width * .09, Paint()..color = _white.withOpacity(.2 * fade)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
      canvas.drawCircle(point, size.width * .027, Paint()..color = _white.withOpacity(fade));
    }
  }

  @override
  bool shouldRepaint(covariant _FynnMarkPainter oldDelegate) => oldDelegate.progress != progress;
}

class _MainShell extends StatefulWidget {
  const _MainShell();
  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(
          index: _tab,
          children: const [
            _HomeScreen(),
            QuestionBankScreen(title: 'Questions', showBackButton: false, showSections: true),
            CompaniesScreen(),
            ToolsScreen(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (index) => setState(() => _tab = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: _background,
          selectedItemColor: _white,
          unselectedItemColor: _muted,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.quiz_rounded), label: 'Questions'),
            BottomNavigationBarItem(icon: Icon(Icons.business_rounded), label: 'Company'),
            BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Tools'),
          ],
        ),
      );
}

class _HomeScreen extends StatefulWidget {
  const _HomeScreen();
  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  final _store = PracticeStore.instance;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B0B0C), _background])),
          child: SafeArea(
            child: AnimatedBuilder(
              animation: _store,
              builder: (context, _) {
                final finished = _store.done.length;
                final progress = placementQuestions.isEmpty ? 0.0 : finished / placementQuestions.length;
                return CustomScrollView(slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(21, 16, 21, 28),
                    sliver: SliverList(delegate: SliverChildListDelegate([
                      _BrandHeader(onSettings: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'settings'), builder: (_) => const _SettingsScreen()))),
                      const SizedBox(height: 28),
                      const Text('Your placement prep,\none step at a time.', style: TextStyle(color: _white, fontSize: 29, height: 1.14, fontWeight: FontWeight.w600, letterSpacing: -.8)),
                      const SizedBox(height: 9),
                      const Text('Short answers. Clear thinking. Better interviews.', style: TextStyle(color: _muted, fontSize: 13, height: 1.4)),
                      const SizedBox(height: 22),
                      _ProgressCard(completed: finished, total: placementQuestions.length, progress: progress),
                      const SizedBox(height: 15),
                      Row(children: [
                        Expanded(child: _ShortcutCard(icon: Icons.bookmarks_outlined, title: 'Bookmarks', count: _store.bookmarks.length, onTap: () => _openSaved(bookmarks: true))),
                        const SizedBox(width: 10),
                        Expanded(child: _ShortcutCard(icon: Icons.replay_rounded, title: 'Revise', count: _store.revise.length, onTap: () => _openSaved(revise: true))),
                      ]),
                      if (_store.dueRevisionCount > 0) ...[
                        const SizedBox(height: 10),
                        _ReviseTodayCard(
                          count: _store.dueRevisionCount,
                          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'revision'), builder: (_) => const RevisionScreen())),
                        ),
                      ],
                      const SizedBox(height: 10),
                      const QuestionOfDayCard(),
                      const SizedBox(height: 10),
                      _MockPracticeCard(onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'quick_mock'), builder: (_) => const _MockInterviewScreen()))),
                      const SizedBox(height: 26),
                      const _ActivityCard(),
                      const SizedBox(height: 14),
                      _OfflineNote(),
                    ])),
                  ),
                ]);
              },
            ),
          ),
        ),
      );

  void _openSaved({bool bookmarks = false, bool revise = false}) => Navigator.of(context).push(MaterialPageRoute<void>(settings: RouteSettings(name: bookmarks ? 'bookmarks' : 'revise'), builder: (_) => QuestionBankScreen(title: bookmarks ? 'Bookmarks' : 'Revise questions', onlyBookmarks: bookmarks, onlyRevise: revise)));
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.onSettings});
  final VoidCallback onSettings;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 43, height: 43, decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(13), border: Border.all(color: _border)), child: const CustomPaint(painter: _FynnMarkPainter(1))),
        const SizedBox(width: 12),
        const Text('Fynn', style: TextStyle(color: _white, fontSize: 21, fontWeight: FontWeight.w600, letterSpacing: 1.1)),
        const Spacer(),
        IconButton(tooltip: 'Settings', onPressed: onSettings, icon: Container(width: 38, height: 38, decoration: BoxDecoration(shape: BoxShape.circle, color: _surface, border: Border.all(color: _border)), child: const Icon(Icons.tune_rounded, color: _silver, size: 18))),
      ]);
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.completed, required this.total, required this.progress});
  final int completed;
  final int total;
  final double progress;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_raised, _surface]), borderRadius: BorderRadius.circular(20), border: Border.all(color: _border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Expanded(child: Text('YOUR PREPARATION', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.w600))), const Icon(Icons.north_east_rounded, color: _muted, size: 17)]),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${(progress * 100).round()}%', style: const TextStyle(color: _white, fontSize: 31, height: 1, fontWeight: FontWeight.w600, letterSpacing: -1)), const SizedBox(width: 9), Flexible(child: Padding(padding: const EdgeInsets.only(bottom: 3), child: Text('$completed of $total questions completed', style: const TextStyle(color: _muted, fontSize: 11))))]),
          const SizedBox(height: 15),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress.clamp(0, 1).toDouble(), minHeight: 5, backgroundColor: const Color(0xFF343438), valueColor: const AlwaysStoppedAnimation<Color>(_silver))),
          const SizedBox(height: 10),
          const Text('A little practice, every day.', style: TextStyle(color: _silver, fontSize: 11)),
          const SizedBox(height: 12),
          const Divider(color: _border, height: 1),
          const SizedBox(height: 8),
          const _LevelSummaryRow(),
        ]),
      );
}

/// Your level, as a small summary inside the Preparation card: level, XP,
/// tap to open the full level screen.
class _LevelSummaryRow extends StatelessWidget {
  const _LevelSummaryRow();

  @override
  Widget build(BuildContext context) => FutureBuilder<int>(
        future: Gamification.totalXp(),
        builder: (context, snapshot) {
          final xp = snapshot.data ?? 0;
          final level = Gamification.levelForXp(xp);
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'gamification'), builder: (_) => const GamificationScreen())),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  const Icon(Icons.emoji_events_outlined, color: _green, size: 15),
                  const SizedBox(width: 8),
                  Flexible(child: Text('Level $level · ${Gamification.levelName(level)} · $xp XP', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _silver, fontSize: 11))),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded, color: _muted, size: 16),
                ]),
              ),
            ),
          );
        },
      );
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({required this.icon, required this.title, required this.count, required this.onTap});
  final IconData icon;
  final String title;
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: _surface, borderRadius: BorderRadius.circular(15), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15), child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13), decoration: BoxDecoration(border: Border.all(color: _border), borderRadius: BorderRadius.circular(15)), child: Row(children: [Icon(icon, color: _silver, size: 19), const SizedBox(width: 9), Expanded(child: Text(title, style: const TextStyle(color: _white, fontSize: 12, fontWeight: FontWeight.w500))), Text('$count', style: const TextStyle(color: _muted, fontSize: 11))]))));
}

const _monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

class _ActivityCard extends StatefulWidget {
  const _ActivityCard();
  @override
  State<_ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<_ActivityCard> {
  final _store = PracticeStore.instance;
  String _range = 'this';

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: _border)),
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('DAILY ACTIVITY', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.w600))),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _range,
                  dropdownColor: _surface,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _muted, size: 16),
                  style: const TextStyle(color: _silver, fontSize: 11, fontWeight: FontWeight.w600),
                  items: const [
                    DropdownMenuItem(value: 'this', child: Text('This month')),
                    DropdownMenuItem(value: 'last', child: Text('Last month')),
                    DropdownMenuItem(value: '6', child: Text('Last 6 months')),
                    DropdownMenuItem(value: '12', child: Text('Last 12 months')),
                  ],
                  onChanged: (value) => setState(() => _range = value ?? 'this'),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            if (_range == 'this' || _range == 'last') _monthGrid(_range == 'this' ? DateTime.now() : DateTime(DateTime.now().year, DateTime.now().month - 1, 1))
            else _monthTotals(int.parse(_range)),
          ]),
        ),
      );

  Widget _monthGrid(DateTime month) {
    final year = month.year;
    final monthValue = month.month;
    final totalDays = PracticeStore.daysInMonth(year, monthValue);
    final opened = _store.openedCountInMonth(year, monthValue);
    final now = DateTime.now();
    final isCurrentMonth = year == now.year && monthValue == now.month;
    final leadingBlanks = (DateTime(year, monthValue, 1).weekday - 1) % 7;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text('${_monthNames[monthValue - 1]} $year', style: const TextStyle(color: _white, fontSize: 15, fontWeight: FontWeight.w600)),
        const Spacer(),
        Text('$opened of $totalDays days', style: const TextStyle(color: _muted, fontSize: 11)),
      ]),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d) => SizedBox(width: 30, child: Center(child: Text(d, style: TextStyle(color: _muted, fontSize: 9, fontWeight: FontWeight.w600))))).toList()),
      const SizedBox(height: 6),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, crossAxisSpacing: 6, mainAxisSpacing: 6),
        itemCount: leadingBlanks + totalDays,
        itemBuilder: (context, index) {
          if (index < leadingBlanks) return const SizedBox.shrink();
          final day = index - leadingBlanks + 1;
          final date = DateTime(year, monthValue, day);
          final isFuture = isCurrentMonth && day > now.day;
          final isToday = isCurrentMonth && day == now.day;
          final wasOpened = _store.openedOn(date);
          return Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: wasOpened ? _green : (isFuture ? Colors.transparent : const Color(0xFF1E1E21)),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: isToday && !wasOpened ? _silver : Colors.transparent),
            ),
            child: Text('$day', style: TextStyle(color: wasOpened ? const Color(0xFF06210F) : _muted, fontSize: 9, fontWeight: FontWeight.w600)),
          );
        },
      ),
      const SizedBox(height: 12),
      Row(children: [
        const Icon(Icons.local_fire_department_rounded, color: _green, size: 15),
        const SizedBox(width: 6),
        Text(isCurrentMonth ? '${_store.currentStreak}-day streak' : 'Green day = app opened that day', style: const TextStyle(color: _silver, fontSize: 11)),
      ]),
    ]);
  }

  Widget _monthTotals(int months) {
    final now = DateTime.now();
    final rows = <Widget>[];
    var totalOpened = 0;
    for (var i = 0; i < months; i++) {
      final month = DateTime(now.year, now.month - i, 1);
      final days = PracticeStore.daysInMonth(month.year, month.month);
      final opened = _store.openedCountInMonth(month.year, month.month);
      totalOpened += opened;
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Text('${_monthNames[month.month - 1]} ${month.year}', style: const TextStyle(color: _white, fontSize: 12, fontWeight: FontWeight.w600)), const Spacer(), Text('$opened/$days days', style: const TextStyle(color: _muted, fontSize: 11))]),
          const SizedBox(height: 7),
          ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: days == 0 ? 0 : opened / days, minHeight: 5, backgroundColor: const Color(0xFF343438), valueColor: const AlwaysStoppedAnimation<Color>(_green))),
        ]),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$totalOpened days opened in the last $months months', style: const TextStyle(color: _silver, fontSize: 12, fontWeight: FontWeight.w600)),
      const SizedBox(height: 14),
      ...rows,
    ]);
  }
}

class _OfflineNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: _border)), child: const Row(children: [Icon(Icons.offline_bolt_outlined, color: _silver, size: 19), SizedBox(width: 10), Expanded(child: Text('Question bank works offline. Your saved progress stays on this device.', style: TextStyle(color: _muted, fontSize: 11, height: 1.4)))]));
}

class _MockPracticeCard extends StatelessWidget {
  const _MockPracticeCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: _raised,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(17), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: _border)), child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.play_arrow_rounded, color: _silver)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Quick mock interview', style: TextStyle(color: _white, fontSize: 13, fontWeight: FontWeight.w600)), SizedBox(height: 4), Text('5 random questions · rate your answers', style: TextStyle(color: _muted, fontSize: 10))])),
          const Icon(Icons.arrow_forward_rounded, color: _silver, size: 17),
        ]))),
      );
}


class _MockInterviewScreen extends StatefulWidget {
  const _MockInterviewScreen();
  @override
  State<_MockInterviewScreen> createState() => _MockInterviewScreenState();
}

class _MockInterviewScreenState extends State<_MockInterviewScreen> {
  late final List<PlacementQuestion> _sessionQuestions;
  final List<int> _ratings = [];
  int _index = 0;
  bool _showAnswer = false;
  bool _hinglish = false;

  @override
  void initState() {
    super.initState();
    final pool = placementQuestions.toList()..shuffle(Random());
    _sessionQuestions = pool.take(min(5, pool.length)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final question = _sessionQuestions[_index];
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(title: const Text('Quick mock interview'), backgroundColor: _background),
      body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(21, 12, 21, 28), children: [
        Row(children: [Expanded(child: Text('QUESTION ${_index + 1} OF ${_sessionQuestions.length}', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700))), Text('${(_index / _sessionQuestions.length * 100).round()}%', style: const TextStyle(color: _silver, fontSize: 11))]),
        const SizedBox(height: 10),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: (_index + 1) / _sessionQuestions.length, minHeight: 4, backgroundColor: _raised, valueColor: const AlwaysStoppedAnimation<Color>(_silver))),
        const SizedBox(height: 29),
        AnimatedSwitcher(duration: const Duration(milliseconds: 240), child: Text(question.question, key: ValueKey(question.id), style: const TextStyle(color: _white, fontSize: 23, height: 1.3, fontWeight: FontWeight.w600))),
        const SizedBox(height: 13),
        Text('${placementSections[int.parse(question.section)].name}  ·  ${question.difficulty.toUpperCase()}', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: .4)),
        const SizedBox(height: 27),
        if (!_showAnswer) OutlinedButton.icon(onPressed: () => setState(() => _showAnswer = true), icon: const Icon(Icons.visibility_outlined), label: const Text('Reveal sample answer'), style: OutlinedButton.styleFrom(foregroundColor: _white, side: const BorderSide(color: _border), minimumSize: const Size.fromHeight(49), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))
        else ...[
          Row(children: [const Expanded(child: Text('SAMPLE ANSWER', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w700))), _LanguageMini(label: 'EN', active: !_hinglish, onTap: () => setState(() => _hinglish = false)), const SizedBox(width: 6), _LanguageMini(label: 'HI', active: _hinglish, onTap: () => setState(() => _hinglish = true))]),
          const SizedBox(height: 10),
          Container(key: ValueKey(_hinglish), padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: _border)), child: Text(_hinglish ? question.answerHinglish : question.answerEnglish, style: const TextStyle(color: _silver, fontSize: 13, height: 1.6))),
          const SizedBox(height: 24),
          const Text('RATE YOUR ANSWER', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
          const SizedBox(height: 11),
          Row(children: List.generate(5, (i) => Expanded(child: Padding(padding: EdgeInsets.only(right: i == 4 ? 0 : 8), child: _RatingButton(value: i + 1, onTap: _saveRating))))),
          const SizedBox(height: 8),
          const Text('1 = needs work     ·     5 = interview ready', style: TextStyle(color: _muted, fontSize: 10)),
        ],
      ])),
    );
  }

  void _saveRating(int rating) {
    _ratings.add(rating);
    if (_index + 1 == _sessionQuestions.length) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(settings: const RouteSettings(name: 'mock_scorecard'), builder: (_) => _MockScorecardScreen(questions: _sessionQuestions, ratings: _ratings)));
      return;
    }
    setState(() { _index++; _showAnswer = false; _hinglish = false; });
  }
}

class _LanguageMini extends StatelessWidget {
  const _LanguageMini({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: Container(width: 34, height: 28, alignment: Alignment.center, decoration: BoxDecoration(color: active ? _raised : Colors.transparent, borderRadius: BorderRadius.circular(8), border: Border.all(color: active ? _muted : _border)), child: Text(label, style: TextStyle(color: active ? _white : _muted, fontSize: 10, fontWeight: FontWeight.w600))));
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({required this.value, required this.onTap});
  final int value;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => SizedBox(height: 45, child: OutlinedButton(onPressed: () => onTap(value), style: OutlinedButton.styleFrom(foregroundColor: _silver, side: const BorderSide(color: _border), padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text('$value', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))));
}

class _MockScorecardScreen extends StatelessWidget {
  const _MockScorecardScreen({required this.questions, required this.ratings});
  final List<PlacementQuestion> questions;
  final List<int> ratings;
  @override
  Widget build(BuildContext context) {
    final total = ratings.fold<int>(0, (sum, value) => sum + value);
    final average = ratings.isEmpty ? 0.0 : total / ratings.length;
    return Scaffold(backgroundColor: _background, appBar: AppBar(title: const Text('Mock scorecard')), body: ListView(padding: const EdgeInsets.all(21), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [_raised, _surface]), borderRadius: BorderRadius.circular(20), border: Border.all(color: _border)), child: Column(children: [const Icon(Icons.auto_graph_rounded, color: _silver, size: 26), const SizedBox(height: 12), Text(average.toStringAsFixed(1), style: const TextStyle(color: _white, fontSize: 42, fontWeight: FontWeight.w600)), const Text('AVERAGE SELF-RATING / 5', style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.5))])),
      const SizedBox(height: 24),
      const Text('SESSION REVIEW', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      ...List.generate(questions.length, (i) => Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)), child: Row(children: [Expanded(child: Text(questions[i].question, style: const TextStyle(color: _white, fontSize: 12.5, height: 1.35))), const SizedBox(width: 10), Text('${ratings[i]}/5', style: const TextStyle(color: _silver, fontSize: 13, fontWeight: FontWeight.w700))]))),
      const SizedBox(height: 12),
      SizedBox(height: 49, child: FilledButton(onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst), style: FilledButton.styleFrom(backgroundColor: _silver, foregroundColor: _background, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Back to home'))),
    ]));
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();
  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor: _background, appBar: AppBar(title: const Text('Settings')), body: Padding(padding: const EdgeInsets.all(21), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('APP PREFERENCES', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
    const SizedBox(height: 13),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)), child: const Row(children: [Icon(Icons.dark_mode_outlined, color: _silver), SizedBox(width: 12), Expanded(child: Text('Black & silver theme', style: TextStyle(color: _white, fontSize: 14))), Text('ON', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.2))])),
    const SizedBox(height: 11),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)), child: const Row(children: [Icon(Icons.cloud_off_outlined, color: _silver), SizedBox(width: 12), Expanded(child: Text('Questions available offline', style: TextStyle(color: _white, fontSize: 14)))])),
    const SizedBox(height: 11),
    const _NotificationSettings(),
    const SizedBox(height: 11),
    const _PackUpdateSettings(),
    const SizedBox(height: 24),
    const Text('PROGRESS', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
    const SizedBox(height: 10),
    OutlinedButton.icon(onPressed: () => _confirmReset(context), icon: const Icon(Icons.restart_alt_rounded), label: const Text('Reset completed and revise marks'), style: OutlinedButton.styleFrom(foregroundColor: _silver, side: const BorderSide(color: _border), minimumSize: const Size.fromHeight(49), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
    const SizedBox(height: 25),
    const Text('Fynn', style: TextStyle(color: _muted, fontSize: 12)),
  ])));

  Future<void> _confirmReset(BuildContext context) async {
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(backgroundColor: _surface, title: const Text('Reset progress?'), content: const Text('Completed and revise marks will be cleared from this device.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset'))]));
    if (confirm == true) await PracticeStore.instance.resetProgress();
  }
}


/// Notifications on/off + test button. Max 2/day, quiet hours
/// 11pm-7am — the copy says so, so the user trusts the switch.
class _NotificationSettings extends StatefulWidget {
  const _NotificationSettings();
  @override
  State<_NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<_NotificationSettings> {
  bool? _enabled;
  @override
  void initState() {
    super.initState();
    notificationsEnabled().then((v) {
      if (mounted) setState(() => _enabled = v);
    });
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.notifications_outlined, color: _silver),
            const SizedBox(width: 12),
            const Expanded(child: Text('Notifications', style: TextStyle(color: _white, fontSize: 14))),
            Switch(
              value: _enabled ?? true,
              activeThumbColor: _green,
              onChanged: (v) async {
                setState(() => _enabled = v);
                await setNotificationsEnabled(v);
                if (v) {
                  await requestNotificationPermission();
                  await scheduleEngagementNotifications();
                }
              },
            ),
          ]),
          const Text('Subah 9 baje Question of the Day, streak aur drive reminders. Din me zyada se zyada 2, raat 11 se subah 7 tak bilkul nahi.',
              style: TextStyle(color: _muted, fontSize: 11, height: 1.45)),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await sendTestNotification();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(ok
                    ? 'Test notification bhej diya — upar dekho.'
                    : 'Notification permission band hai. Phone Settings > Apps > Fynn > Notifications on karo.'),
              ));
            },
            icon: const Icon(Icons.send_outlined, size: 16),
            label: const Text('Test notification bhejo'),
            style: OutlinedButton.styleFrom(foregroundColor: _silver, side: const BorderSide(color: _border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ]),
      );
}

/// Manual question-pack check. Internet is used only when tapped.
class _PackUpdateSettings extends StatefulWidget {
  const _PackUpdateSettings();
  @override
  State<_PackUpdateSettings> createState() => _PackUpdateSettingsState();
}

class _PackUpdateSettingsState extends State<_PackUpdateSettings> {
  bool _checking = false;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.system_update_outlined, color: _silver), SizedBox(width: 12), Expanded(child: Text('Question updates', style: TextStyle(color: _white, fontSize: 14)))]),
          const SizedBox(height: 6),
          Text('Pack v${QuestionPackStore.instance.version} installed. Naye sawal bina app update kiye aa sakte hain — check karne par hi internet use hoga.',
              style: const TextStyle(color: _muted, fontSize: 11, height: 1.45)),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _checking
                ? null
                : () async {
                    setState(() => _checking = true);
                    final outcome = await QuestionPackStore.instance.checkForUpdates();
                    if (!mounted) return;
                    setState(() => _checking = false);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(outcome.message)));
                  },
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text(_checking ? 'Check kar raha hun…' : 'Naye sawal check karo'),
            style: OutlinedButton.styleFrom(foregroundColor: _silver, side: const BorderSide(color: _border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ]),
      );
}

class _ReviseTodayCard extends StatelessWidget {
  const _ReviseTodayCard({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: _green)),
            child: Row(children: [
              const Icon(Icons.replay_rounded, color: _green, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Revise today: $count ${count == 1 ? 'question' : 'questions'}', style: const TextStyle(color: _white, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  const Text('Weak wale questions wapas aaye hain. 2 minute lagega.', style: TextStyle(color: _muted, fontSize: 11, height: 1.35)),
                ]),
              ),
              const Icon(Icons.arrow_outward_rounded, color: _muted, size: 16),
            ]),
          ),
        ),
      );
}
