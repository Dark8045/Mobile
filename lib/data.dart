import 'package:flutter/foundation.dart';

class CareNotification {
  const CareNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.type,
    required this.isRead,
  });

  final int id;
  final String title;
  final String body;
  final DateTime createdAt;
  final String type;
  final bool isRead;

  CareNotification copyWith({bool? isRead}) {
    return CareNotification(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      type: type,
      isRead: isRead ?? this.isRead,
    );
  }
}

class CareNotificationStore {
  CareNotificationStore._();

  static List<CareNotification> _seedNotifications() {
    final now = DateTime.now();
    return [
      CareNotification(
        id: 1,
        title: 'Care request received',
        body: 'Your personal care request is pending caregiver match.',
        createdAt: now.subtract(const Duration(minutes: 8)),
        type: 'Care_Request',
        isRead: false,
      ),
      CareNotification(
        id: 2,
        title: 'Medication support requested',
        body: 'A medication support visit is pending caregiver match.',
        createdAt: now.subtract(const Duration(hours: 2)),
        type: 'Care_Request',
        isRead: false,
      ),
      CareNotification(
        id: 3,
        title: 'Mobility assistance update',
        body: 'Your mobility assistance request is ready for caregiver review.',
        createdAt: now.subtract(const Duration(days: 1)),
        type: 'Care_Request',
        isRead: true,
      ),
    ];
  }

  static final ValueNotifier<List<CareNotification>> notifications =
      ValueNotifier<List<CareNotification>>(_seedNotifications());

  static int get unreadCount =>
      notifications.value.where((notification) => !notification.isRead).length;

  static bool markRead(int id) {
    final index = notifications.value.indexWhere(
      (notification) => notification.id == id,
    );
    if (index == -1) return false;
    if (notifications.value[index].isRead) return true;
    final updated = [...notifications.value];
    updated[index] = updated[index].copyWith(isRead: true);
    notifications.value = updated;
    return true;
  }

  static void markAllRead() {
    notifications.value = [
      for (final notification in notifications.value)
        notification.copyWith(isRead: true),
    ];
  }

  @visibleForTesting
  static void resetForTesting() {
    notifications.value = _seedNotifications();
  }
}

class ActiveCareVisit {
  const ActiveCareVisit({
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

  ActiveCareVisit copyWith({String? status}) {
    return ActiveCareVisit(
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

class ActiveCareVisitStore {
  ActiveCareVisitStore._();

  static List<ActiveCareVisit> _seedCareVisits() {
    final now = DateTime.now();
    return [
      ActiveCareVisit(
        id: 1,
        service: 'Personal care',
        requestedStart: DateTime(now.year, now.month, now.day + 1, 9, 0),
        durationHours: 2,
        addressLabel: 'Home',
        streetAddress: '12 Main Street',
        city: 'Springfield',
        accessInstructions: 'Ring the front door bell.',
        bodyRegion: null,
        medicalNotes: 'Assistance with morning hygiene and dressing.',
        severity: 2,
        status: 'Pending',
      ),
      ActiveCareVisit(
        id: 2,
        service: 'Medication support',
        requestedStart: DateTime(now.year, now.month, now.day + 2, 14, 30),
        durationHours: 1.5,
        addressLabel: 'Home',
        streetAddress: '50 Oak Avenue',
        city: 'Springfield',
        accessInstructions:
            'Side entrance; keypad code is on the care profile.',
        bodyRegion: null,
        medicalNotes: 'Medication reminder and refill check.',
        severity: 2,
        status: 'Pending',
      ),
      ActiveCareVisit(
        id: 3,
        service: 'Mobility assistance',
        requestedStart: DateTime(now.year, now.month, now.day + 3, 10, 0),
        durationHours: 3,
        addressLabel: 'Residence',
        streetAddress: '88 Riverside Drive',
        city: 'Springfield',
        accessInstructions: 'Call when arriving in the lobby.',
        bodyRegion: 'Hips and legs',
        medicalNotes: 'Support for walking and a short outdoor activity.',
        severity: 3,
        status: 'Pending',
      ),
    ];
  }

  static final ValueNotifier<List<ActiveCareVisit>> activeCareVisits =
      ValueNotifier<List<ActiveCareVisit>>(_seedCareVisits());
  static int _nextId = 4;

  static ActiveCareVisit add({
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
    final activeCareVisit = ActiveCareVisit(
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
    activeCareVisits.value = [...activeCareVisits.value, activeCareVisit];
    return activeCareVisit;
  }

  static bool cancel(int id) {
    return updateStatus(id, 'Cancelled');
  }

  static bool accept(int id) {
    return updateStatus(id, 'Accepted');
  }

  static bool updateStatus(int id, String status) {
    final index = activeCareVisits.value.indexWhere(
      (activeCareVisit) => activeCareVisit.id == id,
    );
    if (index == -1) return false;
    final updated = [...activeCareVisits.value];
    updated[index] = updated[index].copyWith(status: status);
    activeCareVisits.value = updated;
    return true;
  }

  @visibleForTesting
  static void clearForTesting() {
    activeCareVisits.value = [];
    _nextId = 1;
  }
}
