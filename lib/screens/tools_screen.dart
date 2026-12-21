import 'package:flutter/material.dart';

import '../widgets/perf_glass.dart';

import '../data/resume_checklist.dart';
import '../state/user_data.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/notifications_sheet.dart';
import 'aptitude_screen.dart';
import 'experiences_screen.dart';
import 'gamification_screen.dart';
import 'home_screen.dart' show HomeAmbientBackground;
import 'mock_interview_screen.dart';
import 'plan_screen.dart';
import 'profile_screen.dart';
import 'resume_screen.dart';
import 'resume_viva_screen.dart';
import 'streak_screens.dart';
import 'test_patterns_screen.dart';
import 'voice_mock_screen.dart';

// Exact recreation of Rishabh's Tools_Screen.zip (Fynn Tools —
// LiquidGlass): floating glass pill header, Tools / 11 TOOLS title,
// PRACTICE / CAREER / TRACK sections of 2-column glass tool cards
// (Drive plan and Resume viva full-width). Real tools wired into
// every card; nothing added beyond the design.
const _bg = Color(0xFF0B0E14);
const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);
const _primaryContainer = Color(0xFF4B8EFF);
const _secondary = Color(0xFF47E266);
const _tertiary = Color(0xFFFFB595);
const _outlineVariant = Color(0xFF414755);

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

/// Tools tab: the 10 tools from the zip, grouped Practice / Career /
/// Track.
class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key, this.onSettings});
  final VoidCallback? onSettings;

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  bool _notifUnread = true;

  void _push(String name, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
          settings: RouteSettings(name: name), builder: (_) => screen));

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bg,
        body: HomeAmbientBackground(
          child: SafeArea(
            bottom: false,
            child: ListView(
              key: const PageStorageKey('tools-scroll'),
              physics: const SmoothScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                  16, 8, 16, 104 + MediaQuery.paddingOf(context).bottom),
              children: [
                RepaintBoundary(child: _header()),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text('Tools',
                              style: TextStyle(
                                  color: _onSurface,
                                  fontSize: 22,
                                  height: 28 / 22,
                                  letterSpacing: -0.3,
                                  fontWeight: FontWeight.w600)),
                        ),
                        Text('11 TOOLS',
                            style: TextStyle(
                                color: _variant,
                                fontSize: 12,
                                letterSpacing: 0.8,
                                fontFeatures: [FontFeature.tabularFigures()])),
                      ]),
                ),
                const SizedBox(height: 16),
                RevealOnScroll(
                    child: _section('PRACTICE', [
                  _Tool(
                      icon: Icons.timer_rounded,
                      color: _primary,
                      title: 'Full mock interview',
                      subtitle: '10 timed questions · 90s each',
                      onTap: () => _push(
                          'mock_interview', const FullMockInterviewScreen())),
                  _Tool(
                      icon: Icons.mic_rounded,
                      color: _secondary,
                      title: 'Voice mock',
                      subtitle: 'Answer out loud · filler feedback',
                      onTap: () =>
                          _push('voice_mock', const VoiceMockScreen())),
                  _Tool(
                      icon: Icons.calculate_rounded,
                      color: _tertiary,
                      title: 'Aptitude quiz',
                      subtitle: 'Quants, logical & verbal',
                      onTap: () => _push('aptitude', const AptitudeScreen())),
                  _Tool(
                      icon: Icons.assignment_rounded,
                      color: _primary,
                      title: 'Test patterns',
                      subtitle: 'Company written test formats',
                      onTap: () =>
                          _push('test_patterns', const TestPatternsScreen())),
                ])),
                const SizedBox(height: 8),
                RevealOnScroll(
                    delayMs: 60,
                    child: _wideTool(
                        icon: Icons.calendar_month_rounded,
                        color: _secondary,
                        title: 'Drive plan',
                        subtitle: 'Choose company + date, day-wise plan ready',
                        onTap: () =>
                            _push('drive_plan', const DrivePlanScreen()))),
                const SizedBox(height: 16),
                RevealOnScroll(
                    delayMs: 90,
                    child: _section('CAREER', [
                      _Tool(
                          icon: Icons.work_rounded,
                          color: _primary,
                          title: 'Interview experiences',
                          subtitle: 'How hiring rounds work',
                          onTap: () =>
                              _push('experiences', const ExperiencesScreen())),
                      _Tool(
                          icon: Icons.description_rounded,
                          color: _secondary,
                          title: 'Resume checklist',
                          subtitle:
                              '${resumeChecklistItems.length} checks · resume score',
                          onTap: () => _push('resume', const ResumeScreen())),
                    ])),
                const SizedBox(height: 8),
                RevealOnScroll(
                    delayMs: 120,
                    child: _wideTool(
                        icon: Icons.record_voice_over_rounded,
                        color: _tertiary,
                        title: 'Resume viva',
                        subtitle:
                            'Paste your resume, questions on your projects',
                        onTap: () =>
                            _push('resume_viva', const ResumeVivaScreen()))),
                const SizedBox(height: 16),
                RevealOnScroll(
                    delayMs: 150,
                    child: _section('TRACK', [
                      _Tool(
                          icon: Icons.emoji_events_rounded,
                          color: _tertiary,
                          title: 'Your level',
                          subtitle: 'XP, levels & badges',
                          onTap: () => _push(
                              'gamification', const GamificationScreen())),
                      _Tool(
                          icon: Icons.local_fire_department_rounded,
                          color: _secondary,
                          title: 'My Journey',
                          subtitle: 'Quests, daily target & streak',
                          onTap: () => _push('quests', const QuestsScreen())),
                    ])),
                const SizedBox(height: 8),
                RevealOnScroll(
                    delayMs: 180,
                    child: _wideTool(
                        icon: Icons.share_rounded,
                        color: _primary,
                        title: 'Share progress',
                        subtitle: 'Your level card · 5 levels',
                        onTap: () => _push(
                            'share_progress', const ShareProgressPage()))),
              ],
            ),
          ),
        ),
      );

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

  // ---- Section: label + 2-column card grid.
  Widget _section(String label, List<_Tool> tools) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(label,
                style: const TextStyle(
                    color: _variant, fontSize: 12, letterSpacing: 0.8)),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < tools.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _toolCard(tools[i])),
                    const SizedBox(width: 8),
                    Expanded(
                        child: i + 1 < tools.length
                            ? _toolCard(tools[i + 1])
                            : const SizedBox.shrink()),
                  ]),
            ),
          ],
        ],
      );

  Widget _iconChip(IconData icon, Color color) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Icon(icon, color: color, size: 20),
      );

  Widget _toolCard(_Tool tool) => glassCard(
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: tool.onTap,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: _glass(),
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _iconChip(tool.icon, tool.color),
                          const Icon(Icons.north_east_rounded,
                              color: _variant, size: 16),
                        ]),
                    const SizedBox(height: 12),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tool.title,
                              style: const TextStyle(
                                  color: _onSurface,
                                  fontSize: 15,
                                  height: 20 / 15,
                                  letterSpacing: -0.1,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(tool.subtitle,
                              style: const TextStyle(
                                  color: _variant,
                                  fontSize: 12,
                                  height: 16 / 12)),
                        ]),
                  ]),
            ),
          ),
        ),
        24,
      );

  Widget _wideTool(
          {required IconData icon,
          required Color color,
          required String title,
          required String subtitle,
          required VoidCallback onTap}) =>
      glassCard(
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: _glass(),
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                _iconChip(icon, color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                color: _onSurface,
                                fontSize: 15,
                                height: 20 / 15,
                                letterSpacing: -0.1,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(subtitle,
                            style: const TextStyle(
                                color: _variant,
                                fontSize: 12,
                                height: 16 / 12)),
                      ]),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.north_east_rounded, color: _variant, size: 16),
              ]),
            ),
          ),
        ),
        24,
      );
}

class _Tool {
  const _Tool(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}
