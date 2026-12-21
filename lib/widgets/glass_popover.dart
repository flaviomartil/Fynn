import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/notifications.dart';

/// Compact liquid-glass "Remind me" popover, recreated natively from
/// the GlassPopover demo: a small glass button that unfolds in place
/// into a glass panel of choices, then folds back showing the pick.
/// Kept small on purpose — 36px button, 40px option rows.
class RemindMePopover extends StatefulWidget {
  const RemindMePopover({
    super.key,
    required this.questionId,
    required this.questionText,
  });

  final String questionId;
  final String questionText;

  @override
  State<RemindMePopover> createState() => _RemindMePopoverState();
}

class _RemindMePopoverState extends State<RemindMePopover> {
  bool _open = false;
  String? _picked;

  static const _options = <(RemindChoice, String, IconData)>[
    (RemindChoice.inAnHour, 'In an hour', Icons.alarm_rounded),
    (RemindChoice.tonight, 'Tonight at 8', Icons.nightlight_round),
    (RemindChoice.tomorrowMorning, 'Tomorrow morning', Icons.wb_sunny_outlined),
  ];

  String get _labelKey => 'fynn_remind_label_${widget.questionId}';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getString(_labelKey);
      if (saved != null && mounted) setState(() => _picked = saved);
    });
  }

  Future<void> _pick(RemindChoice choice, String label) async {
    final ok = await scheduleQuestionReminder(
      questionId: widget.questionId,
      questionText: widget.questionText,
      choice: choice,
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Notifications are off. Turn them on in Settings first.'),
      ));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_labelKey, label);
    if (!mounted) return;
    setState(() {
      _picked = label;
      _open = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Black-tinted glass button, 36 tall, full column width so
        // it matches the button above it exactly.
        GestureDetector(
          onTap: () => setState(() => _open = !_open),
          child: Container(
            key: const ValueKey('detail-button-Remind me'),
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF2A2A2E), Color(0xFF101012)],
              ),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.alarm_rounded,
                  size: 15, color: Color(0xFFF6F6F7)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(_picked ?? 'Remind me',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Color(0xFFF6F6F7),
                        fontSize: 15,
                        height: 20 / 15,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topRight,
          child: !_open
              ? const SizedBox.shrink()
              : IntrinsicHeight(
                  child: OverflowBox(
                    alignment: Alignment.topRight,
                    minWidth: 264,
                    maxWidth: 264,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        width: 264,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF232327), Color(0xFF131315)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28)),
                          boxShadow: const [
                            BoxShadow(
                                color: Colors.black54,
                                blurRadius: 18,
                                offset: Offset(0, 8)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Remind me',
                                style: TextStyle(
                                    color: Color(0xFFF6F6F7),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            const Text(
                                'We will send one notification, then leave you alone.',
                                style: TextStyle(
                                    color: Color(0xFF99999F),
                                    fontSize: 12,
                                    height: 1.4)),
                            const SizedBox(height: 8),
                            for (final (choice, label, icon) in _options) ...[
                              GestureDetector(
                                onTap: () => _pick(choice, label),
                                child: Container(
                                  height: 40,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.14)),
                                  ),
                                  child: Row(children: [
                                    Icon(icon,
                                        size: 16,
                                        color: const Color(0xFFD8D8DC)),
                                    const SizedBox(width: 8),
                                    Text(label,
                                        style: const TextStyle(
                                            color: Color(0xFFF6F6F7),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600)),
                                  ]),
                                ),
                              ),
                              if (choice != _options.last.$1)
                                const SizedBox(height: 6),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
