import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/cats_data.dart';
import '../data/levels_data.dart';
import '../data/shop_catalog.dart';
import '../models/cat_patient.dart';
import '../models/clinic_upgrade.dart';
import '../models/dental_models.dart';
import '../models/shop_item.dart';
import 'sound_service.dart';

/// Klinik Rütbe / Diploma Kademesi
class ClinicRank {
  final String title;
  final String emoji;
  final int minStars;
  final int nextTierStars;

  const ClinicRank({
    required this.title,
    required this.emoji,
    required this.minStars,
    required this.nextTierStars,
  });
}

/// Tedavi Önce / Sonra Gülüş Fotoğrafı Albüm Kaydı
class SmileAlbumEntry {
  final String id;
  final String catId;
  final String catName;
  final int levelNumber;
  final int stars;
  final String diagnosis;
  final String? beforeBase64;
  final String? afterBase64;
  final String dateLabel;

  const SmileAlbumEntry({
    required this.id,
    required this.catId,
    required this.catName,
    required this.levelNumber,
    required this.stars,
    required this.diagnosis,
    this.beforeBase64,
    this.afterBase64,
    required this.dateLabel,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'catId': catId,
        'catName': catName,
        'levelNumber': levelNumber,
        'stars': stars,
        'diagnosis': diagnosis,
        'beforeBase64': beforeBase64,
        'afterBase64': afterBase64,
        'dateLabel': dateLabel,
      };

  static SmileAlbumEntry fromJson(Map<String, dynamic> m) => SmileAlbumEntry(
        id: (m['id'] as String?) ?? '',
        catId: (m['catId'] as String?) ?? 'cat_boncuk',
        catName: (m['catName'] as String?) ?? 'Kedi',
        levelNumber: (m['levelNumber'] as num?)?.toInt() ?? 1,
        stars: (m['stars'] as num?)?.toInt() ?? 3,
        diagnosis: (m['diagnosis'] as String?) ?? 'Diş Bakımı',
        beforeBase64: m['beforeBase64'] as String?,
        afterBase64: m['afterBase64'] as String?,
        dateLabel: (m['dateLabel'] as String?) ?? '',
      );
}

/// Oyunun tüm kalıcı verisini (altın, elmas, leveller, yıldızlar, klinik rütbesi, albüm ve mağaza) yöneten sınıf
class GameState extends ChangeNotifier {
  static const String _storageKey = 'pati_discisi_save_v1';

  int _coins = 200;
  int _gems = 10;
  int _freeTrialTickets = 2;
  int _highestUnlockedLevel = 1;
  bool _isVip = false;
  bool _musicEnabled = true;
  bool _sfxEnabled = true;
  String? _lastDailyRewardDate;

  final Map<int, int> _levelStars = {};
  final Map<String, int> _clinicUpgrades = {
    'muayene_tezgahi': 0,
    'kose_akvaryum': 0,
    'bitki_dekor': 0,
    'duvar_ekipman': 0,
    'tavan_aydinlatma': 0,
    'oyuncak_standi': 0,
  };
  final List<SmileAlbumEntry> _smileAlbum = [];
  final Set<String> _ownedIds = {
    'cat_pamuk',
    'cat_boncuk',
    'theme_classic',
    'acc_bow_classic',
    'acc_doctor_hat',
    'implant_pearl',
    'fill_strawberry',
    'fill_sky',
    'fill_lemon',
    'fill_mint',
    'fill_lavender',
    'brace_classic_pink',
    'brace_classic_blue',
  };

  // Kuşanılan özel aletler, 3D klinik teması ve 3D kedi aksesuarı
  String _equippedBrushId = 'default_brush';
  String _equippedVacuumId = 'default_vacuum';
  String _equippedUvId = 'default_uv';
  String _equippedSprayerId = 'default_sprayer';
  String _equippedThemeId = 'theme_classic';
  String _equippedAccessoryId = 'none';

  // Getters
  int get coins => _coins;
  int get gems => _gems;
  int get freeTrialTickets => _freeTrialTickets;
  int get highestUnlockedLevel => _isVip ? kLevels.length : _highestUnlockedLevel;
  bool get isVip => _isVip;
  bool get musicEnabled => _musicEnabled;
  bool get sfxEnabled => _sfxEnabled;
  String get equippedBrushId => _equippedBrushId;
  String get equippedVacuumId => _equippedVacuumId;
  String get equippedUvId => _equippedUvId;
  String get equippedSprayerId => _equippedSprayerId;
  String get equippedThemeId => _equippedThemeId;
  String get equippedAccessoryId => _equippedAccessoryId;

  int get totalStars => _levelStars.values.fold(0, (a, b) => a + b);
  int get maxPossibleStars => kLevels.length * 3;

  List<SmileAlbumEntry> get smileAlbum => List.unmodifiable(_smileAlbum);

  /// 6 Slotlu 3D Klinik Geliştirme Seviyeleri ve +%5 Altın Gelir Bonusu
  Map<String, int> get clinicUpgrades => Map.unmodifiable(_clinicUpgrades);

  int clinicUpgradeLevel(String slotId) => _clinicUpgrades[slotId] ?? 0;

  int get totalClinicUpgradeLevels =>
      _clinicUpgrades.values.fold(0, (sum, lvl) => sum + lvl);

  /// Her açılan klinik yükseltme seviyesi +%5 Altın Bonusu kazandırır
  int get clinicGoldBonusPercent => totalClinicUpgradeLevels * 5;

  int applyClinicGoldBonus(int baseCoins) {
    if (clinicGoldBonusPercent <= 0) return baseCoins;
    return (baseCoins * (1.0 + clinicGoldBonusPercent / 100.0)).round();
  }

  /// Kazanılan yıldızlara göre Klinik Rütbe & Diploma unvanı!
  ClinicRank get clinicRank {
    final s = totalStars;
    if (s >= 24) {
      return const ClinicRank(
        title: 'Başhekim Neva',
        emoji: '👑',
        minStars: 24,
        nextTierStars: 30,
      );
    }
    if (s >= 16) {
      return const ClinicRank(
        title: 'Gülüş Mimarı',
        emoji: '✨',
        minStars: 16,
        nextTierStars: 24,
      );
    }
    if (s >= 9) {
      return const ClinicRank(
        title: 'Röntgen Uzmanı',
        emoji: '🩻',
        minStars: 9,
        nextTierStars: 16,
      );
    }
    if (s >= 4) {
      return const ClinicRank(
        title: 'Pati Doktoru',
        emoji: '🩺',
        minStars: 4,
        nextTierStars: 9,
      );
    }
    return const ClinicRank(
      title: 'Stajyer Dişçi',
      emoji: '🦷',
      minStars: 0,
      nextTierStars: 4,
    );
  }

  List<String> get unlockedImplantIds {
    const all = [
      'implant_pearl',
      'implant_gold',
      'implant_diamond',
      'implant_rainbow',
    ];
    return all.where((id) => id == 'implant_pearl' || owns(id)).toList();
  }

  int starsForLevel(int level) => _levelStars[level] ?? 0;

  bool isLevelUnlocked(int level) => _isVip || level <= _highestUnlockedLevel;

  bool owns(String itemId) {
    if (_isVip) return true;
    return _ownedIds.contains(itemId);
  }

  bool isCatUnlocked(CatPatient cat) {
    if (_isVip) return true;
    if (_ownedIds.contains(cat.id)) return true;
    if (cat.unlockLevel > 0 && _highestUnlockedLevel >= cat.unlockLevel) {
      return true;
    }
    return false;
  }

  bool isFillingUnlocked(FillingOption option) {
    return !option.isPremium || owns(option.id);
  }

  bool isBracketUnlocked(BracketOption option) {
    return !option.isPremium || owns(option.id);
  }

  bool get hasStickersUnlocked =>
      _isVip || owns('sticker_diamond') || owns('sticker_crown') || owns('sticker_jewel_pack');

  bool get hasJewelPack => _isVip || owns('sticker_jewel_pack');
  bool get hasRainbowPastePack => _isVip || owns('paste_rainbow_pack');
  bool get hasCrystalMusicBraces => _isVip || owns('brace_crystal_music');

  /// Kuşanılan özel aletlere göre hız bonusları
  double get brushSpeedMultiplier {
    if (_equippedBrushId == 'tool_brush_rainbow' && owns('tool_brush_rainbow')) return 2.5;
    if (_equippedBrushId == 'tool_brush_bubble' && owns('tool_brush_bubble')) return 2.2;
    if (_equippedBrushId == 'tool_brush_gold' && owns('tool_brush_gold')) return 2.0;
    return 1.0;
  }

  double get uvSpeedMultiplier {
    if (_equippedUvId == 'tool_uv_diamond' && owns('tool_uv_diamond')) return 2.2;
    return 1.0;
  }

  double get sprayerSpeedMultiplier {
    if (_equippedSprayerId == 'tool_sprayer_butterfly' && owns('tool_sprayer_butterfly')) return 2.2;
    if (_equippedSprayerId == 'tool_sprayer_flower' && owns('tool_sprayer_flower')) return 2.0;
    return 1.0;
  }

  bool get hasTurboVacuum =>
      _equippedVacuumId == 'tool_vacuum_turbo' && owns('tool_vacuum_turbo');

  bool get isRainbowBrushEquipped =>
      _equippedBrushId == 'tool_brush_rainbow' && owns('tool_brush_rainbow');

  bool get isBubbleBrushEquipped =>
      _equippedBrushId == 'tool_brush_bubble' && owns('tool_brush_bubble');

  bool get isGoldBrushEquipped =>
      _equippedBrushId == 'tool_brush_gold' && owns('tool_brush_gold');

  bool get isButterflySprayerEquipped =>
      _equippedSprayerId == 'tool_sprayer_butterfly' && owns('tool_sprayer_butterfly');

  List<String> get unlockedAccessoryIds {
    const all = [
      'acc_bow_classic',
      'acc_doctor_hat',
      'acc_sunglasses',
      'acc_tiara',
      'acc_butterfly',
      'acc_cape',
    ];
    return all.where(owns).toList();
  }

  bool get canClaimDailyReward {
    final today = _todayKey();
    return _lastDailyRewardDate != today;
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _coins = (data['coins'] as int?) ?? 200;
        _gems = (data['gems'] as int?) ?? 10;
        _freeTrialTickets = (data['freeTrialTickets'] as int?) ?? 2;
        _highestUnlockedLevel = (data['highestUnlockedLevel'] as int?) ?? 1;
        _isVip = (data['isVip'] as bool?) ?? false;
        _musicEnabled = (data['musicEnabled'] as bool?) ?? true;
        _sfxEnabled = (data['sfxEnabled'] as bool?) ?? true;
        _lastDailyRewardDate = data['lastDailyRewardDate'] as String?;
        _equippedBrushId = (data['equippedBrushId'] as String?) ?? 'default_brush';
        _equippedVacuumId = (data['equippedVacuumId'] as String?) ?? 'default_vacuum';
        _equippedUvId = (data['equippedUvId'] as String?) ?? 'default_uv';
        _equippedSprayerId = (data['equippedSprayerId'] as String?) ?? 'default_sprayer';
        _equippedThemeId = (data['equippedThemeId'] as String?) ?? 'theme_classic';
        _equippedAccessoryId = (data['equippedAccessoryId'] as String?) ?? 'none';

        final starsMap = data['levelStars'] as Map<String, dynamic>?;
        if (starsMap != null) {
          _levelStars.clear();
          starsMap.forEach((k, v) {
            final lvl = int.tryParse(k);
            if (lvl != null && v is int) _levelStars[lvl] = v;
          });
        }
        final ownedList = data['ownedIds'] as List<dynamic>?;
        if (ownedList != null) {
          _ownedIds.addAll(ownedList.whereType<String>());
        }
        final albumList = data['smileAlbum'] as List<dynamic>?;
        if (albumList != null) {
          _smileAlbum.clear();
          for (final item in albumList) {
            if (item is Map<String, dynamic>) {
              _smileAlbum.add(SmileAlbumEntry.fromJson(item));
            }
          }
        }
        final upgradesMap = data['clinicUpgrades'] as Map<String, dynamic>?;
        if (upgradesMap != null) {
          upgradesMap.forEach((k, v) {
            if (_clinicUpgrades.containsKey(k) && v is num) {
              _clinicUpgrades[k] = v.toInt().clamp(0, 3);
            }
          });
        }
      }
    } catch (_) {
      // İlk açılış veya test ortamı — varsayılan değerlerle başla
    }

    SoundService.instance.sfxEnabled = _sfxEnabled;
    SoundService.instance.musicEnabled = _musicEnabled;
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'coins': _coins,
        'gems': _gems,
        'freeTrialTickets': _freeTrialTickets,
        'highestUnlockedLevel': _highestUnlockedLevel,
        'isVip': _isVip,
        'musicEnabled': _musicEnabled,
        'sfxEnabled': _sfxEnabled,
        'lastDailyRewardDate': _lastDailyRewardDate,
        'equippedBrushId': _equippedBrushId,
        'equippedVacuumId': _equippedVacuumId,
        'equippedUvId': _equippedUvId,
        'equippedSprayerId': _equippedSprayerId,
        'equippedThemeId': _equippedThemeId,
        'equippedAccessoryId': _equippedAccessoryId,
        'levelStars': _levelStars.map((k, v) => MapEntry(k.toString(), v)),
        'ownedIds': _ownedIds.toList(),
        'smileAlbum': _smileAlbum.take(12).map((e) => e.toJson()).toList(),
        'clinicUpgrades': _clinicUpgrades,
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {}
  }

  Future<void> toggleMusic() async {
    _musicEnabled = !_musicEnabled;
    await SoundService.instance.setMusicEnabled(_musicEnabled);
    notifyListeners();
    await _save();
  }

  Future<void> toggleSfx() async {
    _sfxEnabled = !_sfxEnabled;
    SoundService.instance.sfxEnabled = _sfxEnabled;
    notifyListeners();
    await _save();
  }

  /// Günlük hediye sandığını aç (+150 Pati Altını + 3 Elmas)
  Future<bool> claimDailyReward() async {
    if (!canClaimDailyReward) return false;
    _coins += 150;
    _gems += 3;
    _lastDailyRewardDate = _todayKey();
    SoundService.instance.playCashRegister();
    notifyListeners();
    await _save();
    return true;
  }

  /// Level tamamlandığında yıldız ve ödülleri işler, sonraki leveli ve kediyi açar
  Future<void> completeLevel({
    required int levelNumber,
    required int starsEarned,
    required int coinsEarned,
    required int gemsEarned,
  }) async {
    final prevStars = _levelStars[levelNumber] ?? 0;
    if (starsEarned > prevStars) {
      _levelStars[levelNumber] = starsEarned;
    }

    _coins += coinsEarned;
    _gems += gemsEarned;

    if (levelNumber >= _highestUnlockedLevel && levelNumber < kLevels.length) {
      _highestUnlockedLevel = levelNumber + 1;
    }

    // Bu veya yeni açılan levelle açılan kedileri otomatik ekle
    for (final cat in kCatPatients) {
      if (cat.unlockLevel > 0 && _highestUnlockedLevel >= cat.unlockLevel) {
        _ownedIds.add(cat.id);
      }
    }

    notifyListeners();
    await _save();
  }

  /// Tedavi sonrası Önce / Sonra Gülüş Kartını Klinik Albümüne kaydeder
  Future<void> addSmileAlbumEntry(SmileAlbumEntry entry) async {
    _smileAlbum.insert(0, entry);
    if (_smileAlbum.length > 12) {
      _smileAlbum.removeRange(12, _smileAlbum.length);
    }
    notifyListeners();
    await _save();
  }

  /// 6 Slotlu Klinik Geliştirme: Altın harcayarak slotta bir sonraki seviyeyi açar (+%5 Altın Bonusu)
  Future<bool> upgradeClinicSlot(String slotId) async {
    final slot = kClinicUpgradeSlots.firstWhere(
      (s) => s.id == slotId,
      orElse: () => kClinicUpgradeSlots.first,
    );
    if (slot.id != slotId) return false;
    final cur = clinicUpgradeLevel(slotId);
    final next = slot.nextTier(cur);
    if (next == null) return false;
    if (_coins < next.coinPrice) return false;

    _coins -= next.coinPrice;
    _clinicUpgrades[slotId] = next.level;
    SoundService.instance.playCashRegister();
    notifyListeners();
    await _save();
    return true;
  }

  /// Ödüllü Video reklam kancası (+100 Altın)
  Future<void> grantRewardedAdCoins({int amount = 100}) async {
    _coins += amount;
    SoundService.instance.playCashRegister();
    notifyListeners();
    await _save();
  }
  Future<bool> buyWithCurrency(ShopItem item) async {
    if (item.currency == PurchaseCurrency.realMoney) return false;
    if (owns(item.id) && item.bonusCoins == 0 && item.bonusGems == 0) {
      equipItem(item);
      return true;
    }

    if (item.currency == PurchaseCurrency.coins) {
      if (_coins < item.priceAmount) return false;
      _coins -= item.priceAmount;
    } else if (item.currency == PurchaseCurrency.gems) {
      if (_gems < item.priceAmount) return false;
      _gems -= item.priceAmount;
    }

    _grantShopItemContents(item);
    SoundService.instance.playCashRegister();
    notifyListeners();
    await _save();
    return true;
  }

  /// Gerçek para (IAP / Ebeveyn Kilidi onaylı) paket teslimi
  Future<void> deliverIapPurchase(ShopItem item) async {
    _grantShopItemContents(item);
    SoundService.instance.playCashRegister();
    notifyListeners();
    await _save();
  }

  void _grantShopItemContents(ShopItem item) {
    _ownedIds.add(item.id);
    _ownedIds.addAll(item.grantsItemIds);
    _coins += item.bonusCoins;
    _gems += item.bonusGems;

    if (item.grantsVip) {
      _isVip = true;
      for (final c in kCatPatients) {
        _ownedIds.add(c.id);
      }
      for (final s in kShopCatalog) {
        _ownedIds.add(s.id);
        _ownedIds.addAll(s.grantsItemIds);
      }
    }

    // Yeni alınan özel aleti otomatik kuşan!
    _autoEquipIfTool(item.id);
    for (final grantedId in item.grantsItemIds) {
      _autoEquipIfTool(grantedId);
    }
  }

  void _autoEquipIfTool(String id) {
    if (id.startsWith('tool_brush_')) _equippedBrushId = id;
    if (id.startsWith('tool_vacuum_')) _equippedVacuumId = id;
    if (id.startsWith('tool_uv_')) _equippedUvId = id;
    if (id.startsWith('tool_sprayer_')) _equippedSprayerId = id;
    if (id.startsWith('theme_')) _equippedThemeId = id;
    if (id.startsWith('acc_')) _equippedAccessoryId = id;
  }

  void equipItem(ShopItem item) {
    if (!owns(item.id)) return;
    _autoEquipIfTool(item.id);
    notifyListeners();
    _save();
  }

  Future<void> equipAccessoryById(String accId) async {
    if (accId != 'none' && !owns(accId)) return;
    _equippedAccessoryId = (_equippedAccessoryId == accId) ? 'none' : accId;
    notifyListeners();
    await _save();
  }

  Future<bool> useFreeTrialTicket() async {
    if (_freeTrialTickets <= 0) return false;
    _freeTrialTickets -= 1;
    notifyListeners();
    await _save();
    return true;
  }

  bool isEquipped(ShopItem item) {
    return _equippedBrushId == item.id ||
        _equippedVacuumId == item.id ||
        _equippedUvId == item.id ||
        _equippedSprayerId == item.id ||
        _equippedThemeId == item.id ||
        _equippedAccessoryId == item.id;
  }

  /// Kedi bekleme koltuğundan Pati Altını ile kedi açma
  Future<bool> unlockCatWithCoins(CatPatient cat) async {
    if (isCatUnlocked(cat)) return true;
    if (cat.coinPrice > 0 && _coins >= cat.coinPrice) {
      _coins -= cat.coinPrice;
      _ownedIds.add(cat.id);
      SoundService.instance.playMeow();
      SoundService.instance.playCashRegister();
      notifyListeners();
      await _save();
      return true;
    }
    return false;
  }

  /// Elmas ile özel kedi açma
  Future<bool> unlockCatWithGems(CatPatient cat) async {
    if (isCatUnlocked(cat)) return true;
    if (cat.gemPrice > 0 && _gems >= cat.gemPrice) {
      _gems -= cat.gemPrice;
      _ownedIds.add(cat.id);
      SoundService.instance.playMeow();
      SoundService.instance.playCashRegister();
      notifyListeners();
      await _save();
      return true;
    }
    return false;
  }

  /// Ebeveyn onaylı IAP satın alımı sonrası kediyi doğrudan açma
  Future<void> unlockCatDirect(CatPatient cat) async {
    _ownedIds.add(cat.id);
    SoundService.instance.playMeow();
    SoundService.instance.playCashRegister();
    notifyListeners();
    await _save();
  }
}
