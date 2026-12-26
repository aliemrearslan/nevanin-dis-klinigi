import 'package:flutter/material.dart';

enum CatPattern {
  tabby,
  stripedGray,
  solidWhite,
  siamese,
  fluffyPersian,
  royalGold,
  unicat,
  panda,
  lion,
  robot,
}

class CatPatient {
  final String id;
  final String name;
  final String breed;
  final String bio;
  final String
      waitingThought; // Bekleme koltuğunda başının üstündeki sevimli belirti & ipucu
  final String symptomCode; // 'tartar' | 'cavity' | 'xray' | 'crooked' | 'gum' | 'extract' | 'broken' | 'breath' | 'robot' | 'royal'
  final String imageAsset;
  final Rect mouthNormalizedRect;
  final Color furPrimary;
  final Color furSecondary;
  final Color earInner;
  final Color leftEyeColor;
  final Color rightEyeColor;
  final Color noseColor;
  final CatPattern pattern;
  final bool hasCrown;
  final bool hasBow;
  final int
      unlockLevel; // 1 = başlangıçta ücretsiz açık, 0 = satın alarak açılır
  final int coinPrice; // Pati Altını fiyatı (0 = altınla değil)
  final int gemPrice; // Elmas fiyatı (0 = elmasla değil)
  final String?
      realPriceLabel; // İsteğe bağlı gerçek para IAP etiketi (ör. '₺49,99')

  const CatPatient({
    required this.id,
    required this.name,
    required this.breed,
    required this.bio,
    required this.waitingThought,
    this.symptomCode = 'tartar',
    required this.imageAsset,
    required this.mouthNormalizedRect,
    required this.furPrimary,
    required this.furSecondary,
    required this.earInner,
    required this.leftEyeColor,
    required this.rightEyeColor,
    required this.noseColor,
    required this.pattern,
    this.hasCrown = false,
    this.hasBow = false,
    this.unlockLevel = 0,
    this.coinPrice = 0,
    this.gemPrice = 0,
    this.realPriceLabel,
  });
}
