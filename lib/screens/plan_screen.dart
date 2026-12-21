import 'package:flutter/material.dart';

import '../data/companies.dart';
import '../data/question_bank.dart';
import '../state/notifications.dart';
import '../state/practice_store.dart';
import '../state/study_plan.dart';
import '../widgets/glass_select.dart';
import 'question_bank_screen.dart';

// Zip (drive_screen.zip) palette. Copy is English only per Rishabh's
// rule — Hinglish lives only inside question answers.
const _bg = Color(0xFF111318);
const _onSurface = Color(0xFFE2E2E9);
const _variant = Color(0xFFC1C6D7);
const _primary = Color(0xFFADC6FF);
const _secondary = Color(0xFF47E266);
const _tertiary = Color(0xFFFFB595);

/// .liquid-glass-card (zip): radius xl 24, primary-tinted border.
BoxDecoration _glassCard() => BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [
          Colors.white.withValues(alpha: 0.07),
          Colors.white.withValues(alpha: 0.02),
        ],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _primary.withValues(alpha: 0.18)),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 36,
            offset: const Offset(0, 16)),
      ],
    );

/// .liquid-glass-subtle (zip): radius lg 18 unless pill.
BoxDecoration _glassSubtle({double radius = 18}) => BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [
          Colors.white.withValues(alpha: 0.09),
          Colors.white.withValues(alpha: 0.03),
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 6)),
      ],
    );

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
  int? _openDay;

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
      body: Stack(children: [
        // .ambient-canvas (zip): blue glow top, green bottom-right.
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -1.1),
                radius: 1.1,
                colors: [Color(0x24007AFF), Colors.transparent],
                stops: [0, 0.6],
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.6, 0.9),
                radius: 0.9,
                colors: [Color(0x1447E266), Colors.transparent],
                stops: [0, 0.5],
              ),
            ),
          ),
        ),
        SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _primary))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Zip capsule header.
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: const Alignment(-0.6, -1),
                        end: const Alignment(0.6, 1),
                        colors: [
                          Colors.white.withValues(alpha: 0.10),
                          Colors.white.withValues(alpha: 0.03),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: _primary.withValues(alpha: 0.20)),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.30),
                            blurRadius: 28,
                            offset: const Offset(0, 12)),
                      ],
                    ),
                    child: Row(children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: _glassSubtle(radius: 999),
                          child: const Icon(Icons.arrow_back,
                              color: _onSurface, size: 15),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text('Drive plan',
                            style: TextStyle(
                                color: _onSurface,
                                fontSize: 15,
                                height: 20 / 15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.1)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF33353A).withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: const Color(0xFF414755)
                                  .withValues(alpha: 0.4)),
                        ),
                        child: Text(
                            (_company != null && _driveDate != null)
                                ? 'PLAN ACTIVE'
                                : '7/3/1 ALERTS',
                            style: const TextStyle(
                              color: _variant,
                              fontSize: 12,
                              height: 16 / 12,
                              letterSpacing: 0.6,
                              fontWeight: FontWeight.w500,
                            )),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'When is your drive? Pick a company and date — your day-wise plan puts company questions first, then your weak topics.',
                    style: TextStyle(
                        color: _variant, fontSize: 14, height: 1.625),
                  ),
                  const SizedBox(height: 16),
                  // Zip glass card: company select + date row.
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: _glassCard(),
                    child: Column(children: [
                      GlassSelect<CompanyPrep>(
                        label: 'Company',
                        value: _company,
                        options: [for (final c in companyPreps) (c, c.name)],
                        onChanged: (c) async {
                          setState(() => _company = c);
                          await _saveAndRebuild();
                        },
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: _glassSubtle(),
                          child: Row(children: [
                            const Icon(Icons.calendar_month_outlined,
                                color: _primary, size: 15),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                  _driveDate == null
                                      ? 'Choose your drive date'
                                      : 'Drive date',
                                  style: const TextStyle(
                                      color: _onSurface,
                                      fontSize: 12,
                                      height: 16 / 12,
                                      fontWeight: FontWeight.w500)),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _driveDate == null
                                  ? ''
                                  : PracticeStore.dateKey(_driveDate!),
                              style: const TextStyle(
                                color: _variant,
                                fontSize: 12,
                                height: 16 / 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                  if (weak.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('YOUR WEAK TOPICS',
                            style: TextStyle(
                                color: _variant,
                                fontSize: 12,
                                height: 16 / 12,
                                letterSpacing: 0.6,
                                fontWeight: FontWeight.w500)),
                        Text('${weak.length} FOCUS AREAS',
                            style: const TextStyle(
                              color: _tertiary,
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w500,
                            )),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final w in weak)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: _glassSubtle(radius: 999),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  shape: BoxShape.circle, color: _tertiary),
                            ),
                            const SizedBox(width: 8),
                            Text('${w.name} · ${w.struggling} stuck',
                                style: const TextStyle(
                                    color: _onSurface,
                                    fontSize: 12,
                                    height: 16 / 12,
                                    fontWeight: FontWeight.w500)),
                          ]),
                        ),
                    ]),
                  ],
                  const SizedBox(height: 16),
                  if (_plan.isEmpty)
                    // Zip empty state card.
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 20),
                      decoration: _glassCard(),
                      child: Column(children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: _glassSubtle(radius: 999),
                          child: const Icon(Icons.event_outlined,
                              color: _primary, size: 22),
                        ),
                        const SizedBox(height: 12),
                        const Text('Your day-wise plan is ready',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: _onSurface,
                                fontSize: 15,
                                height: 20 / 15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.1)),
                        const SizedBox(height: 6),
                        const SizedBox(
                          width: 320,
                          child: Text(
                            'Pick a company and date and your plan will show up here. Countdown reminders are set too (7/3/1 days before).',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: _variant,
                                fontSize: 12,
                                height: 1.625),
                          ),
                        ),
                      ]),
                    )
                  else
                    // Zip roadmap card with real plan days.
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: _glassCard(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.notifications_active_outlined,
                                color: _secondary, size: 15),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text('${_company!.name} · Day-wise Plan',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: _onSurface,
                                      fontSize: 15,
                                      height: 20 / 15,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -0.1)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _secondary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color: _secondary.withValues(alpha: 0.35)),
                              ),
                              child: const Text('7/3/1 REMINDER ON',
                                  style: TextStyle(
                                    color: _secondary,
                                    fontSize: 12,
                                    height: 16 / 12,
                                    fontWeight: FontWeight.w500,
                                  )),
                            ),
                          ]),
                          const SizedBox(height: 12),
                          for (var i = 0; i < _plan.length; i++) ...[
                            GestureDetector(
                              onTap: () => setState(
                                  () => _openDay = _openDay == i ? null : i),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: _glassSubtle(),
                                child: Row(children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          i == 0
                                              ? 'TODAY · ${PracticeStore.dateKey(_plan[i].date)}'
                                              : 'DAY ${i + 1} · ${PracticeStore.dateKey(_plan[i].date)}',
                                          style: TextStyle(
                                            color:
                                                i == 0 ? _primary : _tertiary,
                                            fontSize: 12,
                                            height: 16 / 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(_plan[i].focus,
                                            style: const TextStyle(
                                                color: _onSurface,
                                                fontSize: 12,
                                                height: 16 / 12,
                                                fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                      _openDay == i
                                          ? Icons.expand_more
                                          : Icons.chevron_right,
                                      color: _variant,
                                      size: 15),
                                ]),
                              ),
                            ),
                            if (_openDay == i)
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
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5, horizontal: 4),
                                      child: Row(children: [
                                        Icon(
                                          _store.done.contains(id)
                                              ? Icons.check_circle_rounded
                                              : Icons.circle_outlined,
                                          color: _store.done.contains(id)
                                              ? _secondary
                                              : _variant,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(byId[id]!.question,
                                              style: const TextStyle(
                                                  color: _variant,
                                                  fontSize: 13,
                                                  height: 1.35)),
                                        ),
                                      ]),
                                    ),
                                  ),
                            if (i < _plan.length - 1) const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
        ),
      ]),
    );
  }
}
