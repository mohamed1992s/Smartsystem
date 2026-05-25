import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/patient_models.dart';
import 'patient_providers.dart';

/// Three-step booking flow:
///  1) Pick a doctor (searchable list)
///  2) Pick a date & time (calendar + time slots)
///  3) Confirm
class BookAppointmentScreen extends ConsumerStatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  ConsumerState<BookAppointmentScreen> createState() =>
      _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends ConsumerState<BookAppointmentScreen> {
  int _step = 0;
  DoctorListItem? _doctor;
  DateTime? _scheduledAt;
  final _searchCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _next() => setState(() => _step = (_step + 1).clamp(0, 2));
  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() => _step -= 1);
    }
  }

  Future<void> _submit() async {
    if (_doctor == null || _scheduledAt == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(patientServiceProvider).bookAppointment(
            doctorId: _doctor!.doctorId,
            scheduledAt: _scheduledAt!,
            notes:
                _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          );
      ref.invalidate(patientAppointmentsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment booked successfully.')),
      );
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: _back,
        ),
        title: const Text('Book Appointment'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _Stepper(step: _step),
            const SizedBox(height: 12),
            Expanded(child: _buildStep()),
          ],
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _DoctorPickerStep(
          searchCtrl: _searchCtrl,
          selected: _doctor,
          onSelect: (d) {
            setState(() => _doctor = d);
            _next();
          },
        );
      case 1:
        return _DateTimeStep(
          initial: _scheduledAt,
          onPicked: (dt) {
            setState(() => _scheduledAt = dt);
            _next();
          },
        );
      case 2:
      default:
        return _ConfirmStep(
          doctor: _doctor!,
          scheduledAt: _scheduledAt!,
          notesCtrl: _notesCtrl,
          busy: _busy,
          onConfirm: _submit,
        );
    }
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.step});
  final int step;

  static const _labels = ['Select Doctor', 'Select Date & Time', 'Confirm'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: List.generate(3, (i) {
          final isActive = i <= step;
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == 0
                            ? Colors.transparent
                            : (i <= step
                                ? AppTheme.brandGreen
                                : const Color(0xFFE6E8EC)),
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive ? AppTheme.brandGreen : Colors.white,
                        border: Border.all(
                          color: isActive
                              ? AppTheme.brandGreen
                              : const Color(0xFFE6E8EC),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color:
                              isActive ? Colors.white : const Color(0xFF98A2B3),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == 2
                            ? Colors.transparent
                            : (i < step
                                ? AppTheme.brandGreen
                                : const Color(0xFFE6E8EC)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _labels[i],
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: isActive
                        ? AppTheme.brandGreen
                        : const Color(0xFF98A2B3),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _DoctorPickerStep extends ConsumerStatefulWidget {
  const _DoctorPickerStep({
    required this.searchCtrl,
    required this.selected,
    required this.onSelect,
  });

  final TextEditingController searchCtrl;
  final DoctorListItem? selected;
  final ValueChanged<DoctorListItem> onSelect;

  @override
  ConsumerState<_DoctorPickerStep> createState() => _DoctorPickerStepState();
}

class _DoctorPickerStepState extends ConsumerState<_DoctorPickerStep> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.searchCtrl.text;
    widget.searchCtrl.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.searchCtrl.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => setState(() => _query = widget.searchCtrl.text);

  @override
  Widget build(BuildContext context) {
    final doctors = ref.watch(availableDoctorsProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          TextField(
            controller: widget.searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search doctor...',
              prefixIcon: const Icon(
                Icons.search,
                color: Color(0xFF98A2B3),
              ),
              fillColor: const Color(0xFFF1F3F6),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AsyncView(
              value: doctors,
              onRetry: () => ref.invalidate(availableDoctorsProvider),
              data: (list) {
                final q = _query.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? list
                    : list
                        .where((d) =>
                            d.fullName.toLowerCase().contains(q) ||
                            d.displaySpecialty.toLowerCase().contains(q))
                        .toList();
                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('No doctors found.'),
                  );
                }
                return ListView.separated(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _DoctorTile(
                    doctor: filtered[i],
                    selected: filtered[i].doctorId == widget.selected?.doctorId,
                    onTap: () => widget.onSelect(filtered[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorTile extends StatelessWidget {
  const _DoctorTile({
    required this.doctor,
    required this.selected,
    required this.onTap,
  });

  final DoctorListItem doctor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppTheme.brandGreen : const Color(0xFFEDEFF3),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.brandGreen.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.person,
                  color: AppTheme.brandGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doctor.displaySpecialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF667085),
                      ),
                    ),
                  ],
                ),
              ),
              const Row(
                children: [
                  Icon(Icons.star, color: Color(0xFFFFB400), size: 16),
                  SizedBox(width: 2),
                  Text(
                    '4.9',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateTimeStep extends StatefulWidget {
  const _DateTimeStep({required this.initial, required this.onPicked});

  final DateTime? initial;
  final ValueChanged<DateTime> onPicked;

  @override
  State<_DateTimeStep> createState() => _DateTimeStepState();
}

class _DateTimeStepState extends State<_DateTimeStep> {
  late DateTime _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _selectedDate =
        widget.initial ?? DateTime.now().add(const Duration(days: 1));
    _selectedTime =
        widget.initial == null ? null : TimeOfDay.fromDateTime(widget.initial!);
  }

  static const _slots = <TimeOfDay>[
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 9, minute: 30),
    TimeOfDay(hour: 10, minute: 0),
    TimeOfDay(hour: 10, minute: 30),
    TimeOfDay(hour: 11, minute: 0),
    TimeOfDay(hour: 13, minute: 0),
    TimeOfDay(hour: 14, minute: 0),
    TimeOfDay(hour: 15, minute: 30),
    TimeOfDay(hour: 16, minute: 0),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomPadding),
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDEFF3)),
          ),
          child: CalendarDatePicker(
            initialDate: _selectedDate,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
            onDateChanged: (d) => setState(() => _selectedDate = d),
          ),
        ),
        const SizedBox(height: 16),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Available Slots',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _slots.map((t) {
            final selected = _selectedTime != null &&
                _selectedTime!.hour == t.hour &&
                _selectedTime!.minute == t.minute;
            return ChoiceChip(
              label: Text(t.format(context)),
              selected: selected,
              onSelected: (_) => setState(() => _selectedTime = t),
              selectedColor: AppTheme.brandGreen,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selected ? AppTheme.brandGreen : const Color(0xFFE6E8EC),
              ),
              labelStyle: TextStyle(
                color: selected ? Colors.white : const Color(0xFF1B1F23),
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _selectedTime == null
              ? null
              : () {
                  final dt = DateTime(
                    _selectedDate.year,
                    _selectedDate.month,
                    _selectedDate.day,
                    _selectedTime!.hour,
                    _selectedTime!.minute,
                  );
                  widget.onPicked(dt);
                },
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep({
    required this.doctor,
    required this.scheduledAt,
    required this.notesCtrl,
    required this.busy,
    required this.onConfirm,
  });

  final DoctorListItem doctor;
  final DateTime scheduledAt;
  final TextEditingController notesCtrl;
  final bool busy;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('EEE, MMM d • hh:mm a');
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + bottomPadding + bottomInset,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDEFF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row(Icons.person_outline, doctor.displayName),
              const SizedBox(height: 8),
              _row(
                Icons.local_hospital_outlined,
                'Specialty: ${doctor.displaySpecialty}',
              ),
              const SizedBox(height: 8),
              _row(
                Icons.event_outlined,
                fmt.format(scheduledAt.toLocal()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: notesCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Notes (optional)',
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: busy ? null : onConfirm,
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Confirm Booking'),
        ),
      ],
    );
  }

  Widget _row(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.brandGreen, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
