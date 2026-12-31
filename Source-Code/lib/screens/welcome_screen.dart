import 'package:material_ui/material_ui.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _trackController;
  late final Animation<double> _illustrationOpacity;
  late final Animation<Offset> _illustrationSlide;
  late final Animation<double> _titleOpacity;
  late final Animation<double> _buttonOpacity;
  late final Animation<Offset> _buttonSlide;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _illustrationOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0, 0.35, curve: Curves.easeOut),
    );
    _illustrationSlide =
        Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0, 0.4, curve: Curves.easeOutCubic),
          ),
        );
    _titleOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.25, 0.55, curve: Curves.easeOut),
    );
    _buttonOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.55, 0.85, curve: Curves.easeOut),
    );
    _buttonSlide = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.55, 0.9, curve: Curves.easeOutCubic),
          ),
        );
    _trackController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _trackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      FadeTransition(
                        opacity: _illustrationOpacity,
                        child: SlideTransition(
                          position: _illustrationSlide,
                          child: _RunningIllustration(
                            skyBlue: colors.primary,
                            lightBlue: colors.primaryContainer,
                            trackAnimation: _trackController,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeTransition(
                        opacity: _titleOpacity,
                        child: Column(
                          children: [
                            Text(
                              'Running journal',
                              style: textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'a little better every run',
                              style: textTheme.titleMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const _FeatureHighlight(
                        icon: Icons.directions_run_outlined,
                        title: 'Track your runs',
                      ),
                      const SizedBox(height: 12),
                      const _FeatureHighlight(
                        icon: Icons.speed_outlined,
                        title: 'See your pace',
                      ),
                      const SizedBox(height: 12),
                      const _FeatureHighlight(
                        icon: Icons.bar_chart_outlined,
                        title: 'Weekly progress',
                      ),
                    ],
                  ),
                ),
              ),
              FadeTransition(
                opacity: _buttonOpacity,
                child: SlideTransition(
                  position: _buttonSlide,
                  child: FilledButton(
                    key: const ValueKey('get-started-button'),
                    onPressed: widget.onGetStarted,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Get started'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RunningIllustration extends StatelessWidget {
  const _RunningIllustration({
    required this.skyBlue,
    required this.lightBlue,
    required this.trackAnimation,
  });

  final Color skyBlue;
  final Color lightBlue;
  final Animation<double> trackAnimation;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DashedTrackPainter(
                color: skyBlue,
                animation: trackAnimation,
              ),
            ),
          ),
          Container(
            width: 118,
            height: 118,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          Icon(Icons.directions_run, size: 86, color: skyBlue),
        ],
      ),
    );
  }
}

class _DashedTrackPainter extends CustomPainter {
  _DashedTrackPainter({required this.color, required this.animation})
    : super(repaint: animation);

  final Color color;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final track = Path()
      ..addOval(
        Rect.fromLTWH(
          size.width * 0.08,
          size.height * 0.18,
          size.width * 0.84,
          size.height * 0.64,
        ),
      );
    final metric = track.computeMetrics().first;
    final paint = Paint()
      ..color = color.withAlpha(90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dashLength = 7.0;
    const dashAndGap = 14.0;
    final offset = animation.value * dashAndGap;

    for (var start = 0.0; start < metric.length; start += dashAndGap) {
      final dashStart = (start + offset) % metric.length;
      final dashEnd = dashStart + dashLength;
      if (dashEnd <= metric.length) {
        canvas.drawPath(metric.extractPath(dashStart, dashEnd), paint);
      } else {
        canvas.drawPath(metric.extractPath(dashStart, metric.length), paint);
        canvas.drawPath(metric.extractPath(0, dashEnd - metric.length), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedTrackPainter oldDelegate) =>
      color != oldDelegate.color || animation != oldDelegate.animation;
}

class _FeatureHighlight extends StatelessWidget {
  const _FeatureHighlight({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colors.primary),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
