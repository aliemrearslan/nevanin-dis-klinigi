import 'package:flutter/material.dart';
import '../data/cats_data.dart';
import '../models/cat_patient.dart';
import '../services/game_state.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/currency_bar.dart';

/// 6 Farklı 3D Pixar Kedi Hastayı inceleyip kilitlerini açabileceğimiz koleksiyon ekranı
class CatCollectionScreen extends StatelessWidget {
  final GameState gameState;

  const CatCollectionScreen({super.key, required this.gameState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD8F3FF), Color(0xFFFFF5FA)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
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
                    const Expanded(
                      child: Text(
                        'Kedi Hastalarım',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.deepInk,
                        ),
                      ),
                    ),
                    CurrencyBar(gameState: gameState, showAudioControls: false),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: gameState,
                  builder: (context, _) {
                    return GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.74,
                      ),
                      itemCount: kCatPatients.length,
                      itemBuilder: (context, index) {
                        final cat = kCatPatients[index];
                        final unlocked = gameState.isCatUnlocked(cat);
                        return _CatCard(
                          cat: cat,
                          unlocked: unlocked,
                          onTap: () async {
                            if (unlocked) {
                              SoundService.instance.playMeow();
                              ScaffoldMessenger.of(context)
                                  .hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${cat.name}: "Miyav! Dişlerime baktığın için teşekkürler!"',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800),
                                  ),
                                  backgroundColor: AppTheme.primaryPink,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else if (cat.coinPrice > 0) {
                              final ok =
                                  await gameState.unlockCatWithCoins(cat);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                  .hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? '${cat.name} kilidi açıldı!'
                                        : '${cat.name} için ${cat.coinPrice} Pati Altını gerekli.',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800),
                                  ),
                                  backgroundColor: ok
                                      ? AppTheme.mintGreen
                                      : AppTheme.deepInk,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else {
                              SoundService.instance.playOops();
                              ScaffoldMessenger.of(context)
                                  .hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${cat.name}, Level ${cat.unlockLevel} ile otomatik açılır!',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800),
                                  ),
                                  backgroundColor: AppTheme.berryPurple,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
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

class _CatCard extends StatefulWidget {
  final CatPatient cat;
  final bool unlocked;
  final VoidCallback onTap;

  const _CatCard({
    required this.cat,
    required this.unlocked,
    required this.onTap,
  });

  @override
  State<_CatCard> createState() => _CatCardState();
}

class _CatCardState extends State<_CatCard> {
  bool _bouncing = false;

  @override
  Widget build(BuildContext context) {
    final cat = widget.cat;
    final unlocked = widget.unlocked;

    return GestureDetector(
      onTap: () {
        setState(() => _bouncing = true);
        Future<void>.delayed(const Duration(milliseconds: 180), () {
          if (mounted) setState(() => _bouncing = false);
        });
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _bouncing ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 140),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: unlocked ? cat.furPrimary : Colors.grey.shade300,
              width: 2.6,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cat.furPrimary.withValues(alpha: 0.16),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Opacity(
                        opacity: unlocked ? 1.0 : 0.40,
                        child: Image.asset(
                          cat.imageAsset,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (_, __, ___) => Icon(Icons.pets_rounded,
                              size: 54, color: cat.furPrimary),
                        ),
                      ),
                    ),
                    if (!unlocked)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.deepInk.withValues(alpha: 0.75),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock_rounded,
                            color: Colors.white, size: 22),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                cat.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.deepInk,
                ),
              ),
              Text(
                cat.breed,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: cat.furSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                cat.bio,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 10.5, color: Color(0xFF6B6588)),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: unlocked
                      ? AppTheme.mintGreen.withValues(alpha: 0.16)
                      : cat.coinPrice > 0
                          ? AppTheme.primaryOrange
                          : AppTheme.berryPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  unlocked
                      ? 'AÇIK • Miyavlat!'
                      : cat.coinPrice > 0
                          ? '${cat.coinPrice} Altınla Aç'
                          : 'Level ${cat.unlockLevel}\'de Açılır',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: unlocked
                        ? const Color(0xFF1F9D55)
                        : cat.coinPrice > 0
                            ? Colors.white
                            : AppTheme.berryPurple,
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
