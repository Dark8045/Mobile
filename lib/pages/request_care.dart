import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';

const _services = [
  'Personal care',
  'Medication support',
  'Mobility assistance',
  'Companionship',
  'Meal preparation',
  'Post-operative support',
];

const _bodyRegions = [
  'Head and neck',
  'Chest',
  'Abdomen',
  'Back',
  'Arms and hands',
  'Hips and legs',
  'Whole body',
];

const _durations = [1.0, 1.5, 2.0, 3.0, 4.0, 6.0, 8.0, 12.0];

class RequestCarePage extends StatefulWidget {
  const RequestCarePage({super.key});

  @override
  State<RequestCarePage> createState() => _RequestCarePageState();
}

class _RequestCarePageState extends State<RequestCarePage> {
  final _formKey = GlobalKey<FormState>();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _accessController = TextEditingController();
  final _notesController = TextEditingController();

  int _step = 0;
  String? _service;
  String? _bodyRegion;
  DateTime? _requestedStart;
  double _duration = 2;
  String _addressLabel = 'Home';
  int _severity = 2;
  bool _submitted = false;
  int? _submittedActiveCareVisitId;

  @override
  void dispose() {
    _streetController.dispose();
    _cityController.dispose();
    _accessController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get _hasValidStart =>
      _requestedStart != null && _requestedStart!.isAfter(DateTime.now());

  bool get _canContinue {
    switch (_step) {
      case 0:
        return _service != null;
      case 1:
        return _hasValidStart;
      case 2:
        return _streetController.text.trim().isNotEmpty &&
            _cityController.text.trim().isNotEmpty &&
            (_notesController.text.trim().isEmpty || _bodyRegion != null);
      default:
        return false;
    }
  }

  void _advance() {
    if (_step == 2) {
      if (!_formKey.currentState!.validate()) return;
      final service = _service;
      final requestedStart = _requestedStart;
      if (service == null || requestedStart == null || !_hasValidStart) return;
      final activeCareVisit = ActiveCareVisitStore.add(
        service: service,
        requestedStart: requestedStart,
        durationHours: _duration,
        addressLabel: _addressLabel,
        streetAddress: _streetController.text.trim(),
        city: _cityController.text.trim(),
        accessInstructions: _accessController.text.trim(),
        bodyRegion: _bodyRegion,
        medicalNotes: _notesController.text.trim(),
        severity: _severity,
      );
      setState(() {
        _submitted = true;
        _submittedActiveCareVisitId = activeCareVisit.id;
      });
      return;
    }
    if (!_canContinue) return;
    setState(() => _step++);
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final initialDate =
        _requestedStart != null &&
            !_requestedStart!.isBefore(DateUtils.dateOnly(now))
        ? _requestedStart!
        : now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return;

    final oldTime = _requestedStart;
    setState(() {
      _requestedStart = DateTime(
        date.year,
        date.month,
        date.day,
        oldTime?.hour ?? 9,
        oldTime?.minute ?? 0,
      );
    });
  }

  Future<void> _selectTime() async {
    final current = _requestedStart;
    final time = await showTimePicker(
      context: context,
      initialTime: current == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;

    final now = DateTime.now();
    final date = current ?? now.add(const Duration(days: 1));
    setState(() {
      _requestedStart = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    final muted = foreground.withValues(alpha: 0.68);

    return Directionality(

      textDirection: state.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(

        backgroundColor: state.backgroundColor,
        body: SafeArea(

          top: false,
          child: LayoutBuilder(

            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              return SingleChildScrollView(

                padding: EdgeInsets.all(wide ? 32 : 20),
                child: Center(

                  child: ConstrainedBox(

                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: _submitted
                        ? _confirmation(
                            state,
                            foreground,
                            muted,
                          )
                        : Column(

                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _pageHeading(
                                state,
                                foreground,
                                muted,
                              ),
                              const SizedBox(height: 22),
                              Container(

                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: state.accentColor.withValues(
                                    alpha: 0.1,
                                  ),
                                  border: Border.all(
                                    color: state.accentColor.withValues(
                                      alpha: 0.32,
                                    ),
                                  ),
                                  borderRadius: BorderRadius.circular(14),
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
                                        'Demo mode: requests are saved only in a temporary in-memory list.',
                                        style: TextStyle(
                                          color: foreground,
                                          height: 1.4,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              if (wide)
                                Row(

                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 7,
                                      child: _activeCareVisitForm(

                                        state,
                                        foreground,
                                        muted,
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      flex: 4,
                                      child: _summary(
                                        state,
                                        foreground,
                                        muted,
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _activeCareVisitForm(
                                  state,
                                  foreground,
                                  muted,
                                ),
                                const SizedBox(height: 18),
                                _summary(state, foreground, muted),
                              ],
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _pageHeading(CarePulseState state, Color foreground, Color muted) {
    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(

          state.translate('PATIENT / NEW ACTIVE CARE VISIT'),
          style: TextStyle(
            color: state.accentColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        Text(

          state.translate('Request care'),
          style: TextStyle(
            color: foreground,
            fontSize: 34,
            height: 1.15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(

          state.translate(
            'Share what support you need and when. Your request will be added to your temporary active care visit list.',
          ),
          style: TextStyle(color: muted, height: 1.5),
        ),
      ],
    );
  }

  Widget _activeCareVisitForm(
    CarePulseState state,
    Color foreground,
    Color muted,
  ) {
    return _Panel(

      state: state,
      child: Form(

        key: _formKey,
        child: Column(

          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StepProgress(

              current: _step,
              state: state,
              foreground: foreground,
              muted: muted,
            ),
            const SizedBox(height: 24),
            if (_step == 0) _serviceStep(state, foreground, muted),
            if (_step == 1) _scheduleStep(state, foreground, muted),
            if (_step == 2) _locationStep(state, foreground, muted),
            const SizedBox(height: 22),
            Row(

              children: [
                if (_step > 0)
                  OutlinedButton.icon(

                    onPressed: () => setState(() => _step--),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(state.translate('Back')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: foreground,
                      side: BorderSide(
                        color: state.accentColor.withValues(alpha: 0.45),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                    ),
                  ),
                const Spacer(),
                FilledButton.icon(

                  onPressed: _canContinue ? _advance : null,
                  icon: Icon(
                    _step == 2 ? Icons.check : Icons.arrow_forward,
                    size: 19,
                  ),
                  label: Text(
                    state.translate(_step == 2 ? 'Save request' : 'Continue'),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: state.accentColor,
                    foregroundColor: foreground,
                    disabledBackgroundColor: state.accentColor.withValues(
                      alpha: 0.35,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceStep(CarePulseState state, Color foreground, Color muted) {
    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(state, foreground, 'What kind of care do you need?'),
        const SizedBox(height: 8),
        Text(

          state.translate('Choose one service for this visit.'),
          style: TextStyle(color: muted, height: 1.45),
        ),
        const SizedBox(height: 18),
        ..._services.map((service) {
          final selected = _service == service;
          return Padding(

            padding: const EdgeInsets.only(bottom: 10),
            child: Material(

              color: selected
                  ? state.accentColor.withValues(alpha: 0.13)
                  : state.backgroundColor.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(13),
              child: InkWell(

                onTap: () => setState(() => _service = service),
                borderRadius: BorderRadius.circular(13),
                child: Container(

                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: selected
                          ? state.accentColor
                          : state.accentColor.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(

                    children: [
                      Icon(

                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected ? state.accentColor : muted,
                        size: 21,
                      ),
                      const SizedBox(width: 12),
                      Expanded(

                        child: Text(
                          state.translate(service),
                          style: TextStyle(
                            color: foreground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (_service == null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              state.translate('Select a service to continue.'),
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _scheduleStep(CarePulseState state, Color foreground, Color muted) {
    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(state, foreground, 'Choose a time'),
        const SizedBox(height: 18),
        _PickerTile(

          label: state.translate('Requested date'),
          value: _requestedStart == null
              ? state.translate('Choose a date')
              : MaterialLocalizations.of(context)
                    .formatMediumDate(_requestedStart!),
          icon: Icons.calendar_month,
          state: state,
          foreground: foreground,
          onTap: _selectDate,
        ),
        const SizedBox(height: 14),
        _PickerTile(

          label: state.translate('Start time'),
          value: _requestedStart == null
              ? state.translate('Choose a time')
              : MaterialLocalizations.of(context)
                    .formatTimeOfDay(TimeOfDay.fromDateTime(_requestedStart!)),
          icon: Icons.schedule,
          state: state,
          foreground: foreground,
          onTap: _selectTime,
        ),
        const SizedBox(height: 18),
        _label(state, foreground, 'Visit length'),
        const SizedBox(height: 8),
        DropdownButtonFormField<double>(

          initialValue: _duration,
          dropdownColor: state.cardColor,
          style: TextStyle(color: foreground),
          decoration: _decoration(state, foreground),
          items: _durations
              .map(
                (hours) => DropdownMenuItem(

                  value: hours,
                  child: Text(
                    '${hours == hours.roundToDouble() ? hours.toInt() : hours} ${state.translate(hours == 1 ? 'hour' : 'hours')}',
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) setState(() => _duration = value);
          },
        ),
        const SizedBox(height: 14),
        _Hint(

          icon: Icons.info_outline,
          text: state.translate(
            'Caregivers can review the requested time and visit length before accepting.',
          ),
          foreground: muted,
          accent: state.accentColor,
        ),
        if (_requestedStart != null && !_hasValidStart)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              state.translate('Choose a start time in the future.'),
              style: TextStyle(color: Colors.orange.shade300, fontSize: 13),
            ),
          ),
      ],
    );
  }

  Widget _locationStep(CarePulseState state, Color foreground, Color muted) {
    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(state, foreground, 'Where and what should we know?'),
        const SizedBox(height: 18),
        _label(state, foreground, 'Address label'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(

          initialValue: _addressLabel,
          dropdownColor: state.cardColor,
          style: TextStyle(color: foreground),
          decoration: _decoration(state, foreground),
          items: [
            DropdownMenuItem(

              value: 'Home',
              child: Text(state.translate('Home')),
            ),
            DropdownMenuItem(

              value: 'Work',
              child: Text(state.translate('Work')),
            ),
            DropdownMenuItem(

              value: 'Other',
              child: Text(state.translate('Other')),
            ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _addressLabel = value);
          },
        ),
        const SizedBox(height: 16),
        _textField(

          state: state,
          foreground: foreground,
          label: state.translate('City'),
          controller: _cityController,
          validator: (value) => (value?.trim().isNotEmpty ?? false)
              ? null
              : state.translate('Enter your city.'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        _textField(

          state: state,
          foreground: foreground,
          label: state.translate('Street address'),
          controller: _streetController,
          validator: (value) => (value?.trim().isNotEmpty ?? false)
              ? null
              : state.translate('Enter your street address.'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        _textField(

          state: state,
          foreground: foreground,
          label: state.translate('Entry or access instructions (optional)'),
          controller: _accessController,
          hint: state.translate('Door code, entry details, and so on'),
          maxLines: 2,
          validator: (_) => null,
        ),
        const SizedBox(height: 16),
        _label(state, foreground, 'Affected area (optional)'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(

          initialValue: _bodyRegion,
          dropdownColor: state.cardColor,
          style: TextStyle(color: foreground),
          decoration: _decoration(
            state,
            foreground,
          ).copyWith(hintText: state.translate('Select a body area')),
          items: _bodyRegions
              .map(
                (region) => DropdownMenuItem(

                  value: region,
                  child: Text(state.translate(region)),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _bodyRegion = value;
            });
          },
        ),
        const SizedBox(height: 16),
        _textField(

          state: state,
          foreground: foreground,
          label: state.translate('Medical notes or symptoms'),
          hint: state.translate(
            'Describe symptoms, mobility needs, or care instructions',
          ),
          controller: _notesController,
          maxLines: 4,
          validator: (value) {
            if ((value?.trim().isNotEmpty ?? false) && _bodyRegion == null) {
              return state.translate(
                'Select an affected area when adding medical notes.',
              );
            }
            return null;
          },
          onChanged: (_) => setState(() {}),
        ),
        if (_notesController.text.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          _label(state, foreground, 'Severity'),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(

            initialValue: _severity,
            dropdownColor: state.cardColor,
            style: TextStyle(color: foreground),
            decoration: _decoration(state, foreground),
            items: List.generate(
              5,
              (index) => DropdownMenuItem(

                value: index + 1,
                child: Text('${index + 1} / 5'),
              ),
            ),
            onChanged: (value) {
              if (value != null) setState(() => _severity = value);
            },
          ),
        ],
        const SizedBox(height: 14),
        _Hint(

          icon: Icons.visibility_outlined,
          text: state.translate(
            'Notes are kept only in the temporary in-memory active care visit list.',
          ),
          foreground: muted,
          accent: state.accentColor,
        ),
      ],
    );
  }

  Widget _summary(CarePulseState state, Color foreground, Color muted) {
    final date = _requestedStart == null
        ? 'Choose a date and time'
        : '${MaterialLocalizations.of(context).formatMediumDate(_requestedStart!)} · ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_requestedStart!))}';
    final hours = _duration == _duration.roundToDouble()
        ? _duration.toInt().toString()
        : _duration.toString();
    return _Panel(

      state: state,
      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(

            state.translate('ACTIVE CARE VISIT SUMMARY'),
            style: TextStyle(
              color: state.accentColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(

            state.translate('Visit overview'),
            style: TextStyle(
              color: foreground,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          _SummaryRow(

            label: 'Service',
            value: _service ?? 'Not selected',
            foreground: foreground,
            muted: muted,
            translate: state.translate,
          ),
          _SummaryRow(

            label: 'When',
            value: _requestedStart == null ? date : date,
            foreground: foreground,
            muted: muted,
            translate: state.translate,
          ),
          _SummaryRow(

            label: 'Duration',
            value: '$hours ${_duration == 1 ? 'hour' : 'hours'}',
            foreground: foreground,
            muted: muted,
            translate: state.translate,
          ),
          _SummaryRow(

            label: 'Location',
            value: _cityController.text.trim().isEmpty
                ? 'Add your city'
                : _cityController.text.trim(),
            foreground: foreground,
            muted: muted,
            translate: state.translate,
          ),
          const SizedBox(height: 14),
          Container(

            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: state.backgroundColor.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: state.accentColor.withValues(alpha: 0.22),
              ),
            ),
            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.translate('Estimated cost'),
                  style: TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(
                  state.translate('Pending caregiver match'),
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.translate('Pricing is not calculated in this preview.'),
                  style: TextStyle(color: muted, height: 1.4, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Hint(

            icon: Icons.event_available,
            text: state.translate(
              'This preview does not create an active care visit or store your details.',
            ),
            foreground: muted,
            accent: state.accentColor,
          ),
        ],
      ),
    );
  }

  Widget _confirmation(CarePulseState state, Color foreground, Color muted) {
    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 40),
      child: _Panel(

        state: state,
        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(

              backgroundColor: state.accentColor,
              foregroundColor: foreground,
              child: const Icon(Icons.check),
            ),
            const SizedBox(height: 20),
            Text(

              state.translate('REQUEST SAVED LOCALLY'),
              style: TextStyle(
                color: state.accentColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(

              state.translate('Your care request was added.'),
              style: TextStyle(
                color: foreground,
                fontSize: 30,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(

              state.translate(
                'This request is stored temporarily in this app session only. It is not sent to a server or saved after the app closes.',
              ),
              style: TextStyle(color: muted, height: 1.6),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(

              onPressed: () =>
                  Navigator.of(context)
                      .pushReplacementNamed('/my-active-care-visits'),
              icon: const Icon(
                Icons.event_available,
              ),
              label: Text(state.translate('View active care visits')),
              style: FilledButton.styleFrom(
                backgroundColor: state.accentColor,
                foregroundColor: foreground,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(

              'Active care visit #${_submittedActiveCareVisitId ?? ''}',
              style: TextStyle(color: muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(CarePulseState state, Color foreground, String title) {
    return Text(
      state.translate(title),
      style: TextStyle(
        color: foreground,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _label(CarePulseState state, Color foreground, String label) {
    return Text(
      state.translate(label),
      style: TextStyle(
        color: foreground,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _textField({
    required CarePulseState state,
    required Color foreground,
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    String? hint,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
  }) {
    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(state, foreground, label),
        const SizedBox(height: 8),
        TextFormField(

          controller: controller,
          maxLines: maxLines,
          validator: (value) {
            final error = validator(value);
            return error == null ? null : state.translate(error);
          },
          onChanged: onChanged,
          style: TextStyle(color: foreground),
          decoration: _decoration(state, foreground).copyWith(
            hintText: hint == null ? null : state.translate(hint),
            alignLabelWithHint: maxLines > 1,
          ),
        ),
      ],
    );
  }

  InputDecoration _decoration(CarePulseState state, Color foreground) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: state.accentColor.withValues(alpha: 0.28)),
    );
    return InputDecoration(
      filled: true,
      fillColor: state.backgroundColor.withValues(alpha: 0.35),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: TextStyle(color: foreground.withValues(alpha: 0.45)),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: state.accentColor, width: 1.5),
      ),
      errorMaxLines: 2,
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.state, required this.child});

  final CarePulseState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(

      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: state.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: state.accentColor.withValues(alpha: 0.24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({
    required this.current,
    required this.state,
    required this.foreground,
    required this.muted,
  });

  final int current;
  final CarePulseState state;
  final Color foreground;
  final Color muted;

  static const labels = ['Service', 'Schedule', 'Location & needs'];

  @override
  Widget build(BuildContext context) {
    return Row(

      children: List.generate(labels.length, (index) {
        final active = current == index;
        final complete = current > index;
        final color = active || complete ? state.accentColor : muted;
        return Expanded(

          child: Padding(

            padding: EdgeInsetsDirectional.only(
              end: index == labels.length - 1 ? 0 : 8,
            ),
            child: Container(

              padding: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active ? state.accentColor : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Row(

                children: [
                  Container(

                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: complete ? state.accentColor : Colors.transparent,
                      border: Border.all(color: color),
                    ),
                    child: complete
                        ? Icon(
                            Icons.check,
                            color: foreground,
                            size: 16,
                          )
                        : Text(
                            '0${index + 1}',
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      state.translate(labels[index]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? foreground : muted,
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.state,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final CarePulseState state;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(

      color: state.backgroundColor.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(

        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(

          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: state.accentColor.withValues(alpha: 0.28),
            ),
          ),
          child: Row(

            children: [
              Icon(
                icon,
                color: state.accentColor,
              ),
              const SizedBox(width: 12),
              Expanded(

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.translate(label),
                      style: TextStyle(
                        color: foreground.withValues(alpha: 0.68),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.translate(value),
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.edit_calendar,
                color: state.accentColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({
    required this.icon,
    required this.text,
    required this.foreground,
    required this.accent,
  });

  final IconData icon;
  final String text;
  final Color foreground;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return Row(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: accent, size: 18),
        const SizedBox(width: 9),
        Expanded(

          child: Text(
            translate(text),
            style: TextStyle(color: foreground, height: 1.45, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.foreground,
    required this.muted,
    required this.translate,
  });

  final String label;
  final String value;
  final Color foreground;
  final Color muted;
  final String Function(String) translate;

  @override
  Widget build(BuildContext context) {
    return Padding(

      padding: const EdgeInsets.only(bottom: 15),
      child: Row(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(

            flex: 2,
            child: Text(
              translate(label),
              style: TextStyle(color: muted, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              translate(value),
              textAlign: TextAlign.end,
              style: TextStyle(
                color: foreground,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
