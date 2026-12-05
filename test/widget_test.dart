import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:carepulse/app_state.dart';
import 'package:carepulse/data.dart';
import 'package:carepulse/i18n.dart';
import 'package:carepulse/main.dart';
import 'package:carepulse/components/header.dart';

void main() {
  test('only English and Arabic are available for translation', () {
    expect(supportedLanguages.map((language) => language.code), ['en', 'ar']);
    final state = CarePulseState();
    expect(state.translate('Request care'), 'Request care');
    state.updatePreferences(language: 'ar');
    expect(state.translate('Request care'), 'طلب الرعاية');
    expect(state.isRtl, isTrue);
    expect(() => state.updatePreferences(language: 'es'), throwsArgumentError);
    state.dispose();
  });

  testWidgets('home page loads and navigation can be opened', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CarePulseApp());
    await tester.pump();

    expect(find.text('CarePulse'), findsOneWidget);
    expect(find.text('Care that starts at home.'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Anatomy'), findsOneWidget);
  });

  testWidgets('about page opens from navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const CarePulseApp());
    await tester.pump();

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('About'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Better care begins at home.'), findsOneWidget);
    expect(find.text('Trust comes first'), findsOneWidget);
    expect(find.text('From request to reassurance.'), findsOneWidget);
  });

  testWidgets('navigation hover animation renders without layout errors', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CarePulseApp());
    await tester.pump();
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Login')));
    await mouse.moveTo(tester.getCenter(find.text('Login')));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);

    await mouse.moveTo(const Offset(500, 500));
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.takeException(), isNull);
    await mouse.removePointer();
  });

  testWidgets('notifications page displays and marks demo notifications read', (
    WidgetTester tester,
  ) async {
    CareNotificationStore.resetForTesting();
    addTearDown(CareNotificationStore.resetForTesting);

    await tester.pumpWidget(const CarePulseApp());
    await tester.pump();

    expect(find.byTooltip('Notifications'), findsOneWidget);
    expect(CareNotificationStore.unreadCount, 2);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Care request received'), findsOneWidget);
    expect(find.text('Medication support requested'), findsOneWidget);
    expect(find.text('Mobility assistance update'), findsOneWidget);

    await tester.tap(find.text('Mark all as read'));
    await tester.pump();

    expect(CareNotificationStore.unreadCount, 0);
    expect(find.byTooltip('Notifications'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Arabic translates About and moves header controls to RTL sides',
    (WidgetTester tester) async {
      await tester.pumpWidget(const CarePulseApp());
      await tester.pump();

      final state = CarePulseScope.of(
        tester.element(find.byType(CarePulseHeader)),
      );
      state.updatePreferences(language: 'ar');
      await tester.pump(const Duration(milliseconds: 100));

      final menu = find.byTooltip('فتح قائمة التنقل');
      final notifications = find.byTooltip('الإشعارات');
      expect(
        tester.getCenter(menu).dx,
        greaterThan(tester.getCenter(notifications).dx),
      );
      expect(find.text('رعاية تبدأ من المنزل.'), findsOneWidget);

      await tester.tap(menu);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('حول'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('رعاية أفضل تبدأ من المنزل.'), findsOneWidget);
      expect(find.text('الثقة أولًا'), findsOneWidget);
      expect(find.text('Better care begins at home.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('login and registration pages navigate without errors', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CarePulseApp());
    await tester.pump();
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Login'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign up for free'));
    await tester.tap(find.text('Sign up for free'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('I am joining as'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('request care is available as a local active care visit form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CarePulseApp());
    await tester.pump();
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Request care'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Request care'), findsNWidgets(2));
    expect(
      find.text(
        'Demo mode: requests are saved only in a temporary in-memory list.',
      ),
      findsOneWidget,
    );
    expect(find.text('What kind of care do you need?'), findsOneWidget);

    await tester.tap(find.text('Personal care'));
    await tester.pump();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a time'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('active care visits read and update the temporary request list', (
    WidgetTester tester,
  ) async {
    ActiveCareVisitStore.clearForTesting();
    addTearDown(ActiveCareVisitStore.clearForTesting);
    final activeCareVisit = ActiveCareVisitStore.add(
      service: 'Personal care',
      requestedStart: DateTime.now().add(const Duration(days: 1)),
      durationHours: 2,
      addressLabel: 'Home',
      streetAddress: '12 Main Street',
      city: 'Springfield',
      accessInstructions: 'Ring the bell',
      bodyRegion: null,
      medicalNotes: '',
      severity: 2,
    );

    await tester.pumpWidget(const CarePulseApp());
    await tester.pump();
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('My active care visits').last);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Personal care'), findsOneWidget);

    await tester.tap(find.text('Personal care'));
    await tester.pumpAndSettle();
    expect(find.text('Home: 12 Main Street, Springfield'), findsOneWidget);
    await tester.tap(find.text('Cancel request'));
    await tester.pumpAndSettle();

    expect(
      ActiveCareVisitStore.activeCareVisits.value.single.status,
      'Cancelled',
    );
    await tester.tap(find.textContaining('Canceled'));
    await tester.pump();
    expect(find.text('Personal care'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(activeCareVisit.id, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dispatch reads and accepts a temporary active care visit', (
    WidgetTester tester,
  ) async {
    ActiveCareVisitStore.clearForTesting();
    addTearDown(ActiveCareVisitStore.clearForTesting);
    final request = ActiveCareVisitStore.add(
      service: 'Medication support',
      requestedStart: DateTime.now().add(const Duration(days: 2)),
      durationHours: 1.5,
      addressLabel: 'Home',
      streetAddress: '50 Oak Avenue',
      city: 'Springfield',
      accessInstructions: '',
      bodyRegion: null,
      medicalNotes: '',
      severity: 2,
    );

    await tester.pumpWidget(const CarePulseApp());
    await tester.pump();
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Care dispatch'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('1 open request'), findsOneWidget);
    expect(find.text('Medication support'), findsOneWidget);
    expect(find.text('Springfield'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pump();

    expect(ActiveCareVisitStore.activeCareVisits.value.single.id, request.id);
    expect(
      ActiveCareVisitStore.activeCareVisits.value.single.status,
      'Accepted',
    );
    expect(find.text('0 open requests'), findsOneWidget);
    expect(
      find.text(
        'Accepted in this app session only. No caregiver was notified.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
