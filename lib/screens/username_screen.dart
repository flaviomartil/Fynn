import 'package:flutter/material.dart';

import '../state/cloud_backup.dart';
import '../state/user_data.dart';
import 'cloud_backup_screen.dart';
import '../widgets/glass_button.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

/// First-launch username ask. Also shown once to existing users after
/// the update that adds it — their streak, XP and progress are not
/// touched, this only adds a name to the profile.
class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key, this.hasProgress = false});

  /// Existing user with saved progress (post-update first open).
  final bool hasProgress;

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final _controller = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final error = UserProfile.validate(_controller.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() => _saving = true);
    // Signed in? The username must be unique — claim it in Firestore
    // first. Offline/signed-out users save locally as before; the
    // name is claimed on first sign-in if it is still free.
    final claimed = await CloudBackup.claimUsername(_controller.text);
    if (claimed == false) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'That username is taken. Try another one.';
        });
      }
      return;
    }
    await UserProfile.save(_controller.text);
    CloudBackup.backupSoon();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final valid = UserProfile.validate(_controller.text) == null;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: _border),
                ),
                child: const Icon(Icons.person_outline_rounded,
                    color: _silver, size: 28),
              ),
              const SizedBox(height: 24),
              const Text('What should we\ncall you?',
                  style: TextStyle(
                      color: _white,
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.8)),
              const SizedBox(height: 10),
              Text(
                widget.hasProgress
                    ? 'Pick a username for your profile. Your streak, XP and progress stay exactly as they are.'
                    : 'Pick a unique username, like rishabh_hx. It stays on your phone — sign in later only if you want cloud backup.',
                style: const TextStyle(color: _muted, fontSize: 14, height: 1.45),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLength: 20,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) => _continue(),
                style: const TextStyle(color: _white, fontSize: 17),
                decoration: InputDecoration(
                  hintText: 'Username',
                  hintStyle: const TextStyle(color: _muted, fontSize: 17),
                  counterText: '',
                  filled: true,
                  fillColor: _surface,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: _silver),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Pick a unique username, like rishabh_hx.',
                  style: TextStyle(color: _muted, fontSize: 13)),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!,
                    style: const TextStyle(
                        color: Color(0xFFFF8A80), fontSize: 13)),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  onPressed: (valid && !_saving) ? _continue : null,
                  height: 52,
                  child: Text(_saving ? 'Saving…' : 'Continue',
                      style: const TextStyle(
                          color: _white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  settings: const RouteSettings(
                                      name: 'cloud_backup'),
                                  builder: (_) =>
                                      const CloudBackupScreen()));
                          // Restored from cloud? Username is back too.
                          if (mounted && UserProfile.hasUsername) {
                            Navigator.of(context).pop();
                          }
                        },
                  child: const Text(
                      'Already have an account? Sign in to restore',
                      style: TextStyle(color: _muted, fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
