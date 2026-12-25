import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/cat_patient.dart';
import '../models/dental_models.dart';
import 'cat_mouth_painter.dart';

/// 3D Rigged Kedinin açık ağzındaki 12–16 anatomik dişin tam ekran koordinatlarını hesaplar.
/// Hem 3D çizim hem de dokunma/sürükleme algılaması bu fonksiyonu kullanır (%100 hizalı!).
List<Rect> computeRiggedToothRects(
  Size areaSize,
  int teethPerRow, {
  double jawOpen = 1.0,
  Offset headParallax = Offset.zero,
}) {
  final headSize = math.min(areaSize.width * 0.90, areaSize.height * 0.86);
  final cx = areaSize.width * 0.5 + headParallax.dx * 0.45;
  final cy = areaSize.height * 0.47 + headParallax.dy * 0.45;

  final mouthW = headSize * 0.62;
  final mouthH = headSize * (0.06 + 0.40 * jawOpen.clamp(0.0, 1.0));
  final mouthCenterY = cy + headSize * (0.14 + 0.08 * jawOpen.clamp(0.0, 1.0));

  final mouth = Rect.fromCenter(
    center: Offset(cx, mouthCenterY),
    width: mouthW,
    height: mouthH,
  );

  final rects = <Rect>[];
  final rowWidth = mouth.width * 0.90;
  const spacing = 2.0;
  final toothW = (rowWidth - spacing * (teethPerRow - 1)) / teethPerRow;
  final baseToothH =
      math.min(mouth.height * 0.35, toothW * 1.52).clamp(10.0, 48.0);
  final startX = mouth.center.dx - rowWidth / 2;

  bool isCanineSlot(int slot) =>
      teethPerRow >= 6 && (slot == 1 || slot == teethPerRow - 2);

  // Üst çene dişleri
  for (int i = 0; i < teethPerRow; i++) {
    final norm = teethPerRow == 1 ? 0.0 : (i / (teethPerRow - 1)) * 2 - 1;
    final archDrop = norm * norm * 6.5;
    final h = isCanineSlot(i) ? baseToothH * 1.15 : baseToothH;
    rects.add(Rect.fromLTWH(
        startX + i * (toothW + spacing), mouth.top + 3 + archDrop, toothW, h));
  }

  // Alt çene dişleri
  for (int i = 0; i < teethPerRow; i++) {
    final norm = teethPerRow == 1 ? 0.0 : (i / (teethPerRow - 1)) * 2 - 1;
    final archRise = norm * norm * 7.5;
    final h = isCanineSlot(i) ? baseToothH * 1.10 : baseToothH * 0.96;
    rects.add(Rect.fromLTWH(startX + i * (toothW + spacing),
        mouth.bottom - 3 - h - archRise, toothW, h));
  }

  return rects;
}

/// Gerçek zamanlı, eklemli, 3D paralakslı, nefes alan, göz kırpan, aleti takip eden,
/// kulak oynatan, çenesini 3D açıp kapatan, dilini kıpırdatan CANLI 3D KEDİ RENDER MOTORU.
class Rigged3DCatPainter extends CustomPainter {
  final CatPatient cat;
  final List<ToothState> teeth;
  final int teethPerRow;
  final CatMood mood;
  final double animPhase; // 0..1 sürekli yaşam döngüsü
  final double jawOpen; // 0.0 (kapalı) .. 1.0 (sonuna kadar açık!)
  final Offset
      lookTargetNorm; // -1..1 normalize bakış yönü (parmağı/aleti takip eder!)
  final DentalTool? activeTool;
  final Offset? pointerLocal;
  final int? nextBracketOrder;
  final double germSpeed;
  final bool isRainbowBrush;
  final bool isGoldBrush;
  final bool showBracketGuides;
  final bool showClinicBib;
  final bool showSpotlight;
  final List<FlyingDebrisEffect> flyingDebris;

  Rigged3DCatPainter({
    required this.cat,
    required this.teeth,
    required this.teethPerRow,
    required this.mood,
    required this.animPhase,
    required this.jawOpen,
    required this.lookTargetNorm,
    this.activeTool,
    this.pointerLocal,
    this.nextBracketOrder,
    this.germSpeed = 1.0,
    this.isRainbowBrush = false,
    this.isGoldBrush = false,
    this.showBracketGuides = false,
    this.showClinicBib = true,
    this.showSpotlight = true,
    this.flyingDebris = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final headSize = math.min(size.width * 0.90, size.height * 0.86);
    final breath = math.sin(animPhase * math.pi * 2);
    final parallax = Offset(lookTargetNorm.dx * 14.0, lookTargetNorm.dy * 9.0);
    final cx = size.width * 0.5;
    final cy = size.height * 0.47;

    // 1. Arka Planda Nefes Alan Gövde + 3D Dişçi Hasta Önlüğü (depthZ = -20)
    if (showClinicBib) {
      _drawShouldersAndBib(canvas, size, cx, cy, headSize, breath, parallax);
    }

    // 2. Bağımsız Hareket Eden 3D Kulaklar (depthZ = -14 — kafadan ters paralaks!)
    _drawArticulatedEars(canvas, cx, cy, headSize, breath, parallax);

    // 3. Hacimsel 3D Kafa, Kabarık Tüy Tutamları & Cins Desenleri (depthZ = 0)
    _drawVolumetricHead(canvas, cx, cy, headSize, breath, parallax);

    // 4. 3D Taç (Kral Miyav) veya 3D Saten Pembe Fiyonk (Prenses Pati)
    if (cat.hasCrown) _draw3DRoyalCrown(canvas, cx, cy, headSize, parallax);
    if (cat.hasBow) _draw3DSatinBow(canvas, cx, cy, headSize, parallax);

    // 5. Eklemli 3D Açılıp Kapanan Çene, Ağız İçi, Sallanan Islak Dil & 12–16 Anatomik Diş!
    _drawArticulatedJawAndTeeth(canvas, size, cx, cy, headSize, parallax);

    // 6. Canlı 3D Küresel Gözler (Göz Takibi + Doğal Göz Kırpma + İfade Kaşları!)
    _drawLive3DEyesAndBrows(canvas, cx, cy, headSize, parallax);

    // 7. 3D Islak Parlak Burun, Kabarık Yanak Yastıkları & Yaylanan Bıyıklar (depthZ = +22)
    _drawSnoutNoseAndWhiskers(canvas, cx, cy, headSize, breath, parallax);

    // 8. Yukarıdan Kedinin Ağzına Düşen 3D Hacimsel Dişçi Lambası Spot Işığı
    if (showSpotlight) {
      _drawClinicSpotlight(canvas, size, cx);
    }

    // 9. Havada Dönen Yemek Artıkları & Aktif Alet Lazer/Su/Vakum/Röntgen Efektleri
    _drawFlyingDebris(canvas);
    final toothRects = computeRiggedToothRects(
      size,
      teethPerRow,
      jawOpen: jawOpen,
      headParallax: parallax,
    );
    if (activeTool == DentalTool.xrayScanner && pointerLocal != null) {
      _drawXrayLens(canvas, pointerLocal!, toothRects);
    } else if (activeTool == DentalTool.uvLight && pointerLocal != null) {
      _drawUvLaserBeam(canvas, pointerLocal!);
    } else if (activeTool == DentalTool.waterSprayer && pointerLocal != null) {
      _drawWaterJet(canvas, pointerLocal!);
    } else if (activeTool == DentalTool.germVacuum && pointerLocal != null) {
      _drawVacuumVortex(canvas, pointerLocal!);
    } else if (activeTool == DentalTool.drill && pointerLocal != null) {
      _drawDrillSparks(canvas, pointerLocal!);
    }
  }

  void _drawShouldersAndBib(
    Canvas canvas,
    Size size,
    double cx,
    double cy,
    double headSize,
    double breath,
    Offset parallax,
  ) {
    final shoulderY = cy + headSize * 0.44 + breath * 2.5;
    final shoulderRect = Rect.fromCenter(
      center: Offset(cx - parallax.dx * 0.15, shoulderY + headSize * 0.16),
      width: headSize * 0.96,
      height: headSize * 0.48,
    );

    // Tüylü kedi omuzları
    canvas.drawOval(
      shoulderRect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.5),
          colors: [
            cat.furPrimary,
            Color.lerp(cat.furPrimary, cat.furSecondary, 0.45)!
          ],
        ).createShader(shoulderRect),
    );

    // 3D Pastel Turkuaz Dişçi Hasta Önlüğü (Bib)
    final bibPath = Path()
      ..moveTo(cx - headSize * 0.28, shoulderY - 6)
      ..quadraticBezierTo(
          cx, shoulderY + 18, cx + headSize * 0.28, shoulderY - 6)
      ..lineTo(cx + headSize * 0.34, size.height + 20)
      ..lineTo(cx - headSize * 0.34, size.height + 20)
      ..close();

    canvas.drawPath(
      bibPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA8F0FF), Color(0xFF56CCF2), Color(0xFF2F80ED)],
        ).createShader(Rect.fromLTWH(
            cx - headSize * 0.34, shoulderY, headSize * 0.68, headSize * 0.5)),
    );
    canvas.drawPath(
      bibPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );

    // Parlak metalik önlük klipsleri
    for (final side in [-1.0, 1.0]) {
      final clipPos = Offset(cx + side * headSize * 0.24, shoulderY + 2);
      canvas.drawCircle(clipPos, 6.5, Paint()..color = const Color(0xFFDCE4EC));
      canvas.drawCircle(clipPos, 4.0, Paint()..color = const Color(0xFFFF5E99));
    }
  }

  void _drawArticulatedEars(
    Canvas canvas,
    double cx,
    double cy,
    double headSize,
    double breath,
    Offset parallax,
  ) {
    // Doğal kulak seğirmesi & ruh haline göre kulak açısı
    final twitchL = (animPhase > 0.72 && animPhase < 0.79)
        ? math.sin((animPhase - 0.72) / 0.07 * math.pi) * 0.18
        : 0.0;
    final twitchR = (animPhase > 0.30 && animPhase < 0.36)
        ? math.sin((animPhase - 0.30) / 0.06 * math.pi) * 0.16
        : 0.0;

    final moodDroop = (mood == CatMood.wince || mood == CatMood.oops)
        ? 0.22
        : (mood == CatMood.happy || mood == CatMood.sparkle)
            ? -0.08
            : 0.0;

    for (final isLeft in [true, false]) {
      final sign = isLeft ? -1.0 : 1.0;
      final base = Offset(
        cx + sign * headSize * 0.29 - parallax.dx * 0.42,
        cy - headSize * 0.30 - parallax.dy * 0.35 + breath * 1.2,
      );
      final angle = sign * (0.28 + moodDroop + (isLeft ? twitchL : twitchR));

      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);

      final earW = headSize * 0.30;
      final earH = headSize * 0.34;
      final outerEar = Path()
        ..moveTo(-earW * 0.52, earH * 0.24)
        ..quadraticBezierTo(-earW * 0.44, -earH * 0.58, 0, -earH * 0.85)
        ..quadraticBezierTo(earW * 0.44, -earH * 0.58, earW * 0.52, earH * 0.24)
        ..close();

      final baseCol =
          cat.pattern == CatPattern.siamese ? cat.furSecondary : cat.furPrimary;
      final darkCol = Color.lerp(baseCol, cat.furSecondary, 0.55)!;

      canvas.drawPath(
        outerEar.shift(const Offset(0, 5)),
        Paint()..color = Colors.black.withValues(alpha: 0.14),
      );
      canvas.drawPath(
        outerEar,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(baseCol, Colors.white, 0.22)!,
              baseCol,
              darkCol
            ],
          ).createShader(Rect.fromCenter(
              center: Offset(0, -earH * 0.3), width: earW, height: earH)),
      );

      // Derin pembe iç kulak konçası
      final innerEar = Path()
        ..moveTo(-earW * 0.31, earH * 0.14)
        ..quadraticBezierTo(-earW * 0.26, -earH * 0.42, 0, -earH * 0.62)
        ..quadraticBezierTo(earW * 0.26, -earH * 0.42, earW * 0.31, earH * 0.14)
        ..close();
      canvas.drawPath(
        innerEar,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              cat.earInner,
              Color.lerp(cat.earInner, const Color(0xFFB54A6A), 0.45)!
            ],
          ).createShader(Rect.fromCenter(
              center: Offset(0, -earH * 0.22),
              width: earW * 0.65,
              height: earH * 0.7)),
      );

      // Yumuşak kulak içi tüy tutamları
      final tuftPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.62)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(-sign * earW * 0.26, -earH * 0.04),
          Offset(-sign * earW * 0.04, -earH * 0.14), tuftPaint);
      canvas.drawLine(Offset(-sign * earW * 0.28, -earH * 0.16),
          Offset(-sign * earW * 0.06, -earH * 0.24), tuftPaint);

      canvas.restore();
    }
  }

  void _drawVolumetricHead(
    Canvas canvas,
    double cx,
    double cy,
    double headSize,
    double breath,
    Offset parallax,
  ) {
    final center =
        Offset(cx + parallax.dx * 0.12, cy + parallax.dy * 0.10 + breath * 1.5);
    final jawStretch = jawOpen * headSize * 0.085;
    final headW = headSize * 0.88;
    final headH = headSize * 0.78 + jawStretch;
    final headRect = Rect.fromCenter(
      center: center + Offset(0, jawStretch * 0.35),
      width: headW,
      height: headH,
    );

    // Kedi kafasının yumuşak tüylü yanak çıkıntılı 3D formu
    final headPath = Path()
      ..moveTo(headRect.center.dx, headRect.top)
      // Sağ üst alın -> sağ kabarık yanak tutamı -> çene
      ..cubicTo(
        headRect.right - headW * 0.10,
        headRect.top,
        headRect.right + headW * 0.05,
        headRect.top + headH * 0.36,
        headRect.right + headW * 0.04,
        headRect.center.dy + headH * 0.04,
      )
      ..lineTo(headRect.right - headW * 0.02, headRect.center.dy + headH * 0.12)
      ..lineTo(headRect.right + headW * 0.02, headRect.center.dy + headH * 0.18)
      ..cubicTo(
        headRect.right - headW * 0.06,
        headRect.bottom - headH * 0.06,
        headRect.center.dx + headW * 0.24,
        headRect.bottom + 4,
        headRect.center.dx,
        headRect.bottom + 4,
      )
      // Sol çene -> sol kabarık yanak tutamı -> sol üst alın
      ..cubicTo(
        headRect.center.dx - headW * 0.24,
        headRect.bottom + 4,
        headRect.left + headW * 0.06,
        headRect.bottom - headH * 0.06,
        headRect.left - headW * 0.02,
        headRect.center.dy + headH * 0.18,
      )
      ..lineTo(headRect.left + headW * 0.02, headRect.center.dy + headH * 0.12)
      ..lineTo(headRect.left - headW * 0.04, headRect.center.dy + headH * 0.04)
      ..cubicTo(
        headRect.left - headW * 0.05,
        headRect.top + headH * 0.36,
        headRect.left + headW * 0.10,
        headRect.top,
        headRect.center.dx,
        headRect.top,
      )
      ..close();

    // Yumuşak 3D drop shadow
    canvas.drawPath(
      headPath.shift(const Offset(0, 10)),
      Paint()
        ..color = const Color(0xFF1D1B38).withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // 3D Küresel Stüdyo Aydınlatmalı Tüy Gövdesi!
    final litFur = Color.lerp(cat.furPrimary, Colors.white, 0.34)!;
    final shadowFur = Color.lerp(cat.furPrimary, cat.furSecondary, 0.45)!;
    canvas.drawPath(
      headPath,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(-0.22 + lookTargetNorm.dx * 0.12, -0.42),
          radius: 0.92,
          colors: [litFur, cat.furPrimary, shadowFur],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(headRect),
    );

    // Kafa içi tüy desenleri (clip içinde!)
    canvas.save();
    canvas.clipPath(headPath);

    // Siyam kedisi yüz maskesi
    if (cat.pattern == CatPattern.siamese) {
      final maskRect = Rect.fromCenter(
        center: center + Offset(parallax.dx * 0.35, headH * 0.04),
        width: headW * 0.64,
        height: headH * 0.44,
      );
      canvas.drawOval(
        maskRect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              cat.furSecondary.withValues(alpha: 0.88),
              cat.furSecondary.withValues(alpha: 0.0)
            ],
          ).createShader(maskRect),
      );
    }

    // Tekir / Sarman / Altın Kral alın M-çizgileri ve yanak çizgileri
    if (cat.pattern == CatPattern.tabby ||
        cat.pattern == CatPattern.stripedGray ||
        cat.pattern == CatPattern.royalGold) {
      final stripePaint = Paint()
        ..color = cat.furSecondary.withValues(alpha: 0.55)
        ..strokeWidth = 7.0
        ..strokeCap = StrokeCap.round;
      final topX = center.dx + parallax.dx * 0.30;
      final topY = headRect.top + headH * 0.05;
      canvas.drawLine(
          Offset(topX, topY), Offset(topX, topY + headH * 0.16), stripePaint);
      canvas.drawLine(Offset(topX - 20, topY + 6),
          Offset(topX - 13, topY + headH * 0.15), stripePaint);
      canvas.drawLine(Offset(topX + 20, topY + 6),
          Offset(topX + 13, topY + headH * 0.15), stripePaint);

      // Yanak çizgileri
      final cheekPaint = Paint()
        ..color = cat.furSecondary.withValues(alpha: 0.42)
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round;
      for (final side in [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(center.dx + side * headW * 0.48, center.dy - 6),
          Offset(center.dx + side * headW * 0.32, center.dy - 2),
          cheekPaint,
        );
        canvas.drawLine(
          Offset(center.dx + side * headW * 0.49, center.dy + 10),
          Offset(center.dx + side * headW * 0.33, center.dy + 12),
          cheekPaint,
        );
      }
    }

    // Yumuşak krem/beyaz çene ve ağız çevresi aydınlığı
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
            center.dx + parallax.dx * 0.38, headRect.bottom - headH * 0.24),
        width: headW * 0.62,
        height: headH * 0.44,
      ),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.0)
          ],
        ).createShader(headRect),
    );

    // Üst stüdyo kenar ışığı (3D rim light)
    canvas.drawPath(
      headPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    canvas.restore();
  }

  void _draw3DRoyalCrown(
      Canvas canvas, double cx, double cy, double headSize, Offset parallax) {
    final c = Offset(
        cx + parallax.dx * 0.28, cy - headSize * 0.39 + parallax.dy * 0.18);
    final w = headSize * 0.34;
    final h = headSize * 0.20;
    final path = Path()
      ..moveTo(c.dx - w * 0.44, c.dy + h * 0.35)
      ..lineTo(c.dx - w * 0.52, c.dy - h * 0.42)
      ..lineTo(c.dx - w * 0.20, c.dy - h * 0.05)
      ..lineTo(c.dx, c.dy - h * 0.65)
      ..lineTo(c.dx + w * 0.20, c.dy - h * 0.05)
      ..lineTo(c.dx + w * 0.52, c.dy - h * 0.42)
      ..lineTo(c.dx + w * 0.44, c.dy + h * 0.35)
      ..close();

    canvas.drawPath(
        path.shift(const Offset(0, 4)), Paint()..color = Colors.black26);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF5B8), Color(0xFFFFC312), Color(0xFFD68910)],
        ).createShader(Rect.fromCenter(center: c, width: w, height: h)),
    );
    canvas.drawCircle(
        Offset(c.dx, c.dy + 2), 6, Paint()..color = const Color(0xFFFF2E63));
    canvas.drawCircle(Offset(c.dx - w * 0.24, c.dy + 4), 4.5,
        Paint()..color = const Color(0xFF00D2D3));
    canvas.drawCircle(Offset(c.dx + w * 0.24, c.dy + 4), 4.5,
        Paint()..color = const Color(0xFF2ED573));
    // Taç tepe topları
    for (final pt in [
      Offset(c.dx, c.dy - h * 0.65),
      Offset(c.dx - w * 0.52, c.dy - h * 0.42),
      Offset(c.dx + w * 0.52, c.dy - h * 0.42),
    ]) {
      canvas.drawCircle(pt, 4.5, Paint()..color = const Color(0xFFFFF2A6));
    }
  }

  void _draw3DSatinBow(
      Canvas canvas, double cx, double cy, double headSize, Offset parallax) {
    final c = Offset(
        cx + parallax.dx * 0.28, cy - headSize * 0.37 + parallax.dy * 0.18);
    final bowPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFF9EC4), Color(0xFFFF3E84), Color(0xFFC2185B)],
      ).createShader(Rect.fromCenter(center: c, width: 72, height: 34));

    canvas.drawOval(
        Rect.fromCenter(
            center: c + const Offset(-20, 0), width: 38, height: 28),
        bowPaint);
    canvas.drawOval(
        Rect.fromCenter(center: c + const Offset(20, 0), width: 38, height: 28),
        bowPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: 16, height: 18),
          const Radius.circular(6)),
      Paint()..color = const Color(0xFFFF6B9D),
    );
    canvas.drawCircle(c + const Offset(-18, -5), 4,
        Paint()..color = Colors.white.withValues(alpha: 0.55));
    canvas.drawCircle(c + const Offset(18, -5), 4,
        Paint()..color = Colors.white.withValues(alpha: 0.55));
  }

  void _drawArticulatedJawAndTeeth(
    Canvas canvas,
    Size size,
    double cx,
    double cy,
    double headSize,
    Offset parallax,
  ) {
    final open = jawOpen.clamp(0.0, 1.0);
    final mouthCenter = Offset(
      cx + parallax.dx * 0.45,
      cy + headSize * (0.14 + 0.08 * open) + parallax.dy * 0.45,
    );

    if (open < 0.08) {
      // Kapalı sevimli 3D kedi gülümsemesi (:3)
      final smilePaint = Paint()
        ..color = const Color(0xFF5D2A3C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round;
      final p = Path()
        ..moveTo(mouthCenter.dx - 24, mouthCenter.dy - 2)
        ..quadraticBezierTo(mouthCenter.dx - 12, mouthCenter.dy + 14,
            mouthCenter.dx, mouthCenter.dy + 2)
        ..quadraticBezierTo(mouthCenter.dx + 12, mouthCenter.dy + 14,
            mouthCenter.dx + 24, mouthCenter.dy - 2);
      canvas.drawPath(p, smilePaint);
      return;
    }

    final mouthW = headSize * 0.62;
    final mouthH = headSize * (0.06 + 0.40 * open);
    final mouthRect =
        Rect.fromCenter(center: mouthCenter, width: mouthW, height: mouthH);
    final outerLip = RRect.fromRectAndRadius(
        mouthRect.inflate(6.5), Radius.circular(mouthH * 0.46));
    final innerMouth =
        RRect.fromRectAndRadius(mouthRect, Radius.circular(mouthH * 0.44));

    // 1. Etli pembe 3D dudak / diş eti dış çerçevesi
    canvas.drawRRect(
      outerLip,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF9BB5), Color(0xFFE05D80), Color(0xFFFF8AA9)],
        ).createShader(outerLip.outerRect),
    );

    // 2. Derin 3D Boğaz Boşluğu
    canvas.save();
    canvas.clipRRect(innerMouth);
    canvas.drawRect(
      mouthRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.05),
          radius: 0.78,
          colors: [Color(0xFF43071B), Color(0xFF7A1436), Color(0xFFA82850)],
        ).createShader(mouthRect),
    );

    // Küçük dil (uvula)
    if (open > 0.45) {
      final uvulaWiggle = math.sin(animPhase * math.pi * 6) * 2.0;
      final uvula = Path()
        ..moveTo(mouthRect.center.dx - 10, mouthRect.top + mouthH * 0.14)
        ..quadraticBezierTo(
          mouthRect.center.dx + uvulaWiggle,
          mouthRect.center.dy + 4,
          mouthRect.center.dx + 10,
          mouthRect.top + mouthH * 0.14,
        );
      canvas.drawPath(uvula, Paint()..color = const Color(0xFF9E2549));
    }

    // 3. Canlı Kıpırdayan 3D Islak Pembe Dil!
    final tongueWiggleX = math.sin(animPhase * math.pi * 4) * 3.5;
    final tongueWiggleY = math.cos(animPhase * math.pi * 4) * 2.2;
    final tongueRect = Rect.fromCenter(
      center: Offset(mouthRect.center.dx + tongueWiggleX,
          mouthRect.bottom - mouthH * 0.24 + tongueWiggleY),
      width: mouthW * 0.56,
      height: mouthH * 0.42,
    );
    canvas.drawOval(
      tongueRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.4),
          colors: [Color(0xFFFF9DB8), Color(0xFFFF5E88), Color(0xFFD63B66)],
        ).createShader(tongueRect),
    );
    // Dil orta çizgisi ve ıslak parlama
    canvas.drawLine(
      Offset(tongueRect.center.dx, tongueRect.top + 6),
      Offset(tongueRect.center.dx, tongueRect.center.dy + 8),
      Paint()
        ..color = const Color(0xFFC9325A).withValues(alpha: 0.65)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(
          center: tongueRect.center + const Offset(-14, -6),
          width: 16,
          height: 6),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );

    // 4. 12–16 GERÇEK ANATOMİK 3D DİŞ + ÇÜRÜK + MATKAP YUVASI + DOLGU + TEL!
    final toothRects = computeRiggedToothRects(
      size,
      teethPerRow,
      jawOpen: open,
      headParallax: parallax,
    );
    for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
      _drawSingle3DTooth(canvas, toothRects[i], teeth[i]);
    }
    _drawGumCollars(canvas, toothRects);
    _drawOrthodonticWiresAndBrackets(canvas, toothRects);

    canvas.restore();
  }

  void _drawLive3DEyesAndBrows(
    Canvas canvas,
    double cx,
    double cy,
    double headSize,
    Offset parallax,
  ) {
    final eyeY = cy - headSize * 0.085 + parallax.dy * 0.55;
    final eyeSpread = headSize * 0.195;
    final eyeR = headSize * 0.118;

    // Doğal göz kırpma zamanlaması (her ~3.5 saniyede bir hızlı doğal kırpma!)
    double blink = 0.0;
    if (animPhase > 0.90 && animPhase < 0.97) {
      blink = math.sin((animPhase - 0.90) / 0.07 * math.pi);
    }

    // Pembe yanak allıkları
    final blushAlpha = (mood == CatMood.happy ||
            mood == CatMood.tickled ||
            mood == CatMood.sparkle)
        ? 0.52
        : 0.28;
    for (final side in [-1.0, 1.0]) {
      final blushCenter = Offset(
          cx + parallax.dx * 0.55 + side * headSize * 0.28, eyeY + eyeR * 1.15);
      canvas.drawOval(
        Rect.fromCenter(
            center: blushCenter,
            width: headSize * 0.16,
            height: headSize * 0.08),
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFF6B9D).withValues(alpha: blushAlpha),
              Colors.transparent
            ],
          ).createShader(Rect.fromCenter(
              center: blushCenter,
              width: headSize * 0.16,
              height: headSize * 0.08)),
      );
    }

    for (final isLeft in [true, false]) {
      final sign = isLeft ? -1.0 : 1.0;
      final center = Offset(cx + parallax.dx * 0.55 + sign * eyeSpread, eyeY);
      final irisCol = isLeft ? cat.leftEyeColor : cat.rightEyeColor;

      // Mutlu / parıltılı ruh halinde kapalı gülen göz yayları (^ ^)
      if (mood == CatMood.happy ||
          mood == CatMood.sparkle ||
          mood == CatMood.tickled) {
        final arc = Paint()
          ..color = const Color(0xFF2D223B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.2
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(
              center: center + const Offset(0, 6),
              width: eyeR * 1.6,
              height: eyeR * 1.2),
          math.pi * 1.12,
          math.pi * 0.76,
          false,
          arc,
        );
      } else if (mood == CatMood.wince) {
        // Matkap / temizlik sırasında sevimli kısık gözler (> <)
        final p = Path();
        if (isLeft) {
          p
            ..moveTo(center.dx - eyeR * 0.7, center.dy - eyeR * 0.45)
            ..lineTo(center.dx + eyeR * 0.45, center.dy)
            ..lineTo(center.dx - eyeR * 0.7, center.dy + eyeR * 0.45);
        } else {
          p
            ..moveTo(center.dx + eyeR * 0.7, center.dy - eyeR * 0.45)
            ..lineTo(center.dx - eyeR * 0.45, center.dy)
            ..lineTo(center.dx + eyeR * 0.7, center.dy + eyeR * 0.45);
        }
        canvas.drawPath(
          p,
          Paint()
            ..color = const Color(0xFF2D223B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.6
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      } else {
        // GERÇEK 3D KÜRESEL GÖZ + PARMAĞI TAKİP EDEN İRİS + CANLI GÖZ KAPAĞI!
        canvas.save();
        final eyeOval = Rect.fromCenter(
            center: center, width: eyeR * 2.0, height: eyeR * 2.06);
        // Göz yuvası yumuşak gölge
        canvas.drawOval(eyeOval.inflate(2.5),
            Paint()..color = cat.furSecondary.withValues(alpha: 0.35));

        canvas.clipPath(Path()..addOval(eyeOval));
        // Küresel sklera
        canvas.drawOval(
          eyeOval,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.2, -0.25),
              colors: [Colors.white, Color(0xFFE6ECF5)],
            ).createShader(eyeOval),
        );

        // Göz bebeği ve iris canlı olarak parmağı/aleti takip eder!
        final trackOffset = Offset(
            lookTargetNorm.dx * eyeR * 0.30, lookTargetNorm.dy * eyeR * 0.28);
        final irisCenter = center + trackOffset;
        final irisR = eyeR * 0.72;
        final pupilScale = mood == CatMood.oops ? 0.45 : 0.62;

        // Dış koyu limbal halka + parlak 3D iris gradyanı
        canvas.drawCircle(
          irisCenter,
          irisR,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(0, 0.25),
              colors: [
                Color.lerp(irisCol, Colors.white, 0.35)!,
                irisCol,
                Color.lerp(irisCol, Colors.black, 0.55)!,
              ],
              stops: const [0.0, 0.65, 1.0],
            ).createShader(Rect.fromCircle(center: irisCenter, radius: irisR)),
        );
        // Derin siyah göz bebeği
        canvas.drawCircle(irisCenter, irisR * pupilScale,
            Paint()..color = const Color(0xFF14111F));
        // Stüdyo cam ışık yansımaları (çift parıltı!)
        canvas.drawCircle(irisCenter + Offset(-irisR * 0.34, -irisR * 0.36),
            irisR * 0.26, Paint()..color = Colors.white);
        canvas.drawCircle(
            irisCenter + Offset(irisR * 0.30, irisR * 0.30),
            irisR * 0.13,
            Paint()..color = Colors.white.withValues(alpha: 0.85));

        // Doğal kapanan üst göz kapağı!
        if (blink > 0.02) {
          final lidBottom = eyeOval.top + eyeOval.height * blink;
          canvas.drawRect(
            Rect.fromLTRB(eyeOval.left - 4, eyeOval.top - 4, eyeOval.right + 4,
                lidBottom),
            Paint()..color = cat.furPrimary,
          );
          canvas.drawLine(
            Offset(eyeOval.left, lidBottom),
            Offset(eyeOval.right, lidBottom),
            Paint()
              ..color = const Color(0xFF2D223B)
              ..strokeWidth = 3.2,
          );
        }

        canvas.restore();

        // Kirpikli üst göz çizgisi
        canvas.drawArc(
          eyeOval,
          math.pi * 1.08,
          math.pi * 0.84,
          false,
          Paint()
            ..color = const Color(0xFF2D223B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.4
            ..strokeCap = StrokeCap.round,
        );
      }

      // İfade Kaşları (ruh haline göre kalkar veya çatılır)
      final browY = center.dy - eyeR * 1.18;
      final browTilt = mood == CatMood.oops
          ? sign * 5.0
          : (mood == CatMood.curious ? -3.0 : 0.0);
      canvas.drawLine(
        Offset(center.dx - eyeR * 0.55, browY + browTilt),
        Offset(center.dx + eyeR * 0.55, browY - browTilt),
        Paint()
          ..color = cat.furSecondary.withValues(alpha: 0.8)
          ..strokeWidth = 3.8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawSnoutNoseAndWhiskers(
    Canvas canvas,
    double cx,
    double cy,
    double headSize,
    double breath,
    Offset parallax,
  ) {
    final snoutCenter = Offset(
        cx + parallax.dx * 0.72, cy + headSize * 0.045 + parallax.dy * 0.65);

    // Kabarık 3D bıyık yastıkları
    for (final side in [-1.0, 1.0]) {
      final pad =
          Offset(snoutCenter.dx + side * headSize * 0.085, snoutCenter.dy + 8);
      canvas.drawOval(
        Rect.fromCenter(
            center: pad, width: headSize * 0.17, height: headSize * 0.11),
        Paint()
          ..shader = RadialGradient(
            colors: [
              Color.lerp(cat.furPrimary, Colors.white, 0.55)!,
              cat.furPrimary.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCenter(
              center: pad, width: headSize * 0.17, height: headSize * 0.11)),
      );
    }

    // Islak parlak 3D pembe kedi burnu!
    final nose = Path()
      ..moveTo(snoutCenter.dx - 13, snoutCenter.dy - 4)
      ..quadraticBezierTo(snoutCenter.dx, snoutCenter.dy - 10,
          snoutCenter.dx + 13, snoutCenter.dy - 4)
      ..quadraticBezierTo(snoutCenter.dx + 4, snoutCenter.dy + 11,
          snoutCenter.dx, snoutCenter.dy + 10)
      ..quadraticBezierTo(snoutCenter.dx - 4, snoutCenter.dy + 11,
          snoutCenter.dx - 13, snoutCenter.dy - 4);
    canvas.drawPath(
        nose.shift(const Offset(0, 2)), Paint()..color = Colors.black26);
    canvas.drawPath(
      nose,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.45),
          colors: [
            Color.lerp(cat.noseColor, Colors.white, 0.42)!,
            cat.noseColor,
            Color.lerp(cat.noseColor, Colors.black, 0.25)!
          ],
        ).createShader(
            Rect.fromCenter(center: snoutCenter, width: 28, height: 22)),
    );
    // Islak burun parlaması
    canvas.drawOval(
      Rect.fromCenter(
          center: snoutCenter + const Offset(-3.5, -3.5),
          width: 7,
          height: 3.5),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );

    // Nefesle hafifçe yaylanan 3D beyaz bıyıklar
    final whiskerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final sway = breath * 3.0;
    for (final side in [-1.0, 1.0]) {
      for (int k = -1; k <= 1; k++) {
        final start = Offset(snoutCenter.dx + side * headSize * 0.11,
            snoutCenter.dy + 6 + k * 7);
        final end = Offset(snoutCenter.dx + side * headSize * 0.46,
            snoutCenter.dy + 2 + k * 14 + sway);
        final ctrl = Offset((start.dx + end.dx) / 2, start.dy - 5 + k * 4);
        final wp = Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy);
        canvas.drawPath(
            wp.shift(const Offset(0, 1)),
            Paint()
              ..color = Colors.black12
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2);
        canvas.drawPath(wp, whiskerPaint);
      }
    }
  }

  void _drawClinicSpotlight(Canvas canvas, Size size, double cx) {
    final cone = Path()
      ..moveTo(cx - 56, -10)
      ..lineTo(cx + 56, -10)
      ..lineTo(cx + size.width * 0.46, size.height * 0.85)
      ..lineTo(cx - size.width * 0.46, size.height * 0.85)
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFFFCE0).withValues(alpha: 0.24),
            const Color(0xFFFFFFFF).withValues(alpha: 0.06),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.85)),
    );
  }

  /// 8 Katmanlı Gerçek 3D Hacimli Porselen Diş Çizimi:
  /// 1) Ağız içi derin gölge + dişler arası karanlık temas gölgesi (AO)
  /// 2) Çene açısına göre 3D kalınlık / yan duvar ekstrüzyonu ve çiğneme yüzeyi
  /// 3) Silindirik + küresel porselen emaye ışık sarması + uç yarı saydamlık
  /// 4) Anatomik 3D dikey oluk kavisleri + dinamik stüdyo cam parlaması
  /// 5) Diş eti altından çıkış gölgesi
  /// 6) 3D oyulmuş derin çürük krateri, kabartmalı 3D tartar ve bombeli 3D dolgu!
  void _drawSingle3DTooth(Canvas canvas, Rect rect, ToothState tooth) {
    final norm = teethPerRow <= 1
        ? 0.0
        : (tooth.archSlot / (teethPerRow - 1)) * 2 - 1; // -1..+1
    final toothPath = buildAnatomicalToothPath(
      rect,
      isUpper: tooth.isUpper,
      slot: tooth.archSlot,
      teethPerRow: teethPerRow,
    );

    // 1. Ağız içi derin yumuşak düşme gölgesi (dişin havada değil ağız boşluğu önünde durduğunu hissettirir)
    canvas.drawPath(
      toothPath.shift(Offset(-norm * 1.8, tooth.isUpper ? 5.2 : -4.2)),
      Paint()
        ..color = const Color(0xFF21020D).withValues(alpha: 0.58)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
    );

    // 2. GERÇEK 3D KALINLIK (Yan Duvar & Çiğneme Yüzeyi Ekstrüzyonu!)
    // Yanlardaki dişler çene kavisine göre açılı durduğu için 3D yan kalınlıkları görünür!
    final extrudeX = -norm * 4.4;
    final extrudeY = tooth.isUpper ? -3.4 : 3.4;
    final backWallPath = toothPath.shift(Offset(extrudeX, extrudeY));
    final sideDark = Color.lerp(const Color(0xFF9AA9C2),
        const Color(0xFF8C6214), tooth.plaqueLevel * 0.85)!;
    final sideMid = Color.lerp(const Color(0xFFC8D5E8), const Color(0xFFC28E28),
        tooth.plaqueLevel * 0.85)!;

    canvas.drawPath(
      backWallPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: tooth.isUpper ? [sideDark, sideMid] : [sideMid, sideDark],
        ).createShader(rect.shift(Offset(extrudeX, extrudeY))),
    );

    // Çiğneme / kesici uç 3D kalınlık bevel yüzeyi (kağıt inceliğini tamamen yok eder!)
    final tipDepthPath =
        toothPath.shift(Offset(extrudeX * 0.45, tooth.isUpper ? 2.4 : -2.4));
    canvas.drawPath(
      tipDepthPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color.lerp(const Color(0xFFB3C3DA), const Color(0xFFA07018),
                tooth.plaqueLevel * 0.85)!,
            Color.lerp(const Color(0xFFE0EBF7), const Color(0xFFD9A63B),
                tooth.plaqueLevel * 0.85)!,
            Color.lerp(const Color(0xFFB3C3DA), const Color(0xFFA07018),
                tooth.plaqueLevel * 0.85)!,
          ],
        ).createShader(rect),
    );

    // 3. ANA 3D PORSELEN ÖN YÜZEY (Silindirik Kavis + Dinamik Işık Kayması!)
    final lightPeak =
        (0.34 + lookTargetNorm.dx * 0.14 - norm * 0.10).clamp(0.18, 0.78);
    final edgeShadow = Color.lerp(const Color(0xFFC2D0E3),
        const Color(0xFF9C6912), tooth.plaqueLevel * 0.88)!;
    final enamelMid = Color.lerp(const Color(0xFFF3F7FD),
        const Color(0xFFE3B13E), tooth.plaqueLevel * 0.86)!;
    final enamelPeak = Color.lerp(const Color(0xFFFFFFFF),
        const Color(0xFFF7DA7A), tooth.plaqueLevel * 0.82)!;

    canvas.drawPath(
      toothPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [edgeShadow, enamelMid, enamelPeak, enamelMid, edgeShadow],
          stops: [
            0.0,
            (lightPeak - 0.16).clamp(0.05, 0.4),
            lightPeak,
            (lightPeak + 0.24).clamp(0.6, 0.95),
            1.0
          ],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipPath(toothPath);

    // 4. DİKEY 3D DİŞ MİNESİ GEÇİŞİ (Kök tarafı sıcak dentin -> Orta parlak porselen -> Uç yarı saydam mavi-cam!)
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: tooth.isUpper ? Alignment.topCenter : Alignment.bottomCenter,
          end: tooth.isUpper ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [
            const Color(0xFFFFD8C8).withValues(
                alpha: 0.45), // Diş eti yakınında sıcak dentin & pembe yansıma
            Colors.transparent,
            Colors.transparent,
            const Color(0xFF98B9E0).withValues(
                alpha: 0.32), // Kesici uçta gerçek yarı saydam emaye tonu!
          ],
          stops: const [0.0, 0.24, 0.76, 1.0],
        ).createShader(rect),
    );

    // Diş eti altından çıkış gölgesi (dişin gerçekten etin içine gömülü olduğunu gösterir!)
    final rootShadowRect = tooth.isUpper
        ? Rect.fromLTWH(rect.left, rect.top, rect.width, rect.height * 0.28)
        : Rect.fromLTWH(rect.left, rect.bottom - rect.height * 0.28, rect.width,
            rect.height * 0.28);
    canvas.drawRect(
      rootShadowRect,
      Paint()
        ..shader = LinearGradient(
          begin: tooth.isUpper ? Alignment.topCenter : Alignment.bottomCenter,
          end: tooth.isUpper ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [
            const Color(0xFF8C2D49).withValues(alpha: 0.52),
            Colors.transparent
          ],
        ).createShader(rootShadowRect),
    );

    // Dişler arası yan temas karanlık gölgesi (interdental ambient occlusion!)
    for (final isLeftSide in [true, false]) {
      final sideRect = isLeftSide
          ? Rect.fromLTWH(rect.left, rect.top, rect.width * 0.22, rect.height)
          : Rect.fromLTWH(rect.right - rect.width * 0.22, rect.top,
              rect.width * 0.22, rect.height);
      canvas.drawRect(
        sideRect,
        Paint()
          ..shader = LinearGradient(
            begin: isLeftSide ? Alignment.centerLeft : Alignment.centerRight,
            end: isLeftSide ? Alignment.centerRight : Alignment.centerLeft,
            colors: [
              const Color(0xFF566B8A).withValues(alpha: 0.32),
              Colors.transparent
            ],
          ).createShader(sideRect),
      );
    }

    // 3D Anatomik Dikey Lob Olukları (gerçek diş ön yüzey kabartısı)
    if (tooth.plaqueLevel < 0.45) {
      final groovePaint = Paint()
        ..color = const Color(0xFF9FB4D1).withValues(alpha: 0.22)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(rect.left + rect.width * 0.36, rect.top + rect.height * 0.24),
        Offset(rect.left + rect.width * 0.36, rect.bottom - rect.height * 0.22),
        groovePaint,
      );
      canvas.drawLine(
        Offset(rect.right - rect.width * 0.36, rect.top + rect.height * 0.24),
        Offset(
            rect.right - rect.width * 0.36, rect.bottom - rect.height * 0.22),
        groovePaint,
      );
    }

    // 5. KABARTMALI 3D SARI-KAHVERENGİ TARTAR & PLAK LEKELERİ
    if (tooth.plaqueLevel > 0.05) {
      final alpha = (tooth.plaqueLevel * 0.96).clamp(0.0, 0.96);
      final tartarY =
          tooth.isUpper ? rect.top + 1 : rect.bottom - rect.height * 0.58;
      final tartarRect = Rect.fromLTWH(
          rect.left - 1, tartarY, rect.width + 2, rect.height * 0.56);
      // Tartar kabartısının dişe düşürdüğü alt gölge
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            tartarRect.shift(Offset(0, tooth.isUpper ? 2.2 : -2.2)),
            const Radius.circular(6)),
        Paint()
          ..color = const Color(0xFF4A2B03).withValues(alpha: alpha * 0.55),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tartarRect, const Radius.circular(6)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFF3C63B).withValues(alpha: alpha),
              const Color(0xFFC48612).withValues(alpha: alpha),
              const Color(0xFF6B4105).withValues(alpha: alpha * 0.95),
            ],
          ).createShader(tartarRect),
      );
      final lumpDark = Paint()
        ..color = const Color(0xFF5D3604).withValues(alpha: alpha * 0.78);
      final lumpLight = Paint()
        ..color = const Color(0xFFFFE07D).withValues(alpha: alpha * 0.70);
      canvas.drawOval(
          Rect.fromCenter(
              center: rect.center + Offset(-rect.width * 0.14, 0),
              width: rect.width * 0.44,
              height: rect.height * 0.28),
          lumpDark);
      canvas.drawOval(
          Rect.fromCenter(
              center: rect.center +
                  Offset(rect.width * 0.16, tooth.isUpper ? -3 : 3),
              width: rect.width * 0.30,
              height: rect.height * 0.18),
          lumpLight);
    }

    // 6. ISLAK 3D PORSELEN STÜDYO CAM PARLAMASI (Kedi hareket ettikçe hafifçe kayar!)
    if (tooth.plaqueLevel < 0.38) {
      final specX = rect.left +
          rect.width * (0.20 + lookTargetNorm.dx * 0.08).clamp(0.12, 0.36);
      final specRect = Rect.fromLTWH(specX, rect.top + rect.height * 0.16,
          rect.width * 0.22, rect.height * 0.44);
      canvas.drawOval(
        specRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.95),
              Colors.white.withValues(alpha: 0.18)
            ],
          ).createShader(specRect),
      );
      // İkincil keskin ışık noktası
      canvas.drawCircle(
        Offset(
            specX + rect.width * 0.12,
            tooth.isUpper
                ? rect.bottom - rect.height * 0.22
                : rect.top + rect.height * 0.22),
        2.1,
        Paint()..color = Colors.white.withValues(alpha: 0.90),
      );
    }

    // 7. 3D DERİNLİKLİ OYULMUŞ ÇÜRÜK KRATERİ -> MATKAP YUVASI -> BOMBELİ 3D RENKLİ DOLGU!
    if (tooth.hasCavity) {
      final holeCenter = rect.center + Offset(0, tooth.isUpper ? 2 : -2);
      final rx = rect.width * 0.34;
      final ry = rect.height * 0.27;
      final cavPath = buildCavityPath(holeCenter, rx, ry, tooth.index);

      if (tooth.appliedFilling == null) {
        if (tooth.needsDrilling) {
          final decayFactor = (1.0 - tooth.decayCleanProgress).clamp(0.15, 1.0);
          // Alt kenarda parlak ışık alan iç duvar (3D çukur illüzyonu!)
          canvas.drawPath(
            buildCavityPath(holeCenter + const Offset(0, 1.8), rx * 1.18,
                ry * 1.18, tooth.index),
            Paint()..color = Colors.white.withValues(alpha: 0.55),
          );
          // Çatlamış kahverengi çürük kenar halkası
          canvas.drawPath(
            buildCavityPath(holeCenter, rx * 1.20, ry * 1.20, tooth.index),
            Paint()
              ..color = Color.lerp(const Color(0xFFD7B5A5),
                  const Color(0xFF5D3A29), decayFactor)!,
          );
          // Derin 3D siyah-kahve oyuk merkez (üst kenar daha koyu gölgeli!)
          canvas.drawPath(
            cavPath,
            Paint()
              ..shader = RadialGradient(
                center: const Alignment(0, -0.45),
                colors: [
                  Color.lerp(const Color(0xFFC5B8B2), const Color(0xFF0A0302),
                      decayFactor)!,
                  Color.lerp(const Color(0xFFD7CCC8), const Color(0xFF3E1C0E),
                      decayFactor)!,
                ],
              ).createShader(Rect.fromCenter(
                  center: holeCenter, width: rx * 2, height: ry * 2)),
          );
        } else {
          // MATKAPLA TEMİZLENMİŞ 3D İÇBÜKEY YUVA (Üst gölge, alt parlak duvar!)
          final basinRect = Rect.fromCenter(
              center: holeCenter, width: rx * 2.05, height: ry * 1.95);
          canvas.drawOval(basinRect.shift(const Offset(0, 1.4)),
              Paint()..color = Colors.white.withValues(alpha: 0.85));
          canvas.drawOval(
            basinRect,
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF8C9EFF),
                  Color(0xFFDDE3FF),
                  Color(0xFFFFFFFF)
                ],
              ).createShader(basinRect),
          );
          canvas.drawOval(
            basinRect,
            Paint()
              ..color = const Color(0xFF536DFE).withValues(alpha: 0.75)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
      } else {
        // BOMBELİ 3D RENKLİ JEL/CAM DOLGU!
        final fill = tooth.appliedFilling!;
        final fillRect = Rect.fromCenter(
            center: holeCenter, width: rx * 2.25, height: ry * 2.15);
        // Dolgu kubbesinin dişe düşürdüğü yumuşak alt gölge
        canvas.drawOval(fillRect.shift(const Offset(0, 1.8)),
            Paint()..color = Colors.black.withValues(alpha: 0.28));

        final fillPaint = Paint();
        if (fill.isRainbow) {
          fillPaint.shader = const SweepGradient(
            colors: [
              Color(0xFFFF5E99),
              Color(0xFFFFD32A),
              Color(0xFF2ED573),
              Color(0xFF45AAF2),
              Color(0xFFA55EEA),
              Color(0xFFFF5E99)
            ],
          ).createShader(fillRect);
        } else if (fill.secondaryColor != null) {
          fillPaint.shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [fill.primaryColor, fill.secondaryColor!],
          ).createShader(fillRect);
        } else {
          fillPaint.shader = RadialGradient(
            center: const Alignment(-0.35, -0.40),
            colors: [
              Color.lerp(fill.primaryColor, Colors.white, 0.45)!,
              fill.primaryColor,
              Color.lerp(fill.primaryColor, Colors.black, 0.28)!,
            ],
          ).createShader(fillRect);
        }
        canvas.drawOval(fillRect, fillPaint);

        if (tooth.uvCureProgress >= 1.0) {
          canvas.drawOval(
            Rect.fromCenter(
                center: holeCenter + Offset(-rx * 0.28, -ry * 0.30),
                width: rx * 0.62,
                height: ry * 0.34),
            Paint()..color = Colors.white.withValues(alpha: 0.95),
          );
        } else {
          canvas.drawArc(
            Rect.fromCenter(
                center: holeCenter, width: rx * 2.45, height: ry * 2.45),
            -math.pi / 2,
            math.pi * 2 * math.max(0.15, tooth.uvCureProgress),
            false,
            Paint()
              ..color = const Color(0xFF00E5FF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..strokeCap = StrokeCap.round,
          );
        }
      }
    }

    // 3D Kabarık Macun Şeridi
    if (tooth.hasToothpaste && tooth.brushProgress < 0.88) {
      final opacity = (1.0 - tooth.brushProgress).clamp(0.32, 0.96);
      final path = Path()
        ..moveTo(rect.left + 3, rect.center.dy)
        ..quadraticBezierTo(rect.center.dx - 2, rect.center.dy - 6,
            rect.center.dx, rect.center.dy)
        ..quadraticBezierTo(rect.center.dx + 2, rect.center.dy + 6,
            rect.right - 3, rect.center.dy);
      canvas.drawPath(
        path.shift(const Offset(0, 1.8)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.20 * opacity)
          ..strokeWidth = 6.2
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = tooth.pasteColor.withValues(alpha: opacity)
          ..strokeWidth = 6.0
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      canvas.drawPath(
        path.shift(const Offset(0, -1.0)),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.65 * opacity)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }

    canvas.restore();

    // 8. İnce 3D Kenar Işığı (Rim highlight — kağıt siyah çizgisi değil, parlak porselen kenar!)
    canvas.drawPath(
      toothPath,
      Paint()
        ..color = tooth.isSparklingClean
            ? const Color(0xFF9CD4FF).withValues(alpha: 0.85)
            : const Color(0xFFAEBBD0).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25,
    );

    if (tooth.debris != DebrisType.none)
      _drawDebris(canvas, rect.center, tooth.debris);
    if (tooth.germCount > 0)
      _drawGerms(canvas, rect, tooth.germCount, tooth.index);
    if (tooth.foamLevel > 0.05)
      _drawFoam(canvas, rect, tooth.foamLevel, tooth.index);
    if (tooth.sticker != ToothSticker.none)
      _drawSticker(canvas, rect, tooth.sticker);
  }

  /// Diş köklerini saran pofuduk, ıslak parlamalı 3D pembe diş eti yakaları!
  void _drawGumCollars(Canvas canvas, List<Rect> toothRects) {
    for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
      final t = teeth[i];
      final r = toothRects[i];
      final collarRect = t.isUpper
          ? Rect.fromLTWH(r.left - 2.0, r.top - 6.5, r.width + 4.0, 12.5)
          : Rect.fromLTWH(r.left - 2.0, r.bottom - 6.0, r.width + 4.0, 12.5);
      // Diş eti kabartı gölgesi
      canvas.drawArc(
        collarRect.shift(Offset(0, t.isUpper ? 1.5 : -1.5)),
        t.isUpper ? 0 : math.pi,
        math.pi,
        true,
        Paint()..color = const Color(0xFF7A1C3A).withValues(alpha: 0.35),
      );
      // 3D dolgun pembe diş eti
      canvas.drawArc(
        collarRect,
        t.isUpper ? 0 : math.pi,
        math.pi,
        true,
        Paint()
          ..shader = LinearGradient(
            begin: t.isUpper ? Alignment.topCenter : Alignment.bottomCenter,
            end: t.isUpper ? Alignment.bottomCenter : Alignment.topCenter,
            colors: const [
              Color(0xFFD95B7F),
              Color(0xFFFF9AB3),
              Color(0xFFFFC1D1)
            ],
          ).createShader(collarRect),
      );
      // Islak tükürük parlaması çizgisi
      canvas.drawArc(
        collarRect.deflate(2.2),
        t.isUpper ? math.pi * 0.22 : math.pi * 1.22,
        math.pi * 0.56,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawDebris(Canvas canvas, Offset c, DebrisType debris,
      {double opacity = 1.0}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    switch (debris) {
      case DebrisType.spinach:
        final leaf = Path()
          ..moveTo(-10, 5)
          ..quadraticBezierTo(-2, -12, 11, -4)
          ..quadraticBezierTo(4, 10, -10, 5);
        canvas.drawPath(
            leaf,
            Paint()
              ..color = const Color(0xFF27AE60).withValues(alpha: opacity));
        break;
      case DebrisType.fishbone:
        final bone = Paint()
          ..color = const Color(0xFFFFFDF8).withValues(alpha: opacity)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
            const Offset(-10, -4),
            const Offset(10, 5),
            Paint()
              ..color = Colors.black38
              ..strokeWidth = 4.0
              ..strokeCap = StrokeCap.round);
        canvas.drawLine(const Offset(-10, -4), const Offset(10, 5), bone);
        canvas.drawLine(const Offset(-3, -7), const Offset(-3, 5), bone);
        canvas.drawLine(const Offset(3, -5), const Offset(3, 7), bone);
        break;
      case DebrisType.candyPiece:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(-7, -5, 14, 10), const Radius.circular(4)),
          Paint()..color = const Color(0xFFFF4D8D).withValues(alpha: opacity),
        );
        break;
      case DebrisType.none:
        break;
    }
    canvas.restore();
  }

  void _drawGerms(Canvas canvas, Rect rect, int count, int seed) {
    final speed = math.max(1.0, germSpeed);
    for (int g = 0; g < count; g++) {
      final t = (animPhase * math.pi * 2 * speed) + seed * 1.4 + g * 2.2;
      final pos = rect.center +
          Offset(math.cos(t) * rect.width * 0.22,
              math.sin(t * 1.4) * rect.height * 0.18);
      final c1 = g.isEven ? const Color(0xFF7BED9F) : const Color(0xFFC59BFF);
      final c2 = g.isEven ? const Color(0xFF1E8449) : const Color(0xFF6C3483);
      for (int k = 0; k < 6; k++) {
        final a = k * math.pi / 3 + animPhase * 3;
        canvas.drawLine(
            pos,
            pos + Offset(math.cos(a) * 9.5, math.sin(a) * 9.5),
            Paint()
              ..color = c2
              ..strokeWidth = 2.0
              ..strokeCap = StrokeCap.round);
      }
      canvas.drawCircle(
          pos,
          7.2,
          Paint()
            ..shader = RadialGradient(colors: [c1, c2])
                .createShader(Rect.fromCircle(center: pos, radius: 7.2)));
      canvas.drawCircle(
          pos + const Offset(-2.4, -1.2), 2.1, Paint()..color = Colors.white);
      canvas.drawCircle(
          pos + const Offset(2.4, -1.2), 2.1, Paint()..color = Colors.white);
      canvas.drawCircle(
          pos + const Offset(-2.1, -1.0), 1.0, Paint()..color = Colors.black);
      canvas.drawCircle(
          pos + const Offset(2.6, -1.0), 1.0, Paint()..color = Colors.black);
    }
  }

  void _drawFoam(Canvas canvas, Rect rect, double foamLevel, int seed) {
    final count = (foamLevel * 7).ceil().clamp(1, 7);
    const rainbow = [
      Color(0xFFFFD6E8),
      Color(0xFFD6F4FF),
      Color(0xFFFFF5C0),
      Color(0xFFD9FFEA)
    ];
    for (int b = 0; b < count; b++) {
      final center = Offset(
        rect.left + 3 + (rect.width - 6) * ((b * 0.37 + seed * 0.21) % 1.0),
        rect.top + 3 + (rect.height - 6) * ((b + 0.5) / count),
      );
      final r = (4.2 + (b % 3) * 2.0) * (0.65 + foamLevel * 0.45);
      final tint = isRainbowBrush
          ? rainbow[(b + seed) % rainbow.length]
          : (isGoldBrush ? const Color(0xFFFFF6CC) : Colors.white);
      canvas.drawCircle(
          center, r, Paint()..color = tint.withValues(alpha: 0.88));
      canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = const Color(0xFF74B9FF).withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0);
    }
  }

  void _drawOrthodonticWiresAndBrackets(Canvas canvas, List<Rect> toothRects) {
    for (final isUpperRow in [true, false]) {
      final pts = <Offset>[];
      Color wireColor = const Color(0xFFDCE4EC);
      bool rainbow = false;
      for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
        if (teeth[i].isUpper == isUpperRow && teeth[i].hasBracket) {
          pts.add(toothRects[i].center);
          if (teeth[i].appliedBracket != null) {
            wireColor = teeth[i].appliedBracket!.wireColor;
            rainbow = teeth[i].appliedBracket!.isRainbow;
          }
        }
      }
      if (pts.length >= 2) {
        final wp = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (int k = 1; k < pts.length; k++) {
          wp.lineTo(pts[k].dx, pts[k].dy);
        }
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;
        if (rainbow) {
          paint.shader = const LinearGradient(colors: [
            Color(0xFFFF5E99),
            Color(0xFFFFD32A),
            Color(0xFF2ED573),
            Color(0xFF45AAF2),
            Color(0xFFA55EEA)
          ]).createShader(Rect.fromPoints(pts.first, pts.last));
        } else {
          paint.color = wireColor;
        }
        canvas.drawPath(wp, paint);
      }
    }

    for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
      final t = teeth[i];
      final r = toothRects[i];
      if (t.hasBracket && t.appliedBracket != null) {
        final opt = t.appliedBracket!;
        final col = opt.isRainbow
            ? const [
                Color(0xFFFF5E99),
                Color(0xFFFF9F43),
                Color(0xFFFFD32A),
                Color(0xFF2ED573),
                Color(0xFF45AAF2),
                Color(0xFFA55EEA)
              ][(t.bracketOrder - 1) % 6]
            : opt.bandColor;
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: r.center, width: 11, height: 9.5),
                const Radius.circular(2.5)),
            Paint()..color = const Color(0xFFDFE6E9));
        canvas.drawCircle(r.center, 4.4, Paint()..color = col);
        canvas.drawCircle(r.center + const Offset(-1.2, -1.2), 1.4,
            Paint()..color = Colors.white);
      } else if (showBracketGuides && t.needsBracket) {
        final isNext = t.bracketOrder == nextBracketOrder;
        final rad = isNext
            ? 9.8 * (1.0 + 0.14 * math.sin(animPhase * math.pi * 6))
            : 7.0;
        canvas.drawCircle(
            r.center,
            rad,
            Paint()
              ..color = isNext
                  ? const Color(0xFFFF5E99)
                  : const Color(0xFF8C52FF).withValues(alpha: 0.55));
        canvas.drawCircle(
            r.center,
            rad,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6);
        final tp = TextPainter(
          text: TextSpan(
              text: '${t.bracketOrder}',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: isNext ? 10.5 : 8.5,
                  fontWeight: FontWeight.w900)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, r.center - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  void _drawSticker(Canvas canvas, Rect rect, ToothSticker sticker) {
    final pos = Offset(rect.right - 5, rect.top + 6);
    final color = sticker == ToothSticker.diamond
        ? const Color(0xFF00D2D3)
        : sticker == ToothSticker.star
            ? const Color(0xFFFFD32A)
            : const Color(0xFFFF5E99);
    canvas.drawCircle(pos, 4.4, Paint()..color = color);
    canvas.drawCircle(
        pos + const Offset(-1, -1), 1.4, Paint()..color = Colors.white);
  }

  void _drawFlyingDebris(Canvas canvas) {
    final now = DateTime.now();
    for (final item in flyingDebris) {
      final sec = now.difference(item.createdAt).inMilliseconds / 1000.0;
      if (sec < 0 || sec > 0.75) continue;
      final pos = Offset(item.start.dx + item.velocity.dx * sec,
          item.start.dy + item.velocity.dy * sec + 420 * sec * sec);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(sec * 9.0);
      _drawDebris(canvas, Offset.zero, item.type,
          opacity: (1.0 - sec / 0.75).clamp(0.0, 1.0));
      canvas.restore();
    }
  }

  void _drawXrayLens(Canvas canvas, Offset center, List<Rect> toothRects) {
    const r = 68.0;
    canvas.save();
    canvas
        .clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: r)));
    canvas.drawCircle(center, r,
        Paint()..color = const Color(0xFF071B33).withValues(alpha: 0.92));
    final scanY = center.dy - r + ((animPhase * 2) % 1.0) * r * 2;
    canvas.drawLine(
        Offset(center.dx - r, scanY),
        Offset(center.dx + r, scanY),
        Paint()
          ..color = const Color(0xFF00E5FF)
          ..strokeWidth = 2.6);
    for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
      final rect = toothRects[i];
      canvas.drawPath(
        buildAnatomicalToothPath(rect,
            isUpper: teeth[i].isUpper,
            slot: teeth[i].archSlot,
            teethPerRow: teethPerRow),
        Paint()
          ..color = const Color(0xFF74B9FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      if (teeth[i].hasHiddenCavity || teeth[i].hasCavity) {
        canvas.drawCircle(
            rect.center, 9.5, Paint()..color = const Color(0xFFFF4757));
      }
    }
    canvas.restore();
    canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = const Color(0xFF00E5FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0);
  }

  void _drawUvLaserBeam(Canvas canvas, Offset center) {
    canvas.drawCircle(
      center,
      36,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.85),
            const Color(0xFF8C52FF).withValues(alpha: 0.60),
            Colors.transparent
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 36)),
    );
  }

  void _drawWaterJet(Canvas canvas, Offset target) {
    final start = target + const Offset(24, 22);
    for (int i = -1; i <= 1; i++) {
      final p = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(
            (start.dx + target.dx) / 2 + i * 7,
            (start.dy + target.dy) / 2 - 10,
            target.dx + i * 6,
            target.dy + i * 4);
      canvas.drawPath(
          p,
          Paint()
            ..color = const Color(0xFF45AAF2).withValues(alpha: 0.82)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round);
    }
  }

  void _drawVacuumVortex(Canvas canvas, Offset center) {
    final angle = animPhase * math.pi * 8;
    for (int i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: 12.0 + i * 7.0),
        angle + i * 2.1,
        math.pi * 0.9,
        false,
        Paint()
          ..color = const Color(0xFF00E5FF).withValues(alpha: 0.75 - i * 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawDrillSparks(Canvas canvas, Offset center) {
    final a = animPhase * math.pi * 16;
    for (int i = 0; i < 6; i++) {
      final ang = a + i * math.pi / 3;
      canvas.drawLine(
        center + Offset(math.cos(ang) * 5, math.sin(ang) * 5),
        center + Offset(math.cos(ang) * 14, math.sin(ang) * 14),
        Paint()
          ..color = const Color(0xFFFFD32A)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant Rigged3DCatPainter oldDelegate) => true;
}
