class LevelConfig {
  final int levelNumber;
  final String title;
  final String subtitle;
  final String catId;
  final int teethPerRow;        // 3 (6 diş), 4 (8 diş), 5 (10 diş), 6 (12 diş)
  final bool enableXray;        // Level 3+ gizli çürük röntgeni
  final bool enableUvLight;     // Level 2+ dolgu UV ışığı
  final bool enableGerms;       // Level 3+ zıplayan mikroplar
  final int debrisCount;        // Yemek artığı olan diş sayısı
  final int plaqueCount;        // Tartarlı diş sayısı
  final int germTeethCount;     // Mikroplu diş sayısı
  final int cavityCount;        // Görünür çürük sayısı
  final int hiddenCavityCount;  // Röntgenle bulunacak gizli çürük sayısı
  final int bracketCount;       // Sırayla tel takılacak diş sayısı
  final bool doubleArchBraces;  // Hem üst hem alt çeneye tel mi?
  final double germSpeed;       // Mikropların hareket hızı (zorluk arttıkça hızlanır)
  final double plaqueToughness; // Tartar temizleme zorluğu (1.0 = kolay, 2.2 = zor)
  final int targetSeconds;      // 3 yıldız için hedef süre (saniye)
  final int rewardCoins;
  final int rewardGems;
  final String? unlockNote;     // Bu levelde yeni açılan özellik mesajı

  const LevelConfig({
    required this.levelNumber,
    required this.title,
    required this.subtitle,
    required this.catId,
    required this.teethPerRow,
    required this.enableXray,
    required this.enableUvLight,
    required this.enableGerms,
    required this.debrisCount,
    required this.plaqueCount,
    required this.germTeethCount,
    required this.cavityCount,
    required this.hiddenCavityCount,
    required this.bracketCount,
    required this.doubleArchBraces,
    required this.germSpeed,
    required this.plaqueToughness,
    required this.targetSeconds,
    required this.rewardCoins,
    required this.rewardGems,
    this.unlockNote,
  });

  int get totalTeeth => teethPerRow * 2;
}
