import 'package:flutter/material.dart';

import '../app_state.dart';

const _principles = <_Principle>[
  _Principle(
    icon: Icons.verified_user_outlined,
    title: 'Trust comes first',
    text: 'We make it easier to choose care with clear profiles, credentials, and a people-first experience.',
  ),
  _Principle(
    icon: Icons.home_work_outlined,
    title: 'Care where you are',
    text: 'Connect with support that fits your home, schedule, needs, and everyday routine.',
  ),
  _Principle(
    icon: Icons.favorite_border,
    title: 'Human by design',
    text: 'Every part of CarePulse is shaped around comfort, dignity, and better care conversations.',
  ),
];

const _steps = <_AboutStep>[
  _AboutStep(
    number: '01',
    title: 'Tell us what you need',
    text: 'Share the kind of support you are looking for and where care should take place.',
  ),
  _AboutStep(
    number: '02',
    title: 'Meet the right caregiver',
    text: 'Review a focused selection of caregivers whose experience fits your request.',
  ),
  _AboutStep(
    number: '03',
    title: 'Feel supported at home',
    text: 'Coordinate care with more confidence, clarity, and continuity.',
  ),
];

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    final muted = foreground.withValues(alpha: 0.7);
    final accent = state.accentColor;

    return Scaffold(

      backgroundColor: state.backgroundColor,
      body: SafeArea(

        top: false,
        child: LayoutBuilder(

          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth < 600
                ? 20.0
                : constraints.maxWidth < 1000
                ? 40.0
                : 64.0;
            return ListView(

              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                28,
                horizontalPadding,
                56,
              ),
              children: [
                Center(

                  child: ConstrainedBox(

                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(

                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeroCard(

                          foreground: foreground,
                          muted: muted,
                          accent: accent,
                          cardColor: state.cardColor,
                        ),
                        const SizedBox(height: 52),
                        _SectionHeading(

                          eyebrow: 'What guides us',
                          title: 'A calmer way to arrange care.',
                          description: 'Whether you are arranging support for yourself or offering care to others, the experience should feel clear, respectful, and close to home.',
                          foreground: foreground,
                          muted: muted,
                          accent: accent,
                        ),
                        const SizedBox(height: 24),
                        LayoutBuilder(

                          builder: (context, cardConstraints) {
                            final columns = cardConstraints.maxWidth >= 800
                                ? 3
                                : cardConstraints.maxWidth >= 520
                                ? 2
                                : 1;
                            final cardWidth =
                                (cardConstraints.maxWidth -
                                    (columns - 1) * 16) /
                                columns;
                            return Wrap(

                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                for (final principle in _principles)
                                  SizedBox(

                                    width: cardWidth,
                                    child: _PrincipleCard(

                                      principle: principle,
                                      foreground: foreground,
                                      muted: muted,
                                      accent: accent,
                                      cardColor: state.cardColor,
                                      headerColor: state.headerColor,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 52),
                        Container(

                          padding: const EdgeInsets.only(top: 32),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: accent.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                          child: LayoutBuilder(

                            builder: (context, sectionConstraints) {
                              final wide = sectionConstraints.maxWidth >= 760;
                              final heading = _SectionHeading(
                                eyebrow: 'How it works',
                                title: 'From request to reassurance.',
                                foreground: foreground,
                                muted: muted,
                                accent: accent,
                                compact: true,
                              );
                              final steps = Column(

                                children: [
                                  for (
                                    var index = 0;
                                    index < _steps.length;
                                    index++
                                  )
                                    _StepRow(

                                      step: _steps[index],
                                      foreground: foreground,
                                      muted: muted,
                                      accent: accent,
                                      showDivider: index < _steps.length - 1,
                                    ),
                                ],
                              );
                              if (wide) {
                                return Row(

                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(

                                      width: sectionConstraints.maxWidth * 0.38,
                                      child: heading,
                                    ),
                                    const SizedBox(width: 48),
                                    Expanded(child: steps),
                                  ],
                                );
                              }
                              return Column(

                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  heading,
                                  const SizedBox(height: 20),
                                  steps,
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.cardColor,
  });

  final Color foreground;
  final Color muted;
  final Color accent;
  final Color cardColor;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(

      padding: EdgeInsets.symmetric(
        horizontal: compact ? 26 : 72,
        vertical: compact ? 40 : 76,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 38,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(

            translate('ABOUT CAREPULSE'),
            style: TextStyle(
              color: accent,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(

            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(

              translate('Better care begins at home.'),
              style: TextStyle(
                color: foreground,
                fontSize: compact ? 40 : 64,
                height: 1.08,
                fontWeight: FontWeight.w600,
                letterSpacing: -2,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(

            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(

              translate(
                'CarePulse connects people who need dependable in-home support with caregivers who are ready to make a meaningful difference.',
              ),
              style: TextStyle(
                color: muted,
                fontSize: compact ? 16 : 18,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Wrap(

            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(

                onPressed: () => Navigator.of(context).pushNamed('/RG'),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: const Color(0xFF172638),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                ),
                child: Text(translate('Get started')),
              ),
              OutlinedButton(

                onPressed: () => Navigator.of(context).pushNamed('/L'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: foreground,
                  side: BorderSide(color: accent.withValues(alpha: 0.55)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                ),
                child: Text(translate('Sign in')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.foreground,
    required this.muted,
    required this.accent,
    this.description,
    this.compact = false,
  });

  final String eyebrow;
  final String title;
  final String? description;
  final Color foreground;
  final Color muted;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(

          translate(eyebrow).toUpperCase(),
          style: TextStyle(
            color: accent,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        Text(

          translate(title),
          style: TextStyle(
            color: foreground,
            fontSize: compact ? 32 : 38,
            height: 1.15,
            fontWeight: FontWeight.w600,
            letterSpacing: -1,
          ),
        ),
        if (description != null) ...[

          const SizedBox(height: 14),
          Text(

            translate(description!),
            style: TextStyle(color: muted, fontSize: 16, height: 1.7),
          ),
        ],
      ],
    );
  }
}

class _PrincipleCard extends StatelessWidget {
  const _PrincipleCard({
    required this.principle,
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.cardColor,
    required this.headerColor,
  });

  final _Principle principle;
  final Color foreground;
  final Color muted;
  final Color accent;
  final Color cardColor;
  final Color headerColor;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return Container(

      constraints: const BoxConstraints(minHeight: 220),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border(top: BorderSide(color: accent, width: 2)),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(

            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              principle.icon,
              color: foreground,
            ),
          ),
          const SizedBox(height: 22),
          Text(

            translate(principle.title),
            style: TextStyle(
              color: foreground,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(

            translate(principle.text),
            style: TextStyle(color: muted, fontSize: 14, height: 1.65),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.showDivider,
  });

  final _AboutStep step;
  final Color foreground;
  final Color muted;
  final Color accent;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return Container(

      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: accent.withValues(alpha: 0.2)))
            : null,
      ),
      child: Row(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(

            width: 56,
            child: Text(

              step.number,
              style: TextStyle(
                color: accent,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(

                  translate(step.title),
                  style: TextStyle(
                    color: foreground,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(

                  translate(step.text),
                  style: TextStyle(color: muted, fontSize: 14, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Principle {
  const _Principle({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;
}

class _AboutStep {
  const _AboutStep({
    required this.number,
    required this.title,
    required this.text,
  });

  final String number;
  final String title;
  final String text;
}
