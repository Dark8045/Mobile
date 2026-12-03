import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';

enum _AppointmentFilter { upcoming, past, canceled }

class MyAppointmentsPage extends StatefulWidget {
  const MyAppointmentsPage({super.key});

  @override
  State<MyAppointmentsPage> createState() => _MyAppointmentsPageState();
}

class _MyAppointmentsPageState extends State<MyAppointmentsPage> {
  _AppointmentFilter _filter = _AppointmentFilter.upcoming;

  List<CareAppointment> _filtered(
    List<CareAppointment> appointments,
    _AppointmentFilter filter,
  ) {
    final now = DateTime.now();
    return appointments.where((appointment) {
      final canceled = appointment.status == 'Cancelled';
      final past =
          appointment.status == 'Completed' ||
          appointment.requestedStart.isBefore(now);
      return switch (filter) {
        _AppointmentFilter.upcoming => !past && !canceled,
        _AppointmentFilter.past => past && !canceled,
        _AppointmentFilter.canceled => canceled,
      };
    }).toList()..sort((a, b) => a.requestedStart.compareTo(b.requestedStart));
  }

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    final muted = foreground.withValues(alpha: 0.68);

    return Scaffold(
      backgroundColor: state.backgroundColor,
      body: SafeArea(
        top: false,
        child: ValueListenableBuilder<List<CareAppointment>>(
          valueListenable: CareAppointmentStore.appointments,
          builder: (context, appointments, _) {
            final filtered = _filtered(appointments, _filter);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        state.translate('PATIENT / CARE HISTORY'),
                        style: TextStyle(
                          color: state.accentColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        state.translate('My appointments'),
                        style: TextStyle(
                          color: foreground,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.translate(
                          'View the care requests created during this app session.',
                        ),
                        style: TextStyle(color: muted, height: 1.5),
                      ),
                      const SizedBox(height: 18),
                      _temporaryNotice(state, foreground),
                      const SizedBox(height: 18),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          _FilterTabs(
                            selected: _filter,
                            state: state,
                            foreground: foreground,
                            muted: muted,
                            counts: {
                              for (final filter in _AppointmentFilter.values)
                                filter: _filtered(appointments, filter).length,
                            },
                            onSelected: (filter) =>
                                setState(() => _filter = filter),
                          ),
                          FilledButton.icon(
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed('/request-care'),
                            icon: const Icon(Icons.arrow_forward, size: 18),
                            label: Text(state.translate('New request')),
                            style: FilledButton.styleFrom(
                              backgroundColor: state.accentColor,
                              foregroundColor: foreground,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      if (filtered.isEmpty)
                        _EmptyAppointments(
                          filter: _filter,
                          state: state,
                          foreground: foreground,
                          muted: muted,
                          onRequestCare: () =>
                              Navigator.of(context).pushNamed('/request-care'),
                        )
                      else
                        ...filtered.map(
                          (appointment) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _AppointmentCard(
                              appointment: appointment,
                              state: state,
                              foreground: foreground,
                              muted: muted,
                              onTap: () => _showDetails(
                                appointment,
                                state,
                                foreground,
                                muted,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _temporaryNotice(CarePulseState state, Color foreground) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: state.accentColor.withValues(alpha: 0.1),
        border: Border.all(color: state.accentColor.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: state.accentColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Temporary list: appointments are kept in memory and clear when the app restarts.',
              style: TextStyle(color: foreground, height: 1.4, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetails(
    CareAppointment appointment,
    CarePulseState state,
    Color foreground,
    Color muted,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: state.cardColor,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${state.translate('APPOINTMENT')} #${appointment.id}',
                  style: TextStyle(
                    color: state.accentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  state.translate(appointment.service),
                  style: TextStyle(
                    color: foreground,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _StatusBadge(
                  status: appointment.status,
                  state: state,
                  foreground: foreground,
                ),
                const SizedBox(height: 20),
                _DetailLine(
                  icon: Icons.schedule,
                  label: 'Date and time',
                  value:
                      '${_dateTime(appointment.requestedStart, state.translate)} · ${_hours(appointment.durationHours)} ${state.translate('hours')}',
                  foreground: foreground,
                  muted: muted,
                ),
                _DetailLine(
                  icon: Icons.location_on_outlined,
                  label: 'Visit location',
                  value:
                      '${state.translate(appointment.addressLabel)}: ${appointment.streetAddress}, ${appointment.city}',
                  foreground: foreground,
                  muted: muted,
                ),
                _DetailLine(
                  icon: Icons.person_outline,
                  label: 'Caregiver',
                  value: state.translate('Waiting for caregiver assignment'),
                  foreground: foreground,
                  muted: muted,
                ),
                _DetailLine(
                  icon: Icons.login,
                  label: 'Arrival',
                  value: state.translate(
                    'Arrival details are not available in this preview.',
                  ),
                  foreground: foreground,
                  muted: muted,
                ),
                if (appointment.accessInstructions.isNotEmpty)
                  _DetailLine(
                    icon: Icons.door_front_door_outlined,
                    label: 'Access instructions',
                    value: appointment.accessInstructions,
                    foreground: foreground,
                    muted: muted,
                  ),
                if (appointment.medicalNotes.isNotEmpty)
                  _DetailLine(
                    icon: Icons.health_and_safety_outlined,
                    label: 'Care notes',
                    value:
                        '${appointment.bodyRegion == null ? '' : state.translate(appointment.bodyRegion!)} · ${appointment.medicalNotes} (${state.translate('severity')} ${appointment.severity}/5)',
                    foreground: foreground,
                    muted: muted,
                  ),
                if (appointment.status != 'Cancelled' &&
                    appointment.requestedStart.isAfter(DateTime.now())) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      CareAppointmentStore.cancel(appointment.id);
                      Navigator.of(sheetContext).pop();
                    },
                    icon: const Icon(Icons.close),
                    label: Text(state.translate('Cancel request')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade300,
                      side: BorderSide(color: Colors.red.shade300),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({
    required this.selected,
    required this.state,
    required this.foreground,
    required this.muted,
    required this.counts,
    required this.onSelected,
  });

  final _AppointmentFilter selected;
  final CarePulseState state;
  final Color foreground;
  final Color muted;
  final Map<_AppointmentFilter, int> counts;
  final ValueChanged<_AppointmentFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    const labels = {
      _AppointmentFilter.upcoming: 'Upcoming',
      _AppointmentFilter.past: 'Past',
      _AppointmentFilter.canceled: 'Canceled',
    };
    return Wrap(
      spacing: 18,
      children: _AppointmentFilter.values.map((filter) {
        final active = selected == filter;
        return TextButton(
          onPressed: () => onSelected(filter),
          style: TextButton.styleFrom(
            foregroundColor: active ? state.accentColor : muted,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: active ? state.accentColor : Colors.transparent,
                width: 0,
              ),
            ),
          ),
          child: Text(
            '${state.translate(labels[filter]!)}  ${counts[filter]}',
            style: TextStyle(
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.state,
    required this.foreground,
    required this.muted,
    required this.onTap,
  });

  final CareAppointment appointment;
  final CarePulseState state;
  final Color foreground;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = appointment.requestedStart;
    return Material(
      color: state.cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: state.accentColor.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: state.accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      date.day.toString().padLeft(2, '0'),
                      style: TextStyle(
                        color: foreground,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _month(date, state.translate),
                      style: TextStyle(
                        color: state.accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.translate(appointment.service),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_dateTime(date, state.translate)} · ${appointment.city}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(
                status: appointment.status,
                state: state,
                foreground: foreground,
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.status,
    required this.state,
    required this.foreground,
  });

  final String status;
  final CarePulseState state;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final canceled = status == 'Cancelled';
    final color = canceled ? Colors.red.shade300 : state.accentColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        state.translate(status),
        style: TextStyle(
          color: canceled ? color : foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.foreground,
    required this.muted,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color foreground;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CarePulseScope.of(context).translate(label),
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  CarePulseScope.of(context).translate(value),
                  style: TextStyle(color: foreground, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyAppointments extends StatelessWidget {
  const _EmptyAppointments({
    required this.filter,
    required this.state,
    required this.foreground,
    required this.muted,
    required this.onRequestCare,
  });

  final _AppointmentFilter filter;
  final CarePulseState state;
  final Color foreground;
  final Color muted;
  final VoidCallback onRequestCare;

  @override
  Widget build(BuildContext context) {
    final message = switch (filter) {
      _AppointmentFilter.upcoming => 'No upcoming appointments',
      _AppointmentFilter.past => 'No past appointments',
      _AppointmentFilter.canceled => 'No canceled appointments',
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: state.cardColor,
        border: Border.all(color: state.accentColor.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.event_available, color: state.accentColor, size: 38),
          const SizedBox(height: 14),
          Text(
            state.translate(message),
            style: TextStyle(
              color: foreground,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            state.translate(
              'Your care requests created in this app session will show here.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, height: 1.5),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onRequestCare,
            child: Text(
              state.translate('Request care'),
              style: TextStyle(color: state.accentColor),
            ),
          ),
        ],
      ),
    );
  }
}

String _dateTime(DateTime date, String Function(String) translate) {
  final local = date.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = translate(local.hour < 12 ? 'AM' : 'PM');
  return '${_month(local, translate)} ${local.day}, ${local.year} · $hour:$minute $period';
}

String _month(DateTime date, String Function(String) translate) {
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
    'Dec',
  ];
  return translate(months[date.month - 1]);
}

String _hours(double hours) =>
    hours == hours.roundToDouble() ? hours.toInt().toString() : '$hours';
