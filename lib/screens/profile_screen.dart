import 'dart:convert';

import 'package:flutter/material.dart';

import '../widgets/perf_glass.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/cloud_backup.dart';
import '../state/gamification.dart';
import '../state/practice_store.dart';
import '../state/user_data.dart';
import '../widgets/scroll_reveal.dart';
import 'streak_screens.dart';

// Exact recreation of Rishabh's Student Profile — LiquidGlass code:
// ambient blue/green glow bg, floating glass pill header, glass identity
// hero, 3 glass metric tiles, stat drawer, segmented pill tabs
// (Details / Links / Badges), inset grouped glass form, year + track
// chips, badge grid, floating glass CTA, avatar + student-card modals.
const _bg = Color(0xFF0B0E14);
const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);
const _primaryContainer = Color(0xFF4B8EFF);
const _secondary = Color(0xFF47E266);
const _tertiary = Color(0xFFFFB595);
const _outlineVariant = Color(0xFF414755);
const _surfaceHigh = Color(0xFF282A2F);
const _surfaceHighest = Color(0xFF33353A);

// Exact avatar images from Rishabh's Profile_screen.zip.
const _avatars = [
  ('cat', 'Cool Cat', 'assets/profile-cat.jpg'),
  ('fox', 'Coder Fox', 'assets/profile-fox.jpg'),
  ('owl', 'Grad Owl', 'assets/profile-owl.jpg'),
  ('cat2', 'Green Cat', 'assets/cat-level2.webp'),
  ('cat5', 'Legend Cat', 'assets/cat-level5.webp'),
];
const _years = ['1st year', '2nd year', '3rd year', '4th year', 'Passed out'];
const _tracks = ['SDE Intern', 'Full-Stack', 'Data & ML', 'Core CS'];
const _statuses = [
  ('Open to Internships', Icons.work_outline_rounded),
  ('Interview Prep', Icons.psychology_outlined),
  ('Building Projects', Icons.code_rounded),
];

BoxDecoration _glass({double radius = 24, bool subtle = false}) =>
    BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: subtle ? 0.10 : 0.13),
          Colors.white.withValues(alpha: subtle ? 0.03 : 0.04),
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
          color: Colors.white.withValues(alpha: subtle ? 0.16 : 0.20)),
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

BoxDecoration _cta({double radius = 999}) => BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xEB0058BC), Color(0xF5004493)],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0x73ADC6FF)),
      boxShadow: const [
        BoxShadow(
            color: Color(0x73004493), blurRadius: 28, offset: Offset(0, 10)),
      ],
    );

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _username =
      TextEditingController(text: UserProfile.username.value ?? '');
  final _email = TextEditingController(text: UserProfile.email.value ?? '');
  final _college = TextEditingController(text: UserProfile.college.value ?? '');
  final _branch = TextEditingController(text: UserProfile.branch.value ?? '');
  final _linkedin =
      TextEditingController(text: UserProfile.linkedin.value ?? '');
  final _github = TextEditingController(text: UserProfile.github.value ?? '');
  String? _year = UserProfile.year.value;
  final _focusNodes = <TextEditingController, FocusNode>{};
  final _editing = <TextEditingController>{};
  String? _error;
  bool _saving = false;
  int _xp = 0;
  int _tab = 0;
  int _statusIdx = 0;
  String? _statKey;
  late final Set<String> _selectedTracks = {...UserProfile.tracks.value};

  @override
  void initState() {
    super.initState();
    final saved = UserProfile.status.value;
    final i = _statuses.indexWhere((s) => s.$1 == saved);
    if (i >= 0) _statusIdx = i;
    for (final c in [
      _username,
      _college,
      _branch,
      _email,
      _linkedin,
      _github
    ]) {
      c.addListener(() => setState(() {}));
    }
    Gamification.refreshXp();
    Gamification.xpNotifier.addListener(_onXp);
  }

  void _onXp() {
    if (mounted) setState(() => _xp = Gamification.xpNotifier.value);
  }

  @override
  void dispose() {
    Gamification.xpNotifier.removeListener(_onXp);
    for (final c in [
      _username,
      _email,
      _college,
      _branch,
      _linkedin,
      _github
    ]) {
      c.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  int get _completeness {
    final inputs = [_username, _email, _college, _branch, _linkedin, _github];
    final filled = inputs.where((c) => c.text.trim().isNotEmpty).length;
    return (filled / inputs.length * 100).round();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF1D2026),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.28))),
      content: Row(children: [
        const Icon(Icons.check_circle_outline_rounded,
            color: _secondary, size: 18),
        const SizedBox(width: 8),
        Text(msg, style: const TextStyle(color: _onSurface, fontSize: 10)),
      ]),
    ));
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 70);
    if (picked == null) return;
    await UserProfile.savePhoto(base64Encode(await picked.readAsBytes()));
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final error = UserProfile.validate(_username.text) ??
        UserProfile.validateEmail(_email.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    // Signed in and name changed? It must stay unique across users.
    if (CloudBackup.normalizeUsername(_username.text) !=
        CloudBackup.normalizeUsername(UserProfile.username.value ?? '')) {
      final claimed = await CloudBackup.claimUsername(_username.text);
      if (claimed == false) {
        if (mounted) {
          setState(() {
            _saving = false;
            _error = 'That username is taken. Try another one.';
          });
        }
        return;
      }
    }
    await UserProfile.save(_username.text);
    CloudBackup.backupSoon();
    await UserProfile.saveEmail(_email.text);
    await UserProfile.saveField(
        UserProfile.collegeKey, UserProfile.college, _college.text);
    await UserProfile.saveField(
        UserProfile.branchKey, UserProfile.branch, _branch.text);
    await UserProfile.saveField(
        UserProfile.yearKey, UserProfile.year, _year ?? '');
    await UserProfile.saveField(
        UserProfile.linkedinKey, UserProfile.linkedin, _linkedin.text);
    await UserProfile.saveField(
        UserProfile.githubKey, UserProfile.github, _github.text);
    await UserProfile.saveField(
        UserProfile.statusKey, UserProfile.status, _statuses[_statusIdx].$1);
    await UserProfile.saveTracks(_selectedTracks.toList());
    if (!mounted) return;
    setState(() => _saving = false);
    _toast('Profile saved on your phone');
  }

  Widget _avatar(int level, double size) {
    return ValueListenableBuilder<String?>(
      valueListenable: UserProfile.photoBase64,
      builder: (_, photo, __) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _primary.withValues(alpha: 0.5)),
          color: _primary.withValues(alpha: 0.3),
          image: photo != null
              ? DecorationImage(
                  image: ResizeImage(MemoryImage(base64Decode(photo)),
                      width: (size * 2).round(), height: (size * 2).round()),
                  fit: BoxFit.cover)
              : null,
        ),
        child: photo == null
            ? ClipOval(
                child: Image.asset(
                  _avatars
                      .firstWhere((a) => a.$1 == UserProfile.avatar.value,
                          orElse: () => _avatars.first)
                      .$3,
                  width: size,
                  height: size,
                  cacheWidth: (size * 2).round(),
                  cacheHeight: (size * 2).round(),
                  fit: BoxFit.cover,
                ),
              )
            : null,
      ),
    );
  }

  void _avatarModal(int level) {
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: fynnSheetAnimation,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: blurredSheet(
          Container(
            padding: const EdgeInsets.all(20),
            decoration: _glass(),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Choose your avatar',
                    style: TextStyle(
                        color: _onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
                IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded,
                        color: _variant, size: 20)),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                for (final (id, label, asset) in _avatars) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        Navigator.pop(ctx);
                        await UserProfile.savePhoto(null);
                        await UserProfile.saveField(
                            UserProfile.avatarKey, UserProfile.avatar, id);
                        if (mounted) setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            Colors.white.withValues(alpha: 0.10),
                            Colors.white.withValues(alpha: 0.03),
                          ]),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: (UserProfile.avatar.value ?? 'cat') == id
                                  ? _primary
                                  : Colors.transparent,
                              width: 2),
                        ),
                        child: Column(children: [
                          ClipOval(
                            child: Image.asset(asset,
                                width: 48,
                                height: 48,
                                cacheWidth: 96,
                                cacheHeight: 96,
                                fit: BoxFit.cover),
                          ),
                          const SizedBox(height: 4),
                          Text(label,
                              style: const TextStyle(
                                  color: _onSurface, fontSize: 12)),
                        ]),
                      ),
                    ),
                  ),
                  if (id != 'cat5') const SizedBox(width: 8),
                ],
              ]),
              const SizedBox(height: 8),
            ]),
          ),
          24,
          sigma: 18,
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {bool divider = true, TextInputType? keyboard, Widget? trailing}) {
    final editing = _editing.contains(c);
    final focusNode = _focusNodes.putIfAbsent(c, FocusNode.new);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: divider
            ? Border(
                bottom:
                    BorderSide(color: _outlineVariant.withValues(alpha: 0.25)))
            : null,
      ),
      child: Row(children: [
        Icon(icon, color: _primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: _variant, fontSize: 12)),
            TextField(
              controller: c,
              focusNode: focusNode,
              readOnly: !editing,
              keyboardType: keyboard,
              style: const TextStyle(color: _onSurface, fontSize: 14),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ]),
        ),
        if (trailing != null) trailing,
        GestureDetector(
          key: ValueKey('edit-$label'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() => _editing.add(c));
            c.selection = TextSelection.collapsed(offset: c.text.length);
            focusNode.requestFocus();
          },
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Icon(Icons.edit_outlined,
                color: editing ? _primary : _variant.withValues(alpha: 0.55),
                size: 14),
          ),
        ),
      ]),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: selected
            ? _cta()
            : BoxDecoration(
                color: _surfaceHigh.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(999),
                border:
                    Border.all(color: _outlineVariant.withValues(alpha: 0.4)),
              ),
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.white : _onSurface,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = PracticeStore.instance;
    final level = Gamification.levelForXp(_xp);
    final since = UserProfile.memberSince.value;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final collegeBranch = [
      if (_college.text.trim().isNotEmpty) _college.text.trim(),
      if (_branch.text.trim().isNotEmpty) _branch.text.trim(),
    ].join(' · ');
    final statDetails = {
      'xp': (
        'XP Breakdown',
        'Earn XP by solving DSA, Aptitude, and Core CS placement questions. Reach 500 XP for Level 2.'
      ),
      'streak': (
        'Daily Streak',
        'Solve at least 1 placement question every day to light up your streak flame.'
      ),
      'questions': (
        'Questions Done',
        'Track your solved count across Arrays, Trees, DBMS, OS, and Quantitative Aptitude.'
      ),
    };

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(children: [
        // apple-ambient-bg radial glows
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _bg,
              gradient: RadialGradient(
                center: const Alignment(-0.7, -0.9),
                radius: 1.1,
                colors: [const Color(0x47007AFF), Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.85, -0.65),
                radius: 0.9,
                colors: [const Color(0x2938BDF8), Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, 1.05),
                radius: 1.0,
                colors: [const Color(0x1F30D158), Colors.transparent],
              ),
            ),
          ),
        ),
        SafeArea(
          child: ListView(
            physics: const SmoothScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 128),
            children: [
              // Floating glass pill navigation
              glassCard(
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: _pill(),
                  child: Row(children: [
                    const Expanded(
                      child: Text('Profile',
                          style: TextStyle(
                              color: _onSurface,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.3)),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              settings:
                                  const RouteSettings(name: 'share_progress'),
                              builder: (_) => const ShareProgressPage())),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.share_rounded,
                            color: _onSurface, size: 20),
                      ),
                    ),
                  ]),
                ),
                999,
              ),
              const SizedBox(height: 16),
              // Identity hero card
              glassCard(
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _glass(),
                  child: Column(children: [
                    Row(children: [
                      GestureDetector(
                        onTap: () => _avatarModal(level),
                        child: Stack(clipBehavior: Clip.none, children: [
                          _avatar(level, 80),
                          Positioned(
                            right: -4,
                            bottom: -4,
                            child: GestureDetector(
                              onTap: _pickPhoto,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: _pill(),
                                child: const Icon(Icons.photo_camera_rounded,
                                    color: _onSurface, size: 16),
                              ),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                  child: Text(_username.text.trim(),
                                      style: const TextStyle(
                                          color: _onSurface,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.4),
                                      overflow: TextOverflow.ellipsis),
                                ),
                                if (_year != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: _pill(),
                                    child: Text(_year!,
                                        style: const TextStyle(
                                            color: _onSurface, fontSize: 12)),
                                  ),
                              ]),
                              const SizedBox(height: 4),
                              Text(
                                  'Level $level · ${Gamification.levelName(level)}',
                                  style: const TextStyle(
                                      color: _onSurface,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500)),
                              const SizedBox(height: 4),
                              Text(
                                [
                                  if (collegeBranch.isNotEmpty) collegeBranch,
                                  if (since != null)
                                    '${months[since.month - 1]} ${since.year}',
                                ].join(' · '),
                                style: const TextStyle(
                                    color: _variant, fontSize: 12),
                              ),
                            ]),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.only(top: 12),
                      decoration: BoxDecoration(
                        border: Border(
                            top: BorderSide(
                                color: _outlineVariant.withValues(alpha: 0.3))),
                      ),
                      child: Column(children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Placement profile completeness',
                                  style:
                                      TextStyle(color: _variant, fontSize: 12)),
                              Text('$_completeness%',
                                  style: const TextStyle(
                                      color: _primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500)),
                            ]),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: _completeness / 100,
                            minHeight: 6,
                            backgroundColor:
                                _surfaceHighest.withValues(alpha: 0.6),
                            valueColor:
                                const AlwaysStoppedAnimation(_primaryContainer),
                          ),
                        ),
                      ]),
                    ),
                  ]),
                ),
                24,
              ),
              const SizedBox(height: 16),
              // 3 metric tiles
              RevealOnScroll(
                  delayMs: 60,
                  child: Row(children: [
                    for (final (key, value, label, icon, color) in [
                      ('xp', '$_xp', 'XP', Icons.bolt_rounded, _primary),
                      (
                        'streak',
                        '${store.currentStreak}',
                        'Day streak',
                        Icons.local_fire_department_rounded,
                        _secondary
                      ),
                      (
                        'questions',
                        '${store.done.length}',
                        'Questions',
                        Icons.task_alt_rounded,
                        _tertiary
                      ),
                    ]) ...[
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _statKey = key),
                          child: glassCard(
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: _glass(radius: 18, subtle: true),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(value,
                                              style: TextStyle(
                                                  color: key == 'streak'
                                                      ? _secondary
                                                      : _onSurface,
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w600)),
                                          Icon(icon, color: color, size: 20),
                                        ]),
                                    const SizedBox(height: 8),
                                    Text(label,
                                        style: const TextStyle(
                                            color: _variant, fontSize: 12)),
                                  ]),
                            ),
                            18,
                          ),
                        ),
                      ),
                      if (key != 'questions') const SizedBox(width: 12),
                    ],
                  ])),
              if (_statKey != null) ...[
                const SizedBox(height: 16),
                glassCard(
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _glass(radius: 18),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(statDetails[_statKey]!.$1,
                                    style: const TextStyle(
                                        color: _onSurface,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600)),
                                GestureDetector(
                                  onTap: () => setState(() => _statKey = null),
                                  child: const Icon(Icons.close_rounded,
                                      color: _variant, size: 20),
                                ),
                              ]),
                          const SizedBox(height: 4),
                          Text(statDetails[_statKey]!.$2,
                              style: const TextStyle(
                                  color: _variant, fontSize: 12)),
                        ]),
                  ),
                  18,
                ),
              ],
              const SizedBox(height: 16),
              // Segmented pill tabs
              glassCard(
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.white.withValues(alpha: 0.10),
                      Colors.white.withValues(alpha: 0.03),
                    ]),
                    borderRadius: BorderRadius.circular(999),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.16)),
                  ),
                  child: Row(children: [
                    for (final (i, label)
                        in ['Details', 'Links', 'Badges'].indexed)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: _tab == i ? _pill() : null,
                            child: Text(label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: _tab == i ? _onSurface : _variant,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                          ),
                        ),
                      ),
                  ]),
                ),
                999,
              ),
              const SizedBox(height: 12),
              if (_tab == 0) ...[
                glassCard(
                  Container(
                    decoration: _glass(),
                    child: Column(children: [
                      _field(
                          _username, 'Username', Icons.person_outline_rounded),
                      _field(_email, 'Email (optional)',
                          Icons.mail_outline_rounded,
                          keyboard: TextInputType.emailAddress),
                      _field(_college, 'College', Icons.school_outlined),
                      _field(_branch, 'Branch', Icons.account_tree_outlined,
                          divider: false),
                    ]),
                  ),
                  24,
                ),
                const SizedBox(height: 12),
                glassCard(
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _glass(),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Year',
                              style: TextStyle(color: _variant, fontSize: 12)),
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            for (final y in _years)
                              _chip(y, _year == y,
                                  () => setState(() => _year = y)),
                          ]),
                        ]),
                  ),
                  24,
                ),
              ] else if (_tab == 1) ...[
                glassCard(
                  Container(
                    decoration: _glass(),
                    child: Column(children: [
                      _field(_linkedin, 'LinkedIn', Icons.work_outline_rounded,
                          keyboard: TextInputType.url,
                          trailing: _openBtn(_linkedin, 'linkedin.com/in')),
                      _field(_github, 'GitHub', Icons.code_rounded,
                          divider: false,
                          keyboard: TextInputType.url,
                          trailing: _openBtn(_github, 'github.com')),
                    ]),
                  ),
                  24,
                ),
                const SizedBox(height: 12),
                glassCard(
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _glass(),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Target placement tracks',
                              style: TextStyle(color: _variant, fontSize: 12)),
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            for (final t in _tracks)
                              _chip(t, _selectedTracks.contains(t), () {
                                setState(() {
                                  _selectedTracks.contains(t)
                                      ? _selectedTracks.remove(t)
                                      : _selectedTracks.add(t);
                                });
                              }),
                          ]),
                        ]),
                  ),
                  24,
                ),
              ] else ...[
                // Fixed 4-badge grid as plain rows: no shrinkWrap
                // grid inside the scrolling column.
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1.25,
                      child: _badge(
                          Icons.verified_rounded,
                          'Unlocked',
                          'First Step',
                          'Created your local placement profile.',
                          true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1.25,
                      child: _badge(
                          Icons.local_fire_department_rounded,
                          '${store.currentStreak} / 7d',
                          '7-Day Grinder',
                          'Maintain a 7-day practice streak.',
                          store.currentStreak >= 7),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1.25,
                      child: _badge(
                          Icons.terminal_rounded,
                          '${store.done.length} / 25',
                          'DSA Starter',
                          'Solve 25 placement questions.',
                          store.done.length >= 25),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1.25,
                      child: _badge(
                          Icons.rocket_launch_rounded,
                          'Level 5',
                          'Campus Ready',
                          'Reach Level 5 across mock sets.',
                          level >= 5),
                    ),
                  ),
                ]),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: const TextStyle(
                        color: Color(0xFFFF8A80), fontSize: 13)),
              ],
            ],
          ),
        ),
        // Floating bottom action bar
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [_bg, _bg.withValues(alpha: 0.85), Colors.transparent],
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                GestureDetector(
                  onTap: _saving ? null : _save,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: _cta(),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline_rounded,
                              color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(_saving ? 'Saving…' : 'Save profile',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                        ]),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                    'Your details stay on your phone. No account, no login.',
                    style: TextStyle(color: _variant, fontSize: 12)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _openBtn(TextEditingController c, String host) {
    return GestureDetector(
      onTap: () async {
        final uri = UserProfile.linkUri(c.text, host);
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          _toast('Opened ${c.text.trim()}');
        }
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: _pill(),
        child:
            const Icon(Icons.open_in_new_rounded, color: _onSurface, size: 16),
      ),
    );
  }

  Widget _badge(
      IconData icon, String tag, String title, String body, bool unlocked) {
    return Opacity(
      opacity: unlocked ? 1 : 0.75,
      child: glassCard(
        Container(
          padding: const EdgeInsets.all(12),
          decoration: _glass(radius: 18, subtle: !unlocked),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Icon(icon, color: unlocked ? _primary : _variant, size: 24),
              Text(tag,
                  style: TextStyle(
                      color: unlocked ? _primary : _variant, fontSize: 12)),
            ]),
            const SizedBox(height: 4),
            Text(title,
                style: const TextStyle(
                    color: _onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(body, style: const TextStyle(color: _variant, fontSize: 12)),
          ]),
        ),
        18,
      ),
    );
  }
}
