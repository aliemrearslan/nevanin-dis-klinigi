import 'package:flutter/material.dart';
import '../data/cats_data.dart';
import '../data/levels_data.dart';
import '../models/level_config.dart';
import '../services/game_state.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/currency_bar.dart';
import 'cabled_clinic_screen.dart';
import 'shop_screen.dart';

/// 10 Giderek Zorlaşan Levelin Harita & Seçim Ekranı
class LevelMapScreen extends StatelessWidget {
  final GameState gameState;
  final bool returnSelectedLevel;

  const LevelMapScreen({
    super.key,
    required this.gameState,
    this.returnSelectedLevel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF8BE2FF), Color(0xFFE7FBFF), Color(0xFFFFF6EA)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Üst Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppTheme.primaryPink, width: 2),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            color: AppTheme.primaryPink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AnimatedBuilder(
                        animation: gameState,
                        builder: (_, __) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Klinik Haritası',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.deepInk,
                              ),
                            ),
                            Text(
                              '⭐ ${gameState.totalStars} / ${gameState.maxPossibleStars} Yıldız',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF645C84),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    CurrencyBar(
                      gameState: gameState,
                      showAudioControls: false,
                      onShopTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ShopScreen(gameState: gameState),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 10 Level Kartları
              Expanded(
                child: AnimatedBuilder(
                  animation: gameState,
                  builder: (context, _) {
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                      itemCount: kLevels.length,
                      itemBuilder: (context, index) {
                        final level = kLevels[index];
                        final unlocked =
                            gameState.isLevelUnlocked(level.levelNumber);
                        final stars =
                            gameState.starsForLevel(level.levelNumber);
                        final isCurrent =
                            level.levelNumber == gameState.highestUnlockedLevel;

                        return _LevelTile(
                          level: level,
                          unlocked: unlocked,
                          isCurrent: isCurrent,
                          stars: stars,
                          onPlay: () {
                            if (!unlocked) {
                              SoundService.instance.playOops();
                              ScaffoldMessenger.of(context)
                                  .hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Önce Level ${level.levelNumber - 1}\'i tamamla!',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800),
                                  ),
                                  backgroundColor: AppTheme.berryPurple,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            SoundService.instance.playPop();
                            if (returnSelectedLevel) {
                              Navigator.of(context).pop(level);
                              return;
                            }
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CabledClinicScreen(
                                  level: level,
                                  gameState: gameState,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  final LevelConfig level;
  final bool unlocked;
  final bool isCurrent;
  final int stars;
  final VoidCallback onPlay;

  const _LevelTile({
    required this.level,
    required this.unlocked,
    required this.isCurrent,
    required this.stars,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final cat = getCatById(level.catId);

    return GestureDetector(
      onTap: onPlay,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unlocked ? Colors.white : Colors.white.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isCurrent
                ? AppTheme.primaryPink
                : unlocked
                    ? cat.furPrimary
                    : Colors.grey.shade300,
            width: isCurrent ? 3.2 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isCurrent ? AppTheme.primaryPink : Colors.black)
                  .withValues(alpha: 0.10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Level 3D Kedi Avatarı & Numara Rozeti
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: unlocked
                        ? cat.furPrimary.withValues(alpha: 0.22)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: unlocked ? cat.furPrimary : Colors.grey.shade300,
                      width: 2.2,
                    ),
                  ),
                  child: unlocked
                      ? Image.asset(
                          cat.imageAsset,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (_, __, ___) => Icon(Icons.pets_rounded,
                              color: cat.furPrimary, size: 30),
                        )
                      : const Center(
                          child: Icon(Icons.lock_rounded,
                              color: Colors.grey, size: 26),
                        ),
                ),
                Positioned(
                  left: -5,
                  top: -5,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? AppTheme.primaryPink
                          : Colors.grey.shade500,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      '${level.levelNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    level.title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: unlocked ? AppTheme.deepInk : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    level.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11.8, color: Color(0xFF6B6588)),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      _FeatureTag(
                          '${level.totalTeeth} Diş', const Color(0xFF45AAF2)),
                      if (level.enableXray)
                        const _FeatureTag('Röntgen', Color(0xFF00A8FF)),
                      if (level.enableUvLight)
                        const _FeatureTag('UV Işık', Color(0xFF5F27CD)),
                      if (level.enableGerms)
                        const _FeatureTag('Mikrop', Color(0xFF2ED573)),
                      _FeatureTag(
                          '${level.bracketCount} Tel', AppTheme.primaryPink),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    return Icon(
                      i < stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 18,
                      color: i < stars
                          ? AppTheme.sunnyYellow
                          : Colors.grey.shade300,
                    );
                  }),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: unlocked ? AppTheme.mintGreen : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    unlocked ? 'OYNA' : 'KİLİTLİ',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureTag extends StatelessWidget {
  final String text;
  final Color color;

  const _FeatureTag(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
