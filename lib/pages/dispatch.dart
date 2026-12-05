import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';

class DispatchPage extends StatefulWidget {
  const DispatchPage({super.key});

  @override
  State<DispatchPage> createState() => _DispatchPageState();
}

class _DispatchPageState extends State<DispatchPage> {
  final Set<int> _dismissedIds = {};

  List<ActiveCareVisit> _openRequests(List<ActiveCareVisit> activeCareVisits) {
    final now = DateTime.now();
    return activeCareVisits.where((activeCareVisit) {
      return activeCareVisit.status == 'Pending' &&
          activeCareVisit.requestedStart.isAfter(now) &&
          !_dismissedIds.contains(activeCareVisit.id);
    }).toList()..sort((a, b) => a.requestedStart.compareTo(b.requestedStart));
  }

  void _accept(ActiveCareVisit activeCareVisit) {
    if (!ActiveCareVisitStore.accept(activeCareVisit.id)) return;
    final translate = CarePulseScope.of(context).translate;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            translate(
              'Accepted in this app session only. No caregiver was notified.',
            ),
          ),
        ),
      );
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
        child: ValueListenableBuilder<List<ActiveCareVisit>>(

          valueListenable: ActiveCareVisitStore.activeCareVisits,
          builder: (context, activeCareVisits, _) {
            final requests = _openRequests(activeCareVisits);
            return SingleChildScrollView(

              padding: const EdgeInsets.all(24),
              child: Center(

                child: ConstrainedBox(

                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(

                        state.translate('CAREGIVER / DISPATCH'),
                        style: TextStyle(
                          color: state.accentColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(

                        state.translate('Available care'),
                        style: TextStyle(
                          color: foreground,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(

                        state.translate(
                          'Review upcoming care requests from the temporary active care visit list.',
                        ),
                        style: TextStyle(color: muted, height: 1.5),
                      ),
                      const SizedBox(height: 18),
                      _Notice(
                        state: state,
                        foreground: foreground,
                      ),
                      const SizedBox(height: 18),
                      Row(

                        children: [
                          Container(

                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: const Color(0xFF77C79D),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF77C79D)
                                      .withValues(alpha: 0.35),
                                  blurRadius: 0,
                                  spreadRadius: 3,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(

                            child: Text(
                              '${requests.length} ${state.translate(requests.length == 1 ? 'open request' : 'open requests')}',
                              style: TextStyle(
                                color: foreground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton.icon(

                            onPressed: () =>
                                setState(() => _dismissedIds.clear()),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(state.translate('Refresh feed')),
                            style: TextButton.styleFrom(
                              foregroundColor: state.accentColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (requests.isEmpty)
                        _EmptyDispatch(

                          state: state,
                          foreground: foreground,
                          muted: muted,
                        )
                      else
                        ...requests.map(
                          (request) => _DispatchCard(

                            request: request,
                            state: state,
                            foreground: foreground,
                            muted: muted,
                            onAccept: () => _accept(request),
                            onDecline: () =>
                                setState(() => _dismissedIds.add(request.id)),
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
}

class _Notice extends StatelessWidget {
  const _Notice({required this.state, required this.foreground});

  final CarePulseState state;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(

      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: state.accentColor.withValues(alpha: 0.1),
        border: Border.all(color: state.accentColor.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(

        children: [
          Icon(
            Icons.info_outline,
            color: state.accentColor,
          ),
          const SizedBox(width: 10),
          Expanded(

            child: Text(
              'Demo dispatch: accepting or declining only changes this app session. No caregiver is notified.',
              style: TextStyle(color: foreground, height: 1.4, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _DispatchCard extends StatelessWidget {
  const _DispatchCard({
    required this.request,
    required this.state,
    required this.foreground,
    required this.muted,
    required this.onAccept,
    required this.onDecline,
  });

  final ActiveCareVisit request;
  final CarePulseState state;
  final Color foreground;
  final Color muted;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Container(

      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: state.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: state.accentColor.withValues(alpha: 0.22)),
      ),
      child: LayoutBuilder(

        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final requestInfo = Column(

            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(

                children: [
                  CircleAvatar(

                    radius: 21,
                    backgroundColor: state.accentColor.withValues(alpha: 0.14),
                    child: Icon(Icons.person_outline, color: state.accentColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(

                    child: Column(

                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.translate(request.addressLabel),
                          style: TextStyle(
                            color: state.accentColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          state.translate(request.service),
                          style: TextStyle(
                            color: foreground,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '#${request.id}',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(

                spacing: 18,
                runSpacing: 10,
                children: [
                  _Meta(

                    icon: Icons.event_available,
                    text: _dateTime(request.requestedStart, state.translate),
                    foreground: muted,
                  ),
                  _Meta(

                    icon: Icons.schedule,
                    text:
                        '${_hours(request.durationHours)} ${state.translate('hours')}',
                    foreground: muted,
                  ),
                  _Meta(

                    icon: Icons.location_on_outlined,
                    text: request.city,
                    foreground: muted,
                  ),
                  _Meta(

                    icon: Icons.person_outline,
                    text: state.translate('Patient request'),
                    foreground: muted,
                  ),
                ],
              ),
              if (request.medicalNotes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(

                  '${request.bodyRegion == null ? state.translate('Care notes') : state.translate(request.bodyRegion!)}: ${request.medicalNotes}',
                  style: TextStyle(color: foreground, height: 1.4),
                ),
              ],
              const SizedBox(height: 10),
              Text(

                state.translate('Temporary request from this app session'),
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ],
          );
          final actions = Wrap(

            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(

                onPressed: onAccept,
                icon: const Icon(Icons.check, size: 18),
                label: Text(state.translate('Accept')),
                style: FilledButton.styleFrom(
                  backgroundColor: state.accentColor,
                  foregroundColor: foreground,
                ),
              ),
              OutlinedButton.icon(

                onPressed: onDecline,
                icon: const Icon(Icons.close, size: 18),
                label: Text(state.translate('Decline')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: muted,
                  side: BorderSide(color: muted.withValues(alpha: 0.4)),
                ),
              ),
            ],
          );

          if (compact) {
            return Column(

              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [requestInfo, const SizedBox(height: 16), actions],
            );
          }
          return Row(

            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: requestInfo),
              const SizedBox(width: 20),
              actions,
            ],
          );
        },
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.icon,
    required this.text,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return Row(

      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: foreground,
        ),
        const SizedBox(width: 6),
        Text(
          translate(text),
          style: TextStyle(color: foreground, fontSize: 12),
        ),
      ],
    );
  }
}

class _EmptyDispatch extends StatelessWidget {
  const _EmptyDispatch({
    required this.state,
    required this.foreground,
    required this.muted,
  });

  final CarePulseState state;
  final Color foreground;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Container(

      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: state.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: state.accentColor.withValues(alpha: 0.2)),
      ),
      child: Column(

        children: [
          Icon(
            Icons.check_circle_outline,
            color: state.accentColor,
            size: 38,
          ),
          const SizedBox(height: 14),
          Text(
            state.translate('You’re all caught up'),
            style: TextStyle(
              color: foreground,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            state.translate(
              'New care requests added in this app session will appear here.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, height: 1.5),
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
  return '${translate(months[local.month - 1])} ${local.day}, $hour:$minute $period';
}

String _hours(double hours) =>
    hours == hours.roundToDouble() ? hours.toInt().toString() : '$hours';
