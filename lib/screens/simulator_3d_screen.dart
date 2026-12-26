import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../data/cats_data.dart';
import '../data/levels_data.dart';
import '../data/shop_catalog.dart';
import '../models/cat_patient.dart';
import '../models/dental_models.dart';
import '../models/level_config.dart';
import '../services/game_state.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/clinic_upgrade_sheet.dart';
import '../widgets/currency_bar.dart';
import '../widgets/ena_branding.dart';
import '../widgets/parental_gate_dialog.dart';
import 'clinic_game_screen.dart';
import 'level_complete_dialog.dart';
import 'level_map_screen.dart';
import 'shop_screen.dart';

/// Gerçek Zamanlı Three.js PBR 3D Dişçi Simülatörü (Bekleme Salonu + 3D Diş Kliniği)
/// iOS WKWebView / Android WebView üzerinde 60 FPS Metal/OpenGL WebGL2 ile çalışır
/// ve Flutter'ın mağaza, ebeveyn kilidi, level haritası ve kalıcı kayıt sistemiyle tam entegredir.
class Simulator3DScreen extends StatefulWidget {
  final GameState gameState;
  final LevelConfig? initialLevel;
  final CatPatient? initialCat;
  final String? initialToolId;

  const Simulator3DScreen({
    super.key,
    required this.gameState,
    this.initialLevel,
    this.initialCat,
    this.initialToolId,
  });

  @override
  State<Simulator3DScreen> createState() => _Simulator3DScreenState();
}

class _Simulator3DScreenState extends State<Simulator3DScreen> {
  WebViewController? _controller;
  bool _engineReady = false;
  bool _inClinic = false;
  bool _webViewUnsupported = false;
  bool _showSplash = true;

  LevelConfig? _activeLevel;
  CatPatient? _activeCat;

  // Canlı 3D klinikten gelen kalan görev sayıları
  int _remHidden = 0;
  int _remDirt = 0;
  int _remDrill = 0;
  int _remFill = 0;
  int _remWash = 0;
  int _remBraces = 0;

  @override
  void initState() {
    super.initState();
    _showSplash = widget.initialLevel == null;
    widget.gameState.addListener(_onGameStateChanged);
    _initWebView();
  }

  @override
  void dispose() {
    widget.gameState.removeListener(_onGameStateChanged);
    super.dispose();
  }

  void _initWebView() {
    if (kIsWeb) {
      _webViewUnsupported = true;
      return;
    }
    try {
      final ctrl = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF9CE2FF))
        ..addJavaScriptChannel(
          'FlutterBridge',
          onMessageReceived: _handleJsMessage,
        )
        ..loadFlutterAsset('assets/3d/index.html');
      _controller = ctrl;
    } catch (_) {
      // Widget test ortamlarında WebView platformu kayıtlı değilse zarifçe yakala
      _webViewUnsupported = true;
    }
  }

  void _onGameStateChanged() {
    if (_engineReady) {
      _syncStateTo3D();
    }
  }

  String _colorHex(Color c) {
    final v = c.value & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0')}';
  }

  String _patternName(CatPattern p) {
    switch (p) {
      case CatPattern.tabby:
        return 'tabby';
      case CatPattern.stripedGray:
        return 'stripedGray';
      case CatPattern.solidWhite:
        return 'solidWhite';
      case CatPattern.siamese:
        return 'siamese';
      case CatPattern.fluffyPersian:
        return 'fluffyPersian';
      case CatPattern.royalGold:
        return 'royalGold';
      case CatPattern.unicat:
        return 'unicat';
      case CatPattern.panda:
        return 'panda';
      case CatPattern.lion:
        return 'lion';
      case CatPattern.robot:
        return 'robot';
    }
  }

  String _debrisName(DebrisType d) {
    switch (d) {
      case DebrisType.fishbone:
        return 'fishbone';
      case DebrisType.spinach:
        return 'spinach';
      case DebrisType.candyPiece:
        return 'candyPiece';
      case DebrisType.none:
        return 'none';
    }
  }

  String _priceLabelForCat(CatPatient cat) {
    if (cat.coinPrice > 0) return '${cat.coinPrice} Altın';
    if (cat.gemPrice > 0) return '${cat.gemPrice} Elmas';
    return cat.realPriceLabel ?? 'Kilitli';
  }

  Map<String, dynamic> _serializeCat(CatPatient c) => {
        'id': c.id,
        'name': c.name,
        'breed': c.breed,
        'waitingThought': c.waitingThought,
        'symptomCode': c.symptomCode,
        'pattern': _patternName(c.pattern),
        'furPrimary': _colorHex(c.furPrimary),
        'furSecondary': _colorHex(c.furSecondary),
        'earInner': _colorHex(c.earInner),
        'leftEyeColor': _colorHex(c.leftEyeColor),
        'rightEyeColor': _colorHex(c.rightEyeColor),
        'noseColor': _colorHex(c.noseColor),
        'hasCrown': c.hasCrown,
        'hasBow': c.hasBow,
        'priceLabel': _priceLabelForCat(c),
      };

  Future<void> _syncStateTo3D() async {
    final ctrl = _controller;
    if (ctrl == null) return;
    final gs = widget.gameState;
    final payload = {
      'cats': kCatPatients.map(_serializeCat).toList(),
      'unlockedCatIds': kCatPatients.where(gs.isCatUnlocked).map((c) => c.id).toList(),
      'unlockedFillings': kFillingOptions.where(gs.isFillingUnlocked).map((f) => f.id).toList(),
      'unlockedBrackets': kBracketOptions.where(gs.isBracketUnlocked).map((b) => b.id).toList(),
      'unlockedAccessoryIds': gs.unlockedAccessoryIds,
      'unlockedImplantIds': gs.unlockedImplantIds,
      'clinicUpgrades': gs.clinicUpgrades,
      'equippedThemeId': gs.equippedThemeId,
      'equippedAccessoryId': gs.equippedAccessoryId,
      'stickersUnlocked': gs.hasStickersUnlocked,
      'jewelPack': gs.hasJewelPack,
      'rainbowPastePack': gs.hasRainbowPastePack,
      'crystalMusicBraces': gs.hasCrystalMusicBraces,
      'goldBrush': gs.isGoldBrushEquipped,
      'rainbowBrush': gs.isRainbowBrushEquipped,
      'bubbleBrush': gs.isBubbleBrushEquipped,
      'butterflySprayer': gs.isButterflySprayerEquipped,
      'turboVacuum': gs.hasTurboVacuum,
      'diamondUv': gs.uvSpeedMultiplier > 1.0,
      'brushSpeed': gs.brushSpeedMultiplier,
      'uvSpeed': gs.uvSpeedMultiplier,
      'sprayerSpeed': gs.sprayerSpeedMultiplier,
      'sfxEnabled': gs.sfxEnabled,
      'musicEnabled': gs.musicEnabled,
    };
    final encoded = jsonEncode(jsonEncode(payload));
    try {
      await ctrl.runJavaScript('window.Pati3D && window.Pati3D.syncAppState($encoded);');
    } catch (_) {}
  }

  Future<void> _launchClinicIn3D(LevelConfig level, CatPatient cat) async {
    final ctrl = _controller;
    if (ctrl == null) return;
    final teeth = buildTeethForLevel(level);
    final payload = {
      'cat': _serializeCat(cat),
      'level': {
        'levelNumber': level.levelNumber,
        'teethPerRow': level.teethPerRow,
        'enableXray': level.enableXray,
        'enableUvLight': level.enableUvLight,
        'enableGerms': level.enableGerms,
        'enableGumCare': level.enableGumCare,
        'enableBreathSpray': level.enableBreathSpray,
        'germSpeed': level.germSpeed,
        'plaqueToughness': level.plaqueToughness,
        'unlockNote': level.unlockNote ?? '',
        'diagnosisSummary': level.diagnosisSummary,
      },
      'teeth': teeth
          .map((t) => {
                'index': t.index,
                'isUpper': t.isUpper,
                'archSlot': t.archSlot,
                'debris': _debrisName(t.debris),
                'plaqueLevel': t.plaqueLevel,
                'germCount': t.germCount,
                'hasInflamedGum': t.hasInflamedGum,
                'needsExtraction': t.needsExtraction,
                'isExtracted': false,
                'hasImplant': false,
                'crookedAngle': t.crookedAngle,
                'isBroken': t.isBroken,
                'repairProgress': 0.0,
                'hasHiddenCavity': t.hasHiddenCavity,
                'xrayRevealed': false,
                'hasCavity': t.hasCavity,
                'decayCleanProgress': 0.0,
                'uvCureProgress': 0.0,
                'hasToothpaste': false,
                'brushProgress': 0.0,
                'foamLevel': 0.0,
                'isRinsed': false,
                'hasBadBreath': t.hasBadBreath,
                'needsBracket': t.needsBracket,
                'bracketOrder': t.bracketOrder,
                'hasBracket': false,
              })
          .toList(),
    };

    setState(() {
      _inClinic = true;
      _activeLevel = level;
      _activeCat = cat;
    });

    final encoded = jsonEncode(jsonEncode(payload));
    try {
      await ctrl.runJavaScript('window.Pati3D && window.Pati3D.startClinic($encoded);');
    } catch (_) {}
  }

  Future<void> _goBackToWaitingRoom() async {
    setState(() {
      _inClinic = false;
      _activeLevel = null;
      _activeCat = null;
    });
    try {
      await _controller?.runJavaScript('window.Pati3D && window.Pati3D.goWaiting();');
      await _syncStateTo3D();
    } catch (_) {}
  }

  void _handleJsMessage(JavaScriptMessage msg) {
    try {
      final data = jsonDecode(msg.message) as Map<String, dynamic>;
      final type = data['type'] as String?;

      if (type == 'ready') {
        _engineReady = true;
        _syncStateTo3D().then((_) async {
          if (widget.initialLevel != null) {
            final c = widget.initialCat ?? getCatById(widget.initialLevel!.catId);
            await _launchClinicIn3D(widget.initialLevel!, c);
            if (widget.initialToolId != null) {
              final t = jsonEncode(widget.initialToolId);
              await _controller?.runJavaScript('window.Pati3D && window.Pati3D.qaJumpTool($t);');
            }
          }
        });
      } else if (type == 'tapWaitingCat') {
        final catId = data['catId'] as String?;
        if (catId == null) return;
        final cat = getCatById(catId);
        if (widget.gameState.isCatUnlocked(cat)) {
          // Her kedinin kendi hastalık vakası! Level 1 henüz bitmediyse ilk 2 kedi temizlik Level 1 ile başlar;
          // ilerledikçe veya özel kediler seçildikçe her kedi kendi imza vakasını (röntgen, çekim, çarpık diş vb.) açar!
          final catSignatureLevel = kLevels.firstWhere(
            (l) => l.catId == cat.id,
            orElse: () => kLevels[(widget.gameState.highestUnlockedLevel - 1)
                .clamp(0, kLevels.length - 1)],
          );
          final useLevel = (widget.gameState.highestUnlockedLevel == 1 &&
                  (cat.id == 'cat_boncuk' || cat.id == 'cat_pamuk'))
              ? kLevels.first
              : catSignatureLevel;
          _launchClinicIn3D(useLevel, cat);
        } else {
          _showUnlockCatDialog(cat);
        }
      } else if (type == 'haptic') {
        final style = data['style'] as String?;
        if (style == 'medium') {
          HapticFeedback.mediumImpact();
        } else {
          HapticFeedback.lightImpact();
        }
      } else if (type == 'requestRewardedAd') {
        final placement = (data['placement'] as String?) ?? 'super_tool';
        _onRequestRewardedAd(placement);
      } else if (type == 'openShop') {
        _openShop();
      } else if (type == 'selectAccessory') {
        final accId = data['accessoryId'] as String?;
        if (accId != null) {
          if (accId == 'none' || widget.gameState.owns(accId)) {
            widget.gameState.equipAccessoryById(accId);
          } else {
            _openShop();
          }
        }
      } else if (type == 'progress') {
        if (!mounted) return;
        setState(() {
          _remHidden = (data['hidden'] as num?)?.toInt() ?? 0;
          _remDirt = (data['dirt'] as num?)?.toInt() ?? 0;
          _remDrill = (data['drill'] as num?)?.toInt() ?? 0;
          _remFill = (data['fill'] as num?)?.toInt() ?? 0;
          _remWash = (data['wash'] as num?)?.toInt() ?? 0;
          _remBraces = (data['braces'] as num?)?.toInt() ?? 0;
        });
      } else if (type == 'finishClinic') {
        final elapsed = (data['elapsedSeconds'] as num?)?.toInt() ?? 60;
        final mistakes = (data['mistakes'] as num?)?.toInt() ?? 0;
        final beforePhoto = data['beforePhoto'] as String?;
        final afterPhoto = data['afterPhoto'] as String?;
        _completeActiveLevel(elapsed, mistakes, beforePhoto, afterPhoto);
      }
    } catch (_) {}
  }

  Future<void> _completeActiveLevel(
    int elapsedSeconds,
    int mistakes,
    String? beforePhoto,
    String? afterPhoto,
  ) async {
    final level = _activeLevel;
    final cat = _activeCat;
    if (level == null || cat == null) return;

    int stars = 3;
    if (elapsedSeconds > level.targetSeconds * 1.45 || mistakes >= 7) {
      stars = 1;
    } else if (elapsedSeconds > level.targetSeconds || mistakes >= 4) {
      stars = 2;
    }

    final baseCoins = level.rewardCoins + (stars == 3 ? 40 : 0);
    final bonusPct = widget.gameState.clinicGoldBonusPercent;
    final coinsEarned = widget.gameState.applyClinicGoldBonus(baseCoins);
    final bonusCoins = coinsEarned - baseCoins;
    final gemsEarned = level.rewardGems + (stars == 3 ? 1 : 0);

    await widget.gameState.completeLevel(
      levelNumber: level.levelNumber,
      starsEarned: stars,
      coinsEarned: coinsEarned,
      gemsEarned: gemsEarned,
    );

    final now = DateTime.now();
    await widget.gameState.addSmileAlbumEntry(
      SmileAlbumEntry(
        id: '${now.millisecondsSinceEpoch}_${cat.id}',
        catId: cat.id,
        catName: cat.name,
        levelNumber: level.levelNumber,
        stars: stars,
        diagnosis: level.diagnosisSummary,
        beforeBase64: beforePhoto,
        afterBase64: afterPhoto,
        dateLabel: '${now.day}.${now.month}.${now.year}',
      ),
    );

    if (!mounted) return;
    final hasNext = level.levelNumber < kLevels.length;
    final nextTeaser = hasNext ? kLevels[level.levelNumber].unlockNote : null;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => LevelCompleteDialog(
        level: level,
        cat: cat,
        stars: stars,
        baseCoins: baseCoins,
        bonusCoins: bonusCoins,
        coinsEarned: coinsEarned,
        gemsEarned: gemsEarned,
        elapsedSeconds: elapsedSeconds,
        hasNextLevel: hasNext,
        beforePhotoBase64: beforePhoto,
        afterPhotoBase64: afterPhoto,
        clinicRank: widget.gameState.clinicRank,
        totalStars: widget.gameState.totalStars,
        clinicBonusPercent: bonusPct,
        nextLevelTeaser: nextTeaser,
        onClaim3xReward: () async {
          await _onRequestRewardedAd('reward_3x', extraCoins: coinsEarned * 2);
        },
        onNextLevel: () {
          Navigator.of(ctx).pop();
          final nextLvl = kLevels[level.levelNumber];
          _launchClinicIn3D(nextLvl, getCatById(nextLvl.catId));
        },
        onReplay: () {
          Navigator.of(ctx).pop();
          _launchClinicIn3D(level, cat);
        },
        onBackToMap: () {
          Navigator.of(ctx).pop();
          _goBackToWaitingRoom();
        },
      ),
    );
  }

  /// Ödüllü Video reklam kancası ('super_tool' | 'reward_3x') — geliştirme/test modunda anında aktifleşir
  Future<void> _onRequestRewardedAd(String placement, {int extraCoins = 0}) async {
    if (placement == 'super_tool') {
      HapticFeedback.mediumImpact();
      await _controller?.runJavaScript('window.Pati3D && window.Pati3D.activateSuperTool();');
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '⚡ Süper Elmas Alet aktif edildi! 2x temizleme hızı & gökkuşağı parıltılar!',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          backgroundColor: AppTheme.mintGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (placement == 'reward_3x' && extraCoins > 0) {
      HapticFeedback.mediumImpact();
      await widget.gameState.grantRewardedAdCoins(amount: extraCoins);
    }
  }

  Uint8List? _decodeImg(String? dataUrl) {
    if (dataUrl == null || dataUrl.isEmpty) return null;
    try {
      final i = dataUrl.indexOf(',');
      return base64Decode(i >= 0 ? dataUrl.substring(i + 1) : dataUrl);
    } catch (_) {
      return null;
    }
  }

  void _openClinicAlbumDialog() {
    final rank = widget.gameState.clinicRank;
    final album = widget.gameState.smileAlbum;
    final stars = widget.gameState.totalStars;
    final prog = ((stars - rank.minStars) /
            (rank.nextTierStars - rank.minStars).clamp(1, 30))
        .clamp(0.0, 1.0);

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(18),
          constraints: const BoxConstraints(maxHeight: 560),
          decoration: BoxDecoration(
            color: AppTheme.clinicCream,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppTheme.berryPurple, width: 3.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '📸 Klinik Albümü & Diploma',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.deepInk,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5F27CD), Color(0xFF8C52FF)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Text(
                      '${rank.emoji} ${rank.title}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Toplam $stars / ${widget.gameState.maxPossibleStars} ⭐',
                      style: const TextStyle(
                        color: Color(0xFFFFE57F),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: prog,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        valueColor:
                            const AlwaysStoppedAnimation(AppTheme.sunnyYellow),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: album.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Text(
                          'Henüz gülüş fotoğrafı yok!\nBir kediyi tedavi edince Önce/Sonra kartı otomatik buraya eklenir!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF5D577A),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: album.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final entry = album[idx];
                          final bImg = _decodeImg(entry.beforeBase64);
                          final aImg = _decodeImg(entry.afterBase64);
                          return Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                  color: Colors.grey.shade200, width: 2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${entry.catName} • Level ${entry.levelNumber}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.deepInk,
                                      ),
                                    ),
                                    Text(
                                      '⭐' * entry.stars,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                                Text(
                                  entry.diagnosis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF4E7A85),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (bImg != null && aImg != null) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: AspectRatio(
                                            aspectRatio: 4 / 3,
                                            child: Image.memory(bImg,
                                                fit: BoxFit.cover),
                                          ),
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 4),
                                        child: Icon(Icons.arrow_forward_rounded,
                                            size: 18,
                                            color: AppTheme.mintGreen),
                                      ),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: AspectRatio(
                                            aspectRatio: 4 / 3,
                                            child: Image.memory(aImg,
                                                fit: BoxFit.cover),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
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

  Future<void> _openShop() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ShopScreen(gameState: widget.gameState)),
    );
    await _syncStateTo3D();
  }

  /// Üst bardaki pembe mağaza/klinik ikonundan alttan açılan 6 Slotlu "Kliniği Geliştir" paneli!
  void _openClinicUpgradeSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ClinicUpgradeSheet(
        gameState: widget.gameState,
        onSlotUpgraded: (slotId, newLevel) {
          final idJs = jsonEncode(slotId);
          _controller?.runJavaScript(
            'window.Pati3D && window.Pati3D.triggerSlotUpgrade($idJs, $newLevel);',
          );
        },
        onOpenFullShop: _openShop,
      ),
    );
  }

  Future<void> _openLevelMap() async {
    final picked = await Navigator.of(context).push<LevelConfig>(
      MaterialPageRoute(
        builder: (_) => LevelMapScreen(
          gameState: widget.gameState,
          returnSelectedLevel: true,
        ),
      ),
    );
    if (picked != null && mounted) {
      await _launchClinicIn3D(picked, getCatById(picked.catId));
    }
  }

  Future<void> _claimDailyGift() async {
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

  Future<void> _showUnlockCatDialog(CatPatient cat) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.clinicCream,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: cat.furPrimary, width: 3.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'ÖZEL KEDİ HASTA',
                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 112,
                height: 112,
                child: Image.asset(
                  cat.imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(Icons.pets_rounded, size: 70, color: cat.furPrimary),
                ),
              ),
              Text(cat.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.deepInk)),
              Text(cat.breed, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: cat.furSecondary)),
              const SizedBox(height: 6),
              Text(cat.bio, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: Color(0xFF5D577A))),
              const SizedBox(height: 14),
              // 🎟️ 1 KEZ ÜCRETSİZ DENE (Sihirli Deneme Bileti — çocuklar kilitli 3D karakteri önce tadıp bayılır!)
              if (widget.gameState.freeTrialTickets > 0) ...[
                SizedBox(
                  width: double.infinity,
                  child: JuicyButton(
                    color: const Color(0xFF2ED573),
                    shadowColor: const Color(0xFF1F9D55),
                    onTap: () async {
                      final used = await widget.gameState.useFreeTrialTicket();
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (used && mounted) {
                        final lvlIdx = (widget.gameState.highestUnlockedLevel - 1)
                            .clamp(0, kLevels.length - 1);
                        _launchClinicIn3D(kLevels[lvlIdx], cat);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '🎟️ Sihirli Deneme Bileti kullanıldı! ${cat.name} ile ücretsiz muayene başlıyor!',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            backgroundColor: AppTheme.mintGreen,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: Text(
                      '🎟️ 1 Kez Ücretsiz Dene! (Kalan: ${widget.gameState.freeTrialTickets})',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 9),
              ],
              if (cat.coinPrice > 0)
                SizedBox(
                  width: double.infinity,
                  child: JuicyButton(
                    color: const Color(0xFFFF9F43),
                    shadowColor: const Color(0xFFD67822),
                    onTap: () async {
                      final ok = await widget.gameState.unlockCatWithCoins(cat);
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      await _syncStateTo3D();
                      _showUnlockSnack(cat, ok, 'Pati Altını');
                    },
                    child: Text(
                      '${cat.coinPrice} Pati Altını ile Aç',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              if (cat.gemPrice > 0) ...[
                if (cat.coinPrice > 0) const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: JuicyButton(
                    color: const Color(0xFF00B8B9),
                    shadowColor: const Color(0xFF008384),
                    onTap: () async {
                      final ok = await widget.gameState.unlockCatWithGems(cat);
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      await _syncStateTo3D();
                      _showUnlockSnack(cat, ok, 'Elmas');
                    },
                    child: Text(
                      '${cat.gemPrice} Elmas ile Aç',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
              if (cat.realPriceLabel != null) ...[
                const SizedBox(height: 8),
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
                      await _syncStateTo3D();
                      _showUnlockSnack(cat, true, '');
                    },
                    child: Text(
                      'Hemen Aç (${cat.realPriceLabel})',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
              // 👑 HEPSİNİ AÇ — AİLE MEGA PAKETİ (Ebeveynler için tek seferlik tüm kilitler açık!)
              if (!widget.gameState.isVip) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: JuicyButton(
                    color: const Color(0xFF8C52FF),
                    shadowColor: const Color(0xFF5F27CD),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final vipItem = kShopCatalog.firstWhere((i) => i.id == 'bundle_vip_all');
                      final approved = await showParentalGateDialog(
                        context,
                        itemTitle: vipItem.title,
                        priceLabel: vipItem.realPriceLabel ?? '₺149,99',
                      );
                      if (!approved || !mounted) return;
                      await widget.gameState.deliverIapPurchase(vipItem);
                      await _syncStateTo3D();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '👑 Aile Mega Paketi açıldı! Tüm 10 3D karakter, temalar ve aksesuarlar artık senin!',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          backgroundColor: AppTheme.mintGreen,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text(
                      '👑 HEPSİNİ AÇ • Aile Mega Paketi (₺149,99)',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900),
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
                    label: const Text('Mağaza', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Kapat', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUnlockSnack(CatPatient cat, bool ok, String missing) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '${cat.name} açıldı! Artık bekleme koltuğundan üzerine basıp tedavi edebilirsin!'
              : 'Yeterli $missing yok! Mağazaya göz atabilir veya diğer kedileri tedavi edebilirsin.',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: ok ? AppTheme.mintGreen : AppTheme.deepInk,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Web veya test ortamında WebView yoksa mevcut Flutter ekranına zarifçe geç
    if (_webViewUnsupported || _controller == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('PATİ DİŞÇİSİ', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.primaryPink)),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _openShop, child: const Text('MAĞAZA')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF9CE2FF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. TAM EKRAN GERÇEK 3D THREE.JS WEBGL2 SİMÜLATÖR SAHNESİ!
          WebViewWidget(controller: _controller!),

          // 2. Üst Native Flutter HUD (Sadece üst bar dokunmaları yakalar; alt 3D sahneyi hiç engellemez!)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                    child: Row(
                      children: [
                        if (_inClinic) ...[
                          _HudCircleBtn(
                            icon: Icons.arrow_back_rounded,
                            color: const Color(0xFF5D78FF),
                            iconColor: Colors.white,
                            tooltip: 'Bekleme Salonu',
                            onTap: _goBackToWaitingRoom,
                          ),
                          const SizedBox(width: 6),
                          _HudCircleBtn(
                            icon: Icons.pets_rounded,
                            color: AppTheme.primaryPink,
                            iconColor: Colors.white,
                            tooltip: 'Tam Kedi / Yakın',
                            onTap: () {
                              _controller?.runJavaScript('window.Pati3D && window.Pati3D.toggleZoom();');
                            },
                          ),
                          const Spacer(),
                          CurrencyBar(gameState: widget.gameState, onShopTap: _openShop, showAudioControls: false),
                          const SizedBox(width: 5),
                          _HudCircleBtn(
                            icon: Icons.refresh_rounded,
                            color: const Color(0xFF5D78FF),
                            iconColor: Colors.white,
                            tooltip: 'Yeniden Başla',
                            onTap: () {
                              _controller?.runJavaScript('window.Pati3D && window.Pati3D.restartClinic();');
                            },
                          ),
                          const SizedBox(width: 5),
                          _HudCircleBtn(
                            icon: Icons.fast_forward_rounded,
                            color: const Color(0xFF5D78FF),
                            iconColor: Colors.white,
                            tooltip: 'Sonraki Alet',
                            onTap: () {
                              _controller?.runJavaScript('window.Pati3D && window.Pati3D.skipStep();');
                            },
                          ),
                        ] else ...[
                          AnimatedBuilder(
                            animation: widget.gameState,
                            builder: (_, __) {
                              final avail = widget.gameState.canClaimDailyReward;
                              return _HudCircleBtn(
                                icon: Icons.card_giftcard_rounded,
                                color: avail ? AppTheme.sunnyYellow : Colors.white.withOpacity(0.85),
                                iconColor: avail ? AppTheme.deepInk : Colors.grey,
                                tooltip: 'Günlük Hediye',
                                onTap: _claimDailyGift,
                              );
                            },
                          ),
                          const SizedBox(width: 4),
                          _HudCircleBtn(
                            icon: Icons.map_rounded,
                            color: AppTheme.berryPurple,
                            iconColor: Colors.white,
                            tooltip: 'Leveller',
                            onTap: _openLevelMap,
                          ),
                          const SizedBox(width: 4),
                          _HudCircleBtn(
                            icon: Icons.photo_library_rounded,
                            color: const Color(0xFF00B894),
                            iconColor: Colors.white,
                            tooltip: 'Klinik Albümü',
                            onTap: _openClinicAlbumDialog,
                          ),
                          const SizedBox(width: 4),
                          _HudCircleBtn(
                            icon: Icons.storefront_rounded,
                            color: AppTheme.primaryPink,
                            iconColor: Colors.white,
                            tooltip: 'Kliniği Geliştir',
                            onTap: _openClinicUpgradeSheet,
                          ),
                          const Spacer(),
                          CurrencyBar(gameState: widget.gameState, onShopTap: _openShop),
                        ],
                      ],
                    ),
                  ),

                  if (!_inClinic)
                    IgnorePointer(
                      child: Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFFE06488), width: 2.6),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'NEVA\'NIN DİŞ KLİNİĞİ',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFFE06488)),
                            ),
                            AnimatedBuilder(
                              animation: widget.gameState,
                              builder: (_, __) {
                                final r = widget.gameState.clinicRank;
                                return Text(
                                  '${r.emoji} ${r.title} • Level ${widget.gameState.highestUnlockedLevel} • ⭐ ${widget.gameState.totalStars}',
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF4E7A85)),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Klinikte üst barı sade bırak (adım bilgisi 3D sahnenin kendi sade hapında görünür!)
                  if (_inClinic) const SizedBox.shrink(),
                ],
              ),
            ),
          ),

          // 3. Kalıcı Sağ Alt Firma Logosu — ENA Oyun Geliştirme
          Positioned(
            right: 10,
            bottom: MediaQuery.of(context).padding.bottom + 6,
            child: const EnaStudioLogoBadge(),
          ),

          // 4. Oyun Açılış Karşılama Animasyonu — ENA Oyun Geliştirme & Neva'nın Diş Kliniği
          if (_showSplash)
            Positioned.fill(
              child: EnaSplashIntro(
                onFinished: () {
                  if (mounted) setState(() => _showSplash = false);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _HudCircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const _HudCircleBtn({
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
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.16), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
      ),
    );
  }
}

class _MiniCounter extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;

  const _MiniCounter({required this.icon, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    final done = count == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: done ? AppTheme.mintGreen : Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: done ? Colors.white : color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(done ? Icons.check_rounded : icon, size: 12.5, color: done ? Colors.white : color),
          if (!done) ...[
            const SizedBox(width: 3),
            Text('$count', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: AppTheme.deepInk)),
          ],
        ],
      ),
    );
  }
}
