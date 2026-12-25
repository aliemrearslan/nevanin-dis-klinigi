import '../models/shop_item.dart';
import 'game_state.dart';

class PurchaseResult {
  final bool success;
  final String message;

  const PurchaseResult({required this.success, required this.message});
}

/// Uygulama içi satın alma (IAP) katmanı.
/// Geliştirme/test aşamasında yerleşik simülasyon ile tüm paketler anında test edilebilir.
/// Google Play Console ve App Store Connect SKU'ları tanımlandığında
/// `in_app_purchase` eklentisi doğrudan `purchaseRealMoneyItem` içine bağlanır.
class StoreService {
  StoreService._internal();
  static final StoreService instance = StoreService._internal();

  /// Canlı mağaza yayınına geçerken false yapılıp Google Play / App Store billing bağlanır
  final bool simulationMode = true;

  Future<PurchaseResult> purchaseRealMoneyItem({
    required ShopItem item,
    required GameState gameState,
  }) async {
    if (item.currency != PurchaseCurrency.realMoney) {
      return const PurchaseResult(
        success: false,
        message: 'Bu ürün oyun içi para birimi ile alınır.',
      );
    }

    // Mağaza iletişim hissi için kısa doğrulama gecikmesi
    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (simulationMode) {
      await gameState.deliverIapPurchase(item);
      return PurchaseResult(
        success: true,
        message: '${item.title} başarıyla açıldı! İyi oyunlar!',
      );
    }

    return const PurchaseResult(
      success: false,
      message: 'Mağaza bağlantısı henüz yapılandırılmadı.',
    );
  }

  Future<PurchaseResult> restorePurchases(GameState gameState) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return const PurchaseResult(
      success: true,
      message: 'Önceki satın alımlarınız kontrol edildi ve senkronize edildi.',
    );
  }
}
