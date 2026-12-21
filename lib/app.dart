import 'dart:math';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/question_bank.dart';
import 'screens/companies_screen.dart';
import 'screens/home_screen.dart';
import 'screens/question_bank_screen.dart';
import 'screens/streak_screens.dart';
import 'screens/tools_screen.dart';
import 'screens/username_screen.dart';
import 'features/question_packs.dart';
import 'features/app_update.dart';
import 'state/notifications.dart';
import 'state/practice_store.dart';
import 'state/question_of_day.dart';
import 'state/user_data.dart';
import 'widgets/glass_switch.dart';
import 'widgets/glass_button.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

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
          colorScheme: const ColorScheme.dark(
              primary: _silver,
              secondary: _muted,
              surface: _surface,
              onSurface: _white),
          appBarTheme: const AppBarTheme(
              foregroundColor: _white, backgroundColor: _background),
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

class _FynnExperienceState extends State<_FynnExperience>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2600))
      ..forward();
    _maybeAskUsername();
  }

  // Username first: new users on first launch, existing users once
  // after the update that adds it. Nothing else is touched.
  Future<void> _maybeAskUsername() async {
    await Future<void>.delayed(const Duration(milliseconds: 2750));
    if (!mounted) return;
    if (!UserProfile.hasUsername) await UserProfile.load();
    if (!mounted) return;
    if (!UserProfile.hasUsername) {
      final store = PracticeStore.instance;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'username'),
        fullscreenDialog: true,
        builder: (_) => UsernameScreen(
            hasProgress: store.done.isNotEmpty || store.currentStreak > 0),
      ));
    }
    _maybeShowStreak(skipDelay: true);
  }

  // Streak celebration on app open, once per day only — Continue
  // dismisses it and it stays away until tomorrow.
  Future<void> _maybeShowStreak({bool skipDelay = false}) async {
    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 2750));
    }
    if (!mounted || PracticeStore.instance.currentStreak < 1) return;
    final prefs = await SharedPreferences.getInstance();
    final today = PracticeStore.dateKey(DateTime.now());
    if (prefs.getString('fynn_streak_shown_v1') == today) return;
    await prefs.setString('fynn_streak_shown_v1', today);
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'streak'),
      fullscreenDialog: true,
      builder: (_) => const StreakCelebrationScreen(),
    ));
  }

  // Android may keep the process alive in recents overnight, so main()
  // does not rerun the next day. Record the open on every resume too,
  // otherwise today never lands in activityDays and the streak stalls.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      PracticeStore.instance.recordAppOpen();
      DataGuard.writeBackup();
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
            opacity: CurvedAnimation(
                parent: _controller,
                curve: const Interval(.82, 1, curve: Curves.easeOut)),
            child: SlideTransition(
              position: Tween<Offset>(
                      begin: const Offset(0, .035), end: Offset.zero)
                  .animate(CurvedAnimation(
                      parent: _controller,
                      curve:
                          const Interval(.82, 1, curve: Curves.easeOutCubic))),
              child: const _MainShell(),
            ),
          ),
          IgnorePointer(
            child: FadeTransition(
              opacity: Tween<double>(begin: 1, end: 0).animate(CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(.78, .98, curve: Curves.easeInOut))),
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
    final mark = CurvedAnimation(
        parent: controller,
        curve: const Interval(.12, .61, curve: Curves.easeInOutCubic));
    final word = CurvedAnimation(
        parent: controller,
        curve: const Interval(.53, .74, curve: Curves.easeOut));
    return Container(
      color: _background,
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          FadeTransition(
              opacity: mark,
              child: ScaleTransition(
                  scale: Tween<double>(begin: .92, end: 1).animate(mark),
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.asset('assets/fynn-logo.webp',
                          width: 132, height: 132, fit: BoxFit.cover)))),
          const SizedBox(height: 17),
          FadeTransition(
              opacity: word,
              child: const Text('Fynn',
                  style: TextStyle(
                      color: _white,
                      fontSize: 27,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w500))),
        ]),
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();
  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tab = 0;

  // Floating iOS 26 Liquid Glass bottom tab bar from Home_Screen.zip:
  // glass pill container, selected tab on a brighter glass pill.
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0B0E14),
        extendBody: true,
        body: IndexedStack(
          index: _tab,
          children: [
            HomeScreen(
                onSettings: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        settings: const RouteSettings(name: 'settings'),
                        builder: (_) => const _SettingsScreen()))),
            QuestionBankScreen(
                title: 'Questions',
                showBackButton: false,
                showSections: true,
                onSettings: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        settings: const RouteSettings(name: 'settings'),
                        builder: (_) => const _SettingsScreen()))),
            const CompaniesScreen(),
            ToolsScreen(
                onSettings: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        settings: const RouteSettings(name: 'settings'),
                        builder: (_) => const _SettingsScreen()))),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Color(0xCC0B0E14),
                Color(0xFF0B0E14)
              ],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: SafeArea(
            top: false,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: const Alignment(-0.6, -1),
                  end: const Alignment(0.6, 1),
                  colors: [
                    Colors.white.withValues(alpha: 0.13),
                    Colors.white.withValues(alpha: 0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x5C000000),
                      blurRadius: 36,
                      offset: Offset(0, 16)),
                ],
              ),
              padding: const EdgeInsets.all(4),
              child: Row(children: [
                for (final (index, icon, label) in [
                  (0, Icons.home_rounded, 'Home'),
                  (1, Icons.quiz_rounded, 'Questions'),
                  (2, Icons.business_rounded, 'Company'),
                  (3, Icons.grid_view_rounded, 'Tools'),
                ])
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _tab = index),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        decoration: _tab == index
                            ? BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.20),
                                    Colors.white.withValues(alpha: 0.08),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.28)),
                              )
                            : null,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(icon,
                              size: 18,
                              color: _tab == index
                                  ? Colors.white
                                  : const Color(0xFFC1C6D7)),
                          const SizedBox(height: 2),
                          Text(label,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: _tab == index
                                      ? Colors.white
                                      : const Color(0xFFC1C6D7))),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ),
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
      appBar: AppBar(
          title: const Text('Quick mock interview'),
          backgroundColor: _background),
      body: SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(21, 12, 21, 28),
              children: [
            Row(children: [
              Expanded(
                  child: Text(
                      'QUESTION ${_index + 1} OF ${_sessionQuestions.length}',
                      style: const TextStyle(
                          color: _muted,
                          fontSize: 10,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700))),
              Text('${(_index / _sessionQuestions.length * 100).round()}%',
                  style: const TextStyle(color: _silver, fontSize: 11))
            ]),
            const SizedBox(height: 10),
            ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: (_index + 1) / _sessionQuestions.length,
                    minHeight: 4,
                    backgroundColor: _raised,
                    valueColor: const AlwaysStoppedAnimation<Color>(_silver))),
            const SizedBox(height: 29),
            AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: Text(question.question,
                    key: ValueKey(question.id),
                    style: const TextStyle(
                        color: _white,
                        fontSize: 23,
                        height: 1.3,
                        fontWeight: FontWeight.w600))),
            const SizedBox(height: 13),
            Text(
                '${placementSections[int.parse(question.section)].name}  ·  ${question.difficulty.toUpperCase()}',
                style: const TextStyle(
                    color: _muted, fontSize: 10, letterSpacing: .4)),
            const SizedBox(height: 27),
            if (!_showAnswer)
              OutlinedButton.icon(
                  onPressed: () => setState(() => _showAnswer = true),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Reveal sample answer'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: _white,
                      side: const BorderSide(color: _border),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))))
            else ...[
              Row(children: [
                const Expanded(
                    child: Text('SAMPLE ANSWER',
                        style: TextStyle(
                            color: _muted,
                            fontSize: 10,
                            letterSpacing: 1.3,
                            fontWeight: FontWeight.w700))),
                _LanguageMini(
                    label: 'EN',
                    active: !_hinglish,
                    onTap: () => setState(() => _hinglish = false)),
                const SizedBox(width: 6),
                _LanguageMini(
                    label: 'HI',
                    active: _hinglish,
                    onTap: () => setState(() => _hinglish = true))
              ]),
              const SizedBox(height: 10),
              Container(
                  key: ValueKey(_hinglish),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: _border)),
                  child: Text(
                      _hinglish
                          ? question.answerHinglish
                          : question.answerEnglish,
                      style: const TextStyle(
                          color: _silver, fontSize: 13, height: 1.6))),
              const SizedBox(height: 24),
              const Text('RATE YOUR ANSWER',
                  style: TextStyle(
                      color: _muted,
                      fontSize: 10,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 11),
              Row(
                  children: List.generate(
                      5,
                      (i) => Expanded(
                          child: Padding(
                              padding: EdgeInsets.only(right: i == 4 ? 0 : 8),
                              child: _RatingButton(
                                  value: i + 1, onTap: _saveRating))))),
              const SizedBox(height: 8),
              const Text('1 = needs work     ·     5 = interview ready',
                  style: TextStyle(color: _muted, fontSize: 10)),
            ],
          ])),
    );
  }

  void _saveRating(int rating) {
    _ratings.add(rating);
    if (_index + 1 == _sessionQuestions.length) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'mock_scorecard'),
          builder: (_) => _MockScorecardScreen(
              questions: _sessionQuestions, ratings: _ratings)));
      return;
    }
    setState(() {
      _index++;
      _showAnswer = false;
      _hinglish = false;
    });
  }
}

class _LanguageMini extends StatelessWidget {
  const _LanguageMini(
      {required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: Container(
          width: 34,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: active ? _raised : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: active ? _muted : _border)),
          child: Text(label,
              style: TextStyle(
                  color: active ? _white : _muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600))));
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({required this.value, required this.onTap});
  final int value;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
      height: 45,
      child: OutlinedButton(
          onPressed: () => onTap(value),
          style: OutlinedButton.styleFrom(
              foregroundColor: _silver,
              side: const BorderSide(color: _border),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: Text('$value',
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))));
}

class _MockScorecardScreen extends StatelessWidget {
  const _MockScorecardScreen({required this.questions, required this.ratings});
  final List<PlacementQuestion> questions;
  final List<int> ratings;
  @override
  Widget build(BuildContext context) {
    final total = ratings.fold<int>(0, (sum, value) => sum + value);
    final average = ratings.isEmpty ? 0.0 : total / ratings.length;
    return Scaffold(
        backgroundColor: _background,
        appBar: AppBar(title: const Text('Mock scorecard')),
        body: ListView(padding: const EdgeInsets.all(21), children: [
          Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_raised, _surface]),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _border)),
              child: Column(children: [
                const Icon(Icons.auto_graph_rounded, color: _silver, size: 26),
                const SizedBox(height: 12),
                Text(average.toStringAsFixed(1),
                    style: const TextStyle(
                        color: _white,
                        fontSize: 42,
                        fontWeight: FontWeight.w600)),
                const Text('AVERAGE SELF-RATING / 5',
                    style: TextStyle(
                        color: _muted, fontSize: 9, letterSpacing: 1.5))
              ])),
          const SizedBox(height: 24),
          const Text('SESSION REVIEW',
              style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...List.generate(
              questions.length,
              (i) => Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _border)),
                  child: Row(children: [
                    Expanded(
                        child: Text(questions[i].question,
                            style: const TextStyle(
                                color: _white, fontSize: 12.5, height: 1.35))),
                    const SizedBox(width: 10),
                    Text('${ratings[i]}/5',
                        style: const TextStyle(
                            color: _silver,
                            fontSize: 13,
                            fontWeight: FontWeight.w700))
                  ]))),
          const SizedBox(height: 12),
          SizedBox(
              height: 49,
              child: GlassButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  style: FilledButton.styleFrom(
                      backgroundColor: _silver,
                      foregroundColor: _background,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  child: const Text('Back to home'))),
        ]));
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: _background,
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('APP PREFERENCES',
                style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border)),
                child: const Row(children: [
                  Icon(Icons.cloud_off_outlined, color: _silver, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                      child: Text('Questions available offline',
                          style: TextStyle(color: _white, fontSize: 14)))
                ])),
            const SizedBox(height: 12),
            const _NotificationSettings(),
            const SizedBox(height: 12),
            const _PackUpdateSettings(),
            const SizedBox(height: 24),
            const Text('PROGRESS',
                style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
                onPressed: () => _confirmReset(context),
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Reset completed and revise marks'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: _silver,
                    side: const BorderSide(color: _border),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)))),
            const SizedBox(height: 24),
            const Text('ABOUT',
                style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            _SettingsRow(
                icon: Icons.share_outlined,
                label: 'Share Fynn',
                onTap: () => Share.share(
                    'Preparing for placement interviews? Try Fynn — 882 interview questions with simple English + Hinglish answers, works offline. Download: https://fynn.r1shabh.me')),
            const SizedBox(height: 12),
            _SettingsRow(
                icon: Icons.lock_outline_rounded,
                label: 'Privacy Policy',
                onTap: () => launchUrl(
                    Uri.parse('https://fynn.r1shabh.me/privacy'),
                    mode: LaunchMode.externalApplication)),
            const SizedBox(height: 12),
            // Keep in sync with pubspec version.
            const Text('Fynn v1.6.0',
                style: TextStyle(color: _muted, fontSize: 12)),
          ])));

  Future<void> _confirmReset(BuildContext context) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                backgroundColor: _surface,
                title: const Text('Reset progress?'),
                content: const Text(
                    'Completed and revise marks will be cleared from this device.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Reset'))
                ]));
    if (confirm == true) await PracticeStore.instance.resetProgress();
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _border)),
          child: Row(children: [
            Icon(icon, color: _silver, size: 20),
            const SizedBox(width: 8),
            Expanded(
                child: Text(label,
                    style: const TextStyle(color: _white, fontSize: 14))),
            const Icon(Icons.chevron_right_rounded, color: _muted, size: 18)
          ])));
}

/// Notifications on/off glass switch. Max 2/day, quiet hours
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
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border)),
        child: Center(
            child: GlassSwitch(
          value: _enabled ?? true,
          label: 'Notifications',
          onChanged: (v) async {
            setState(() => _enabled = v);
            await setNotificationsEnabled(v);
            if (v) {
              await requestNotificationPermission();
              await scheduleQuestionOfDayNotifications();
              await scheduleEngagementNotifications();
            }
          },
        )),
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
  AppUpdateInfo? _update;
  String? _status;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.system_update_outlined, color: _silver, size: 20),
            SizedBox(width: 8),
            Expanded(
                child: Text('Updates',
                    style: TextStyle(color: _white, fontSize: 14)))
          ]),
          const SizedBox(height: 12),
          Text(
              'Pack v${QuestionPackStore.instance.version} installed. Tap below to get new questions. Internet is used only when you tap.',
              style:
                  const TextStyle(color: _muted, fontSize: 11, height: 1.45)),
          const SizedBox(height: 12),
          GlassButton.icon(
            height: 40,
            fontSize: 13,
            horizontalPadding: 14,
            onPressed: _checking
                ? null
                : () async {
                    setState(() {
                      _checking = true;
                      _status = null;
                    });
                    final update = await checkAppUpdate();
                    final outcome =
                        await QuestionPackStore.instance.checkForUpdates();
                    if (!mounted) return;
                    setState(() {
                      _checking = false;
                      _update = (update != null && update.updateAvailable)
                          ? update
                          : null;
                      _status = update == null
                          ? 'Could not check for updates. ${outcome.message}'
                          : update.updateAvailable
                              ? 'Version ${update.latestVersion} is available. ${outcome.message}'
                              : 'You are on the latest version. ${outcome.message}';
                    });
                  },
            icon: const Icon(Icons.refresh_rounded, size: 15),
            label: Text(_checking ? 'Checking…' : 'Check for update'),
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text(_status!,
                style:
                    const TextStyle(color: _muted, fontSize: 11, height: 1.45)),
          ],
          if (_update != null) ...[
            const SizedBox(height: 12),
            GlassButton.icon(
              height: 40,
              fontSize: 13,
              horizontalPadding: 14,
              onPressed: () => launchUrl(Uri.parse(_update!.downloadUrl),
                  mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.download_rounded, size: 15),
              label: Text('Update to v${_update!.latestVersion}'),
            ),
          ],
        ]),
      );
}
