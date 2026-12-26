import 'package:flutter/material.dart';

/// Klinik tedavisinin sırayla ilerleyen ana aşamaları
enum TreatmentPhase {
  xray, // 1. Canlı Röntgen taraması (Level 3+ gizli çürük & hasta kök bul)
  cleaning, // 2. Cımbız, tartar temizleyici, mikrop vakumu, diş eti jeli
  extraction, // 3. Sallanan çürük diş çekme + yeni implant diş takma (Level 5+)
  filling, // 4. Matkap + Renkli dolgu + UV ışığı + kırık diş onarımı (Level 2+)
  brushing, // 5. Macun sıkma -> Fırçalama -> Su ile yıkama (+ ferahlık spreyi)
  braces, // 6. Çarpık diş düzeltme + sıralı tel takma + sticker süsleme (Level 6+)
  complete, // 7. Tedavi tamamlandı!
}

/// Oyuncunun kullanabileceği 3D dişçi aletleri
enum DentalTool {
  xrayScanner, // Canlı Röntgen tarayıcı
  tweezers, // Cımbız (yemek artığı/kılçık)
  scaler, // Tartar temizleyici (sarı-kahverengi plak/kir)
  germVacuum, // Mikrop vakumu (hareketli mikroplar)
  gumGel, // Diş eti yatıştırıcı jel (kızarmış diş etini iyileştirir)
  toothExtractor, // Diş çekme pensesi (sallanan çürük dişi çıkarır)
  implantPlacer, // Yeni 3D diş / altın implant yerleştirici
  drill, // 3D Diş matkabı / mikromotor (çürüğü oyup temizleme)
  fillingApplicator, // 3D Dolgu malası (renkli dolgu macunu uygulama)
  uvLight, // UV dolgu sertleştirme ışığı
  repairGel, // Kırık diş onarım jeli
  toothpaste, // Diş macunu tüpü
  toothbrush, // Diş fırçası
  waterSprayer, // Su püskürtücü (yıkama)
  breathSpray, // Naneli ağız ferahlık spreyi
  bracePlacer, // Diş teli braket yerleştirici & çarpık diş hizalayıcı
  stickerPlacer, // Diş sticker süsleyici & kedi giydirme
}

/// Dişin üzerinde bulunan yemek artığı tipi
enum DebrisType { none, fishbone, spinach, candyPiece }

/// Braket şekilleri
enum BracketStyle {
  classic,
  star,
  heart,
  rainbow,
  crown,
  snowflake,
}

/// Diş sticker türleri
enum ToothSticker {
  none,
  diamond,
  star,
  heart,
  paw,
  crown,
}

/// Dolgu renk seçeneği
class FillingOption {
  final String id;
  final String name;
  final Color primaryColor;
  final Color? secondaryColor; // Gradyan / gökkuşağı dolgular için
  final bool isRainbow;
  final bool isGlitter;
  final bool isPremium;

  const FillingOption({
    required this.id,
    required this.name,
    required this.primaryColor,
    this.secondaryColor,
    this.isRainbow = false,
    this.isGlitter = false,
    this.isPremium = false,
  });
}

/// Diş teli braket seti seçeneği
class BracketOption {
  final String id;
  final String name;
  final BracketStyle style;
  final Color bandColor;
  final Color wireColor;
  final bool isRainbow;
  final bool isPremium;

  const BracketOption({
    required this.id,
    required this.name,
    required this.style,
    required this.bandColor,
    required this.wireColor,
    this.isRainbow = false,
    this.isPremium = false,
  });
}

/// Kedinin canlı ruh hali / yüz ifadesi
enum CatMood {
  nervous, // Başlangıçta çekingen
  curious, // Alet yaklaştığında meraklı (göz takibi)
  wince, // Matkap/tartar çalışırken hafifçe göz kısma
  tickled, // Fırçalanırken / vakumlanırken gıdıklanma
  oops, // Yanlış alet seçildiğinde irkilme
  happy, // Bir diş iyileştiğinde mutlu gülüş
  sparkle, // Tedavi bitince yıldızlı dev gülüş!
}

/// Tek bir dişin tüm tedavi durumu
class ToothState {
  final int index;
  final bool isUpper;
  final int archSlot; // 0..7 sol-sağ sırası

  // Temizlik sorunları
  DebrisType debris;
  double plaqueLevel; // 0.0 (temiz) .. 1.0 (yoğun sarı-kahverengi tartar)
  int germCount; // 0..3 hareketli mikrop
  bool hasInflamedGum; // Kızarmış/hassas diş eti

  // Çekim & Yeni İmplant Diş (Level 5+)
  bool needsExtraction; // Kurtarılamaz sallanan siyah diş (önce çekilir, sonra yeni diş takılır)
  bool isExtracted;
  bool hasImplant;
  String? implantStyle; // 'pearl' | 'gold' | 'diamond' | 'rainbow'

  // Çarpık Diş & Kırık Diş (Level 6+, 7+)
  double crookedAngle; // Radyan (-0.36..+0.36); tel takılınca 0.0'a hizalanır!
  bool isBroken; // Kırık diş ucu (repairGel ile onarılır)
  double repairProgress; // 0.0 .. 1.0

  // Çürük, Matkap Temizliği ve Dolgu durumu
  bool hasHiddenCavity; // Röntgen çekilmeden görünmeyen çürük
  bool xrayRevealed; // Röntgenle tespit edildi mi?
  bool hasCavity; // Görünür çürük boşluğu
  double decayCleanProgress; // 0.0 .. 1.0
  FillingOption? appliedFilling;
  double uvCureProgress; // 0.0 .. 1.0 (UV ışığı ile sertleştirme)

  // Macun, Fırçalama, Yıkama ve Ağız Kokusu durumu
  bool hasToothpaste;
  Color pasteColor;
  double brushProgress; // 0.0 .. 1.0
  double foamLevel; // 0.0 .. 1.0
  bool isRinsed;
  bool hasBadBreath; // Yeşil ağız kokusu bulutu (breathSpray ile ferahlar)

  // Sıralı Diş Teli & Sticker durumu
  bool needsBracket;
  int bracketOrder; // 1, 2, 3... sırayla takılacak numara (0 = gerekmiyor)
  bool hasBracket;
  BracketOption? appliedBracket;
  ToothSticker sticker;

  ToothState({
    required this.index,
    required this.isUpper,
    required this.archSlot,
    this.debris = DebrisType.none,
    this.plaqueLevel = 0.0,
    this.germCount = 0,
    this.hasInflamedGum = false,
    this.needsExtraction = false,
    this.isExtracted = false,
    this.hasImplant = false,
    this.implantStyle,
    this.crookedAngle = 0.0,
    this.isBroken = false,
    this.repairProgress = 0.0,
    this.hasHiddenCavity = false,
    this.xrayRevealed = false,
    this.hasCavity = false,
    this.decayCleanProgress = 0.0,
    this.appliedFilling,
    this.uvCureProgress = 0.0,
    this.hasToothpaste = false,
    this.pasteColor = const Color(0xFF4CE0B3),
    this.brushProgress = 0.0,
    this.foamLevel = 0.0,
    this.isRinsed = false,
    this.hasBadBreath = false,
    this.needsBracket = false,
    this.bracketOrder = 0,
    this.hasBracket = false,
    this.appliedBracket,
    this.sticker = ToothSticker.none,
  });

  bool get needsXray => (hasHiddenCavity || needsExtraction) && !xrayRevealed;
  bool get needsCleaning =>
      debris != DebrisType.none ||
      plaqueLevel > 0.05 ||
      germCount > 0 ||
      hasInflamedGum;
  bool get needsImplant => needsExtraction && isExtracted && !hasImplant;
  bool get needsRepair => isBroken && repairProgress < 1.0;
  bool get needsDrilling => hasCavity && decayCleanProgress < 1.0;
  bool get needsFilling =>
      hasCavity && decayCleanProgress >= 1.0 && appliedFilling == null;
  bool get needsUvCure =>
      hasCavity && appliedFilling != null && uvCureProgress < 1.0;
  bool get needsBrushing => brushProgress < 1.0;
  bool get needsRinsing => brushProgress >= 1.0 && foamLevel > 0.05;
  bool get isSparklingClean =>
      !needsXray &&
      !needsCleaning &&
      !(needsExtraction && !hasImplant) &&
      !needsRepair &&
      !needsDrilling &&
      !needsFilling &&
      !needsUvCure &&
      !hasBadBreath &&
      isRinsed;
}
