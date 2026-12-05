import 'package:flutter/material.dart';

import '../app_state.dart';
import '../i18n.dart';

const _darkPalette = <Color>[
  Color(0xFF101B2A),
  Color(0xFF172638),
  Color(0xFF1D3141),
  Color(0xFFF0B96B),
  Color(0xFF244C5A),
  Color(0xFF573F43),
  Color(0xFF312A4F),
  Color(0xFF3B4936),
];

const _lightPalette = <Color>[
  Color(0xFFF4F0E8),
  Color(0xFFFFFFFF),
  Color(0xFFE7E2D8),
  Color(0xFF176B64),
  Color(0xFFDCEAE6),
  Color(0xFFF2DFDF),
  Color(0xFFE5E1F2),
  Color(0xFFE3EBD9),
];

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    final muted = foreground.withValues(alpha: 0.65);
    final spacing = state.compactLayout ? 12.0 : 20.0;

    return Directionality(

      textDirection: state.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(

        backgroundColor: state.backgroundColor,
        body: SafeArea(

          top: false,
          child: Center(

            child: ConstrainedBox(

              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(

                padding: EdgeInsets.all(state.compactLayout ? 16 : 28),
                children: [
                  Container(

                    padding: EdgeInsets.all(state.compactLayout ? 18 : 28),
                    decoration: BoxDecoration(
                      color: state.cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: state.accentColor.withValues(alpha: 0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(

                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(

                          children: [
                            Expanded(

                              child: Column(

                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(

                                    state.translate('CAREPULSE WORKSPACE'),
                                    style: TextStyle(
                                      color: state.accentColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(

                                    state.translate('Settings'),
                                    style: TextStyle(
                                      color: foreground,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(

                                    state.translate(
                                      'Shape your workspace, appearance, and preferences.',
                                    ),
                                    style: TextStyle(color: muted, height: 1.5),
                                  ),
                                ],
                              ),
                            ),
                            Icon(

                              Icons.tune,
                              color: state.accentColor,
                              size: 38,
                            ),
                          ],
                        ),
                        SizedBox(height: spacing),
                        _Section(

                          title: 'Appearance',
                          description: 'These preferences apply in this app session only.',
                          foreground: foreground,
                          muted: muted,
                          accent: state.accentColor,
                          child: Column(

                            children: [
                              _BooleanPreference(

                                label: 'Dark mode',
                                description: 'Use a darker workspace palette.',
                                icon: state.darkMode
                                    ? Icons.dark_mode
                                    : Icons.light_mode,
                                value: state.darkMode,
                                foreground: foreground,
                                muted: muted,
                                accent: state.accentColor,
                                onChanged: (value) {
                                  final palette = value
                                      ? _darkPalette
                                      : _lightPalette;
                                  state.updatePreferences(
                                    darkMode: value,
                                    backgroundColor: palette[0],
                                    headerColor: palette[1],
                                    cardColor: palette[2],
                                    accentColor: palette[3],
                                  );
                                },
                              ),
                              _ColorPreference(

                                label: 'Background color',
                                description: 'Set the foundation color for the workspace.',
                                value: state.backgroundColor,
                                palette: state.darkMode
                                    ? _darkPalette
                                    : _lightPalette,
                                foreground: foreground,
                                muted: muted,
                                onChanged: (color) => state.updatePreferences(
                                  backgroundColor: color,
                                ),
                              ),
                              _ColorPreference(

                                label: 'Header and navigation color',
                                description: 'Set the color of the header and navigation panel.',
                                value: state.headerColor,
                                palette: state.darkMode
                                    ? _darkPalette
                                    : _lightPalette,
                                foreground: foreground,
                                muted: muted,
                                onChanged: (color) =>
                                    state.updatePreferences(headerColor: color),
                              ),
                              _ColorPreference(

                                label: 'Card color',
                                description: 'Set the color of cards and content panels.',
                                value: state.cardColor,
                                palette: state.darkMode
                                    ? _darkPalette
                                    : _lightPalette,
                                foreground: foreground,
                                muted: muted,
                                onChanged: (color) =>
                                    state.updatePreferences(cardColor: color),
                              ),
                              _ColorPreference(

                                label: 'Accent color',
                                description: 'Highlight titles, actions, and active states.',
                                value: state.accentColor,
                                palette: state.darkMode
                                    ? _darkPalette
                                    : _lightPalette,
                                foreground: foreground,
                                muted: muted,
                                onChanged: (color) =>
                                    state.updatePreferences(accentColor: color),
                              ),
                            ],
                          ),
                        ),
                        _Section(

                          title: 'Language',
                          description: 'Choose the reading direction used in the workspace.',
                          foreground: foreground,
                          muted: muted,
                          accent: state.accentColor,
                          child: DropdownButtonFormField<String>(

                            initialValue: state.language,
                            dropdownColor: state.cardColor,
                            style: TextStyle(color: foreground),
                            decoration: _inputDecoration(
                              state.accentColor,
                              foreground,
                            ),
                            items: [
                              for (final language in supportedLanguages)
                                DropdownMenuItem(

                                  value: language.code,
                                  child: Text(language.label),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                state.updatePreferences(language: value);
                              }
                            },
                          ),
                        ),
                        _Section(

                          title: 'Experience',
                          description:
                              'Keep the interface comfortable and predictable.',
                          foreground: foreground,
                          muted: muted,
                          accent: state.accentColor,
                          child: Column(

                            children: [
                              _BooleanPreference(

                                label: 'Reduce motion',
                                description: 'Limit animated transitions across the workspace.',
                                icon: Icons.motion_photos_off,
                                value: state.reduceMotion,
                                foreground: foreground,
                                muted: muted,
                                accent: state.accentColor,
                                onChanged: (value) => state.updatePreferences(
                                  reduceMotion: value,
                                ),
                              ),
                              _BooleanPreference(

                                label: 'Compact layout',
                                description:
                                    'Fit more information into each view.',
                                icon: Icons.view_compact,
                                value: state.compactLayout,
                                foreground: foreground,
                                muted: muted,
                                accent: state.accentColor,
                                onChanged: (value) => state.updatePreferences(
                                  compactLayout: value,
                                ),
                              ),
                              _BooleanPreference(

                                label: 'Confirm important actions',
                                description: 'Ask before potentially disruptive actions.',
                                icon: Icons.notifications_none,
                                value: state.confirmActions,
                                foreground: foreground,
                                muted: muted,
                                accent: state.accentColor,
                                onChanged: (value) => state.updatePreferences(
                                  confirmActions: value,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(

                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(

                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 16,
                            runSpacing: 12,
                            children: [
                              SizedBox(

                                width: 460,
                                child: Text(
                                  'Restore the original dark palette and preferences.',
                                  style: TextStyle(color: muted),
                                ),
                              ),
                              FilledButton(

                                onPressed: state.resetPreferences,
                                style: FilledButton.styleFrom(
                                  backgroundColor: state.accentColor,
                                  foregroundColor: state.darkMode
                                      ? const Color(0xFF172638)
                                      : Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                ),
                                child: Text(
                                  state.translate('Reset to original settings'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.description,
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.child,
  });

  final String title;
  final String description;
  final Color foreground;
  final Color muted;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return Container(

      width: double.infinity,
      margin: const EdgeInsets.only(top: 22),
      padding: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: accent.withValues(alpha: 0.25))),
      ),
      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(

            translate(title),
            style: TextStyle(
              color: foreground,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(

            translate(description),
            style: TextStyle(color: muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BooleanPreference extends StatelessWidget {
  const _BooleanPreference({
    required this.label,
    required this.description,
    required this.icon,
    required this.value,
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.onChanged,
  });

  final String label;
  final String description;
  final IconData icon;
  final bool value;
  final Color foreground;
  final Color muted;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return ListTile(

      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Icon(icon, color: accent),
      title: Text(

        translate(label),
        style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        translate(description),
        style: TextStyle(color: muted),
      ),
      trailing: Switch(

        value: value,
        activeThumbColor: accent,
        onChanged: onChanged,
      ),
      onTap: () => onChanged(!value),
    );
  }
}

class _ColorPreference extends StatelessWidget {
  const _ColorPreference({
    required this.label,
    required this.description,
    required this.value,
    required this.palette,
    required this.foreground,
    required this.muted,
    required this.onChanged,
  });

  final String label;
  final String description;
  final Color value;
  final List<Color> palette;
  final Color foreground;
  final Color muted;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return ListTile(

      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(

        translate(label),
        style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        translate(description),
        style: TextStyle(color: muted),
      ),
      trailing: InkWell(

        onTap: () async {
          final color = await showDialog<Color>(
            context: context,
            builder: (context) => AlertDialog(

              title: Text(translate(label)),
              content: Wrap(

                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final color in palette)
                    InkWell(

                      onTap: () => Navigator.pop(context, color),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(

                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color == value
                                ? foreground
                                : foreground.withValues(alpha: 0.25),
                            width: color == value ? 3 : 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(

                  onPressed: () => Navigator.pop(context),
                  child: Text(translate('Cancel')),
                ),
              ],
            ),
          );
          if (color != null) onChanged(color);
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(

          width: 48,
          height: 36,
          decoration: BoxDecoration(
            color: value,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: foreground.withValues(alpha: 0.5)),
          ),
          child: Icon(

            Icons.color_lens_outlined,
            color: value.computeLuminance() > 0.5
                ? Colors.black54
                : Colors.white70,
            size: 19,
          ),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration(Color accent, Color foreground) {
  return InputDecoration(
    filled: true,
    fillColor: foreground.withValues(alpha: 0.04),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: accent.withValues(alpha: 0.35)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: accent, width: 2),
    ),
  );
}
