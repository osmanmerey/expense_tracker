import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Soft drifting orbs + diagonal grid — adapts to light/dark.
class AnimatedMeshBackground extends StatefulWidget {
  final Widget child;

  const AnimatedMeshBackground({super.key, required this.child});

  @override
  State<AnimatedMeshBackground> createState() => _AnimatedMeshBackgroundState();
}

class _AnimatedMeshBackgroundState extends State<AnimatedMeshBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _MeshPainter(
                progress: _controller.value,
                isDark: isDark,
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _MeshPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _MeshPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                AppColors.darkBackground,
                Color(0xFF161825),
                AppColors.darkBackground,
              ]
            : const [
                Color(0xFFE8F6F4),
                AppColors.lightBackground,
                Color(0xFFF4FCFA),
              ],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    final t = progress * math.pi * 2;

    void orb(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: isDark ? 0.28 : 0.45),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    orb(
      Offset(
        size.width * (0.18 + 0.06 * math.sin(t)),
        size.height * (0.22 + 0.05 * math.cos(t * 0.9)),
      ),
      size.shortestSide * 0.42,
      isDark ? const Color(0xFF2DD4BF) : const Color(0xFF14B8A6),
    );
    orb(
      Offset(
        size.width * (0.82 + 0.05 * math.cos(t * 1.1)),
        size.height * (0.28 + 0.07 * math.sin(t * 0.8)),
      ),
      size.shortestSide * 0.38,
      isDark ? const Color(0xFF6366F1) : const Color(0xFF0F766E),
    );
    orb(
      Offset(
        size.width * (0.55 + 0.08 * math.sin(t * 0.7 + 1)),
        size.height * (0.78 + 0.04 * math.cos(t * 1.2)),
      ),
      size.shortestSide * 0.48,
      isDark ? const Color(0xFFA78BFA) : const Color(0xFF5EEAD4),
    );

    final grid = Paint()
      ..color = (isDark ? AppColors.accent : AppColors.accentDeep)
          .withValues(alpha: isDark ? 0.05 : 0.06)
      ..strokeWidth = 1;

    const spacing = 36.0;
    final drift = (progress * spacing * 2) % spacing;
    for (double x = -spacing + drift; x < size.width + spacing; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * 0.35, size.height),
        grid,
      );
    }
    for (double y = -spacing + drift * 0.6;
        y < size.height + spacing;
        y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y + size.width * 0.12),
        grid,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MeshPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
