import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'components/header.dart';
import 'components/nav_bar.dart';
import 'pages/about.dart';
import 'pages/dispatch.dart';
import 'pages/home.dart';
import 'pages/login.dart';
import 'pages/my_active_care_visits.dart';
import 'pages/notifications.dart';
import 'pages/register.dart';
import 'pages/request_care.dart';
import 'pages/settings.dart';

const _baseColor = Color(0xFF101B2A);
const _mainColor = Color(0xFFF0B96B);
const _textColor = Color(0xFFF5EADB);

void main() {
  runApp(const CarePulseApp());
}

class CarePulseApp extends StatefulWidget {
  const CarePulseApp({super.key});

  @override
  State<CarePulseApp> createState() => _CarePulseAppState();
}

class _CarePulseAppState extends State<CarePulseApp> {
  final CarePulseState _appState = CarePulseState();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final _routeObserver = _CarePulseRouteObserver(_appState);

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  void _navigate(String path) {
    final previousPath = _appState.currentPath;
    _appState.setNavVisible(false);
    if (previousPath == path) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    } else {
      _navigatorKey.currentState?.pushNamed(path);
    }
  }

  Widget _pageFor(String path) {
    if (path == '/') return const HomePage();
    if (path == '/A') return const AboutPage();
    if (path == '/S') return const SettingsPage();
    if (path == '/L') return const LoginPage();
    if (path == '/RG') return const RegisterPage();
    if (path == '/request-care') return const RequestCarePage();
    if (path == '/my-active-care-visits') return const MyActiveCareVisitsPage();
    if (path == '/dispatch') return const DispatchPage();
    if (path == '/notifications') return const NotificationsPage();

    const titles = <String, String>{
      '/L': 'Login',
      '/RG': 'Register',
      '/dashboard/patient': 'Patient dashboard',
      '/dashboard/caregiver': 'Caregiver dashboard',
      '/dashboard/admin': 'Admin dashboard',
      '/admin/users': 'User management',
      '/admin/dashboard': 'Safety operations',
      '/request-care': 'Request care',
      '/my-active-care-visits': 'My active care visits',
      '/medical-profile': 'Medical profile',
      '/caregiver/service-zones': 'Coverage & availability',
      '/medications': 'Medications',
      '/items': 'Items & equipment',
      '/emergency': 'Emergency',
      '/notifications': 'Notifications',
      '/settings/security': 'Security',
      '/dispatch': 'Care dispatch',
      '/billing': 'Billing',
      '/A': 'About',
      '/S': 'Settings',
      '/AN': 'Anatomy',
      '/F': 'Flights',
      '/R': 'Reserved Flights',
      '/C': 'Contact',
      '/M': 'Messages',
      '/P': 'Planes',
      '/T': 'Test',
      '/AC': 'Accounts',
    };

    final title =
        titles[path] ??
        (path.startsWith('/shift/')
            ? 'Shift execution'
            : path.startsWith('/review/')
            ? 'Shift review'
            : 'Page not found');
    return PlaceholderPage(title: title);
  }

  Route<void> _onGenerateRoute(RouteSettings settings) {
    final path = settings.name ?? '/';
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => _pageFor(path),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(

      animation: _appState,

      builder: (context, _) => CarePulseScope(
        notifier: _appState,
        child: MaterialApp(

          title: 'CarePulse',
          debugShowCheckedModeBanner: false,
          locale: Locale(_appState.language),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => Directionality(

            textDirection: _appState.isRtl
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          ),
          theme: ThemeData(

            brightness: _appState.darkMode ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: _appState.backgroundColor,
            colorScheme: ColorScheme(
              brightness: _appState.darkMode
                  ? Brightness.dark
                  : Brightness.light,
              primary: _appState.accentColor,
              onPrimary: _appState.darkMode ? _textColor : Colors.white,
              secondary: _appState.accentColor,
              onSecondary: _appState.darkMode ? _textColor : Colors.white,
              error: Colors.red,
              onError: Colors.white,
              surface: _appState.headerColor,
              onSurface: _appState.darkMode
                  ? _textColor
                  : const Color(0xFF172638),
            ),
            fontFamily: 'Roboto',
            useMaterial3: true,
          ),
          home: Builder(

            builder: (context) {
              final screenHeight = MediaQuery.sizeOf(context).height;
              final headerHeight = math.max(56.0, screenHeight * 0.1);
              return Scaffold(

                body: Column(

                  children: [
                    SizedBox(

                      height: headerHeight,
                      child: CarePulseHeader(
                        onNavigate: _navigate,
                      ),
                    ),
                    Expanded(

                      child: Stack(

                        children: [
                          Positioned.fill(

                            child: Navigator(
                              key: _navigatorKey,
                              initialRoute: '/',
                              onGenerateRoute: _onGenerateRoute,
                              observers: [_routeObserver],
                            ),
                          ),
                          Positioned(

                            top: 0,
                            bottom: 0,
                            left: _appState.isRtl ? null : 0,
                            right: _appState.isRtl ? 0 : null,
                            child: AnimatedBuilder(
                              animation: _appState,
                              builder: (context, _) {
                                final width = math.min(
                                  240.0,
                                  MediaQuery.sizeOf(context).width * 0.78,
                                );
                                return SizedBox(
                                  width: width,
                                  child: IgnorePointer(

                                    ignoring: !_appState.isNavVisible,
                                    child: AnimatedSlide(

                                      duration: Duration(
                                        milliseconds: _appState.reduceMotion
                                            ? 0
                                            : 300,
                                      ),
                                      curve: Curves.easeInOut,
                                      offset: _appState.isNavVisible
                                          ? Offset.zero
                                          : Offset(_appState.isRtl ? 1 : -1, 0),
                                      child: CarePulseNavBar(

                                        onNavigate: _navigate,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CarePulseRouteObserver extends NavigatorObserver {
  _CarePulseRouteObserver(this.state);

  final CarePulseState state;

  void _updatePath(Route<dynamic>? route) {
    final path = route?.settings.name;
    if (path != null) state.setCurrentPath(path);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _updatePath(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _updatePath(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _updatePath(newRoute);
  }
}

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    return ColoredBox(

      color: _baseColor,
      child: Center(

        child: Padding(

          padding: const EdgeInsets.all(24),
          child: Column(

            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.translate('CarePulse'),
                style: const TextStyle(
                  color: _mainColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                state.translate(title),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _textColor,
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                state.translate(
                  'This page is not available in the current project yet.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _textColor.withValues(alpha: 0.62),
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
