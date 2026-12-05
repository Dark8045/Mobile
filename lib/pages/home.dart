import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';

const _baseColor = Color(0xFF101B2A);
const _textColor = Color(0xFFF5EADB);
const _accentColor = Color(0xFFF0B96B);

const _chapters = <_Chapter>[
  _Chapter(
    eyebrow: '01 / CarePulse',
    title: 'Care that starts at home.',
    copy: 'CarePulse brings patients, families, and qualified healthcare professionals together for personalized care where it matters most.',
    alignRight: false,
  ),
  _Chapter(
    eyebrow: '02 / Trust by design',
    title: 'The right professional, verified.',
    copy: 'Credential verification and multi-role access controls help families choose caregivers with confidence and keep every interaction accountable.',
    alignRight: true,
  ),
  _Chapter(
    eyebrow: '03 / Smarter matching',
    title: 'Care shaped around the person.',
    copy: 'AI-driven caregiver matching and interactive 3D symptom intake turn each patient story into a more informed care plan.',
    alignRight: false,
  ),
  _Chapter(
    eyebrow: '04 / Always connected',
    title: 'Every shift, visible in real time.',
    copy: 'GPS shift tracking, sentiment-aware reviews, SOS hospital routing, and medication pricing keep care teams aligned when timing matters.',
    alignRight: true,
  ),
  _Chapter(
    eyebrow: '05 / One care ecosystem',
    title: 'Better coordination. Better outcomes.',
    copy: 'A secure operational foundation connects home visits, families, and professionals so care stays transparent, responsive, and human.',
    alignRight: false,
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _sceneController;
  CarePulseState? _carePulseState;
  int _activeChapter = 0;

  @override
  void initState() {
    super.initState();
    _sceneController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
    _scrollController.addListener(_updateChapter);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = CarePulseScope.of(context);
    if (_carePulseState != state) {
      _carePulseState?.removeListener(_syncSceneAnimation);
      _carePulseState = state;
      state.addListener(_syncSceneAnimation);
    }
    _syncSceneAnimation();
  }

  void _syncSceneAnimation() {
    final shouldAnimate = _carePulseState?.currentPath == '/';
    if (shouldAnimate && !_sceneController.isAnimating) {
      _sceneController.repeat();
    } else if (!shouldAnimate && _sceneController.isAnimating) {
      _sceneController.stop();
    }
  }

  void _updateChapter() {
    if (!_scrollController.hasClients ||
        _scrollController.position.maxScrollExtent <= 0) {
      return;
    }
    final progress =
        (_scrollController.offset / _scrollController.position.maxScrollExtent)
            .clamp(0.0, 1.0);
    final chapter = math.min(
      _chapters.length - 1,
      (progress * _chapters.length).floor(),
    );
    if (chapter != _activeChapter && mounted) {
      setState(() => _activeChapter = chapter);
    }
  }

  @override
  void dispose() {
    _carePulseState?.removeListener(_syncSceneAnimation);
    _scrollController
      ..removeListener(_updateChapter)
      ..dispose();
    _sceneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    return LayoutBuilder(

      builder: (context, constraints) {
        final viewportHeight = math.max(520.0, constraints.maxHeight);
        final screenWidth = constraints.maxWidth;
        return Stack(

          fit: StackFit.expand,
          children: [
            const _AnatomyStage(),
            Positioned.fill(

              child: IgnorePointer(

                child: _AnatomyIllustration(animation: _sceneController),
              ),
            ),
            SingleChildScrollView(

              controller: _scrollController,
              child: Column(

                children: [
                  for (var index = 0; index < _chapters.length; index++)
                    _ChapterSection(

                      chapter: _chapters[index],
                      number: index + 1,
                      height: viewportHeight,
                      width: screenWidth,
                      translate: state.translate,
                    ),
                ],
              ),
            ),
            Positioned(

              top: viewportHeight * 0.12,
              right: 24,
              bottom: viewportHeight * 0.12,
              child: IgnorePointer(

                child: Container(

                  width: 2,
                  decoration: BoxDecoration(
                    color: _textColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  alignment: Alignment.topCenter,
                  child: AnimatedContainer(

                    duration: const Duration(milliseconds: 300),
                    width: 2,
                    height:
                        (viewportHeight * 0.76) *
                        ((_activeChapter + 1) / _chapters.length),
                    color: _accentColor,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AnatomyStage extends StatelessWidget {
  const _AnatomyStage();

  @override
  Widget build(BuildContext context) {
    return Stack(

      fit: StackFit.expand,
      children: [
        const DecoratedBox(

          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.15),
              radius: 1.05,
              colors: [Color(0xFF304454), Color(0xFF1D3141), _baseColor],
              stops: [0, 0.48, 1],
            ),
          ),
        ),
        const Positioned.fill(

          child: DecoratedBox(

            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0x0DFFD2A0),
                  Colors.transparent,
                  Color(0x0D74CED8),
                ],
              ),
            ),
          ),
        ),
        Positioned(

          left: 0,
          right: 0,
          bottom: 0,
          height: 270,
          child: CustomPaint(
            painter: _GridPainter(),
          ),
        ),
        Positioned(

          left: 22,
          right: 22,
          bottom: 18,
          child: Row(

            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StageCaption(text: 'CarePulse / Anatomy atlas'),
              _StageCaption(text: 'Live model study'),
            ],
          ),
        ),
      ],
    );
  }
}

class _StageCaption extends StatelessWidget {
  const _StageCaption({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final translate = CarePulseScope.of(context).translate;
    return Text(
      translate(text),
      style: TextStyle(
        color: _textColor.withValues(alpha: 0.54),
        fontSize: 10,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ChapterSection extends StatelessWidget {
  const _ChapterSection({
    required this.chapter,
    required this.number,
    required this.height,
    required this.width,
    required this.translate,
  });

  final _Chapter chapter;
  final int number;
  final double height;
  final double width;
  final String Function(String) translate;

  @override
  Widget build(BuildContext context) {
    final isMobile = width < 700;
    final isCompact = isMobile || height < 700;
    return SizedBox(

      height: height,
      child: Padding(

        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 24 : width * 0.08,
          vertical: isCompact ? 24 : 56,
        ),
        child: Align(

          alignment: isMobile
              ? Alignment.bottomLeft
              : chapter.alignRight
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: ConstrainedBox(

            constraints: BoxConstraints(maxWidth: isMobile ? 460 : 550),
            child: Stack(

              clipBehavior: Clip.none,
              children: [
                Positioned(

                  top: -50,
                  left: -10,
                  child: Text(
                    number.toString().padLeft(2, '0'),
                    style: TextStyle(
                      color: _textColor.withValues(alpha: 0.08),
                      fontSize: isMobile ? 100 : 150,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      letterSpacing: -8,
                    ),
                  ),
                ),
                Padding(

                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(

                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        translate(chapter.eyebrow),
                        style: const TextStyle(
                          color: _accentColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.2,
                        ),
                      ),
                      SizedBox(
                        height: isCompact ? 12 : 17,
                      ),
                      Text(
                        translate(chapter.title),
                        style: TextStyle(
                          color: _textColor,
                          fontSize: isCompact ? 45 : 70,
                          height: 0.98,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -2,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 18),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: isCompact ? 14 : 20,
                      ),
                      Text(
                        translate(chapter.copy),
                        style: TextStyle(
                          color: _textColor.withValues(alpha: 0.78),
                          fontSize: isCompact ? 14 : 16,
                          height: 1.65,
                          shadows: const [
                            Shadow(color: Colors.black87, blurRadius: 12),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: isCompact ? 20 : 38,
                      ),
                      Row(

                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            translate('Scroll to continue').toUpperCase(),
                            style: TextStyle(
                              color: _textColor.withValues(alpha: 0.65),
                              fontSize: 10,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Icon(
                            Icons.south,
                            size: 17,
                            color: _accentColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnatomyIllustration extends StatelessWidget {
  const _AnatomyIllustration({required this.animation});

  final Animation<double> animation;

  static const _systems = <_SystemIcon>[
    _SystemIcon(Icons.psychology, Color(0xFFE98E9A)),
    _SystemIcon(Icons.air, Color(0xFF89C8D5)),
    _SystemIcon(Icons.favorite, Color(0xFFD84F5B)),
    _SystemIcon(Icons.restaurant, Color(0xFFE5A35C)),
    _SystemIcon(Icons.water_drop, Color(0xFF8B9EE8)),
    _SystemIcon(Icons.accessibility, Color(0xFFF0D6A4)),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(

      animation: animation,
      builder: (context, _) {
        final loop = animation.value;
        final spreadIn = _smoothStep(loop, 0.16, 0.27);
        final returnToCenter = _smoothStep(loop, 0.72, 0.86);
        final explosionProgress = loop < 0.72 ? spreadIn : 1 - returnToCenter;
        final fadeOut = 1 - _smoothStep(loop, 0.74, 0.86);
        final systemOpacity = math.min(spreadIn, fadeOut).clamp(0.0, 1.0);
        final shortestSide = MediaQuery.sizeOf(context).shortestSide;
        final radius = math.min(shortestSide * 0.36, 210.0);
        final bodySize = math.min(shortestSide * 0.56, 330.0);

        return Center(

          child: SizedBox(

            width: bodySize + radius * 2,
            height: bodySize + radius * 2,
            child: Stack(

              alignment: Alignment.center,
              children: [
                for (var i = 0; i < _systems.length; i++)
                  _buildSystem(

                    index: i,
                    system: _systems[i],
                    radius: radius,
                    progress: explosionProgress,
                    opacity: systemOpacity,
                  ),
                Transform.rotate(

                  angle: math.sin(loop * math.pi * 2) * 0.025,
                  child: Icon(
                    Icons.accessibility_new,
                    size: bodySize,
                    color: const Color(0xFFD99A78).withValues(alpha: 0.86),
                    shadows: const [
                      Shadow(color: Color(0x8879C3D0), blurRadius: 34),
                    ],
                  ),
                ),
                Positioned(

                  bottom: 16,
                  child: Text(
                    CarePulseScope.of(context).translate('CARE / ANATOMY'),
                    style: TextStyle(
                      color: _textColor.withValues(alpha: 0.42),
                      fontSize: 9,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSystem({
    required int index,
    required _SystemIcon system,
    required double radius,
    required double progress,
    required double opacity,
  }) {
    final angle = index * (math.pi / 3) - math.pi / 2;
    final dx = math.cos(angle) * radius * progress;
    final dy = math.sin(angle) * radius * progress;
    return Transform.translate(

      offset: Offset(dx, dy),
      child: Opacity(

        opacity: opacity,
        child: Container(

          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: system.color.withValues(alpha: 0.13),
            shape: BoxShape.circle,
            border: Border.all(color: system.color.withValues(alpha: 0.68)),
            boxShadow: [
              BoxShadow(
                color: system.color.withValues(alpha: 0.18),
                blurRadius: 22,
              ),
            ],
          ),
          child: Icon(
            system.icon,
            color: system.color,
            size: 27,
          ),
        ),
      ),
    );
  }
}

double _smoothStep(double value, double edge0, double edge1) {
  final x = ((value - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _textColor.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    const spacing = 42.0;
    for (var y = 0.0; y <= size.height; y += spacing) {
      final opacity = (y / size.height * 0.7).clamp(0.0, 0.7);
      paint.color = _textColor.withValues(alpha: opacity * 0.2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (var x = 0.0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}

class _Chapter {
  const _Chapter({
    required this.eyebrow,
    required this.title,
    required this.copy,
    required this.alignRight,
  });

  final String eyebrow;
  final String title;
  final String copy;
  final bool alignRight;
}

class _SystemIcon {
  const _SystemIcon(this.icon, this.color);

  final IconData icon;
  final Color color;
}
