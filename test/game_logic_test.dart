import 'package:flutter_test/flutter_test.dart';
import 'package:pati_discisi/data/cats_data.dart';
import 'package:pati_discisi/data/levels_data.dart';
import 'package:pati_discisi/data/shop_catalog.dart';
import 'package:pati_discisi/models/clinic_upgrade.dart';
import 'package:pati_discisi/screens/clinic_game_screen.dart';
import 'package:pati_discisi/services/game_state.dart';
import 'package:pati_discisi/services/store_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Pati Dişçisi Oyun Mantığı Testleri', () {
    test('10 level zorluk artışı ve doğru diş sayıları', () {
      expect(kLevels.length, 10);
      expect(kLevels.first.totalTeeth, 12);
      expect(kLevels.last.totalTeeth, 16);
      expect(kLevels[0].enableXray, false);
      expect(kLevels[2].enableXray, true);
      expect(kLevels[9].plaqueToughness > kLevels[0].plaqueToughness, true);
    });

    test('buildTeethForLevel sıralı diş teli numaralarını 1..N doğru atar', () {
      for (final level in kLevels) {
        final teeth = buildTeethForLevel(level);
        expect(teeth.length, level.totalTeeth);

        final bracketOrders = teeth
            .where((t) => t.needsBracket)
            .map((t) => t.bracketOrder)
            .toList()
          ..sort();
        expect(bracketOrders.length, level.bracketCount);
        for (int i = 0; i < bracketOrders.length; i++) {
          expect(bracketOrders[i], i + 1);
        }
      }
    });

    test('Başlangıçta 2 kedi ücretsiz açık, diğer 4 kedi satın alınarak açılır', () async {
      final state = GameState();
      expect(state.isCatUnlocked(getCatById('cat_pamuk')), true);
      expect(state.isCatUnlocked(getCatById('cat_boncuk')), true);
      expect(state.isCatUnlocked(getCatById('cat_kartopu')), false);
      expect(state.isCatUnlocked(getCatById('cat_moka')), false);
      expect(state.isCatUnlocked(getCatById('cat_prenses')), false);
      expect(state.isCatUnlocked(getCatById('cat_kral')), false);

      await state.completeLevel(
        levelNumber: 1,
        starsEarned: 3,
        coinsEarned: 200,
        gemsEarned: 5,
      );
      expect(state.highestUnlockedLevel, 2);
      expect(state.coins, 400);

      // Kar Topu 350 Altın ile açılır
      final boughtKartopu = await state.unlockCatWithCoins(getCatById('cat_kartopu'));
      expect(boughtKartopu, true);
      expect(state.isCatUnlocked(getCatById('cat_kartopu')), true);

      // Prenses Pati 12 Elmas ile açılır
      final boughtPrenses = await state.unlockCatWithGems(getCatById('cat_prenses'));
      expect(boughtPrenses, true);
      expect(state.isCatUnlocked(getCatById('cat_prenses')), true);
    });

    test('Mağaza ürün satın alma, kuşanma ve VIP tüm kilitleri açma', () async {
      final state = GameState();
      await state.completeLevel(
        levelNumber: 1,
        starsEarned: 3,
        coinsEarned: 500,
        gemsEarned: 0,
      );

      final goldBrush = kShopCatalog.firstWhere((i) => i.id == 'tool_brush_gold');
      final bought = await state.buyWithCurrency(goldBrush);
      expect(bought, true);
      expect(state.owns('tool_brush_gold'), true);
      expect(state.brushSpeedMultiplier, 2.0);

      final vipPack = kShopCatalog.firstWhere((i) => i.id == 'bundle_vip_all');
      final res = await StoreService.instance.purchaseRealMoneyItem(
        item: vipPack,
        gameState: state,
      );
      expect(res.success, true);
      expect(state.isVip, true);
      expect(state.isLevelUnlocked(10), true);
      expect(state.isCatUnlocked(getCatById('cat_kral')), true);
      expect(state.isFillingUnlocked(kFillingOptions.last), true);
      expect(state.isBracketUnlocked(kBracketOptions.last), true);
      expect(state.isCatUnlocked(getCatById('cat_unicat')), true);
      expect(state.isCatUnlocked(getCatById('cat_panda')), true);
      expect(state.isCatUnlocked(getCatById('cat_lion')), true);
      expect(state.isCatUnlocked(getCatById('cat_robot')), true);
    });

    test('Yeni 3D karakterler, tema kuşanma, aksesuar ve ücretsiz deneme bileti', () async {
      final state = GameState();
      expect(kCatPatients.length, 10);
      expect(state.freeTrialTickets, 2);
      expect(await state.useFreeTrialTicket(), true);
      expect(state.freeTrialTickets, 1);

      expect(state.equippedThemeId, 'theme_classic');
      final unicornTheme = kShopCatalog.firstWhere((i) => i.id == 'theme_unicorn');
      await state.deliverIapPurchase(unicornTheme);
      expect(state.owns('theme_unicorn'), true);
      expect(state.equippedThemeId, 'theme_unicorn');

      await state.equipAccessoryById('acc_doctor_hat');
      expect(state.equippedAccessoryId, 'acc_doctor_hat');
    });

    test('Kademeli 10 level ilerleyişi, yeni hastalıklar, klinik rütbe ve albüm', () async {
      // Level 1: Sadece temizlik & fırçalama (çürük, tel, röntgen YOK!)
      expect(kLevels[0].cavityCount, 0);
      expect(kLevels[0].bracketCount, 0);
      expect(kLevels[0].enableXray, false);
      expect(kLevels[0].enableUvLight, false);

      // Level 2: Dolgu + UV açılır
      expect(kLevels[1].cavityCount > 0, true);
      expect(kLevels[1].enableUvLight, true);
      expect(kLevels[1].bracketCount, 0);

      // Level 3: Röntgen açılır
      expect(kLevels[2].enableXray, true);
      expect(kLevels[2].hiddenCavityCount > 0, true);

      // Level 4: Mikrop Vakumu + Diş Eti Jeli açılır
      expect(kLevels[3].enableGerms, true);
      expect(kLevels[3].enableGumCare, true);

      // Level 5: Diş Çekme & İmplant açılır
      expect(kLevels[4].extractCount > 0, true);
      final l5Teeth = buildTeethForLevel(kLevels[4]);
      expect(l5Teeth.where((t) => t.needsExtraction).length, kLevels[4].extractCount);

      // Level 6: Çarpık Dişler + Diş Teli açılır
      expect(kLevels[5].crookedCount > 0, true);
      expect(kLevels[5].bracketCount > 0, true);
      final l6Teeth = buildTeethForLevel(kLevels[5]);
      expect(l6Teeth.where((t) => t.crookedAngle != 0).length, kLevels[5].crookedCount);

      // Level 7: Kırık Diş Onarımı, Level 8: Ağız Kokusu Spreyi açılır
      expect(kLevels[6].brokenCount > 0, true);
      expect(kLevels[7].enableBreathSpray, true);

      // Klinik Rütbe ve Önce/Sonra Albüm testi
      final state = GameState();
      expect(state.clinicRank.title, 'Stajyer Dişçi');
      await state.completeLevel(levelNumber: 1, starsEarned: 3, coinsEarned: 100, gemsEarned: 2);
      await state.completeLevel(levelNumber: 2, starsEarned: 3, coinsEarned: 100, gemsEarned: 2);
      expect(state.clinicRank.title, 'Pati Doktoru');

      await state.addSmileAlbumEntry(
        const SmileAlbumEntry(
          id: 'test_1',
          catId: 'cat_boncuk',
          catName: 'Tom',
          levelNumber: 1,
          stars: 3,
          diagnosis: '🐟 Kılçık & Sarı Tartar Temizliği',
          dateLabel: '26.12.2026',
        ),
      );
      expect(state.smileAlbum.length, 1);
      expect(state.unlockedImplantIds.contains('implant_pearl'), true);
    });

    test('Telif güvenli kedi isimleri ve 6 slotlu klinik geliştirme +%5 altın bonusu', () async {
      // Kedi isimleri telif güvenli özgün isimlerle güncellendi
      expect(getCatById('cat_boncuk').name, 'Duman');
      expect(getCatById('cat_pamuk').name, 'Tarçın');
      expect(getCatById('cat_kartopu').name, 'Pamuk');
      expect(getCatById('cat_lion').name, 'Cesur');

      expect(kClinicUpgradeSlots.length, 6);
      final state = GameState(); // Başlangıç: 200 Altın
      expect(state.clinicGoldBonusPercent, 0);
      expect(state.clinicUpgradeLevel('muayene_tezgahi'), 0);

      // Lv1 Peluş Minderli (150 Altın) satın al -> 50 Altın kalır, +%5 bonus!
      final ok1 = await state.upgradeClinicSlot('muayene_tezgahi');
      expect(ok1, true);
      expect(state.clinicUpgradeLevel('muayene_tezgahi'), 1);
      expect(state.coins, 50);
      expect(state.clinicGoldBonusPercent, 5);
      expect(state.applyClinicGoldBonus(200), 210);

      // Yetersiz altın (50 < 120) ile bitki_dekor Lv1 alınamaz
      final fail = await state.upgradeClinicSlot('bitki_dekor');
      expect(fail, false);

      // Ödüllü Video kancasıyla +100 Altın kazan -> 150 Altın -> bitki_dekor Lv1 alınır (+%10 bonus!)
      await state.grantRewardedAdCoins(amount: 100);
      expect(state.coins, 150);
      final ok2 = await state.upgradeClinicSlot('bitki_dekor');
      expect(ok2, true);
      expect(state.clinicUpgradeLevel('bitki_dekor'), 1);
      expect(state.clinicGoldBonusPercent, 10);
      expect(state.applyClinicGoldBonus(200), 220);
    });
  });
}
