import 'package:flutter/material.dart';

import '../data/resume_checklist.dart';
import 'aptitude_screen.dart';
import 'experiences_screen.dart';
import 'gamification_screen.dart';
import 'mock_interview_screen.dart';
import 'plan_screen.dart';
import 'resume_viva_screen.dart';
import 'resume_screen.dart';
import 'streak_screens.dart';
import 'test_patterns_screen.dart';
import 'voice_mock_screen.dart';

const _bg = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

/// Tool rows below; keep in sync when adding a tool.
const _toolCount = 10;

/// Tools tab: every tool that used to live under MORE TOOLS on Home,
/// grouped — Practice / Career / Track.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          surfaceTintColor: Colors.transparent,
          title: const Text('Tools', style: TextStyle(color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Center(child: Text('$_toolCount TOOLS', style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.2))),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(21, 8, 21, 30),
            children: [
              const _SectionLabel('PRACTICE'),
              _ToolRow(icon: Icons.timer_outlined, title: 'Full mock interview', subtitle: '10 timed questions · 90 seconds each', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'mock_interview'), builder: (_) => const FullMockInterviewScreen()))),
              const SizedBox(height: 10),
              _ToolRow(icon: Icons.mic_outlined, title: 'Voice mock', subtitle: 'Bolke jawab do · speed + filler feedback', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'voice_mock'), builder: (_) => const VoiceMockScreen()))),
              const SizedBox(height: 10),
              _ToolRow(icon: Icons.calculate_outlined, title: 'Aptitude quiz', subtitle: '10 timed questions · quants, logical, verbal', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'aptitude'), builder: (_) => const AptitudeScreen()))),
              const SizedBox(height: 10),
              _ToolRow(icon: Icons.assignment_outlined, title: 'Test patterns', subtitle: 'How each company\'s written test looks', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'test_patterns'), builder: (_) => const TestPatternsScreen()))),
              const SizedBox(height: 10),
              _ToolRow(icon: Icons.calendar_month_outlined, title: 'Drive plan', subtitle: 'Company + date chun, din-wise plan ready', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'drive_plan'), builder: (_) => const DrivePlanScreen()))),
              const SizedBox(height: 26),
              const _SectionLabel('CAREER'),
              _ToolRow(icon: Icons.work_outline_rounded, title: 'Interview experiences', subtitle: 'How hiring rounds actually work', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'experiences'), builder: (_) => const ExperiencesScreen()))),
              const SizedBox(height: 10),
              _ToolRow(icon: Icons.description_outlined, title: 'Resume checklist', subtitle: '${resumeChecklistItems.length} checks · your resume score', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'resume'), builder: (_) => const ResumeScreen()))),
              const SizedBox(height: 10),
              _ToolRow(icon: Icons.record_voice_over_outlined, title: 'Resume viva', subtitle: 'Resume paste karo, tumhare projects par sawal', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'resume_viva'), builder: (_) => const ResumeVivaScreen()))),
              const SizedBox(height: 26),
              const _SectionLabel('TRACK'),
              _ToolRow(icon: Icons.emoji_events_outlined, title: 'Your level', subtitle: 'XP, levels & badges', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'gamification'), builder: (_) => const GamificationScreen()))),
              const SizedBox(height: 10),
              _ToolRow(icon: Icons.local_fire_department_outlined, title: 'Quests & streak', subtitle: 'Monthly challenge, solo quest', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'quests'), builder: (_) => const QuestsScreen()))),
              const SizedBox(height: 10),
              _ToolRow(icon: Icons.share_outlined, title: 'Share progress', subtitle: 'Your streak card, ready to post', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'share_progress'), builder: (_) => const ShareProgressPage()))),
            ],
          ),
        ),
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(alignment: Alignment.centerLeft, child: Text(label, style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.w600))),
      );
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: _raised,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(17), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: _border)), child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: _silver)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: _white, fontSize: 13, fontWeight: FontWeight.w600)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10))])),
          const Icon(Icons.arrow_forward_rounded, color: _silver, size: 17),
        ]))),
      );
}
