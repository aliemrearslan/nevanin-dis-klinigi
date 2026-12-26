class LevelConfig {
  final int levelNumber;
  final String title;
  final String subtitle;
  final String catId;
  final int teethPerRow;        // 6 (12 diş), 7 (14 diş), 8 (16 diş)
  final bool enableXray;        // Level 3+ canlı röntgen tarayıcı
  final bool enableUvLight;     // Level 2+ dolgu UV ışığı
  final bool enableGerms;       // Level 4+ zıplayan mikroplar
  final bool enableGumCare;     // Level 4+ kızarmış diş eti yatıştırıcı jeli
  final bool enableBreathSpray; // Level 8+ ağız kokusu naneli spreyi
  final int debrisCount;        // Yemek artığı / kılçık olan diş sayısı
  final int plaqueCount;        // Tartarlı diş sayısı
  final int germTeethCount;     // Mikroplu diş sayısı
  final int cavityCount;        // Görünür çürük sayısı
  final int hiddenCavityCount;  // Röntgenle bulunacak gizli çürük sayısı
  final int extractCount;       // Level 5+ çekilip yeni implant takılacak sallanan diş sayısı
  final int crookedCount;       // Level 6+ telle hizalanacak çarpık diş sayısı
  final int brokenCount;        // Level 7+ onarım jeliyle tamir edilecek kırık diş sayısı
  final int bracketCount;       // Sırayla tel takılacak diş sayısı
  final bool doubleArchBraces;  // Hem üst hem alt çeneye tel mi?
  final double germSpeed;       // Mikropların hareket hızı
  final double plaqueToughness; // Tartar temizleme zorluğu (1.0 = kolay, 2.2 = zor)
  final int targetSeconds;      // 3 yıldız için hedef süre (saniye)
  final int rewardCoins;
  final int rewardGems;
  final String? unlockNote;     // Bu levelde yeni açılan özellik kutlama mesajı
  final String diagnosisSummary;// Hasta dosyası kısa teşhis özeti

  const LevelConfig({
    required this.levelNumber,
    required this.title,
    required this.subtitle,
    required this.catId,
    required this.teethPerRow,
    required this.enableXray,
    required this.enableUvLight,
    required this.enableGerms,
    this.enableGumCare = false,
    this.enableBreathSpray = false,
    required this.debrisCount,
    required this.plaqueCount,
    required this.germTeethCount,
    required this.cavityCount,
    required this.hiddenCavityCount,
    this.extractCount = 0,
    this.crookedCount = 0,
    this.brokenCount = 0,
    required this.bracketCount,
    required this.doubleArchBraces,
    required this.germSpeed,
    required this.plaqueToughness,
    required this.targetSeconds,
    required this.rewardCoins,
    required this.rewardGems,
    this.unlockNote,
    this.diagnosisSummary = '🦷 Genel Diş Kontrolü',
  });

  int get totalTeeth => teethPerRow * 2;
}
