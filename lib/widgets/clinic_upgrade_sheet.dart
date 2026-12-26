import 'package:flutter/material.dart';
import '../models/clinic_upgrade.dart';
import '../services/game_state.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';

/// Üst bardaki pembe mağaza/klinik ikonundan alttan açılan (Bottom Sheet)
/// 6 Slotlu 3D "Kliniği Geliştir" Paneli!
class ClinicUpgradeSheet extends StatelessWidget {
  final GameState gameState;
  final void Function(String slotId, int newLevel) onSlotUpgraded;
  final VoidCallback onOpenFullShop;

  const ClinicUpgradeSheet({
    super.key,
    required this.gameState,
    required this.onSlotUpgraded,
    required this.onOpenFullShop,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: gameState,
      builder: (ctx, _) {
        final bonusPct = gameState.clinicGoldBonusPercent;
        final totalLv = gameState.totalClinicUpgradeLevels;
        const maxTotal = 18;

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFFFFBF4),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            border: Border(
              top: BorderSide(color: Color(0xFFFF85A2), width: 3.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x331B263B),
                blurRadius: 24,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Üst tutamaç
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 46,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              // Başlık & Altın Bonus Özeti
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 12, 8),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6B9D), Color(0xFFFF9F43)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Text('🏥', style: TextStyle(fontSize: 22)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kliniği Geliştir',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.deepInk,
                            ),
                          ),
                          Text(
                            'Gelir Bonusu: +%$bonusPct Altın • $totalLv/$maxTotal Geliştirme',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1F9D55),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Mevcut Altın göstergesi
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3CC),
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: AppTheme.sunnyYellow, width: 1.8),
                      ),
                      child: Text(
                        '🪙 ${gameState.coins}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.deepInk,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: AppTheme.deepInk),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              // Aletler & VIP Mağazaya hızlı geçiş şeridi
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF6F2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: const Color(0xFFA7DFCE), width: 1.4),
                        ),
                        child: const Text(
                          '✨ Her yükseltme 3D kliniği anında değiştirir ve +%5 Altın kazandırır!',
                          style: TextStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF285E56),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        onOpenFullShop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: AppTheme.berryPurple,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.berryPurple.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          '🛍️ Aletler',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 6 Slot Kart Listesi
              Flexible(
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    2,
                    16,
                    MediaQuery.of(ctx).padding.bottom + 18,
                  ),
                  itemCount: kClinicUpgradeSlots.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final slot = kClinicUpgradeSlots[idx];
                    final curLv = gameState.clinicUpgradeLevel(slot.id);
                    final next = slot.nextTier(curLv);
                    final isMax = next == null;
                    final canAfford = !isMax && gameState.coins >= next.coinPrice;

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isMax
                              ? AppTheme.mintGreen
                              : slot.accentColor.withValues(alpha: 0.55),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Slot ikonu + seviye rozeti
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: slot.accentColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(slot.emoji,
                                    style: const TextStyle(fontSize: 22)),
                                Text(
                                  'Lv $curLv/3',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    color: slot.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 11),
                          // Slot detayları
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        slot.title,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                          color: AppTheme.deepInk,
                                        ),
                                      ),
                                    ),
                                    // Yıldız seviye göstergesi
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: List.generate(3, (sIdx) {
                                        return Icon(
                                          sIdx < curLv
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 16,
                                          color: sIdx < curLv
                                              ? AppTheme.sunnyYellow
                                              : Colors.grey.shade300,
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isMax
                                      ? '🌟 Maksimum: ${slot.nameForLevel(curLv)}'
                                      : 'Sonraki: ${next.name}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: isMax
                                        ? AppTheme.mintGreen
                                        : const Color(0xFF4E7A85),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F8F0),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isMax
                                        ? 'Aktif Katkı: +%${curLv * 5} Altın'
                                        : '+%5 Altın Bonusu',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF1E9B52),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Fiyat veya Ödüllü Video kancası
                          if (isMax)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.mintGreen,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Text(
                                'TAMAM',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            )
                          else
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: canAfford
                                      ? () async {
                                          final ok = await gameState
                                              .upgradeClinicSlot(slot.id);
                                          if (ok) {
                                            onSlotUpgraded(
                                                slot.id, next.level);
                                          }
                                        }
                                      : () {
                                          SoundService.instance.playOops();
                                        },
                                  child: Opacity(
                                    opacity: canAfford ? 1.0 : 0.45,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 11, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: canAfford
                                            ? const Color(0xFFFF9F43)
                                            : Colors.grey.shade400,
                                        borderRadius: BorderRadius.circular(14),
                                        boxShadow: canAfford
                                            ? const [
                                                BoxShadow(
                                                  color: Color(0xFFD67822),
                                                  offset: Offset(0, 3),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Text(
                                        '🪙 ${next.coinPrice}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (!canAfford) ...[
                                  const SizedBox(height: 5),
                                  GestureDetector(
                                    onTap: () async {
                                      await gameState.grantRewardedAdCoins(
                                          amount: 100);
                                      if (!ctx.mounted) return;
                                      ScaffoldMessenger.of(ctx)
                                          .hideCurrentSnackBar();
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            '🎬 Ödüllü Video Bonusu: +100 Altın eklendi!',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w800),
                                          ),
                                          backgroundColor: AppTheme.mintGreen,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF5F27CD),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        '🎬 +100 🪙',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
