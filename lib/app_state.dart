import 'package:flutter/material.dart';

import 'i18n.dart';

class CarePulseUser {
  const CarePulseUser({
    required this.firstName,
    required this.lastName,
    required this.roleName,
  });

  final String firstName;
  final String lastName;
  final String roleName;
}

class CarePulseState extends ChangeNotifier {
  bool isNavVisible = false;
  bool isViewLocked = false;
  bool darkMode = true;
  String language = 'en';
  String currentPath = '/';
  Color backgroundColor = const Color(0xFF101B2A);
  Color headerColor = const Color(0xFF172638);
  Color cardColor = const Color(0xFF1D3141);
  Color accentColor = const Color(0xFFF0B96B);
  bool reduceMotion = false;
  bool compactLayout = false;
  bool confirmActions = true;
  CarePulseUser? user;

  bool get isRtl => language == 'ar';

  String translate(String text) => translateText(text, language: language);

  void setNavVisible(bool visible) {
    if (isNavVisible == visible) return;
    isNavVisible = visible;
    notifyListeners();
  }

  void toggleNav() {
    isNavVisible = !isNavVisible;
    notifyListeners();
  }

  void toggleViewLock() {
    isViewLocked = !isViewLocked;
    notifyListeners();
  }

  void setCurrentPath(String path) {
    if (currentPath == path) return;
    currentPath = path;
    notifyListeners();
  }

  void updatePreferences({
    bool? darkMode,
    String? language,
    Color? backgroundColor,
    Color? headerColor,
    Color? cardColor,
    Color? accentColor,
    bool? reduceMotion,
    bool? compactLayout,
    bool? confirmActions,
  }) {
    if (language != null &&
        !supportedLanguages.any((supported) => supported.code == language)) {
      throw ArgumentError.value(language, 'language', 'Unsupported language');
    }
    this.darkMode = darkMode ?? this.darkMode;
    this.language = language ?? this.language;
    this.backgroundColor = backgroundColor ?? this.backgroundColor;
    this.headerColor = headerColor ?? this.headerColor;
    this.cardColor = cardColor ?? this.cardColor;
    this.accentColor = accentColor ?? this.accentColor;
    this.reduceMotion = reduceMotion ?? this.reduceMotion;
    this.compactLayout = compactLayout ?? this.compactLayout;
    this.confirmActions = confirmActions ?? this.confirmActions;
    notifyListeners();
  }

  void resetPreferences() {
    darkMode = true;
    language = 'en';
    backgroundColor = const Color(0xFF101B2A);
    headerColor = const Color(0xFF172638);
    cardColor = const Color(0xFF1D3141);
    accentColor = const Color(0xFFF0B96B);
    reduceMotion = false;
    compactLayout = false;
    confirmActions = true;
    notifyListeners();
  }
}

class CarePulseScope extends InheritedNotifier<CarePulseState> {
  const CarePulseScope({
    required CarePulseState notifier,
    required super.child,
    super.key,
  }) : super(notifier: notifier);

  static CarePulseState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CarePulseScope>();
    final state = scope?.notifier;
    assert(state != null, 'CarePulseScope is missing from the widget tree.');
    return state!;
  }
}
