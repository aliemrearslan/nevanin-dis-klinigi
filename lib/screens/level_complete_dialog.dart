import 'package:flutter/material.dart';
import '../models/cat_patient.dart';
import '../models/level_config.dart';
import '../theme/app_theme.dart';

/// Tedavi sonunda gösterilen "Gülümseme Karnesi" & Ödül Kutlaması
class LevelCompleteDialog extends StatelessWidget {
  final LevelConfig level;
  final CatPatient cat;
  final int stars;
  final int coinsEarned;
  final int gemsEarned;
  final int elapsedSeconds;
  final bool hasNextLevel;
  final VoidCallback onNextLevel;
  final VoidCallback onReplay;
  final VoidCallback onBackToMap;

  const LevelCompleteDialog({
    super.key,
    required this.level,
    required this.cat,
    required this.stars,
    required this.coinsEarned,
    required this.gemsEarned,
    required this.elapsedSeconds,
    required this.hasNextLevel,
    required this.onNextLevel,
    required this.onReplay,
    required this.onBackToMap,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppTheme.clinicCream,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppTheme.sunnyYellow, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppTheme.deepInk.withValues(alpha: 0.28),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryPink, AppTheme.primaryOrange],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'LEVEL ${level.levelNumber} TAMAMLANDI!',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 10),
            // 3D Kedi Gülümseme Fotoğrafı Çerçevesi
            Container(
              width: 102,
              height: 102,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.sunnyYellow, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPink.withValues(alpha: 0.22),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Image.asset(
                cat.imageAsset,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.pets_rounded, size: 48, color: cat.furPrimary),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Harika Dişçi! ${cat.name} Çok Mutlu!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppTheme.deepInk,
              ),
            ),
            const SizedBox(height: 14),
            // 3 Yıldız Göstergesi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final filled = i < stars;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: i == 1 ? 56 : 46,
                    color: filled ? AppTheme.sunnyYellow : Colors.grey.shade300,
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            // Dişçi Karnesi Özeti
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200, width: 2),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _RewardBadge(
                        icon: Icons.monetization_on_rounded,
                        color: const Color(0xFFFFB142),
                        label: '+$coinsEarned Altın',
                      ),
                      _RewardBadge(
                        icon: Icons.diamond_rounded,
                        color: const Color(0xFF00D2D3),
                        label: '+$gemsEarned Elmas',
                      ),
                      _RewardBadge(
                        icon: Icons.timer_rounded,
                        color: AppTheme.berryPurple,
                        label: '${elapsedSeconds}sn',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Dişler tertemiz, renkli dolgular parlak ve diş telleri pırıl pırıl!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF635E82)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (hasNextLevel)
              SizedBox(
                width: double.infinity,
                child: JuicyButton(
                  color: AppTheme.mintGreen,
                  shadowColor: const Color(0xFF1E9B52),
                  onTap: onNextLevel,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sonraki Levele Geç',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: JuicyButton(
                    color: AppTheme.primaryOrange,
                    shadowColor: const Color(0xFFD67822),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onTap: onReplay,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.replay_rounded,
                            color: Colors.white, size: 20),
                        SizedBox(width: 6),
                        Text(
                          'Tekrar',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: JuicyButton(
                    color: AppTheme.berryPurple,
                    shadowColor: const Color(0xFF6533CC),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onTap: onBackToMap,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map_rounded, color: Colors.white, size: 20),
                        SizedBox(width: 6),
                        Text(
                          'Harita',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w900),
                        ),
                      ],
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

class _RewardBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _RewardBadge({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: AppTheme.deepInk,
          ),
        ),
      ],
    );
  }
}
