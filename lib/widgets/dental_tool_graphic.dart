import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/dental_models.dart';

/// Nano Banana 3D PNG görselleri + yüksek detaylı 3D Pixar gölgelendirmeli
/// dişçi aletleri (ucunda canlı renkli macun topağı taşıyan Dolgu Malası ve
/// ucunda seçilen braketi tutan Diş Teli Maşası dahil!).
class DentalToolGraphic extends StatelessWidget {
  final DentalTool tool;
  final double size;
  final FillingOption?
      loadedFilling; // Dolgu malasının ucundaki renkli dolgu macunu!
  final BracketOption?
      loadedBracket; // Braket maşasının ucundaki şekilli braket!
  final Color? pasteColor;
  final bool isGoldBrush;
  final bool isRainbowBrush;
  final bool isTurboVacuum;
  final bool isDiamondUv;

  const DentalToolGraphic({
    super.key,
    required this.tool,
    this.size = 64,
    this.loadedFilling,
    this.loadedBracket,
    this.pasteColor,
    this.isGoldBrush = false,
    this.isRainbowBrush = false,
    this.isTurboVacuum = false,
    this.isDiamondUv = false,
  });

  String? get _assetPath {
    switch (tool) {
      case DentalTool.tweezers:
        return 'assets/images/tool_tweezers.png';
      case DentalTool.scaler:
        return 'assets/images/tool_scaler.png';
      case DentalTool.xrayScanner:
        return 'assets/images/tool_xray.png';
      case DentalTool.toothpaste:
        return 'assets/images/tool_paste.png';
      case DentalTool.waterSprayer:
        return 'assets/images/tool_sprayer.png';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = _assetPath;
    if (path != null) {
      return Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Image.asset(
            path,
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => _buildPaintedTool(),
          ),
          // Diş macunu ucunda seçilen aromanın rengini gösteren parlak damla
          if (tool == DentalTool.toothpaste && pasteColor != null)
            Positioned(
              left: size * 0.10,
              top: size * 0.12,
              child: Container(
                width: size * 0.22,
                height: size * 0.22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, -0.3),
                    colors: [Colors.white, pasteColor!],
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: pasteColor!.withValues(alpha: 0.5),
                        blurRadius: 5),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    return _buildPaintedTool();
  }

  Widget _buildPaintedTool() {
    return CustomPaint(
      size: Size(size, size),
      painter: _Glossy3DToolPainter(
        tool: tool,
        loadedFilling: loadedFilling,
        loadedBracket: loadedBracket,
        isGoldBrush: isGoldBrush,
        isRainbowBrush: isRainbowBrush,
        isTurboVacuum: isTurboVacuum,
        isDiamondUv: isDiamondUv,
      ),
    );
  }
}

/// Yandan açılan 3D Renkli Dolgu Macunu Kavanozu (Buton değil, gerçek açık kavanoz!)
class FillingJarGraphic extends StatelessWidget {
  final FillingOption option;
  final double size;
  final bool locked;
  final bool selected;

  const FillingJarGraphic({
    super.key,
    required this.option,
    this.size = 58,
    this.locked = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _FillingJarPainter(option: option, selected: selected),
          ),
          if (locked)
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.lock_rounded, color: Colors.white, size: 16),
            ),
        ],
      ),
    );
  }
}

class _FillingJarPainter extends CustomPainter {
  final FillingOption option;
  final bool selected;

  _FillingJarPainter({required this.option, required this.selected});

  @override
  void paint(Canvas canvas, Size s) {
    // Alt gölge
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(s.width * 0.5, s.height * 0.88),
          width: s.width * 0.72,
          height: s.height * 0.16),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );

    // 3D Cam Kavanoz Gövdesi
    final jarRect = Rect.fromLTWH(
        s.width * 0.16, s.height * 0.36, s.width * 0.68, s.height * 0.50);
    final jarRR =
        RRect.fromRectAndRadius(jarRect, Radius.circular(s.width * 0.18));

    final fillPaint = Paint();
    if (option.isRainbow) {
      fillPaint.shader = const LinearGradient(
        colors: [
          Color(0xFFFF5E99),
          Color(0xFFFFD32A),
          Color(0xFF2ED573),
          Color(0xFF45AAF2),
          Color(0xFFA55EEA)
        ],
      ).createShader(jarRect);
    } else if (option.secondaryColor != null) {
      fillPaint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [option.primaryColor, option.secondaryColor!],
      ).createShader(jarRect);
    } else {
      fillPaint.shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color.lerp(option.primaryColor, Colors.white, 0.28)!,
          option.primaryColor,
          Color.lerp(option.primaryColor, Colors.black, 0.20)!,
        ],
      ).createShader(jarRect);
    }

    canvas.drawRRect(jarRR, fillPaint);

    // Kavanozun üstünden taşan pofuduk renkli dolgu macunu tepesi!
    final scoopRect = Rect.fromCenter(
        center: Offset(s.width * 0.5, s.height * 0.34),
        width: s.width * 0.60,
        height: s.height * 0.32);
    canvas.drawOval(scoopRect, fillPaint);
    // Macun üstü parlak krema yansıması
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(s.width * 0.42, s.height * 0.28),
          width: s.width * 0.22,
          height: s.height * 0.09),
      Paint()..color = Colors.white.withValues(alpha: 0.75),
    );

    // Parlak beyaz cam ağız kenarı
    final rimRect = Rect.fromLTWH(
        s.width * 0.13, s.height * 0.32, s.width * 0.74, s.height * 0.13);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rimRect, const Radius.circular(8)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.white, Color(0xFFDCE7F3), Colors.white],
        ).createShader(rimRect),
    );

    // Cam parlama şeridi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
            jarRect.left + 5, jarRect.top + 8, 5, jarRect.height * 0.62),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );

    // Seçiliyse dış altın/beyaz parlama halkası
    if (selected) {
      canvas.drawRRect(
        jarRR.inflate(2.5),
        Paint()
          ..color = const Color(0xFFFFD32A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FillingJarPainter oldDelegate) =>
      oldDelegate.option.id != option.id || oldDelegate.selected != selected;
}

class _Glossy3DToolPainter extends CustomPainter {
  final DentalTool tool;
  final FillingOption? loadedFilling;
  final BracketOption? loadedBracket;
  final bool isGoldBrush;
  final bool isRainbowBrush;
  final bool isTurboVacuum;
  final bool isDiamondUv;

  _Glossy3DToolPainter({
    required this.tool,
    this.loadedFilling,
    this.loadedBracket,
    required this.isGoldBrush,
    required this.isRainbowBrush,
    required this.isTurboVacuum,
    required this.isDiamondUv,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    switch (tool) {
      case DentalTool.toothbrush:
        _draw3DToothbrush(canvas, size);
        break;
      case DentalTool.germVacuum:
        _draw3DVacuum(canvas, size);
        break;
      case DentalTool.drill:
        _draw3DDrill(canvas, size);
        break;
      case DentalTool.fillingApplicator:
        _draw3DFillingSpatula(canvas, size);
        break;
      case DentalTool.uvLight:
        _draw3DUvWand(canvas, size);
        break;
      case DentalTool.bracePlacer:
        _draw3DBracePlacer(canvas, size);
        break;
      case DentalTool.stickerPlacer:
        _draw3DStickerWand(canvas, size);
        break;
      default:
        _draw3DToothbrush(canvas, size);
    }
    canvas.restore();
  }

  /// Gerçekçi 3D Diş Matkabı / Mikromotor (çürüğü oyup dolguya hazırlar!)
  void _draw3DDrill(Canvas canvas, Size s) {
    canvas.translate(s.width * 0.5, s.height * 0.5);
    canvas.rotate(-math.pi / 4);

    // Dönen metalik elmas matkap ucu (sol uç)
    final bur = Path()
      ..moveTo(-s.width * 0.48, 0)
      ..lineTo(-s.width * 0.24, -s.height * 0.065)
      ..lineTo(-s.width * 0.24, s.height * 0.065)
      ..close();
    canvas.drawPath(bur, Paint()..color = const Color(0xFFE0E8F0));
    canvas.drawCircle(Offset(-s.width * 0.45, 0), s.width * 0.045,
        Paint()..color = const Color(0xFF00E5FF));

    // Parlak krom açılı başlık
    final headRect = Rect.fromCenter(
        center: Offset(-s.width * 0.16, 0),
        width: s.width * 0.20,
        height: s.height * 0.20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(headRect, const Radius.circular(6)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFB2BEC3), Color(0xFF636E72)],
        ).createShader(headRect),
    );

    // Turkuaz-Lacivert 3D mikromotor gövdesi
    final body = Rect.fromCenter(
        center: Offset(s.width * 0.18, 0),
        width: s.width * 0.54,
        height: s.height * 0.24);
    final rr = RRect.fromRectAndRadius(body, Radius.circular(s.height * 0.12));
    canvas.drawRRect(rr.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withValues(alpha: 0.20));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF74F9FF), Color(0xFF00A8CC), Color(0xFF0C5B7A)],
        ).createShader(body),
    );
    canvas.drawLine(
      Offset(body.left + 8, body.top + 4),
      Offset(body.right - 8, body.top + 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Gerçekçi 3D Dişçi Dolgu Malası (Spatulası) — Macun seçildiğinde ucunda o renkte parlak macun topağı görünür!
  void _draw3DFillingSpatula(Canvas canvas, Size s) {
    canvas.translate(s.width * 0.5, s.height * 0.5);
    canvas.rotate(-math.pi / 4);

    // Yassı paslanmaz çelik mala/spatula ucu (sol uç)
    final blade = Path()
      ..moveTo(-s.width * 0.48, -s.height * 0.04)
      ..quadraticBezierTo(
          -s.width * 0.42, -s.height * 0.14, -s.width * 0.24, -s.height * 0.07)
      ..lineTo(-s.width * 0.04, -s.height * 0.05)
      ..lineTo(-s.width * 0.04, s.height * 0.05)
      ..lineTo(-s.width * 0.24, s.height * 0.07)
      ..quadraticBezierTo(
          -s.width * 0.42, s.height * 0.14, -s.width * 0.48, s.height * 0.04)
      ..close();

    canvas.drawPath(blade.shift(const Offset(0, 2.5)),
        Paint()..color = Colors.black.withValues(alpha: 0.18));
    canvas.drawPath(
      blade,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFD5DEE8), Color(0xFF8395A7)],
        ).createShader(Rect.fromLTWH(
            -s.width * 0.48, -s.height * 0.15, s.width * 0.46, s.height * 0.3)),
    );

    // Ergonomik pastel-pembe & gümüş 3D sap
    final handle = Rect.fromCenter(
        center: Offset(s.width * 0.20, 0),
        width: s.width * 0.54,
        height: s.height * 0.22);
    final rr =
        RRect.fromRectAndRadius(handle, Radius.circular(s.height * 0.11));
    canvas.drawRRect(rr.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withValues(alpha: 0.20));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFA5C8), Color(0xFFFF5E99), Color(0xFFC2255C)],
        ).createShader(handle),
    );
    // Sap üzerindeki tutuş çizgileri & parlama
    canvas.drawLine(
      Offset(handle.left + 8, handle.top + 4),
      Offset(handle.right - 8, handle.top + 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.68)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // EĞER KAVANOZDAN DOLGU MACUNU ALINDIYSA: Malanın ucunda kocaman parlak macun topağı!!
    if (loadedFilling != null) {
      final f = loadedFilling!;
      final blobCenter = Offset(-s.width * 0.37, -s.height * 0.03);
      final blobRect = Rect.fromCenter(
          center: blobCenter, width: s.width * 0.28, height: s.height * 0.22);
      final blobPaint = Paint();
      if (f.isRainbow) {
        blobPaint.shader = const SweepGradient(
          colors: [
            Color(0xFFFF5E99),
            Color(0xFFFFD32A),
            Color(0xFF2ED573),
            Color(0xFF45AAF2),
            Color(0xFFA55EEA)
          ],
        ).createShader(blobRect);
      } else if (f.secondaryColor != null) {
        blobPaint.shader =
            LinearGradient(colors: [f.primaryColor, f.secondaryColor!])
                .createShader(blobRect);
      } else {
        blobPaint.shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          colors: [
            Color.lerp(f.primaryColor, Colors.white, 0.35)!,
            f.primaryColor
          ],
        ).createShader(blobRect);
      }
      canvas.drawOval(
          blobRect.shift(const Offset(0, 2)), Paint()..color = Colors.black26);
      canvas.drawOval(blobRect, blobPaint);
      canvas.drawOval(
        Rect.fromCenter(
            center: blobCenter + Offset(-s.width * 0.04, -s.height * 0.04),
            width: s.width * 0.09,
            height: s.height * 0.05),
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
    }
  }

  void _draw3DToothbrush(Canvas canvas, Size s) {
    canvas.translate(s.width * 0.5, s.height * 0.5);
    canvas.rotate(-math.pi / 4);

    final handleRect = Rect.fromCenter(
        center: Offset(s.width * 0.08, 0),
        width: s.width * 0.88,
        height: s.height * 0.22);
    final handleRRect =
        RRect.fromRectAndRadius(handleRect, Radius.circular(s.height * 0.11));

    canvas.drawRRect(handleRRect.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withValues(alpha: 0.20));

    final handlePaint = Paint();
    if (isRainbowBrush) {
      handlePaint.shader = const LinearGradient(
        colors: [
          Color(0xFFFF5E99),
          Color(0xFFFFD32A),
          Color(0xFF2ED573),
          Color(0xFF45AAF2),
          Color(0xFFA55EEA)
        ],
      ).createShader(handleRect);
    } else if (isGoldBrush) {
      handlePaint.shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF0A6), Color(0xFFFFB142), Color(0xFFC87D0A)],
      ).createShader(handleRect);
    } else {
      handlePaint.shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF74D6FF), Color(0xFF2E86DE), Color(0xFF1B4F9C)],
      ).createShader(handleRect);
    }
    canvas.drawRRect(handleRRect, handlePaint);

    final gripRect = Rect.fromCenter(
        center: Offset(s.width * 0.22, 0),
        width: s.width * 0.34,
        height: s.height * 0.14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(gripRect, const Radius.circular(8)),
      Paint()
        ..color =
            isGoldBrush ? const Color(0xFFFFE066) : const Color(0xFFFFD32A),
    );

    canvas.drawLine(
      Offset(handleRect.left + 8, handleRect.top + 4),
      Offset(handleRect.right - 10, handleRect.top + 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.68)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    final bristleBaseX = -s.width * 0.36;
    for (int i = 0; i < 6; i++) {
      final bx = bristleBaseX + i * (s.width * 0.048);
      final bRect =
          Rect.fromLTWH(bx, -s.height * 0.29, s.width * 0.040, s.height * 0.22);
      final bColor = isRainbowBrush
          ? [
              const Color(0xFFFF5E99),
              const Color(0xFFFFD32A),
              const Color(0xFF2ED573),
              const Color(0xFF45AAF2)
            ][i % 4]
          : (i.isEven ? Colors.white : const Color(0xFFD6F4FF));
      canvas.drawRRect(RRect.fromRectAndRadius(bRect, const Radius.circular(4)),
          Paint()..color = bColor);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bRect, const Radius.circular(4)),
        Paint()
          ..color = const Color(0xFF74B9FF).withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  void _draw3DVacuum(Canvas canvas, Size s) {
    canvas.translate(s.width * 0.5, s.height * 0.5);
    canvas.rotate(-math.pi / 4);

    final nozzle = Path()
      ..moveTo(-s.width * 0.44, -s.height * 0.16)
      ..lineTo(-s.width * 0.16, -s.height * 0.09)
      ..lineTo(-s.width * 0.16, s.height * 0.09)
      ..lineTo(-s.width * 0.44, s.height * 0.16)
      ..close();
    canvas.drawPath(
      nozzle,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC7ECEE), Color(0xFF00D2D3), Color(0xFF008B8C)],
        ).createShader(Rect.fromLTWH(
            -s.width * 0.45, -s.height * 0.2, s.width * 0.35, s.height * 0.4)),
    );
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(-s.width * 0.43, 0),
          width: s.width * 0.09,
          height: s.height * 0.30),
      Paint()..color = const Color(0xFF1B1464),
    );

    final body = Rect.fromCenter(
        center: Offset(s.width * 0.14, 0),
        width: s.width * 0.62,
        height: s.height * 0.34);
    final bodyRRect =
        RRect.fromRectAndRadius(body, Radius.circular(s.height * 0.16));
    canvas.drawRRect(bodyRRect.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withValues(alpha: 0.18));
    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isTurboVacuum
              ? const [Color(0xFFFFD32A), Color(0xFFFF5E99), Color(0xFF8C52FF)]
              : const [Color(0xFFC59BFF), Color(0xFF8C52FF), Color(0xFF4B1FA8)],
        ).createShader(body),
    );
    canvas.drawCircle(Offset(s.width * 0.06, 0), s.height * 0.075,
        Paint()..color = const Color(0xFF00E5FF));
    canvas.drawLine(
      Offset(body.left + 12, body.top + 6),
      Offset(body.right - 12, body.top + 6),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  void _draw3DUvWand(Canvas canvas, Size s) {
    canvas.translate(s.width * 0.5, s.height * 0.5);
    canvas.rotate(-math.pi / 4);

    canvas.drawCircle(
      Offset(-s.width * 0.36, 0),
      s.width * 0.16,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            const Color(0xFF00E5FF),
            const Color(0xFF6C5CE7).withValues(alpha: 0.0)
          ],
        ).createShader(Rect.fromCircle(
            center: Offset(-s.width * 0.36, 0), radius: s.width * 0.16)),
    );

    final body = Rect.fromCenter(
        center: Offset(s.width * 0.08, 0),
        width: s.width * 0.72,
        height: s.height * 0.26);
    final rr = RRect.fromRectAndRadius(body, Radius.circular(s.height * 0.13));
    canvas.drawRRect(rr.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withValues(alpha: 0.18));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDiamondUv
              ? const [Color(0xFFC7ECEE), Color(0xFF00D2D3), Color(0xFF5F27CD)]
              : const [Color(0xFFA29BFE), Color(0xFF5F27CD), Color(0xFF341F97)],
        ).createShader(body),
    );
    canvas.drawCircle(Offset(-s.width * 0.30, 0), s.height * 0.11,
        Paint()..color = const Color(0xFF00E5FF));
    canvas.drawCircle(Offset(-s.width * 0.30, 0), s.height * 0.06,
        Paint()..color = Colors.white);
  }

  void _draw3DBracePlacer(Canvas canvas, Size s) {
    canvas.translate(s.width * 0.5, s.height * 0.5);
    canvas.rotate(-math.pi / 4);

    final metal = Paint()
      ..color = const Color(0xFFDCE4EC)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(-s.width * 0.36, -3), Offset(s.width * 0.02, -5), metal);
    canvas.drawLine(
        Offset(-s.width * 0.36, 3), Offset(s.width * 0.02, 5), metal);

    final handle = Rect.fromCenter(
        center: Offset(s.width * 0.22, 0),
        width: s.width * 0.48,
        height: s.height * 0.24);
    final rr =
        RRect.fromRectAndRadius(handle, Radius.circular(s.height * 0.12));
    canvas.drawRRect(rr.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withValues(alpha: 0.18));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9ED4FF), Color(0xFF5F27CD), Color(0xFF341F97)],
        ).createShader(handle),
    );

    // Maşanın ucunda tutulan seçili şekilli braket!
    final tip = Offset(-s.width * 0.40, 0);
    final bColor = loadedBracket?.bandColor ?? const Color(0xFFFF5E99);
    final bStyle = loadedBracket?.style ?? BracketStyle.star;
    if (bStyle == BracketStyle.heart) {
      final r = s.width * 0.10;
      canvas.drawCircle(
          tip + Offset(-r * 0.4, -r * 0.2), r * 0.65, Paint()..color = bColor);
      canvas.drawCircle(
          tip + Offset(r * 0.4, -r * 0.2), r * 0.65, Paint()..color = bColor);
      canvas.drawCircle(
          tip + Offset(0, r * 0.3), r * 0.65, Paint()..color = bColor);
    } else if (bStyle == BracketStyle.classic) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: tip, width: s.width * 0.20, height: s.width * 0.16),
            const Radius.circular(3)),
        Paint()..color = bColor,
      );
      canvas.drawCircle(tip, s.width * 0.04, Paint()..color = Colors.white);
    } else {
      final path = Path();
      for (int i = 0; i < 10; i++) {
        final r = i.isEven ? s.width * 0.14 : s.width * 0.065;
        final a = -math.pi / 2 + i * math.pi / 5;
        final p = tip + Offset(math.cos(a) * r, math.sin(a) * r);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, Paint()..color = bColor);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  void _draw3DStickerWand(Canvas canvas, Size s) {
    final c = Offset(s.width * 0.5, s.height * 0.5);
    final d = Path()
      ..moveTo(c.dx, c.dy - s.height * 0.36)
      ..lineTo(c.dx + s.width * 0.32, c.dy)
      ..lineTo(c.dx, c.dy + s.height * 0.36)
      ..lineTo(c.dx - s.width * 0.32, c.dy)
      ..close();
    canvas.drawPath(
      d,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFCCFBF1), Color(0xFF00D2D3), Color(0xFF0984E3)],
        ).createShader(Rect.fromCenter(
            center: c, width: s.width * 0.7, height: s.height * 0.76)),
    );
    canvas.drawPath(
      d,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(covariant _Glossy3DToolPainter oldDelegate) =>
      oldDelegate.tool != tool ||
      oldDelegate.loadedFilling?.id != loadedFilling?.id ||
      oldDelegate.loadedBracket?.id != loadedBracket?.id ||
      oldDelegate.isGoldBrush != isGoldBrush ||
      oldDelegate.isRainbowBrush != isRainbowBrush;
}
