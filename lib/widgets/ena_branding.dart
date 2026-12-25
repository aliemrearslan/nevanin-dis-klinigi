import 'dart:math' as math;
import 'package:flutter/material.dart';

/// ENA Oyun Geliştirme — Kalıcı Sağ Alt Firma Logosu Filigranı
/// Bundan sonraki tüm oyunlarda sağ altta şık, zarif ve etkileşimi engellemeyen şekilde görünür.
class EnaStudioLogoBadge extends StatelessWidget {
  final double scale;
  const EnaStudioLogoBadge({super.key, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.bottomRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2235).withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFB86C), Color(0xFFFF5E99), Color(0xFF7B61FF)],
                  ),
                ),
                child: const Center(
                  child: Text(
                    'E',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'ENA Oyun Geliştirme',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Oyun Açılış Karşılama Animasyonu — ENA Oyun Geliştirme + Neva'nın Diş Kliniği
class EnaSplashIntro extends StatefulWidget {
  final VoidCallback onFinished;
  const EnaSplashIntro({super.key, required this.onFinished});

  @override
  State<EnaSplashIntro> createState() => _EnaSplashIntroState();
}

class _EnaSplashIntroState extends State<EnaSplashIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
    _ctrl.addStatusListener((st) {
      if (st == AnimationStatus.completed && mounted) {
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value;
        // 0..0.30 giriş, 0.30..0.80 parlama & bekleme, 0.80..1.00 yumuşak geçiş
        final enter = Curves.easeOutBack.transform((t / 0.32).clamp(0.0, 1.0));
        final fadeOut = t > 0.82 ? 1.0 - ((t - 0.82) / 0.18).clamp(0.0, 1.0) : 1.0;
        final shimmer = ((t - 0.25) / 0.55).clamp(0.0, 1.0);
        final subOpacity = Curves.easeOut.transform(((t - 0.28) / 0.25).clamp(0.0, 1.0));

        return Opacity(
          opacity: fadeOut,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A1E33),
                  Color(0xFF282D4D),
                  Color(0xFF1B2B3A),
                ],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Yumuşak ışıltılı arka plan halkaları
                CustomPaint(
                  painter: _SplashGlowPainter(progress: t),
                ),

                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ENA Amblemi
                      Transform.scale(
                        scale: 0.55 + enter * 0.45,
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFFFC178),
                                Color(0xFFFF5E99),
                                Color(0xFF7B61FF),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                              width: 3.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF5E99).withValues(alpha: 0.45),
                                blurRadius: 32,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Parlama şeridi
                              ClipRRect(
                                borderRadius: BorderRadius.circular(28),
                                child: Transform.translate(
                                  offset: Offset((shimmer * 2 - 1) * 140, 0),
                                  child: Transform.rotate(
                                    angle: 0.45,
                                    child: Container(
                                      width: 34,
                                      height: 150,
                                      color: Colors.white.withValues(alpha: 0.32),
                                    ),
                                  ),
                                ),
                              ),
                              const Text(
                                'ENA',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 38,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Opacity(
                        opacity: enter.clamp(0.0, 1.0),
                        child: const Text(
                          'ENA Oyun Geliştirme',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Opacity(
                        opacity: subOpacity,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.30),
                            ),
                          ),
                          child: const Text(
                            '🦷 Neva\'nın Diş Kliniği',
                            style: TextStyle(
                              color: Color(0xFFFFE5A5),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SplashGlowPainter extends CustomPainter {
  final double progress;
  _SplashGlowPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (int i = 0; i < 14; i++) {
      final angle = (i / 14) * math.pi * 2 + progress * 0.8;
      final dist = 95.0 + (i % 3) * 48.0 + progress * 24.0;
      final p = c + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      final alpha = (math.sin(progress * math.pi + i) * 0.5 + 0.5) * 0.45;
      canvas.drawCircle(
        p,
        3.5 + (i % 3) * 2.0,
        Paint()..color = const Color(0xFFFFE5A5).withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SplashGlowPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
