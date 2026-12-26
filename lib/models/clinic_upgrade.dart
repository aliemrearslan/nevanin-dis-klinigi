import 'package:flutter/material.dart';

/// Tek bir klinik yükseltme seviyesi bilgisi (Lv1..Lv3)
class ClinicSlotTier {
  final int level;
  final String name;
  final int coinPrice;
  final String glbFileName;

  const ClinicSlotTier({
    required this.level,
    required this.name,
    required this.coinPrice,
    required this.glbFileName,
  });
}

/// 6 Sabit 3D Klinik Geliştirme Slotundan biri
class ClinicUpgradeSlot {
  final String id;
  final String title;
  final String baseName; // Lv0 başlangıç adı
  final String emoji;
  final Color accentColor;
  final List<ClinicSlotTier> tiers; // 3 yükseltme seviyesi (Lv1, Lv2, Lv3)

  const ClinicUpgradeSlot({
    required this.id,
    required this.title,
    required this.baseName,
    required this.emoji,
    required this.accentColor,
    required this.tiers,
  });

  int get maxLevel => tiers.length;

  String nameForLevel(int lvl) {
    if (lvl <= 0) return baseName;
    final idx = (lvl - 1).clamp(0, tiers.length - 1);
    return tiers[idx].name;
  }

  ClinicSlotTier? nextTier(int currentLevel) {
    if (currentLevel >= tiers.length) return null;
    return tiers[currentLevel];
  }
}

/// Altınla açılan 6 Sabit 3D Klinik Dekorasyon Slotu (Her seviye +%5 Altın Bonusu!)
const List<ClinicUpgradeSlot> kClinicUpgradeSlots = [
  ClinicUpgradeSlot(
    id: 'muayene_tezgahi',
    title: 'Muayene Ünitesi & Minderler',
    baseName: 'Sade Tezgâh',
    emoji: '🛋️',
    accentColor: Color(0xFF4ECDC4),
    tiers: [
      ClinicSlotTier(
        level: 1,
        name: 'Peluş Minderli',
        coinPrice: 150,
        glbFileName: 'muayene_tezgahi_lv1.glb',
      ),
      ClinicSlotTier(
        level: 2,
        name: 'Ahşap & LED Detaylı',
        coinPrice: 400,
        glbFileName: 'muayene_tezgahi_lv2.glb',
      ),
      ClinicSlotTier(
        level: 3,
        name: 'VIP Altın Detaylı Klinik Ünitesi',
        coinPrice: 900,
        glbFileName: 'muayene_tezgahi_lv3.glb',
      ),
    ],
  ),
  ClinicUpgradeSlot(
    id: 'kose_akvaryum',
    title: 'Bekleme Köşesi Akvaryumu',
    baseName: 'Boş Köşe',
    emoji: '🐠',
    accentColor: Color(0xFF38BDF8),
    tiers: [
      ClinicSlotTier(
        level: 1,
        name: 'Küçük Fanus',
        coinPrice: 200,
        glbFileName: 'kose_akvaryum_lv1.glb',
      ),
      ClinicSlotTier(
        level: 2,
        name: 'Işıklı Tropikal Akvaryum',
        coinPrice: 500,
        glbFileName: 'kose_akvaryum_lv2.glb',
      ),
      ClinicSlotTier(
        level: 3,
        name: 'Dev Mercan Akvaryumu',
        coinPrice: 1100,
        glbFileName: 'kose_akvaryum_lv3.glb',
      ),
    ],
  ),
  ClinicUpgradeSlot(
    id: 'bitki_dekor',
    title: 'Köşe Bitki Alanı',
    baseName: 'Boş Alan',
    emoji: '🪴',
    accentColor: Color(0xFF2ED573),
    tiers: [
      ClinicSlotTier(
        level: 1,
        name: 'Küçük Saksı',
        coinPrice: 120,
        glbFileName: 'bitki_dekor_lv1.glb',
      ),
      ClinicSlotTier(
        level: 2,
        name: 'Büyük Monstera Bitkisi',
        coinPrice: 350,
        glbFileName: 'bitki_dekor_lv2.glb',
      ),
      ClinicSlotTier(
        level: 3,
        name: 'Işıklı Botanik Köşesi',
        coinPrice: 750,
        glbFileName: 'bitki_dekor_lv3.glb',
      ),
    ],
  ),
  ClinicUpgradeSlot(
    id: 'duvar_ekipman',
    title: 'Arka Duvar Ekipmanları',
    baseName: 'Sade Poster',
    emoji: '🩻',
    accentColor: Color(0xFF8C52FF),
    tiers: [
      ClinicSlotTier(
        level: 1,
        name: 'Diploma & Ödül Çerçeveleri',
        coinPrice: 180,
        glbFileName: 'duvar_ekipman_lv1.glb',
      ),
      ClinicSlotTier(
        level: 2,
        name: 'Işıklı Dijital Röntgen Panosu',
        coinPrice: 450,
        glbFileName: 'duvar_ekipman_lv2.glb',
      ),
      ClinicSlotTier(
        level: 3,
        name: 'Akıllı Ekran & Modern Klinik Duvarı',
        coinPrice: 1000,
        glbFileName: 'duvar_ekipman_lv3.glb',
      ),
    ],
  ),
  ClinicUpgradeSlot(
    id: 'tavan_aydinlatma',
    title: 'Üst Stüdyo Aydınlatma',
    baseName: 'Standart',
    emoji: '💡',
    accentColor: Color(0xFFFFB142),
    tiers: [
      ClinicSlotTier(
        level: 1,
        name: 'Modern Yuvarlak LED',
        coinPrice: 160,
        glbFileName: 'tavan_aydinlatma_lv1.glb',
      ),
      ClinicSlotTier(
        level: 2,
        name: 'Sıcak Klinik Avizesi',
        coinPrice: 420,
        glbFileName: 'tavan_aydinlatma_lv2.glb',
      ),
      ClinicSlotTier(
        level: 3,
        name: 'Akıllı Yıldız/Diş Temalı Stüdyo Işığı',
        coinPrice: 850,
        glbFileName: 'tavan_aydinlatma_lv3.glb',
      ),
    ],
  ),
  ClinicUpgradeSlot(
    id: 'oyuncak_standi',
    title: 'Kedi Ödül & Oyuncak Rafı',
    baseName: 'Boş Köşe',
    emoji: '🧶',
    accentColor: Color(0xFFFF6B9D),
    tiers: [
      ClinicSlotTier(
        level: 1,
        name: 'Küçük Ödül Sepeti',
        coinPrice: 140,
        glbFileName: 'oyuncak_standi_lv1.glb',
      ),
      ClinicSlotTier(
        level: 2,
        name: 'Kedi Tırmalama Kulesi',
        coinPrice: 380,
        glbFileName: 'oyuncak_standi_lv2.glb',
      ),
      ClinicSlotTier(
        level: 3,
        name: 'Lüks Kedi Oyun Parkı',
        coinPrice: 800,
        glbFileName: 'oyuncak_standi_lv3.glb',
      ),
    ],
  ),
];
