import 'package:flutter/material.dart';

import '../app_state.dart';

class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.panelEyebrow,
    required this.panelTitle,
    required this.panelDescription,
    required this.form,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String panelEyebrow;
  final String panelTitle;
  final String panelDescription;
  final Widget form;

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
        child: LayoutBuilder(

          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final content = Column(

              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!wide) ...[
                  _BrandMark(foreground: foreground, accent: state.accentColor),
                  const SizedBox(height: 28),
                ],
                Text(

                  state.translate(eyebrow).toUpperCase(),
                  style: TextStyle(
                    color: state.accentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(

                  state.translate(title),
                  style: TextStyle(
                    color: foreground,
                    fontSize: wide ? 36 : 32,
                    fontWeight: FontWeight.w700,
                    height: 1.12,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 12),
                Text(

                  state.translate(description),
                  style: TextStyle(color: muted, height: 1.55),
                ),
                const SizedBox(height: 28),
                form,
              ],
            );
            return SingleChildScrollView(

              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              child: Center(

                child: ConstrainedBox(

                  constraints: const BoxConstraints(maxWidth: 1152),
                  child: Container(

                    decoration: BoxDecoration(
                      color: state.cardColor,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: state.accentColor.withValues(alpha: 0.24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 40,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: wide
                        ? Row(

                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(

                                flex: 43,
                                child: _BrandPanel(
                                  foreground: foreground,
                                  muted: muted,
                                  accent: state.accentColor,
                                  eyebrow: state.translate(panelEyebrow),
                                  title: state.translate(panelTitle),
                                  description: state.translate(
                                    panelDescription,
                                  ),
                                ),
                              ),
                              Expanded(

                                flex: 57,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 48,
                                    vertical: 40,
                                  ),
                                  child: Align(

                                    alignment: Alignment.topCenter,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 440,
                                      ),
                                      child: content,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Padding(

                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 32,
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: content,
                            ),
                          ),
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

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final Color foreground;
  final Color muted;
  final Color accent;
  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 560,
      child: Stack(

        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(

            right: -112,
            top: -112,
            child: Container(

              width: 310,
              height: 310,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: accent.withValues(alpha: 0.2),
                  width: 42,
                ),
              ),
            ),
          ),
          Positioned(

            left: -90,
            bottom: -96,
            child: Container(

              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(

            padding: const EdgeInsets.all(48),
            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BrandMark(foreground: foreground, accent: accent),
                const Spacer(),
                Text(

                  eyebrow.toUpperCase(),
                  style: TextStyle(
                    color: foreground.withValues(alpha: 0.88),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(
                  height: 18,
                ),
                Text(

                  title,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    letterSpacing: -1,
                  ),
                ),
                const Spacer(),
                Text(

                  description,
                  style: TextStyle(color: muted, height: 1.6, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.foreground, required this.accent});

  final Color foreground;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(

      mainAxisSize: MainAxisSize.min,
      children: [
        Container(

          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(

            'S',
            style: TextStyle(
              color: foreground,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(
          width: 12,
        ),
        Text(
          'Senior',
          style: TextStyle(
            color: foreground,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
