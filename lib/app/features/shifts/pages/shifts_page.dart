import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/shift.dart';
import '../../../shared/models/staff.dart';
import '../../auth/bloc/auth_bloc.dart';

class ShiftsPage extends StatelessWidget {
  const ShiftsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: Hive.box<Shift>('shifts').listenable(),
          builder: (context, Box<Shift> box, _) {
            final auth = context.watch<AuthBloc>();
            final branchId = auth.state?.branchId;

            final shifts = (auth.isAdmin
                    ? box.values.toList()
                    : box.values.where((s) => s.branchId == branchId).toList())
              ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

            final openShifts = shifts.where((s) => s.isOpen).toList();
            final closedShifts = shifts.where((s) => !s.isOpen).toList();

            final myOpenShift = shifts.firstWhere(
              (s) => s.staffId == auth.state?.id && s.isOpen,
              orElse: () => Shift(id: '', staffId: '', staffName: '', branchId: '', openingCash: 0, startedAt: DateTime.now()),
            );
            final hasMyOpenShift = myOpenShift.id.isNotEmpty;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [

                // ── HEADER ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Shifts', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                          Text('Staff work schedules', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ]),
                      ),
                      if (auth.isManager || auth.isAdmin)
                        GestureDetector(
                          onTap: () => _showAssignShiftSheet(context, auth),
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.add_rounded, color: Colors.black, size: 22),
                          ),
                        ),
                    ]),
                  ),
                ),

                // ── CASHIER: MY SHIFT ────────────────────────────────
                if (auth.isCashier)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: hasMyOpenShift
                          ? _ActiveShiftCard(shift: myOpenShift, isOwn: true, onEnd: () => _showEndShiftSheet(context, myOpenShift))
                          : _StartShiftCard(onStart: () => _showStartShiftSheet(context, auth)),
                    ),
                  ),

                // ── ACTIVE SHIFTS ────────────────────────────────────
                if ((auth.isManager || auth.isAdmin) && openShifts.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                      child: _SectionLabel(label: 'ACTIVE SHIFTS', count: openShifts.length, color: AppColors.warning),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ActiveShiftCard(
                            shift: openShifts[i],
                            isOwn: openShifts[i].staffId == auth.state?.id,
                            onEnd: () => _showEndShiftSheet(context, openShifts[i]),
                          ),
                        ),
                        childCount: openShifts.length,
                      ),
                    ),
                  ),
                ],

                // ── HISTORY ──────────────────────────────────────────
                if (closedShifts.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                      child: _SectionLabel(label: 'COMPLETED', count: closedShifts.length, color: AppColors.textMuted),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _CompletedShiftCard(shift: closedShifts[i]),
                        ),
                        childCount: closedShifts.length,
                      ),
                    ),
                  ),
                ],

                if (shifts.isEmpty)
                  SliverFillRemaining(
                    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)), child: const Icon(Icons.schedule_rounded, color: AppColors.textMuted, size: 30)),
                      const SizedBox(height: 14),
                      const Text('No shifts yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
                    ])),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── MANAGER: ASSIGN SHIFT WITH TIME RANGE ────────────────────────────────
  void _showAssignShiftSheet(BuildContext ctx, AuthBloc auth) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AssignShiftSheet(auth: auth),
    );
  }

  void _showStartShiftSheet(BuildContext ctx, AuthBloc auth) {
    final cashCtrl = TextEditingController();
    showModalBottomSheet(
      context: ctx, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: _Sheet(
          title: 'Clock In',
          subtitle: 'Count the opening cash in the drawer.',
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: cashCtrl, keyboardType: TextInputType.number, autofocus: true, decoration: const InputDecoration(labelText: 'Opening Cash', prefixText: '₹ ')),
            const SizedBox(height: 20),
            _PrimaryBtn(label: 'Start Shift', onTap: () async {
              final cash = double.tryParse(cashCtrl.text) ?? 0;
              HapticFeedback.mediumImpact();
              final shift = Shift(id: const Uuid().v4(), staffId: auth.state!.id, staffName: auth.state!.name, branchId: auth.state?.branchId ?? '', openingCash: cash, startedAt: DateTime.now());
              await Hive.box<Shift>('shifts').put(shift.id, shift);
              if (ctx.mounted) Navigator.pop(ctx);
            }),
          ]),
        ),
      ),
    );
  }

  void _showEndShiftSheet(BuildContext ctx, Shift shift) {
    final cashCtrl = TextEditingController();
    showModalBottomSheet(
      context: ctx, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: _Sheet(
          title: 'End Shift',
          subtitle: null,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // Staff info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.warningDim, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.person_rounded, color: AppColors.warning, size: 20)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(shift.staffName, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                  Text('Started ${_fmt(shift.startedAt)}  ·  ${_fmtDur(shift.duration)} elapsed', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ])),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _InfoTile(label: 'Opening', value: '₹${shift.openingCash.toStringAsFixed(0)}')),
              const SizedBox(width: 8),
              Expanded(child: _InfoTile(label: 'Duration', value: _fmtDur(shift.duration))),
            ]),
            const SizedBox(height: 14),
            TextField(controller: cashCtrl, keyboardType: TextInputType.number, autofocus: true, decoration: const InputDecoration(labelText: 'Closing Cash', prefixText: '₹ ')),
            const SizedBox(height: 20),
            _PrimaryBtn(label: 'End Shift', color: AppColors.danger, onTap: () async {
              final cash = double.tryParse(cashCtrl.text) ?? 0;
              HapticFeedback.heavyImpact();
              shift.closingCash = cash;
              shift.endedAt = DateTime.now();
              await shift.save();
              if (ctx.mounted) Navigator.pop(ctx);
            }),
          ]),
        ),
      ),
    );
  }

  static String _fmt(DateTime dt) => '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
  static String _fmtDur(Duration d) { final h = d.inHours; final m = d.inMinutes % 60; return h == 0 ? '${m}m' : '${h}h ${m}m'; }
}

// ── ASSIGN SHIFT SHEET (stateful for time picking) ────────────────────────────
class _AssignShiftSheet extends StatefulWidget {
  final AuthBloc auth;
  const _AssignShiftSheet({required this.auth});
  @override
  State<_AssignShiftSheet> createState() => _AssignShiftSheetState();
}

class _AssignShiftSheetState extends State<_AssignShiftSheet> {
  Staff? _selectedStaff;
  DateTime _date = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);

  List<Staff> get _staffList {
    final box = Hive.box<Staff>('staff');
    return widget.auth.isAdmin
        ? box.values.toList()
        : box.values.where((s) => s.branchId == widget.auth.state?.branchId).toList();
  }

  Duration get _scheduledDuration {
    final start = _startTime.hour * 60 + _startTime.minute;
    final end = _endTime.hour * 60 + _endTime.minute;
    final mins = end > start ? end - start : (24 * 60 - start + end);
    return Duration(minutes: mins);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.accent, surface: AppColors.surfaceAlt),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final t = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.accent, surface: AppColors.surfaceAlt),
          timePickerTheme: const TimePickerThemeData(backgroundColor: AppColors.surface),
        ),
        child: child!,
      ),
    );
    if (t != null) setState(() { if (isStart) _startTime = t; else _endTime = t; });
  }

  DateTime _combine(DateTime date, TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  String _fmtDur(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return h == 0 ? '${m}m' : '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final staffList = _staffList;
    final dur = _scheduledDuration;
    final isNextDay = _endTime.hour * 60 + _endTime.minute < _startTime.hour * 60 + _startTime.minute;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Handle
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),

          const Text('Assign Shift', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Set staff member and scheduled work hours', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 20),

          // ── STAFF PICKER ────────────────────────────────────
          const Text('STAFF MEMBER', style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
          const SizedBox(height: 8),
          staffList.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
                  child: const Text('No staff found. Add staff first.', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                )
              : Wrap(
                  spacing: 8, runSpacing: 8,
                  children: staffList.map((s) {
                    final sel = _selectedStaff?.id == s.id;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedStaff = s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.accent : AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: sel ? AppColors.accent : AppColors.border),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.person_rounded, size: 13, color: sel ? Colors.black : AppColors.textMuted),
                          const SizedBox(width: 5),
                          Text(s.name, style: TextStyle(color: sel ? Colors.black : AppColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                        ]),
                      ),
                    );
                  }).toList(),
                ),

          const SizedBox(height: 20),

          // ── DATE PICKER ─────────────────────────────────────
          const Text('DATE', style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.accent),
                const SizedBox(width: 10),
                Text(
                  '${_date.day.toString().padLeft(2,'0')} / ${_date.month.toString().padLeft(2,'0')} / ${_date.year}',
                  style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                const Icon(Icons.edit_rounded, size: 14, color: AppColors.textMuted),
              ]),
            ),
          ),

          const SizedBox(height: 16),

          // ── TIME RANGE ──────────────────────────────────────
          const Text('SHIFT HOURS', style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
          const SizedBox(height: 8),
          Row(children: [
            // Start
            Expanded(
              child: GestureDetector(
                onTap: () => _pickTime(isStart: true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.success.withOpacity(.4))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      const Text('Start', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                    ]),
                    const SizedBox(height: 6),
                    Text(_startTime.format(context), style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  ]),
                ),
              ),
            ),
            // Arrow + duration
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(children: [
                const Icon(Icons.arrow_forward_rounded, color: AppColors.textMuted, size: 18),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.accentDim, borderRadius: BorderRadius.circular(8)),
                  child: Text(_fmtDur(dur), style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
            // End
            Expanded(
              child: GestureDetector(
                onTap: () => _pickTime(isStart: false),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.danger.withOpacity(.4))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      const Text('End', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                    ]),
                    const SizedBox(height: 6),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(_endTime.format(context), style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                      if (isNextDay) ...[
                        const SizedBox(width: 4),
                        const Padding(padding: EdgeInsets.only(bottom: 3), child: Text('+1', style: TextStyle(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w700))),
                      ],
                    ]),
                  ]),
                ),
              ),
            ),
          ]),

          const SizedBox(height: 20),

          // ── SAVE BTN ─────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedStaff == null ? null : () async {
                HapticFeedback.mediumImpact();
                final scheduledStart = _combine(_date, _startTime);
                final endDate = _endTime.hour * 60 + _endTime.minute < _startTime.hour * 60 + _startTime.minute
                    ? _date.add(const Duration(days: 1))
                    : _date;
                final scheduledEnd = _combine(endDate, _endTime);

                final shift = Shift(
                  id: const Uuid().v4(),
                  staffId: _selectedStaff!.id,
                  staffName: _selectedStaff!.name,
                  branchId: _selectedStaff!.branchId,
                  openingCash: 0,
                  startedAt: scheduledStart, // treat scheduled start as start
                  scheduledStart: scheduledStart,
                  scheduledEnd: scheduledEnd,
                );
                await Hive.box<Shift>('shifts').put(shift.id, shift);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Assign Shift'),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── SHARED WIDGETS ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _SectionLabel({required this.label, required this.count, required this.color});
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 8),
    Text('$label ($count)', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
  ]);
}

class _Sheet extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  const _Sheet({required this.title, this.subtitle, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
      const SizedBox(height: 20),
      Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
      if (subtitle != null) ...[
        const SizedBox(height: 4),
        Text(subtitle!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      ],
      const SizedBox(height: 20),
      child,
    ]),
  );
}

class _InfoTile extends StatelessWidget {
  final String label, value;
  const _InfoTile({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
    ]),
  );
}

class _PrimaryBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _PrimaryBtn({required this.label, required this.onTap, this.color = AppColors.accent});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: color == AppColors.accent ? Colors.black : Colors.white),
      onPressed: onTap,
      child: Text(label),
    ),
  );
}

// ── START SHIFT CARD ─────────────────────────────────────────────────────────
class _StartShiftCard extends StatelessWidget {
  final VoidCallback onStart;
  const _StartShiftCard({required this.onStart});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: AppColors.successDim, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.success.withOpacity(.25))),
    child: Row(children: [
      Container(width: 46, height: 46, decoration: BoxDecoration(color: AppColors.success.withOpacity(.15), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.play_circle_rounded, color: AppColors.success, size: 26)),
      const SizedBox(width: 14),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('No Active Shift', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
        Text('Tap to clock in', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ])),
      GestureDetector(
        onTap: onStart,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(10)),
          child: const Text('Clock In', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
      ),
    ]),
  );
}

// ── ACTIVE SHIFT CARD ─────────────────────────────────────────────────────────
class _ActiveShiftCard extends StatelessWidget {
  final Shift shift;
  final bool isOwn;
  final VoidCallback onEnd;
  const _ActiveShiftCard({required this.shift, required this.isOwn, required this.onEnd});

  @override
  Widget build(BuildContext context) {
    final hasSched = shift.scheduledStart != null && shift.scheduledEnd != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.warningDim, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.warning.withOpacity(.25))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.warning.withOpacity(.15), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.access_time_filled_rounded, color: AppColors.warning, size: 24)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(shift.staffName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
            if (hasSched)
              Text(
                '${_fmt(shift.scheduledStart!)} – ${_fmt(shift.scheduledEnd!)}  ·  ${_fmtDur(shift.scheduledDuration!)} scheduled',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              )
            else
              Text('Started ${_fmt(shift.startedAt)}  ·  ${_fmtDur(shift.duration)} elapsed', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.warning.withOpacity(.15), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.warning.withOpacity(.3))),
            child: const Text('LIVE', style: TextStyle(color: AppColors.warning, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
          ),
        ]),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: onEnd,
          child: Container(
            width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(10)),
            alignment: Alignment.center,
            child: Text(isOwn ? 'Clock Out' : 'End ${shift.staffName.split(' ').first}\'s Shift', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          ),
        ),
      ]),
    );
  }

  static String _fmt(DateTime dt) => '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
  static String _fmtDur(Duration d) { final h = d.inHours; final m = d.inMinutes % 60; return h == 0 ? '${m}m' : '${h}h ${m}m'; }
}

// ── COMPLETED SHIFT CARD ──────────────────────────────────────────────────────
class _CompletedShiftCard extends StatelessWidget {
  final Shift shift;
  const _CompletedShiftCard({required this.shift});

  @override
  Widget build(BuildContext context) {
    final cashDiff = shift.closingCash != null ? shift.closingCash! - shift.openingCash : null;
    final hasSched = shift.scheduledStart != null && shift.scheduledEnd != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.person_rounded, color: AppColors.textMuted, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(shift.staffName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
          if (hasSched)
            Text('${_fmtDate(shift.scheduledStart!)}  ·  ${_fmt(shift.scheduledStart!)} – ${_fmt(shift.scheduledEnd!)}  ·  ${_fmtDur(shift.scheduledDuration!)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))
          else
            Text('${_fmtDate(shift.startedAt)}  ·  ${_fmtDur(shift.duration)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ])),
        if (cashDiff != null)
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${cashDiff >= 0 ? '+' : ''}₹${cashDiff.toStringAsFixed(0)}', style: TextStyle(color: cashDiff >= 0 ? AppColors.success : AppColors.danger, fontWeight: FontWeight.w700, fontSize: 13)),
            const Text('diff', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
          ])
        else
          Text(_fmtDur(shift.duration), style: const TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  static String _fmt(DateTime dt) => '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
  static String _fmtDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';
  static String _fmtDur(Duration d) { final h = d.inHours; final m = d.inMinutes % 60; return h == 0 ? '${m}m' : '${h}h ${m}m'; }
}
