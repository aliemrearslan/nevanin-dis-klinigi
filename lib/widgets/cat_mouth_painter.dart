import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/cat_patient.dart';
import '../models/dental_models.dart';

/// Kedi görselinin ekrandaki 1:1 karesini hesaplar (ağız büyük ve net görünecek şekilde optimize).
Rect computeCatSpriteRect(Size areaSize) {
  final side = math.min(areaSize.width * 1.06, areaSize.height * 1.02);
  final left = (areaSize.width - side) / 2;
  final top = (areaSize.height - side) / 2;
  return Rect.fromLTWH(left, top, side, side);
}

/// Gerçek Nano Banana 3D kedi görselinin ağzının tam içine hizalanmış
/// 12, 14 veya 16 dişlik doğal kemerli diş konumlarını hesaplar.
List<Rect> computeToothRects(
  Size areaSize,
  int teethPerRow, {
  Rect mouthNormalized = const Rect.fromLTRB(0.32, 0.59, 0.68, 0.82),
}) {
  final sprite = computeCatSpriteRect(areaSize);
  // Ağız genişliğini gerçekçi tam çene doluluğu için hafif genişlet
  final mouth = Rect.fromLTRB(
    sprite.left + sprite.width * (mouthNormalized.left - 0.025),
    sprite.top + sprite.height * (mouthNormalized.top - 0.005),
    sprite.left + sprite.width * (mouthNormalized.right + 0.025),
    sprite.top + sprite.height * (mouthNormalized.bottom + 0.005),
  );

  final rects = <Rect>[];
  final rowWidth = mouth.width * 0.98;
  const spacing = 1.6;
  final toothW = (rowWidth - spacing * (teethPerRow - 1)) / teethPerRow;
  final baseToothH =
      math.min(mouth.height * 0.36, toothW * 1.45).clamp(24.0, 44.0);
  final startX = mouth.center.dx - rowWidth / 2;

  bool isCanineSlot(int slot) =>
      teethPerRow >= 6 && (slot == 1 || slot == teethPerRow - 2);

  // Üst çene dişleri (köpek dişleri doğal olarak biraz daha uzun!)
  for (int i = 0; i < teethPerRow; i++) {
    final norm = teethPerRow == 1 ? 0.0 : (i / (teethPerRow - 1)) * 2 - 1;
    final archDrop = norm * norm * 6.5;
    final h = isCanineSlot(i) ? baseToothH * 1.14 : baseToothH;
    final left = startX + i * (toothW + spacing);
    final top = mouth.top + archDrop;
    rects.add(Rect.fromLTWH(left, top, toothW, h));
  }

  // Alt çene dişleri
  for (int i = 0; i < teethPerRow; i++) {
    final norm = teethPerRow == 1 ? 0.0 : (i / (teethPerRow - 1)) * 2 - 1;
    final archRise = norm * norm * 7.5;
    final h = isCanineSlot(i) ? baseToothH * 1.08 : baseToothH * 0.95;
    final left = startX + i * (toothW + spacing);
    final top = mouth.bottom - h - archRise;
    rects.add(Rect.fromLTWH(left, top, toothW, h));
  }

  return rects;
}

/// Gerçek anatomik 3D diş şekli (Kesici, Sevimli Kedi Köpek Dişi veya Çift Tepeli Azı Dişi) oluşturur.
Path buildAnatomicalToothPath(Rect r,
    {required bool isUpper, required int slot, required int teethPerRow}) {
  final isOuterMolar = slot == 0 || slot == teethPerRow - 1;
  final isCanine = teethPerRow >= 6 && (slot == 1 || slot == teethPerRow - 2);
  final w = r.width;
  final h = r.height;
  final p = Path();

  if (isUpper) {
    // Kök diş etinin içinde başlar, aşağı doğru doğal taç şekliyle iner
    p.moveTo(r.left + w * 0.08, r.top);
    p.lineTo(r.right - w * 0.08, r.top);
    if (isCanine) {
      // Sevimli yuvarlatılmış kedi köpek dişi (hafif sivri taç)
      p.cubicTo(r.right + w * 0.04, r.top + h * 0.42, r.right - w * 0.08,
          r.bottom - h * 0.16, r.center.dx, r.bottom);
      p.cubicTo(r.left + w * 0.08, r.bottom - h * 0.16, r.left - w * 0.04,
          r.top + h * 0.42, r.left + w * 0.08, r.top);
    } else if (isOuterMolar) {
      // Çift tepeli gerçek azı dişi (W/M taç kavisli)
      p.cubicTo(r.right + w * 0.06, r.top + h * 0.48, r.right + w * 0.02,
          r.bottom, r.right - w * 0.24, r.bottom - h * 0.03);
      p.quadraticBezierTo(r.center.dx, r.bottom - h * 0.17, r.left + w * 0.24,
          r.bottom - h * 0.03);
      p.cubicTo(r.left - w * 0.02, r.bottom, r.left - w * 0.06,
          r.top + h * 0.48, r.left + w * 0.08, r.top);
    } else {
      // Gerçek ön kesici diş (hafif daralan taç, doğal kavisli alt kenar)
      p.cubicTo(r.right + w * 0.04, r.top + h * 0.45, r.right - w * 0.02,
          r.bottom - h * 0.04, r.right - w * 0.22, r.bottom);
      p.quadraticBezierTo(
          r.center.dx, r.bottom + h * 0.04, r.left + w * 0.22, r.bottom);
      p.cubicTo(r.left + w * 0.02, r.bottom - h * 0.04, r.left - w * 0.04,
          r.top + h * 0.45, r.left + w * 0.08, r.top);
    }
  } else {
    // Alt çene dişleri (kök altta diş etinde, taç yukarı bakar)
    p.moveTo(r.left + w * 0.08, r.bottom);
    p.lineTo(r.right - w * 0.08, r.bottom);
    if (isCanine) {
      p.cubicTo(r.right + w * 0.04, r.bottom - h * 0.42, r.right - w * 0.08,
          r.top + h * 0.16, r.center.dx, r.top);
      p.cubicTo(r.left + w * 0.08, r.top + h * 0.16, r.left - w * 0.04,
          r.bottom - h * 0.42, r.left + w * 0.08, r.bottom);
    } else if (isOuterMolar) {
      p.cubicTo(r.right + w * 0.06, r.bottom - h * 0.48, r.right + w * 0.02,
          r.top, r.right - w * 0.24, r.top + h * 0.03);
      p.quadraticBezierTo(
          r.center.dx, r.top + h * 0.17, r.left + w * 0.24, r.top + h * 0.03);
      p.cubicTo(r.left - w * 0.02, r.top, r.left - w * 0.06,
          r.bottom - h * 0.48, r.left + w * 0.08, r.bottom);
    } else {
      p.cubicTo(r.right + w * 0.04, r.bottom - h * 0.45, r.right - w * 0.02,
          r.top + h * 0.04, r.right - w * 0.22, r.top);
      p.quadraticBezierTo(
          r.center.dx, r.top - h * 0.04, r.left + w * 0.22, r.top);
      p.cubicTo(r.left + w * 0.02, r.top + h * 0.04, r.left - w * 0.04,
          r.bottom - h * 0.45, r.left + w * 0.08, r.bottom);
    }
  }
  p.close();
  return p;
}

/// Çürük deliği için gerçekçi düzensiz pürüzlü krater şekli
Path buildCavityPath(Offset c, double rx, double ry, int seed) {
  final p = Path();
  const pts = 10;
  for (int i = 0; i < pts; i++) {
    final a = (i / pts) * math.pi * 2;
    final jitter = 0.78 + 0.34 * math.sin(i * 2.7 + seed * 1.9);
    final x = c.dx + math.cos(a) * rx * jitter;
    final y = c.dy + math.sin(a) * ry * jitter;
    if (i == 0) {
      p.moveTo(x, y);
    } else {
      p.lineTo(x, y);
    }
  }
  p.close();
  return p;
}

/// Cımbızla çıkarılınca havada dönerek uçan yemek artığı animasyonu için veri modeli
class FlyingDebrisEffect {
  final DebrisType type;
  final Offset start;
  final Offset velocity;
  final DateTime createdAt;

  FlyingDebrisEffect({
    required this.type,
    required this.start,
    required this.velocity,
    required this.createdAt,
  });
}

/// Gerçek anatomik 3D dişler, pembe diş eti yakaları, yüksek kontrastlı belirgin çürükler,
/// pürüzlü sarı-kahverengi tartar lekeleri, canlı mikroplar, parlak renkli dolgular,
/// sıralı diş telleri ve uçan artık efektlerini çizer.
class CatMouthPainter extends CustomPainter {
  final CatPatient cat;
  final List<ToothState> teeth;
  final int teethPerRow;
  final CatMood mood;
  final TreatmentPhase phase;
  final DentalTool? activeTool;
  final Offset? pointerPos;
  final double animPhase;
  final int? nextBracketOrder;
  final double germSpeed;
  final bool isRainbowBrush;
  final bool isGoldBrush;
  final bool showBracketGuides;
  final List<FlyingDebrisEffect> flyingDebris;

  CatMouthPainter({
    required this.cat,
    required this.teeth,
    required this.teethPerRow,
    required this.mood,
    required this.phase,
    required this.activeTool,
    required this.pointerPos,
    required this.animPhase,
    required this.nextBracketOrder,
    required this.germSpeed,
    required this.isRainbowBrush,
    required this.isGoldBrush,
    this.showBracketGuides = false,
    this.flyingDebris = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final toothRects = computeToothRects(
      size,
      teethPerRow,
      mouthNormalized: cat.mouthNormalizedRect,
    );

    // 1. Her anatomik 3D dişi çiz
    for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
      _drawAnatomical3DTooth(canvas, toothRects[i], teeth[i]);
    }

    // 2. Diş köklerini saran pembe etsi diş eti yakaları (dişlerin gerçekten etten çıktığı hissi!)
    _drawGumCollars(canvas, toothRects);

    // 3. Sıralı Ortodontik Diş Teli & 3D Şekilli Braketler
    _drawOrthodonticWiresAndBrackets(canvas, toothRects);

    // 4. Havada dönerek uçan yemek artıkları!
    _drawFlyingDebris(canvas);

    // 5. Mutlu kedi parıltıları
    if (mood == CatMood.happy || mood == CatMood.sparkle) {
      _drawMoodSparkles(canvas, computeCatSpriteRect(size));
    }

    // 6. Aktif Alet Özel Efektleri (Röntgen, UV Lazer, Su Hüzmesi, Vakum Girdabı)
    if (activeTool == DentalTool.xrayScanner && pointerPos != null) {
      _drawXrayLens(canvas, pointerPos!, toothRects);
    }
    if (activeTool == DentalTool.uvLight && pointerPos != null) {
      _drawUvLaserBeam(canvas, pointerPos!);
    }
    if (activeTool == DentalTool.waterSprayer && pointerPos != null) {
      _drawWaterJet(canvas, pointerPos!);
    }
    if (activeTool == DentalTool.germVacuum && pointerPos != null) {
      _drawVacuumVortex(canvas, pointerPos!);
    }
  }

  void _drawGumCollars(Canvas canvas, List<Rect> toothRects) {
    for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
      final t = teeth[i];
      final r = toothRects[i];
      final collarRect = t.isUpper
          ? Rect.fromLTWH(r.left - 1.5, r.top - 5, r.width + 3, 9.5)
          : Rect.fromLTWH(r.left - 1.5, r.bottom - 4.5, r.width + 3, 9.5);
      final gumPaint = Paint()
        ..shader = LinearGradient(
          begin: t.isUpper ? Alignment.topCenter : Alignment.bottomCenter,
          end: t.isUpper ? Alignment.bottomCenter : Alignment.topCenter,
          colors: const [Color(0xFFE06C88), Color(0xFFFF9DB2)],
        ).createShader(collarRect);

      canvas.drawArc(
        collarRect,
        t.isUpper ? 0 : math.pi,
        math.pi,
        true,
        gumPaint,
      );
    }
  }

  void _drawAnatomical3DTooth(Canvas canvas, Rect rect, ToothState tooth) {
    final toothPath = buildAnatomicalToothPath(
      rect,
      isUpper: tooth.isUpper,
      slot: tooth.archSlot,
      teethPerRow: teethPerRow,
    );

    // 1. Derin ağız içi düşme gölgesi
    canvas.drawPath(
      toothPath.shift(Offset(0, tooth.isUpper ? 3.2 : -2.4)),
      Paint()..color = const Color(0xFF2B0511).withValues(alpha: 0.50),
    );

    // 2. 3D Porselen Emaye Gölgelendirme (yatay silindirik + dikey kök geçişi!)
    final ivoryLight = Color.lerp(const Color(0xFFFFFFFF),
        const Color(0xFFF2D06B), tooth.plaqueLevel * 0.85)!;
    final ivoryMid = Color.lerp(const Color(0xFFF6F9FF),
        const Color(0xFFE0AE3A), tooth.plaqueLevel * 0.88)!;
    final ivoryEdge = Color.lerp(const Color(0xFFD6E0F0),
        const Color(0xFFB57C18), tooth.plaqueLevel * 0.90)!;

    canvas.drawPath(
      toothPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [ivoryEdge, ivoryLight, ivoryMid, ivoryEdge],
          stops: const [0.0, 0.30, 0.72, 1.0],
        ).createShader(rect),
    );

    // Diş içi kırpma (lekeler, tartar, çürük ve dolgu dışarı taşmadan gerçekçi otursun!)
    canvas.save();
    canvas.clipPath(toothPath);

    // Diş eti tarafı sıcak pembe gölge geçişi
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
            const Color(0xFFE68EA2).withValues(alpha: 0.42),
            Colors.transparent
          ],
        ).createShader(rootShadowRect),
    );

    // 3. ÇOK BELİRGİN PÜRÜZLÜ SARI-KAHVERENGİ TARTAR & LEKELER!
    if (tooth.plaqueLevel > 0.05) {
      final alpha = (tooth.plaqueLevel * 0.95).clamp(0.0, 0.95);
      // Diş eti çizgisinde kalın pürüzlü tartar birikintisi
      final tartarY =
          tooth.isUpper ? rect.top + 1 : rect.bottom - rect.height * 0.58;
      final tartarRect = Rect.fromLTWH(
          rect.left - 1, tartarY, rect.width + 2, rect.height * 0.56);
      canvas.drawRRect(
        RRect.fromRectAndRadius(tartarRect, const Radius.circular(6)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFD99B16).withValues(alpha: alpha),
              const Color(0xFF9E6B0B).withValues(alpha: alpha),
              const Color(0xFF6E4706).withValues(alpha: alpha * 0.9),
            ],
          ).createShader(tartarRect),
      );
      // Koyu kahverengi belirgin plak lekeleri ve taş kabarcıkları
      final stainDark = Paint()
        ..color = const Color(0xFF6B4207).withValues(alpha: alpha * 0.78);
      final stainMustard = Paint()
        ..color = const Color(0xFFF3C63B).withValues(alpha: alpha * 0.85);
      canvas.drawOval(
          Rect.fromCenter(
              center: rect.center + Offset(-rect.width * 0.16, 0),
              width: rect.width * 0.42,
              height: rect.height * 0.28),
          stainDark);
      canvas.drawOval(
          Rect.fromCenter(
              center: rect.center +
                  Offset(rect.width * 0.18, tooth.isUpper ? -4 : 4),
              width: rect.width * 0.36,
              height: rect.height * 0.24),
          stainMustard);
      canvas.drawCircle(rect.center + Offset(0, tooth.isUpper ? 5 : -5),
          rect.width * 0.14, stainDark);
    }

    // 4. Parlak 3D Emaye Işık Şeridi (temizse çok parlak cam gibi!)
    if (tooth.plaqueLevel < 0.35) {
      final shinePath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
                rect.left + rect.width * 0.16,
                rect.top + rect.height * 0.18,
                rect.width * 0.20,
                rect.height * 0.50),
            const Radius.circular(4),
          ),
        );
      canvas.drawPath(
          shinePath, Paint()..color = Colors.white.withValues(alpha: 0.82));
    }

    // 5. ÇOK BELİRGİN ÇÜRÜK KRATERİ veya 3D PARLAK RENKLİ DOLGU!
    if (tooth.hasCavity) {
      final holeCenter = rect.center + Offset(0, tooth.isUpper ? 2 : -2);
      final rx = rect.width * 0.32;
      final ry = rect.height * 0.26;
      final cavPath = buildCavityPath(holeCenter, rx, ry, tooth.index);

      if (tooth.appliedFilling == null) {
        // Çürük çevresi çatlak kahverengi çürümüş emaye halkası
        canvas.drawPath(
          buildCavityPath(holeCenter, rx * 1.24, ry * 1.24, tooth.index),
          Paint()..color = const Color(0xFF6D4C41).withValues(alpha: 0.88),
        );
        // Derin koyu siyah-kahve çürük deliği!
        canvas.drawPath(
          cavPath,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.2, -0.2),
              colors: [Color(0xFF0D0604), Color(0xFF2E150B), Color(0xFF4E2615)],
            ).createShader(Rect.fromCenter(
                center: holeCenter, width: rx * 2, height: ry * 2)),
        );
        // Çürük kenar vurgusu
        canvas.drawPath(
          cavPath,
          Paint()
            ..color = const Color(0xFF3E2723)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      } else {
        // DOLGU YAPILDI! Tüm krateri dolduran kabarık parlak 3D renkli dolgu!
        final fill = tooth.appliedFilling!;
        final fillRect = Rect.fromCenter(
            center: holeCenter, width: rx * 2.3, height: ry * 2.3);
        final fillPaint = Paint();
        if (fill.isRainbow) {
          fillPaint.shader = const SweepGradient(
            colors: [
              Color(0xFFFF5E99),
              Color(0xFFFFD32A),
              Color(0xFF2ED573),
              Color(0xFF45AAF2),
              Color(0xFFA55EEA),
              Color(0xFFFF5E99),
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
            center: const Alignment(-0.35, -0.35),
            colors: [
              Color.lerp(fill.primaryColor, Colors.white, 0.38)!,
              fill.primaryColor,
              Color.lerp(fill.primaryColor, Colors.black, 0.24)!,
            ],
          ).createShader(fillRect);
        }
        final domePath =
            buildCavityPath(holeCenter, rx * 1.15, ry * 1.15, tooth.index);
        canvas.drawPath(domePath, fillPaint);
        canvas.drawPath(
          domePath,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );

        // Sertleştirilmiş (UV) parlak elmas yansıma veya bekleyen UV halkası
        if (tooth.uvCureProgress >= 1.0) {
          canvas.drawOval(
            Rect.fromCenter(
                center: holeCenter + Offset(-rx * 0.30, -ry * 0.30),
                width: rx * 0.55,
                height: ry * 0.32),
            Paint()..color = Colors.white.withValues(alpha: 0.95),
          );
        } else {
          canvas.drawArc(
            Rect.fromCenter(
                center: holeCenter, width: rx * 2.5, height: ry * 2.5),
            -math.pi / 2,
            math.pi * 2 * math.max(0.16, tooth.uvCureProgress),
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

    // 6. Sıkılmış Diş Macunu Şeridi
    if (tooth.hasToothpaste && tooth.brushProgress < 0.88) {
      final opacity = (1.0 - tooth.brushProgress).clamp(0.32, 0.96);
      final path = Path()
        ..moveTo(rect.left + 3, rect.center.dy)
        ..quadraticBezierTo(rect.center.dx - 2, rect.center.dy - 6,
            rect.center.dx, rect.center.dy)
        ..quadraticBezierTo(rect.center.dx + 2, rect.center.dy + 6,
            rect.right - 3, rect.center.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = tooth.pasteColor.withValues(alpha: opacity)
          ..strokeWidth = 6.2
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: opacity * 0.6)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }

    canvas.restore(); // Diş içi kırpmayı kapat

    // 7. İnce dış emaye çizgisi
    canvas.drawPath(
      toothPath,
      Paint()
        ..color = tooth.isSparklingClean
            ? const Color(0xFF74B9FF)
            : const Color(0xFFB5A8B8).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = tooth.isSparklingClean ? 1.7 : 1.15,
    );

    // 8. Tedavi edilmemiş çürükten yükselen hafif çizgi film "sızı/koku" dalgası (dikkat çekici!)
    if (tooth.needsFilling) {
      final waveShift = math.sin(animPhase * math.pi * 4 + tooth.index) * 2.0;
      final stinkPaint = Paint()
        ..color = const Color(0xFF8D6E63).withValues(alpha: 0.60)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      final base = rect.center +
          Offset(0, tooth.isUpper ? rect.height * 0.35 : -rect.height * 0.35);
      final dir = tooth.isUpper ? 1.0 : -1.0;
      final stink = Path()
        ..moveTo(base.dx - 2, base.dy)
        ..quadraticBezierTo(base.dx + waveShift, base.dy + dir * 4, base.dx - 1,
            base.dy + dir * 8);
      canvas.drawPath(stink, stinkPaint);
    }

    // 9. Dişin üstünde çıkıntılı duran ÇOK BELİRGİN Yemek Artığı (Cımbızla alınır!)
    if (tooth.debris != DebrisType.none) {
      _draw3DDebris(canvas, rect.center, tooth.debris, scale: 1.15);
    }

    // 10. Hareketli Yaramaz 3D Mikroplar
    if (tooth.germCount > 0) {
      _draw3DGerms(canvas, rect, tooth.germCount, tooth.index);
    }

    // 11. Pofuduk Kabarcıklı Fırça Köpükleri (dişin dışına da hafif taşar!)
    if (tooth.foamLevel > 0.05) {
      _draw3DFoam(canvas, rect, tooth.foamLevel, tooth.index);
    }

    // 12. Parlak porselen yıldız pırıltısı
    if (tooth.isSparklingClean &&
        ((animPhase * 6 + tooth.index * 0.7) % 3.0) < 0.7) {
      final sp = Offset(
          rect.right - 4, tooth.isUpper ? rect.bottom - 6 : rect.top + 6);
      _drawTinyGlint(canvas, sp, 5.5);
    }

    // 13. Diş Sticker'ı
    if (tooth.sticker != ToothSticker.none) {
      _drawSticker(canvas, rect, tooth.sticker);
    }
  }

  void _drawFlyingDebris(Canvas canvas) {
    final now = DateTime.now();
    for (final item in flyingDebris) {
      final sec = now.difference(item.createdAt).inMilliseconds / 1000.0;
      if (sec < 0 || sec > 0.75) continue;
      final pos = Offset(
        item.start.dx + item.velocity.dx * sec,
        item.start.dy + item.velocity.dy * sec + 420 * sec * sec,
      );
      final alpha = (1.0 - sec / 0.75).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(sec * 9.0);
      canvas.scale(1.0 + sec * 0.4, 1.0 + sec * 0.4);
      _draw3DDebris(canvas, Offset.zero, item.type, scale: 1.2, opacity: alpha);
      canvas.restore();
    }
  }

  void _draw3DDebris(Canvas canvas, Offset c, DebrisType debris,
      {double scale = 1.0, double opacity = 1.0}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(scale, scale);

    switch (debris) {
      case DebrisType.spinach:
        final leaf = Path()
          ..moveTo(-11, 5)
          ..quadraticBezierTo(-3, -13, 12, -5)
          ..quadraticBezierTo(5, 11, -11, 5);
        canvas.drawPath(leaf.shift(const Offset(0, 2)),
            Paint()..color = Colors.black.withValues(alpha: 0.32 * opacity));
        canvas.drawPath(
          leaf,
          Paint()
            ..shader = LinearGradient(
              colors: [
                const Color(0xFF2ECC71).withValues(alpha: opacity),
                const Color(0xFF145A32).withValues(alpha: opacity)
              ],
            ).createShader(const Rect.fromLTWH(-12, -12, 24, 24)),
        );
        canvas.drawLine(
          const Offset(-6, 2),
          const Offset(7, -3),
          Paint()
            ..color = const Color(0xFFA9DFBF).withValues(alpha: opacity)
            ..strokeWidth = 1.4,
        );
        break;
      case DebrisType.fishbone:
        final shadow = Paint()
          ..color = Colors.black.withValues(alpha: 0.45 * opacity)
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round;
        final bone = Paint()
          ..color = const Color(0xFFFFFDF8).withValues(alpha: opacity)
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(-11, -5), const Offset(11, 6), shadow);
        canvas.drawLine(const Offset(-11, -5), const Offset(11, 6), bone);
        canvas.drawLine(const Offset(-4, -8), const Offset(-4, 5), bone);
        canvas.drawLine(const Offset(2, -6), const Offset(2, 7), bone);
        canvas.drawLine(const Offset(7, -3), const Offset(7, 8), bone);
        break;
      case DebrisType.candyPiece:
        const candyRect = Rect.fromLTWH(-7.5, -5.5, 15, 11);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              candyRect.shift(const Offset(0, 2)), const Radius.circular(4)),
          Paint()..color = Colors.black.withValues(alpha: 0.32 * opacity),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(candyRect, const Radius.circular(4)),
          Paint()
            ..shader = LinearGradient(
              colors: [
                const Color(0xFFFF4D8D).withValues(alpha: opacity),
                const Color(0xFFC2185B).withValues(alpha: opacity)
              ],
            ).createShader(candyRect),
        );
        canvas.drawLine(
          const Offset(-4, -5),
          const Offset(2, 5),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.75 * opacity)
            ..strokeWidth = 2.2,
        );
        break;
      case DebrisType.none:
        break;
    }

    canvas.restore();
  }

  void _draw3DGerms(Canvas canvas, Rect rect, int count, int seed) {
    final speed = math.max(1.0, germSpeed);
    for (int g = 0; g < count; g++) {
      final t = (animPhase * math.pi * 2 * speed) + seed * 1.4 + g * 2.2;
      final dx = math.cos(t) * (rect.width * 0.22);
      final dy = math.sin(t * 1.4) * (rect.height * 0.18);
      final pos = rect.center + Offset(dx, dy);
      final wobble = 1.0 + 0.14 * math.sin(t * 3);
      final c1 = g.isEven ? const Color(0xFF7BED9F) : const Color(0xFFC59BFF);
      final c2 = g.isEven ? const Color(0xFF1E8449) : const Color(0xFF6C3483);

      for (int k = 0; k < 6; k++) {
        final a = k * math.pi / 3 + animPhase * 3;
        final tip = pos + Offset(math.cos(a) * 10, math.sin(a) * 10);
        canvas.drawLine(
          pos,
          tip,
          Paint()
            ..color = c2
            ..strokeWidth = 2.1
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(tip, 1.9, Paint()..color = c1);
      }

      final r = 7.6 * wobble;
      canvas.drawCircle(
        pos,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.35),
            colors: [c1, c2],
          ).createShader(Rect.fromCircle(center: pos, radius: r)),
      );
      canvas.drawCircle(
          pos + const Offset(-2.5, -1.2), 2.3, Paint()..color = Colors.white);
      canvas.drawCircle(
          pos + const Offset(2.5, -1.2), 2.3, Paint()..color = Colors.white);
      canvas.drawCircle(
          pos + const Offset(-2.2, -1.0), 1.15, Paint()..color = Colors.black);
      canvas.drawCircle(
          pos + const Offset(2.7, -1.0), 1.15, Paint()..color = Colors.black);
      canvas.drawArc(
        Rect.fromCenter(
            center: pos + const Offset(0, 2.4), width: 4.8, height: 3.2),
        0,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFF2D142C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
  }

  void _draw3DFoam(Canvas canvas, Rect rect, double foamLevel, int seed) {
    final bubbleCount = (foamLevel * 8).ceil().clamp(1, 8);
    const rainbowPalette = [
      Color(0xFFFFD6E8),
      Color(0xFFD6F4FF),
      Color(0xFFFFF5C0),
      Color(0xFFD9FFEA),
    ];

    for (int b = 0; b < bubbleCount; b++) {
      final bx =
          rect.left + 2 + (rect.width - 4) * ((b * 0.37 + seed * 0.21) % 1.0);
      final by = rect.top + 3 + (rect.height - 6) * ((b + 0.5) / bubbleCount);
      final r = (4.5 + (b % 3) * 2.1) * (0.65 + foamLevel * 0.48);
      final tint = isRainbowBrush
          ? rainbowPalette[(b + seed) % rainbowPalette.length]
          : isGoldBrush
              ? const Color(0xFFFFF6CC)
              : Colors.white;
      final center = Offset(bx, by);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.35),
            colors: [
              Colors.white.withValues(alpha: 0.96),
              tint.withValues(alpha: 0.78)
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = const Color(0xFF74B9FF).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  void _drawOrthodonticWiresAndBrackets(Canvas canvas, List<Rect> toothRects) {
    for (final isUpperRow in [true, false]) {
      final placedCenters = <Offset>[];
      Color wireColor = const Color(0xFFDCE4EC);
      bool rainbowWire = false;

      for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
        final t = teeth[i];
        if (t.isUpper == isUpperRow && t.hasBracket) {
          placedCenters.add(toothRects[i].center);
          if (t.appliedBracket != null) {
            wireColor = t.appliedBracket!.wireColor;
            rainbowWire = t.appliedBracket!.isRainbow;
          }
        }
      }

      if (placedCenters.length >= 2) {
        final wirePath = Path()
          ..moveTo(placedCenters.first.dx, placedCenters.first.dy);
        for (int k = 1; k < placedCenters.length; k++) {
          wirePath.lineTo(placedCenters[k].dx, placedCenters[k].dy);
        }
        canvas.drawPath(
          wirePath.shift(const Offset(0, 1.4)),
          Paint()
            ..color = Colors.black26
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round,
        );
        final wirePaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;

        if (rainbowWire) {
          wirePaint.shader = const LinearGradient(
            colors: [
              Color(0xFFFF5E99),
              Color(0xFFFFD32A),
              Color(0xFF2ED573),
              Color(0xFF45AAF2),
              Color(0xFFA55EEA)
            ],
          ).createShader(
              Rect.fromPoints(placedCenters.first, placedCenters.last));
        } else {
          wirePaint.color = wireColor;
        }
        canvas.drawPath(wirePath, wirePaint);
      }
    }

    for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
      final t = teeth[i];
      final rect = toothRects[i];

      if (t.hasBracket && t.appliedBracket != null) {
        _drawBracketShape(
            canvas, rect.center, t.appliedBracket!, t.bracketOrder);
      } else if (showBracketGuides && t.needsBracket) {
        final isNext = t.bracketOrder == nextBracketOrder;
        final pulse =
            isNext ? (1.0 + 0.14 * math.sin(animPhase * math.pi * 6)) : 1.0;
        final badgeRadius = (isNext ? 9.8 : 7.2) * pulse;

        canvas.drawCircle(
          rect.center,
          badgeRadius,
          Paint()
            ..color = isNext
                ? const Color(0xFFFF5E99)
                : const Color(0xFF8C52FF).withValues(alpha: 0.55),
        );
        canvas.drawCircle(
          rect.center,
          badgeRadius,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = isNext ? 2.0 : 1.2,
        );

        final tp = TextPainter(
          text: TextSpan(
            text: '${t.bracketOrder}',
            style: TextStyle(
              color: Colors.white,
              fontSize: isNext ? 10.5 : 8.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, rect.center - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  void _drawBracketShape(
      Canvas canvas, Offset center, BracketOption opt, int order) {
    const rainbowPalette = [
      Color(0xFFFF5E99),
      Color(0xFFFF9F43),
      Color(0xFFFFD32A),
      Color(0xFF2ED573),
      Color(0xFF45AAF2),
      Color(0xFFA55EEA),
    ];
    final bandColor = opt.isRainbow
        ? rainbowPalette[(order - 1) % rainbowPalette.length]
        : opt.bandColor;

    final baseRect = Rect.fromCenter(center: center, width: 12.0, height: 10.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          baseRect.shift(const Offset(0, 1.2)), const Radius.circular(2.6)),
      Paint()..color = Colors.black26,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(baseRect, const Radius.circular(2.6)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFB2BEC3)],
        ).createShader(baseRect),
    );

    final fill = Paint()..color = bandColor;

    switch (opt.style) {
      case BracketStyle.classic:
      case BracketStyle.rainbow:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: 9.2, height: 7.8),
            const Radius.circular(2.2),
          ),
          fill,
        );
        canvas.drawCircle(center + const Offset(-1.2, -1.2), 1.8,
            Paint()..color = Colors.white.withValues(alpha: 0.85));
        break;
      case BracketStyle.star:
        _drawStar(canvas, center, 7.8, 3.6, fill);
        break;
      case BracketStyle.heart:
        const s = 4.9;
        final heart = Path()
          ..moveTo(center.dx, center.dy + s)
          ..cubicTo(
              center.dx - s * 1.7,
              center.dy - s * 0.2,
              center.dx - s * 0.9,
              center.dy - s * 1.5,
              center.dx,
              center.dy - s * 0.4)
          ..cubicTo(
              center.dx + s * 0.9,
              center.dy - s * 1.5,
              center.dx + s * 1.7,
              center.dy - s * 0.2,
              center.dx,
              center.dy + s);
        canvas.drawPath(heart, fill);
        break;
      case BracketStyle.crown:
        final crown = Path()
          ..moveTo(center.dx - 5.8, center.dy + 4.0)
          ..lineTo(center.dx - 6.8, center.dy - 3.0)
          ..lineTo(center.dx - 2.4, center.dy)
          ..lineTo(center.dx, center.dy - 5.8)
          ..lineTo(center.dx + 2.4, center.dy)
          ..lineTo(center.dx + 6.8, center.dy - 3.0)
          ..lineTo(center.dx + 5.8, center.dy + 4.0)
          ..close();
        canvas.drawPath(crown, fill);
        break;
      case BracketStyle.snowflake:
        final sp = Paint()
          ..color = bandColor
          ..strokeWidth = 1.9
          ..strokeCap = StrokeCap.round;
        for (int a = 0; a < 3; a++) {
          final rad = a * math.pi / 3;
          canvas.drawLine(
            center - Offset(math.cos(rad) * 6.5, math.sin(rad) * 6.5),
            center + Offset(math.cos(rad) * 6.5, math.sin(rad) * 6.5),
            sp,
          );
        }
        canvas.drawCircle(center, 2.0, Paint()..color = Colors.white);
        break;
    }
  }

  void _drawStar(
      Canvas canvas, Offset center, double outerR, double innerR, Paint paint) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final p = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawTinyGlint(Canvas canvas, Offset center, double r) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final rad = i.isEven ? r : r * 0.28;
      final a = i * math.pi / 4;
      final p = center + Offset(math.cos(a) * rad, math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  void _drawSticker(Canvas canvas, Rect rect, ToothSticker sticker) {
    final pos = Offset(rect.right - 5, rect.top + 6);
    switch (sticker) {
      case ToothSticker.diamond:
        final d = Path()
          ..moveTo(pos.dx, pos.dy - 5)
          ..lineTo(pos.dx + 4.5, pos.dy)
          ..lineTo(pos.dx, pos.dy + 5)
          ..lineTo(pos.dx - 4.5, pos.dy)
          ..close();
        canvas.drawPath(d, Paint()..color = const Color(0xFF00D2D3));
        canvas.drawPath(
            d,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0);
        break;
      case ToothSticker.star:
        _drawStar(
            canvas, pos, 5.5, 2.5, Paint()..color = const Color(0xFFFFD32A));
        break;
      case ToothSticker.heart:
        canvas.drawCircle(pos, 4.2, Paint()..color = const Color(0xFFFF4757));
        break;
      case ToothSticker.paw:
        canvas.drawCircle(pos + const Offset(0, 1.3), 3.0,
            Paint()..color = const Color(0xFFFF5E99));
        canvas.drawCircle(pos + const Offset(-2.6, -1.8), 1.3,
            Paint()..color = const Color(0xFFFF5E99));
        canvas.drawCircle(pos + const Offset(0, -2.6), 1.3,
            Paint()..color = const Color(0xFFFF5E99));
        canvas.drawCircle(pos + const Offset(2.6, -1.8), 1.3,
            Paint()..color = const Color(0xFFFF5E99));
        break;
      case ToothSticker.crown:
        canvas.drawCircle(pos, 4.2, Paint()..color = const Color(0xFFFFB142));
        break;
      case ToothSticker.none:
        break;
    }
  }

  void _drawMoodSparkles(Canvas canvas, Rect spriteRect) {
    final p1 = Offset(spriteRect.left + spriteRect.width * 0.18,
        spriteRect.top + spriteRect.height * 0.36);
    final p2 = Offset(spriteRect.right - spriteRect.width * 0.18,
        spriteRect.top + spriteRect.height * 0.36);
    final scale = 0.8 + 0.35 * math.sin(animPhase * math.pi * 6);
    _drawTinyGlint(canvas, p1, 10 * scale);
    _drawTinyGlint(canvas, p2, 10 * scale);
  }

  void _drawXrayLens(Canvas canvas, Offset center, List<Rect> toothRects) {
    const lensRadius = 66.0;
    canvas.save();
    canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: center, radius: lensRadius)));

    canvas.drawCircle(center, lensRadius,
        Paint()..color = const Color(0xFF071B33).withValues(alpha: 0.90));

    final gridPaint = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.22)
      ..strokeWidth = 1;
    for (double x = center.dx - lensRadius;
        x <= center.dx + lensRadius;
        x += 14) {
      canvas.drawLine(Offset(x, center.dy - lensRadius),
          Offset(x, center.dy + lensRadius), gridPaint);
    }
    for (double y = center.dy - lensRadius;
        y <= center.dy + lensRadius;
        y += 14) {
      canvas.drawLine(Offset(center.dx - lensRadius, y),
          Offset(center.dx + lensRadius, y), gridPaint);
    }

    final scanY =
        center.dy - lensRadius + ((animPhase * 2) % 1.0) * lensRadius * 2;
    canvas.drawLine(
      Offset(center.dx - lensRadius, scanY),
      Offset(center.dx + lensRadius, scanY),
      Paint()
        ..color = const Color(0xFF00E5FF).withValues(alpha: 0.68)
        ..strokeWidth = 2.6,
    );

    for (int i = 0; i < teeth.length && i < toothRects.length; i++) {
      final r = toothRects[i];
      canvas.drawPath(
        buildAnatomicalToothPath(r,
            isUpper: teeth[i].isUpper,
            slot: teeth[i].archSlot,
            teethPerRow: teethPerRow),
        Paint()
          ..color = const Color(0xFF74B9FF).withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      if (teeth[i].hasHiddenCavity || teeth[i].hasCavity) {
        canvas.drawCircle(r.center, 9.5,
            Paint()..color = const Color(0xFFFF4757).withValues(alpha: 0.95));
        canvas.drawCircle(
          r.center,
          13.5,
          Paint()
            ..color = const Color(0xFFFFD32A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
    }

    canvas.restore();
    canvas.drawCircle(
      center,
      lensRadius,
      Paint()
        ..color = const Color(0xFF00E5FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0,
    );
  }

  void _drawUvLaserBeam(Canvas canvas, Offset center) {
    final cone = Path()
      ..moveTo(center.dx + 22, center.dy + 22)
      ..lineTo(center.dx - 24, center.dy - 14)
      ..lineTo(center.dx - 14, center.dy - 24)
      ..close();
    canvas.drawPath(
        cone, Paint()..color = const Color(0xFF00E5FF).withValues(alpha: 0.35));
    canvas.drawCircle(
      center,
      36,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.85),
            const Color(0xFF8C52FF).withValues(alpha: 0.58),
            const Color(0xFF00E5FF).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 36)),
    );
  }

  void _drawWaterJet(Canvas canvas, Offset target) {
    final start = target + const Offset(24, 22);
    for (int i = -1; i <= 1; i++) {
      final ctrl = Offset(
          (start.dx + target.dx) / 2 + i * 7, (start.dy + target.dy) / 2 - 10);
      final p = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(
            ctrl.dx, ctrl.dy, target.dx + i * 6, target.dy + i * 4);
      canvas.drawPath(
        p,
        Paint()
          ..color = const Color(0xFF45AAF2).withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawVacuumVortex(Canvas canvas, Offset center) {
    final angle = animPhase * math.pi * 8;
    for (int i = 0; i < 3; i++) {
      final r = 12.0 + i * 7.0;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        angle + i * 2.1,
        math.pi * 0.9,
        false,
        Paint()
          ..color = const Color(0xFF00E5FF).withValues(alpha: 0.7 - i * 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CatMouthPainter oldDelegate) => true;
}
