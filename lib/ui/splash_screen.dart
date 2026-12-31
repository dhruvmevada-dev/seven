import 'package:material_ui/material_ui.dart';

import '../models/pillar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _colorAt(double t) {
    final colors = sevenPillars.map((p) => p.accentColor).toList();
    final scaled = t * colors.length;
    final index = scaled.floor() % colors.length;
    final nextIndex = (index + 1) % colors.length;
    final frac = scaled - scaled.floor();
    return Color.lerp(colors[index], colors[nextIndex], frac) ?? colors[index];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0D),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final currentColor = _colorAt(_controller.value);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentColor,
                    boxShadow: [
                      BoxShadow(
                        color: currentColor.withValues(alpha: 0.85),
                        blurRadius: 14,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 6.5,
                      color: Colors.white,
                    ),
                    children: [
                      const TextSpan(text: 'SE'),
                      TextSpan(
                        text: 'V',
                        style: TextStyle(color: currentColor),
                      ),
                      const TextSpan(text: 'EN'),
                    ],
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
