import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/resume_checklist.dart';
import '../widgets/glass_checkbox.dart';

const _background = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);

/// Resume checklist + score. Checked items persist on-device under
/// 'fynn_resume_checklist_v1' as a string list of item ids.
class ResumeScreen extends StatefulWidget {
  const ResumeScreen({super.key});
  @override
  State<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen> {
  static const _checkedKey = 'fynn_resume_checklist_v1';
  final Set<String> _checked = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_checkedKey) ?? const <String>[];
    if (!mounted) return;
    setState(() {
      _checked
        ..clear()
        ..addAll(saved
            .where((id) => resumeChecklistItems.any((item) => item.id == id)));
      _loaded = true;
    });
  }

  Future<void> _toggle(String id) async {
    setState(() {
      _checked.contains(id) ? _checked.remove(id) : _checked.add(id);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_checkedKey, _checked.toList());
  }

  String get _verdict {
    final score = _checked.length / resumeChecklistItems.length;
    if (score < 0.5) return 'Needs work — start with the unchecked items';
    if (score < 0.8) return 'Good — a few gaps left';
    return 'Interview ready';
  }

  @override
  Widget build(BuildContext context) {
    final total = resumeChecklistItems.length;
    final done = _checked.length;
    final progress = total == 0 ? 0.0 : done / total;
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: const Text('Resume checklist',
            style: TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: !_loaded
            ? const Center(child: CircularProgressIndicator(color: _silver))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_raised, _surface]),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('YOUR RESUME SCORE',
                            style: TextStyle(
                                color: _muted,
                                fontSize: 10,
                                letterSpacing: 1.7,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${(progress * 100).round()}%',
                                style: const TextStyle(
                                    color: _white,
                                    fontSize: 31,
                                    height: 1,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -1)),
                            const SizedBox(width: 9),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text('$done of $total checks done',
                                  style: const TextStyle(
                                      color: _muted, fontSize: 11)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0, 1).toDouble(),
                            minHeight: 5,
                            backgroundColor: const Color(0xFF343438),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(_silver),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(_verdict,
                            style:
                                const TextStyle(color: _silver, fontSize: 11)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('TAP EACH ITEM YOUR RESUME ALREADY HAS',
                      style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ...resumeChecklistItems.map((item) {
                    final isChecked = _checked.contains(item.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          onTap: () => _toggle(item.id),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: isChecked ? _silver : _border),
                                borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GlassCheckbox(checked: isChecked, size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          color: isChecked ? _muted : _white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(item.why,
                                          style: const TextStyle(
                                              color: _muted,
                                              fontSize: 11,
                                              height: 1.4)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
