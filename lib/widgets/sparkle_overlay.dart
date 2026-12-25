import 'dart:math' as math;
import 'package:flutter/material.dart';

enum ParticleKind { sparkle, bubble, water, heart, confetti }

class _Particle {
  Offset pos;
  Offset vel;
  double size;
  Color color;
  ParticleKind kind;
  double life; // 1.0 -> 0.0
  double decay;
  double rotation;

  _Particle({
    required this.pos,
    required this.vel,
    required this.size,
    required this.color,
    required this.kind,
    required this.decay,
    this.rotation = 0,
  }) : life = 1.0;
}

class ParticleController extends ChangeNotifier {
  final List<_Particle> particles = [];
  final math.Random _rng = math.Random();

  void spawnBurst(
    Offset origin, {
    required ParticleKind kind,
    int count = 8,
    Color? baseColor,
  }) {
    final palette = [
      const Color(0xFFFF5E99),
      const Color(0xFFFFD32A),
      const Color(0xFF45AAF2),
      const Color(0xFF2ED573),
      const Color(0xFFA55EEA),
    ];

    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2;
      final speed = kind == ParticleKind.confetti
          ? 2.2 + _rng.nextDouble() * 4.5
          : 0.9 + _rng.nextDouble() * 2.6;
      final color = baseColor ?? palette[_rng.nextInt(palette.length)];

      particles.add(
        _Particle(
          pos: origin +
              Offset((_rng.nextDouble() - 0.5) * 16,
                  (_rng.nextDouble() - 0.5) * 16),
          vel: Offset(
            math.cos(angle) * speed,
            math.sin(angle) * speed - (kind == ParticleKind.heart ? 1.8 : 0.6),
          ),
          size: kind == ParticleKind.bubble
              ? 6 + _rng.nextDouble() * 9
              : 5 + _rng.nextDouble() * 7,
          color: color,
          kind: kind,
          decay: kind == ParticleKind.confetti
              ? 0.014
              : 0.028 + _rng.nextDouble() * 0.015,
          rotation: _rng.nextDouble() * math.pi,
        ),
      );
    }
    if (particles.length > 140) {
      particles.removeRange(0, particles.length - 140);
    }
    notifyListeners();
  }

  void tick() {
    if (particles.isEmpty) return;
    for (int i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.pos += p.vel;
      if (p.kind == ParticleKind.water || p.kind == ParticleKind.confetti) {
        p.vel += const Offset(0, 0.12);
      } else if (p.kind == ParticleKind.bubble ||
          p.kind == ParticleKind.heart) {
        p.vel += const Offset(0, -0.04);
      }
      p.rotation += 0.08;
      p.life -= p.decay;
      if (p.life <= 0) {
        particles.removeAt(i);
      }
    }
    notifyListeners();
  }
}

class SparkleOverlay extends StatefulWidget {
  final ParticleController controller;

  const SparkleOverlay({super.key, required this.controller});

  @override
  State<SparkleOverlay> createState() => _SparkleOverlayState();
}

class _SparkleOverlayState extends State<SparkleOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(() {
        widget.controller.tick();
      });
    _ticker.repeat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: widget.controller,
        builder: (_, __) {
          return CustomPaint(
            painter: _ParticlePainter(widget.controller.particles),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final alpha = p.life.clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withValues(alpha: alpha);

      canvas.save();
      canvas.translate(p.pos.dx, p.pos.dy);
      canvas.rotate(p.rotation);

      switch (p.kind) {
        case ParticleKind.bubble:
          final stroke = Paint()
            ..color = Colors.white.withValues(alpha: alpha * 0.9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6;
          canvas.drawCircle(Offset.zero, p.size,
              paint..color = p.color.withValues(alpha: alpha * 0.35));
          canvas.drawCircle(Offset.zero, p.size, stroke);
          canvas.drawCircle(
            Offset(-p.size * 0.3, -p.size * 0.3),
            p.size * 0.22,
            Paint()..color = Colors.white.withValues(alpha: alpha),
          );
          break;
        case ParticleKind.water:
          final path = Path()
            ..moveTo(0, -p.size)
            ..quadraticBezierTo(p.size * 0.8, 0, 0, p.size * 0.8)
            ..quadraticBezierTo(-p.size * 0.8, 0, 0, -p.size);
          canvas.drawPath(path, paint);
          break;
        case ParticleKind.sparkle:
          final path = Path();
          for (int i = 0; i < 4; i++) {
            final angle = i * math.pi / 2;
            path.lineTo(math.cos(angle) * p.size, math.sin(angle) * p.size);
            final mid = angle + math.pi / 4;
            path.lineTo(
                math.cos(mid) * p.size * 0.3, math.sin(mid) * p.size * 0.3);
          }
          path.close();
          canvas.drawPath(path, paint);
          break;
        case ParticleKind.heart:
          final s = p.size * 0.65;
          final path = Path()
            ..moveTo(0, s)
            ..cubicTo(-s * 1.6, -s * 0.2, -s * 0.9, -s * 1.5, 0, -s * 0.5)
            ..cubicTo(s * 0.9, -s * 1.5, s * 1.6, -s * 0.2, 0, s);
          canvas.drawPath(path, paint);
          break;
        case ParticleKind.confetti:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset.zero,
                  width: p.size * 1.4,
                  height: p.size * 0.75),
              const Radius.circular(2),
            ),
            paint,
          );
          break;
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
