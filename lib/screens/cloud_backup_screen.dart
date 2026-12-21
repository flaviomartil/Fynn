import 'package:flutter/material.dart';

import '../state/cloud_backup.dart';
import '../state/user_data.dart';
import '../widgets/glass_button.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF22C55E);

/// Optional cloud backup login. Skipping keeps Fynn fully offline —
/// login only adds a unique username and backup/restore across
/// installs and phones. Never blocks the app.
class CloudBackupScreen extends StatefulWidget {
  const CloudBackupScreen({super.key});

  @override
  State<CloudBackupScreen> createState() => _CloudBackupScreenState();
}

class _CloudBackupScreenState extends State<CloudBackupScreen> {
  bool _busy = false;
  String? _message;

  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final error = await action();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _white,
        title: const Text('Cloud backup'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: ValueListenableBuilder<String?>(
            valueListenable: CloudBackup.accountEmail,
            builder: (_, email, __) => email == null
                ? _signedOut(context)
                : _signedIn(context, email),
          ),
        ),
      ),
    );
  }

  Widget _signedOut(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _surface,
            shape: BoxShape.circle,
            border: Border.all(color: _border),
          ),
          child: const Icon(Icons.cloud_upload_outlined,
              color: _silver, size: 28),
        ),
        const SizedBox(height: 24),
        const Text('Back up your\nprogress',
            style: TextStyle(
                color: _white,
                fontSize: 30,
                height: 1.15,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.8)),
        const SizedBox(height: 12),
        const Text(
          'Sign in with Google and your username, streak, XP and '
          'progress stay safe — even if you uninstall the app or '
          'change your phone. Your username also becomes unique, '
          'so no one else can take it.',
          style: TextStyle(color: _muted, fontSize: 14, height: 1.5),
        ),
        const SizedBox(height: 20),
        const _Point(
            icon: Icons.verified_outlined,
            text: 'Unique username, only yours'),
        const _Point(
            icon: Icons.local_fire_department_outlined,
            text: 'Streak, XP and progress restored on a new phone'),
        const _Point(
            icon: Icons.lock_outline_rounded,
            text: 'Only you can read your backup'),
        if (_message != null) ...[
          const SizedBox(height: 16),
          Text(_message!,
              style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 13)),
        ],
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: GlassButton(
            onPressed: _busy
                ? null
                : () => _run(CloudBackup.signInWithGoogle),
            height: 52,
            child: Text(_busy ? 'Signing in…' : 'Continue with Google',
                style: const TextStyle(
                    color: _white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: const Text('Skip for now — use offline',
                style: TextStyle(color: _muted, fontSize: 15)),
          ),
        ),
      ],
    );
  }

  Widget _signedIn(BuildContext context, String email) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _surface,
            shape: BoxShape.circle,
            border: Border.all(color: _border),
          ),
          child: const Icon(Icons.cloud_done_outlined,
              color: _green, size: 28),
        ),
        const SizedBox(height: 24),
        const Text('Backup is on',
            style: TextStyle(
                color: _white,
                fontSize: 30,
                height: 1.15,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.8)),
        const SizedBox(height: 12),
        ValueListenableBuilder<String?>(
          valueListenable: UserProfile.username,
          builder: (_, name, __) => Text(
            [
              if (name != null && name.isNotEmpty) '@$name',
              email,
            ].join('  ·  '),
            style: const TextStyle(color: _muted, fontSize: 14, height: 1.5),
          ),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder<DateTime?>(
          valueListenable: CloudBackup.lastBackupAt,
          builder: (_, at, __) => Text(
            at == null
                ? 'Your progress backs up automatically.'
                : 'Last backed up ${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}.',
            style: const TextStyle(color: _muted, fontSize: 14, height: 1.5),
          ),
        ),
        if (_message != null) ...[
          const SizedBox(height: 16),
          Text(_message!,
              style: const TextStyle(color: _silver, fontSize: 13)),
        ],
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: GlassButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                      final ok = await CloudBackup.backupNow();
                      return ok
                          ? 'Backed up just now.'
                          : 'Backup failed. Check your connection.';
                    }),
            height: 52,
            child: Text(_busy ? 'Working…' : 'Back up now',
                style: const TextStyle(
                    color: _white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                      final ok = await CloudBackup.restoreAndMerge();
                      return ok
                          ? 'Progress restored from cloud.'
                          : 'No cloud backup found for this account.';
                    }),
            child: const Text('Restore from cloud',
                style: TextStyle(color: _silver, fontSize: 15)),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                      await CloudBackup.signOut();
                      return null;
                    }),
            child: const Text('Sign out',
                style: TextStyle(color: _muted, fontSize: 15)),
          ),
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Icon(icon, color: _green, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: _silver, fontSize: 14)),
          ),
        ]),
      );
}
