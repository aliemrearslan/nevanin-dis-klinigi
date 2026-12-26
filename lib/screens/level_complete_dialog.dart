import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/cat_patient.dart';
import '../models/level_config.dart';
import '../services/game_state.dart';
import '../theme/app_theme.dart';

/// Tedavi sonunda gösterilen "Önce / Sonra Gülümseme Karnesi", Klinik Rütbesi & Ödül Kutlaması
class LevelCompleteDialog extends StatelessWidget {
  final LevelConfig level;
  final CatPatient cat;
  final int stars;
  final int coinsEarned;
  final int gemsEarned;
  final int elapsedSeconds;
  final bool hasNextLevel;
  final String? beforePhotoBase64;
  final String? afterPhotoBase64;
  final ClinicRank? clinicRank;
  final int totalStars;
  final int clinicBonusPercent;
  final String? nextLevelTeaser;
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
    this.beforePhotoBase64,
    this.afterPhotoBase64,
    this.clinicRank,
    this.totalStars = 0,
    this.clinicBonusPercent = 0,
    this.nextLevelTeaser,
    required this.onNextLevel,
    required this.onReplay,
    required this.onBackToMap,
  });

  Uint8List? _decodeDataUrl(String? dataUrl) {
    if (dataUrl == null || dataUrl.isEmpty) return null;
    try {
      final comma = dataUrl.indexOf(',');
      final raw = comma >= 0 ? dataUrl.substring(comma + 1) : dataUrl;
      return base64Decode(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final beforeBytes = _decodeDataUrl(beforePhotoBase64);
    final afterBytes = _decodeDataUrl(afterPhotoBase64);
    final hasBeforeAfter = beforeBytes != null && afterBytes != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(20),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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

              // ÖNCE / SONRA 3D GÜLÜŞ FOTOĞRAF KARTI (veya klasik portre)
              if (hasBeforeAfter) ...[
                Row(
                  children: [
                    Expanded(
                      child: _PhotoCard(
                        bytes: beforeBytes,
                        label: 'ÖNCE',
                        badgeColor: const Color(0xFFFF7675),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: AppTheme.mintGreen,
                        size: 26,
                      ),
                    ),
                    Expanded(
                      child: _PhotoCard(
                        bytes: afterBytes,
                        label: 'SONRA ✨',
                        badgeColor: AppTheme.mintGreen,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Container(
                  width: 98,
                  height: 98,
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
              ],
              const SizedBox(height: 10),
              Text(
                'Harika Dişçi! ${cat.name} Çok Mutlu!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.deepInk,
                ),
              ),
              const SizedBox(height: 8),
              // 3 Yıldız Göstergesi
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final filled = i < stars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Icon(
                      filled ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: i == 1 ? 50 : 42,
                      color:
                          filled ? AppTheme.sunnyYellow : Colors.grey.shade300,
                    ),
                  );
                }),
              ),
              if (clinicRank != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5F27CD), Color(0xFF8C52FF)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(clinicRank!.emoji,
                          style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(
                        'Rütbe: ${clinicRank!.title} ($totalStars ⭐)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              // Dişçi Karnesi Özeti
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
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
                    const SizedBox(height: 6),
                    if (clinicBonusPercent > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F8F0),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppTheme.mintGreen, width: 1.2),
                        ),
                        child: Text(
                          '🏥 +%$clinicBonusPercent Klinik Geliştirme Bonusu dahil!',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E9B52),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      level.diagnosisSummary,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4E7A85),
                      ),
                    ),
                    if (nextLevelTeaser != null && nextLevelTeaser!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.sunnyYellow, width: 1.5),
                        ),
                        child: Text(
                          'Sonraki Bölümde: $nextLevelTeaser',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF8B5E00),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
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
                            fontSize: 16.5,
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
                      padding: const EdgeInsets.symmetric(vertical: 11),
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
                                color: Colors.white,
                                fontWeight: FontWeight.w900),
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
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      onTap: onBackToMap,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.pets_rounded,
                              color: Colors.white, size: 20),
                          SizedBox(width: 6),
                          Text(
                            'Bekleme',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900),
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
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  final Uint8List bytes;
  final String label;
  final Color badgeColor;

  const _PhotoCard({
    required this.bytes,
    required this.label,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.memory(bytes, fit: BoxFit.cover),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 3),
            color: badgeColor,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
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
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: AppTheme.deepInk,
          ),
        ),
      ],
    );
  }
}
