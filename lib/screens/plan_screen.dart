import 'package:flutter/material.dart';

import '../data/companies.dart';
import '../data/question_bank.dart';
import '../state/notifications.dart';
import '../state/practice_store.dart';
import '../state/study_plan.dart';
import 'question_bank_screen.dart';

const _bg = Color(0xFF050505);
const _surface = Color(0xFF111113);
const _raised = Color(0xFF19191C);
const _border = Color(0xFF303034);
const _silver = Color(0xFFD8D8DC);
const _muted = Color(0xFF99999F);
const _white = Color(0xFFF6F6F7);
const _green = Color(0xFF3FB950);

/// Personal drive plan: pick company + drive date, get a day-wise set
/// (company questions first, then your weak topics, then revision).
/// Fully offline; weak topics come from your own revise/mock data.
class DrivePlanScreen extends StatefulWidget {
  const DrivePlanScreen({super.key});

  @override
  State<DrivePlanScreen> createState() => _DrivePlanScreenState();
}

class _DrivePlanScreenState extends State<DrivePlanScreen> {
  final _store = PracticeStore.instance;
  CompanyPrep? _company;
  DateTime? _driveDate;
  List<PlanDay> _plan = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final saved = await DriveTargetStore.load();
    if (!mounted) return;
    setState(() {
      _company = saved?.company;
      _driveDate = saved?.date;
      _loading = false;
    });
    _rebuild();
  }

  void _rebuild() {
    if (_company == null || _driveDate == null) {
      setState(() => _plan = const []);
      return;
    }
    setState(() {
      _plan = buildDrivePlan(
          company: _company!, driveDate: _driveDate!, store: _store);
    });
  }

  Future<void> _saveAndRebuild() async {
    if (_company != null && _driveDate != null) {
      await DriveTargetStore.save(DriveTarget(_company!.id, _driveDate!));
      // Countdown notifications follow the saved drive date.
      await scheduleEngagementNotifications();
    }
    _rebuild();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _driveDate ?? now.add(const Duration(days: 12)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked == null) return;
    setState(() => _driveDate = picked);
    await _saveAndRebuild();
  }

  @override
  Widget build(BuildContext context) {
    final weak = weakTopics(_store);
    final byId = {for (final q in placementQuestions) q.id: q};
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: Colors.transparent,
        title: const Text('Drive plan',
            style: TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _silver))
          : ListView(
              padding: const EdgeInsets.fromLTRB(21, 8, 21, 30),
              children: [
                const Text(
                  'Drive kab hai bhai? Company aur date chun, din-wise plan main bana deta hun — company ke sawal pehle, phir tere weak topics.',
                  style: TextStyle(color: _muted, fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<CompanyPrep>(
                  initialValue: _company,
                  dropdownColor: _raised,
                  style: const TextStyle(color: _white, fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Company',
                    labelStyle: TextStyle(color: _muted),
                    enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: _border)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: _silver)),
                  ),
                  items: [
                    for (final c in companyPreps)
                      DropdownMenuItem(value: c, child: Text(c.name)),
                  ],
                  onChanged: (c) async {
                    setState(() => _company = c);
                    await _saveAndRebuild();
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(_driveDate == null
                      ? 'Drive ki date chun'
                      : 'Drive: ${PracticeStore.dateKey(_driveDate!)}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _white,
                    side: const BorderSide(color: _border),
                    minimumSize: const Size.fromHeight(49),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                if (weak.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  const Text('TERE WEAK TOPICS',
                      style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          letterSpacing: 1.7,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final w in weak)
                      Chip(
                        label: Text('${w.name} · ${w.struggling} atke hue',
                            style:
                                const TextStyle(color: _white, fontSize: 11)),
                        backgroundColor: _raised,
                        side: const BorderSide(color: _border),
                      ),
                  ]),
                ],
                const SizedBox(height: 22),
                if (_plan.isEmpty)
                  const Text(
                    'Company + date chunte hi plan yahan dikhega. Countdown reminder bhi set ho jayega (7/3/1 din pehle).',
                    style:
                        TextStyle(color: _muted, fontSize: 13, height: 1.5),
                  )
                else
                  for (var i = 0; i < _plan.length; i++) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: i == 0 ? _raised : _surface,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                            color: i == 0 ? _green : _border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${i == 0 ? 'AAJ' : 'DIN ${i + 1}'} · ${PracticeStore.dateKey(_plan[i].date)} · ${_plan[i].focus}',
                            style: const TextStyle(
                                color: _muted,
                                fontSize: 10,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          for (final id in _plan[i].questionIds)
                            if (byId[id] != null)
                              InkWell(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => QuestionBankScreen(
                                      title: 'Plan question',
                                      initialSearch: byId[id]!.question,
                                    ),
                                  ),
                                ),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  child: Row(children: [
                                    Icon(
                                      _store.done.contains(id)
                                          ? Icons.check_circle_rounded
                                          : Icons.circle_outlined,
                                      color: _store.done.contains(id)
                                          ? _green
                                          : _muted,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(byId[id]!.question,
                                          style: const TextStyle(
                                              color: _silver,
                                              fontSize: 13,
                                              height: 1.35)),
                                    ),
                                  ]),
                                ),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
    );
  }
}
