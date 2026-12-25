import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/cats_data.dart';
import '../data/levels_data.dart';
import '../models/cat_patient.dart';
import '../models/dental_models.dart';
import '../services/game_state.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/currency_bar.dart';
import '../widgets/parental_gate_dialog.dart';
import 'cabled_clinic_screen.dart';
import 'level_map_screen.dart';
import 'shop_screen.dart';

/// Oyun Açılışı: Canlı 3D Diş Kliniği Bekleme Salonu!
/// Kediler sıra koltuğunda yan yana oturup nefes alır, göz kırpar ve sırasını bekler.
/// Açık kedilerin üzerine basınca doğrudan diş muayenesine geçilir;
/// kilitli kedilerin üzerine basınca satın alma / kilit açma penceresi açılır!
class HomeScreen extends StatefulWidget {
  final GameState gameState;

  const HomeScreen({super.key, required this.gameState});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lifeAnim;
  Offset _lookNorm = Offset.zero;
  String? _jumpingCatId;

  @override
  void initState() {
    super.initState();
    _lifeAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    SoundService.instance.startBackgroundMusic();
  }

  @override
  void dispose() {
    _lifeAnim.dispose();
    super.dispose();
  }

  void _openShop() {
    SoundService.instance.unlockAudioOnUserGesture();
    SoundService.instance.playPop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShopScreen(gameState: widget.gameState),
      ),
    );
  }

  void _openLevelMap() {
    SoundService.instance.unlockAudioOnUserGesture();
    SoundService.instance.playPop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LevelMapScreen(gameState: widget.gameState),
      ),
    );
  }

  Future<void> _claimDailyGift() async {
    SoundService.instance.unlockAudioOnUserGesture();
    final claimed = await widget.gameState.claimDailyReward();
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          claimed
              ? 'Günlük Hediye Açıldı! +150 Pati Altını & +3 Elmas kazandın!'
              : 'Bugünkü hediyeni zaten aldın! Yarın tekrar gel!',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: claimed ? AppTheme.mintGreen : AppTheme.berryPurple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Bekleme koltuğundaki bir kedinin üzerine basıldığında:
  /// - Açıksa: Kedi sevinçle sıçrayıp miyavlar ve doğrudan o kedinin diş muayenesine girilir!
  /// - Kilitliyse: Canlı 3D Kedi Kilit Açma / Satın Alma penceresi açılır!
  Future<void> _onTapWaitingCat(CatPatient cat) async {
    SoundService.instance.unlockAudioOnUserGesture();
    HapticFeedback.lightImpact();

    final unlocked = widget.gameState.isCatUnlocked(cat);
    if (!unlocked) {
      SoundService.instance.playMeow();
      await _showUnlockCatDialog(cat);
      return;
    }

    SoundService.instance.playMeow();
    setState(() => _jumpingCatId = cat.id);
    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (!mounted) return;
    setState(() => _jumpingCatId = null);

    // Oyuncunun mevcut en yüksek açık levelinde seçtiği kediyi muayene et!
    final lvlIdx = (widget.gameState.highestUnlockedLevel - 1)
        .clamp(0, kLevels.length - 1);
    final levelConfig = kLevels[lvlIdx];

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CabledClinicScreen(
          level: levelConfig,
          gameState: widget.gameState,
          overrideCat: cat,
        ),
      ),
    );
  }

  Future<void> _showUnlockCatDialog(CatPatient cat) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 22),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.clinicCream,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: cat.furPrimary, width: 3.5),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.deepInk.withValues(alpha: 0.28),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPink,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'ÖZEL KEDİ HASTA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 146,
                  height: 146,
                  child: Image.asset(
                    cat.imageAsset,
                    fit: BoxFit.contain,
                  ),
                ),
                Text(
                  cat.name,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.deepInk,
                  ),
                ),
                Text(
                  cat.breed,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: cat.furSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  cat.bio,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 12.5, color: Color(0xFF5D577A)),
                ),
                const SizedBox(height: 16),

                // Pati Altını ile Açma Butonu
                if (cat.coinPrice > 0)
                  SizedBox(
                    width: double.infinity,
                    child: JuicyButton(
                      color: const Color(0xFFFF9F43),
                      shadowColor: const Color(0xFFD67822),
                      onTap: () async {
                        final ok =
                            await widget.gameState.unlockCatWithCoins(cat);
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        _showUnlockFeedback(cat, ok,
                            missingLabel: 'Pati Altını');
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.monetization_on_rounded,
                              color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            '${cat.coinPrice} Pati Altını ile Aç',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Elmas ile Açma Butonu
                if (cat.gemPrice > 0)
                  SizedBox(
                    width: double.infinity,
                    child: JuicyButton(
                      color: const Color(0xFF00B8B9),
                      shadowColor: const Color(0xFF008384),
                      onTap: () async {
                        final ok =
                            await widget.gameState.unlockCatWithGems(cat);
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        _showUnlockFeedback(cat, ok, missingLabel: 'Elmas');
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.diamond_rounded,
                              color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            '${cat.gemPrice} Elmas ile Aç',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Ebeveyn Onaylı Hemen Satın Al Seçeneği
                if (cat.realPriceLabel != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: JuicyButton(
                      color: AppTheme.primaryPink,
                      shadowColor: const Color(0xFFD03870),
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        final approved = await showParentalGateDialog(
                          context,
                          itemTitle: '${cat.name} (${cat.breed})',
                          priceLabel: cat.realPriceLabel!,
                        );
                        if (!approved || !mounted) return;
                        await widget.gameState.unlockCatDirect(cat);
                        if (mounted) _showUnlockFeedback(cat, true);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock_open_rounded,
                              color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            'Hemen Aç (${cat.realPriceLabel})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _openShop();
                      },
                      icon: const Icon(Icons.storefront_rounded, size: 18),
                      label: const Text('Mağazaya Git',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Kapat',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUnlockFeedback(CatPatient cat, bool success,
      {String missingLabel = ''}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Harika! ${cat.name} açıldı! Şimdi üzerine dokunup dişlerine bakabilirsin!',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          backgroundColor: AppTheme.mintGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      SoundService.instance.playOops();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Yeterli $missingLabel yok! Açık kedileri tedavi ederek kazanabilir veya Mağazaya bakabilirsin.',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          backgroundColor: AppTheme.deepInk,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'MAĞAZA',
            textColor: AppTheme.sunnyYellow,
            onPressed: _openShop,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MouseRegion(
        onHover: (e) {
          final size = MediaQuery.of(context).size;
          setState(() {
            _lookNorm = Offset(
              ((e.position.dx / size.width) * 2 - 1).clamp(-1.0, 1.0),
              ((e.position.dy / size.height) * 2 - 1).clamp(-1.0, 1.0),
            );
          });
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Pixar / Nano Banana Diş Kliniği Bekleme Salonu Arka Planı
            Image.asset(
              'assets/images/waiting_room_bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF9DE4FF),
                      Color(0xFFE7FBFF),
                      Color(0xFFFFF3E6)
                    ],
                  ),
                ),
              ),
            ),

            // 2. Bekleme Salonu İçeriği
            SafeArea(
              child: Column(
                children: [
                  // Üst Minimal Klinik Barı (Hediye, Leveller, Mağaza, Altın/Elmas, Ses)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                    child: Row(
                      children: [
                        AnimatedBuilder(
                          animation: widget.gameState,
                          builder: (_, __) {
                            final available =
                                widget.gameState.canClaimDailyReward;
                            return _TopPillIcon(
                              icon: Icons.card_giftcard_rounded,
                              color: available
                                  ? AppTheme.sunnyYellow
                                  : Colors.white.withValues(alpha: 0.85),
                              iconColor:
                                  available ? AppTheme.deepInk : Colors.grey,
                              tooltip: 'Günlük Hediye',
                              onTap: _claimDailyGift,
                            );
                          },
                        ),
                        const SizedBox(width: 4),
                        _TopPillIcon(
                          icon: Icons.map_rounded,
                          color: AppTheme.berryPurple,
                          iconColor: Colors.white,
                          tooltip: 'Leveller',
                          onTap: _openLevelMap,
                        ),
                        const SizedBox(width: 4),
                        _TopPillIcon(
                          icon: Icons.storefront_rounded,
                          color: AppTheme.primaryPink,
                          iconColor: Colors.white,
                          tooltip: 'MAĞAZA',
                          onTap: _openShop,
                        ),
                        const Spacer(),
                        CurrencyBar(
                          gameState: widget.gameState,
                          onShopTap: _openShop,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Klinik Tabela Başlığı
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.white, Color(0xFFFFF4F9)],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: AppTheme.primaryPink, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryPink.withValues(alpha: 0.24),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'PATİ DİŞÇİSİ',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.primaryPink,
                            letterSpacing: 0.9,
                          ),
                        ),
                        AnimatedBuilder(
                          animation: widget.gameState,
                          builder: (_, __) => Text(
                            'Bekleme Salonu • Level ${widget.gameState.highestUnlockedLevel} • ⭐ ${widget.gameState.totalStars}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.berryPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // YAN YANA SIRA KOLTUĞUNDA BEKLEYEN CANLI 3D KEDİLER!!
                  SizedBox(
                    height: 335,
                    child: AnimatedBuilder(
                      animation:
                          Listenable.merge([_lifeAnim, widget.gameState]),
                      builder: (context, _) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            clipBehavior: Clip.none,
                            children: [
                              // Uzun 3D Pofuduk Dişçi Bekleme Sıra Koltuğu (Arkalık + Minder + Ahşap Ayaklar!)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 18,
                                child: _WaitingRoomSofaBench(
                                  seatCount: kCatPatients.length,
                                ),
                              ),

                              // Sıra Koltuğunda Yan Yana Oturan Tüm Canlı 3D Kediler!
                              Padding(
                                padding: const EdgeInsets.only(
                                    bottom: 34, left: 16, right: 16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children:
                                      List.generate(kCatPatients.length, (idx) {
                                    final cat = kCatPatients[idx];
                                    final unlocked =
                                        widget.gameState.isCatUnlocked(cat);
                                    final isJumping = _jumpingCatId == cat.id;
                                    // Her kedinin kendi fazı var — hepsi birbirinden bağımsız kırpar ve nefes alır!
                                    final catPhase =
                                        (_lifeAnim.value + idx * 0.17) % 1.0;

                                    return _WaitingBenchCatSeat(
                                      cat: cat,
                                      unlocked: unlocked,
                                      isJumping: isJumping,
                                      animPhase: catPhase,
                                      lookNorm: _lookNorm,
                                      onTap: () => _onTapWaitingCat(cat),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Alt Yönlendirme İpucu (Buton değil, sade oyun rehberi!)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.deepInk.withValues(alpha: 0.10),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.touch_app_rounded,
                              color: AppTheme.primaryPink, size: 19),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Dişlerine bakmak istediğin kedinin üzerine dokun! (Koltuğu kaydır →)',
                              style: TextStyle(
                                fontSize: 12.2,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.deepInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3D Pofuduk Dişçi Bekleme Sıra Koltuğu (Arkalık, Oturma Minderi, Kolçaklar & Ahşap Ayaklar)
class _WaitingRoomSofaBench extends StatelessWidget {
  final int seatCount;

  const _WaitingRoomSofaBench({required this.seatCount});

  @override
  Widget build(BuildContext context) {
    final totalWidth = seatCount * 158.0 + 32.0;
    return SizedBox(
      width: totalWidth,
      height: 175,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Zemin gölgesi
          Positioned(
            left: 16,
            right: 16,
            bottom: -4,
            child: Container(
              height: 18,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // Ahşap koltuk ayakları
          for (final frac in [0.06, 0.35, 0.65, 0.94])
            Positioned(
              left: totalWidth * frac - 9,
              bottom: 0,
              child: Container(
                width: 18,
                height: 28,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFC88A52), Color(0xFF8C5528)],
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),

          // Pofuduk Turkuaz-Pastel Sıra Koltuğu Arkalığı
          Positioned(
            left: 10,
            right: 10,
            top: 0,
            bottom: 52,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF8BE5F6),
                    Color(0xFF47B8D6),
                    Color(0xFF2D8FA8)
                  ],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(32)),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1D4E5F).withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(seatCount, (i) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                            width: 1.5),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          // 3D Oturma Minderi
          Positioned(
            left: 0,
            right: 0,
            bottom: 18,
            height: 62,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFB5F2FF),
                    Color(0xFF56C5E0),
                    Color(0xFF2B8BA3)
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1D4E5F).withValues(alpha: 0.26),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
            ),
          ),

          // Sol ve Sağ Yumuşak 3D Kolçaklar
          for (final isLeft in [true, false])
            Positioned(
              left: isLeft ? -4 : null,
              right: isLeft ? null : -4,
              bottom: 24,
              child: Container(
                width: 24,
                height: 92,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFA0ECFA), Color(0xFF39A3BE)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sıra koltuğunda oturan tek bir canlı 3D kedi hasta!
class _WaitingBenchCatSeat extends StatelessWidget {
  final CatPatient cat;
  final bool unlocked;
  final bool isJumping;
  final double animPhase;
  final Offset lookNorm;
  final VoidCallback onTap;

  const _WaitingBenchCatSeat({
    required this.cat,
    required this.unlocked,
    required this.isJumping,
    required this.animPhase,
    required this.lookNorm,
    required this.onTap,
  });

  String get _priceLabel {
    if (cat.coinPrice > 0) return '${cat.coinPrice} Altın';
    if (cat.gemPrice > 0) return '${cat.gemPrice} Elmas';
    if (cat.realPriceLabel != null) return cat.realPriceLabel!;
    return 'Kilitli';
  }

  @override
  Widget build(BuildContext context) {
    final bob = math.sin(animPhase * math.pi * 2) * 3.5;
    final yaw = (lookNorm.dx * 0.16 + math.sin(animPhase * math.pi * 2) * 0.08)
        .clamp(-0.24, 0.24);
    final pitch = -lookNorm.dy * 0.09;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0014)
      ..rotateY(yaw)
      ..rotateX(pitch);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 158,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Düşünce Balonu (Neden dişçiye geldiğini gösterir!)
            Transform.translate(
              offset: Offset(0, bob * 0.8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: unlocked ? 0.96 : 0.82),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: unlocked ? cat.furPrimary : Colors.grey.shade300,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  unlocked ? cat.waitingThought : '🔒 $_priceLabel',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: unlocked ? AppTheme.deepInk : AppTheme.primaryPink,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 6),

            // Koltukta Oturan CANLI Pixar Kedi (Yumuşak tüylü gövde + tasma + altın çıngırak + patiler!)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              transform: Matrix4.translationValues(0, isJumping ? -22 : bob, 0),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Opacity(
                    opacity: unlocked ? 1.0 : 0.80,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: matrix,
                      child: SizedBox(
                        width: 146,
                        height: 162,
                        child: Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            // Sevimli oturan gövde, beyaz göbek, tasma & patiler!
                            Positioned(
                              bottom: 2,
                              child: CustomPaint(
                                size: const Size(110, 68),
                                painter: _WaitingCatBodyPainter(cat: cat),
                              ),
                            ),
                            // Gerçek Pixar / Nano Banana kedi başı
                            Positioned(
                              top: 0,
                              child: SizedBox(
                                width: 122,
                                height: 122,
                                child: Image.asset(
                                  cat.imageAsset,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Kilitli kedinin göğsünde parlak 3D kilit rozeti
                  if (!unlocked)
                    Positioned(
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD32A), Color(0xFFFF9F43)],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.24),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.lock_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                ],
              ),
            ),

            // Minder Önündeki Kedi İsim Etiketi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: unlocked ? Colors.white : const Color(0xFFFFF0F5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: unlocked ? AppTheme.mintGreen : AppTheme.primaryPink,
                  width: 2.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    unlocked
                        ? Icons.medical_services_rounded
                        : Icons.shopping_bag_rounded,
                    size: 13,
                    color: unlocked ? AppTheme.mintGreen : AppTheme.primaryPink,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      cat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.deepInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaitingCatBodyPainter extends CustomPainter {
  final CatPatient cat;
  _WaitingCatBodyPainter({required this.cat});

  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width / 2;
    // Pofuduk oturan kedi gövdesi
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, s.height * 0.62), width: 84, height: 64),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [cat.furPrimary, Color.lerp(cat.furPrimary, cat.furSecondary, 0.35)!],
        ).createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
    );
    // Beyaz-krem göğüs kürkü
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, s.height * 0.68), width: 46, height: 42),
      Paint()..color = Colors.white.withValues(alpha: 0.86),
    );
    // Sevimli ön patiler
    for (final dx in [-22.0, 22.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx + dx, s.height * 0.82), width: 22, height: 18),
          const Radius.circular(9),
        ),
        Paint()..color = Color.lerp(cat.furPrimary, Colors.white, 0.55)!,
      );
    }
    // Tasma & Altın Çıngırak!
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, s.height * 0.26), width: 58, height: 10),
        const Radius.circular(6),
      ),
      Paint()
        ..color = cat.id == 'cat_boncuk'
            ? const Color(0xFF2ECC71)
            : const Color(0xFFFF5E99),
    );
    canvas.drawCircle(
      Offset(cx, s.height * 0.38),
      7.5,
      Paint()..color = const Color(0xFFFFD32A),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopPillIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const _TopPillIcon({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
      ),
    );
  }
}
