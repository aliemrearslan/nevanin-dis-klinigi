import 'package:flutter/material.dart';
import '../services/game_state.dart';
import '../theme/app_theme.dart';

/// Üst barda Pati Altını, Elmas, VIP rozeti ve Müzik/Ses açma-kapama düğmeleri
class CurrencyBar extends StatelessWidget {
  final GameState gameState;
  final VoidCallback? onShopTap;
  final bool showAudioControls;

  const CurrencyBar({
    super.key,
    required this.gameState,
    this.onShopTap,
    this.showAudioControls = true,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: gameState,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (gameState.isVip)
              Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF4757), Color(0xFFFFB142)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: const Text(
                  'VIP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            _CurrencyPill(
              icon: Icons.monetization_on_rounded,
              iconColor: const Color(0xFFFFB142),
              value: '${gameState.coins}',
              onTap: onShopTap,
            ),
            const SizedBox(width: 6),
            _CurrencyPill(
              icon: Icons.diamond_rounded,
              iconColor: const Color(0xFF00D2D3),
              value: '${gameState.gems}',
              onTap: onShopTap,
            ),
            if (showAudioControls) ...[
              const SizedBox(width: 6),
              _MiniIconButton(
                icon: gameState.musicEnabled
                    ? Icons.music_note_rounded
                    : Icons.music_off_rounded,
                active: gameState.musicEnabled,
                onTap: gameState.toggleMusic,
              ),
              const SizedBox(width: 4),
              _MiniIconButton(
                icon: gameState.sfxEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                active: gameState.sfxEnabled,
                onTap: gameState.toggleSfx,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CurrencyPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final VoidCallback? onTap;

  const _CurrencyPill({
    required this.icon,
    required this.iconColor,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: iconColor.withValues(alpha: 0.55), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppTheme.deepInk,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 3),
              const Icon(Icons.add_circle, color: AppTheme.mintGreen, size: 15),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _MiniIconButton({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.white.withValues(alpha: 0.6),
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? AppTheme.primaryPink : Colors.grey.shade400,
            width: 2,
          ),
        ),
        child: Icon(
          icon,
          size: 17,
          color: active ? AppTheme.primaryPink : Colors.grey.shade600,
        ),
      ),
    );
  }
}
