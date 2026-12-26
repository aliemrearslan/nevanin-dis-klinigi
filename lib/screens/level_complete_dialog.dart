import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/cat_patient.dart';
import '../models/level_config.dart';
import '../services/game_state.dart';
import '../theme/app_theme.dart';

/// Tedavi sonunda gösterilen "Önce / Sonra Gülümseme Karnesi", Baz + Klinik Bonusu & 3x Ödüllü Video Ekranı
class LevelCompleteDialog extends StatefulWidget {
  final LevelConfig level;
  final CatPatient cat;
  final int stars;
  final int? baseCoins;
  final int bonusCoins;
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
  final Future<void> Function()? onClaim3xReward;
  final VoidCallback onNextLevel;
  final VoidCallback onReplay;
  final VoidCallback onBackToMap;

  const LevelCompleteDialog({
    super.key,
    required this.level,
    required this.cat,
    required this.stars,
    this.baseCoins,
    this.bonusCoins = 0,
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
    this.onClaim3xReward,
    required this.onNextLevel,
    required this.onReplay,
    required this.onBackToMap,
  });

  @override
  State<LevelCompleteDialog> createState() => _LevelCompleteDialogState();
}

class _LevelCompleteDialogState extends State<LevelCompleteDialog> {
  bool _showNormalContinue = false;
  bool _claimed3x = false;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    // 1,5 saniye sonra sade "Normal Ödülle Devam Et" butonu belirir
    _delayTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _showNormalContinue = true);
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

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

  Future<void> _handle3xTap() async {
    if (_claimed3x || widget.onClaim3xReward == null) return;
    setState(() {
      _claimed3x = true;
      _showNormalContinue = true;
    });
    await widget.onClaim3xReward!();
  }

  @override
  Widget build(BuildContext context) {
    final beforeBytes = _decodeDataUrl(widget.beforePhotoBase64);
    final afterBytes = _decodeDataUrl(widget.afterPhotoBase64);
    final hasBeforeAfter = beforeBytes != null && afterBytes != null;
    final baseCoinsVal = widget.baseCoins ?? (widget.coinsEarned - widget.bonusCoins);
    final displayedTotalCoins = _claimed3x ? widget.coinsEarned * 3 : widget.coinsEarned;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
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
                  'LEVEL ${widget.level.levelNumber} TAMAMLANDI!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ÖNCE / SONRA 3D GÜLÜŞ FOTOĞRAF KARTI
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
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.sunnyYellow, width: 3),
                  ),
                  child: Image.asset(
                    widget.cat.imageAsset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) => Icon(Icons.pets_rounded,
                        size: 48, color: widget.cat.furPrimary),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Harika Dişçi! ${widget.cat.name} Işıl Işıl Gülümsüyor!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.deepInk,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final filled = i < widget.stars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Icon(
                      filled ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: i == 1 ? 48 : 40,
                      color:
                          filled ? AppTheme.sunnyYellow : Colors.grey.shade300,
                    ),
                  );
                }),
              ),
              if (widget.clinicRank != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5F27CD), Color(0xFF8C52FF)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${widget.clinicRank!.emoji} Rütbe: ${widget.clinicRank!.title} (${widget.totalStars} ⭐)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),

              // Ayrı Satırlı Baz Tedavi Ödülü + 6 Slotlu Klinik Bonusu (+%X) Özeti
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
                    _RewardLine(
                      label: '🦷 Baz Tedavi Ödülü',
                      value: '+$baseCoinsVal Altın',
                      valueColor: AppTheme.deepInk,
                    ),
                    const SizedBox(height: 4),
                    _RewardLine(
                      label: '🏥 Klinik Bonusu (+%${widget.clinicBonusPercent})',
                      value: '+${widget.bonusCoins} Altın',
                      valueColor: const Color(0xFF1E9B52),
                    ),
                    const Divider(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _claimed3x ? '🎉 3x TOPLAM ÖDÜL' : '🪙 TOPLAM ÖDÜL',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.deepInk,
                          ),
                        ),
                        Text(
                          '+$displayedTotalCoins 🪙  •  +${widget.gemsEarned} 💎',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: _claimed3x
                                ? AppTheme.mintGreen
                                : const Color(0xFFD67822),
                          ),
                        ),
                      ],
                    ),
                    if (widget.nextLevelTeaser != null &&
                        widget.nextLevelTeaser!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.sunnyYellow, width: 1.5),
                        ),
                        child: Text(
                          'Sonraki Bölüm: ${widget.nextLevelTeaser}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF8B5E00),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ANA BUTON: "3x Altın Al (Video İzle)" Ödüllü Video Kancası!
              if (widget.onClaim3xReward != null && !_claimed3x)
                SizedBox(
                  width: double.infinity,
                  child: JuicyButton(
                    color: const Color(0xFFFF9F43),
                    shadowColor: const Color(0xFFD67822),
                    onTap: _handle3xTap,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🎬', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text(
                          '3x Altın Al (+${widget.coinsEarned * 3} 🪙 Video İzle)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (_claimed3x)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F8F0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.mintGreen, width: 2),
                  ),
                  child: Text(
                    '🎉 Harika! +${widget.coinsEarned * 2} Ekstra Altın hesabına eklendi!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF1E9B52),
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),

              const SizedBox(height: 10),

              // 1,5 SANİYE SONRA BELİREN SADE "Normal Ödülle Devam Et" + Navigasyon!
              AnimatedOpacity(
                opacity: _showNormalContinue ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 350),
                child: IgnorePointer(
                  ignoring: !_showNormalContinue,
                  child: Column(
                    children: [
                      if (widget.hasNextLevel)
                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: widget.onNextLevel,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              backgroundColor: _claimed3x
                                  ? AppTheme.mintGreen
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: _claimed3x
                                      ? AppTheme.mintGreen
                                      : Colors.grey.shade300,
                                  width: 1.8,
                                ),
                              ),
                            ),
                            child: Text(
                              _claimed3x
                                  ? 'Sonraki Levele Geç →'
                                  : 'Normal Ödülle Devam Et →',
                              style: TextStyle(
                                color: _claimed3x
                                    ? Colors.white
                                    : const Color(0xFF5D577A),
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
                              onPressed: widget.onReplay,
                              icon: const Icon(Icons.replay_rounded, size: 18),
                              label: const Text('Tekrar',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w900)),
                            ),
                          ),
                          Expanded(
                            child: TextButton.icon(
                              onPressed: widget.onBackToMap,
                              icon: const Icon(Icons.pets_rounded, size: 18),
                              label: const Text('Bekleme',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RewardLine extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _RewardLine({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF5D577A),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: valueColor,
          ),
        ),
      ],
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
