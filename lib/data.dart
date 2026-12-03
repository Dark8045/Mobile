import 'package:flutter/foundation.dart';

class CareAppointment {
  const CareAppointment({
    required this.id,
    required this.service,
    required this.requestedStart,
    required this.durationHours,
    required this.addressLabel,
    required this.streetAddress,
    required this.city,
    required this.accessInstructions,
    required this.bodyRegion,
    required this.medicalNotes,
    required this.severity,
    required this.status,
  });

  final int id;
  final String service;
  final DateTime requestedStart;
  final double durationHours;
  final String addressLabel;
  final String streetAddress;
  final String city;
  final String accessInstructions;
  final String? bodyRegion;
  final String medicalNotes;
  final int severity;
  final String status;

  CareAppointment copyWith({String? status}) {
    return CareAppointment(
      id: id,
      service: service,
      requestedStart: requestedStart,
      durationHours: durationHours,
      addressLabel: addressLabel,
      streetAddress: streetAddress,
      city: city,
      accessInstructions: accessInstructions,
      bodyRegion: bodyRegion,
      medicalNotes: medicalNotes,
      severity: severity,
      status: status ?? this.status,
    );
  }
}

class CareAppointmentStore {
  CareAppointmentStore._();

  static final ValueNotifier<List<CareAppointment>> appointments =
      ValueNotifier<List<CareAppointment>>([]);
  static int _nextId = 1;

  static CareAppointment add({
    required String service,
    required DateTime requestedStart,
    required double durationHours,
    required String addressLabel,
    required String streetAddress,
    required String city,
    required String accessInstructions,
    required String? bodyRegion,
    required String medicalNotes,
    required int severity,
  }) {
    final appointment = CareAppointment(
      id: _nextId++,
      service: service,
      requestedStart: requestedStart,
      durationHours: durationHours,
      addressLabel: addressLabel,
      streetAddress: streetAddress,
      city: city,
      accessInstructions: accessInstructions,
      bodyRegion: bodyRegion,
      medicalNotes: medicalNotes,
      severity: severity,
      status: 'Pending',
    );
    appointments.value = [...appointments.value, appointment];
    return appointment;
  }

  static bool cancel(int id) {
    return updateStatus(id, 'Cancelled');
  }

  static bool accept(int id) {
    return updateStatus(id, 'Accepted');
  }

  static bool updateStatus(int id, String status) {
    final index = appointments.value.indexWhere(
      (appointment) => appointment.id == id,
    );
    if (index == -1) return false;
    final updated = [...appointments.value];
    updated[index] = updated[index].copyWith(status: status);
    appointments.value = updated;
    return true;
  }

  @visibleForTesting
  static void clearForTesting() {
    appointments.value = [];
    _nextId = 1;
  }
}
