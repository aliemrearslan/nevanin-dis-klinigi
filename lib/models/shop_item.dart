import 'package:flutter/material.dart';

enum ShopCategory {
  bundles, // Özel & Sezonluk Paketler (IAP)
  themes, // Sihirli 3D Klinik Temaları & Kedi Giydirme Aksesuarları
  tools, // Altın Fırça, Baloncuklu Fırça, Kelebek Püskürtücü, Turbo Vakum vb.
  fillings, // Gökkuşağı, Galaksi, Altın, Simli Macunlar
  braces, // Şekilli & Müzikli Braketler & Diş Mücevherleri
  coins, // Pati Altını, Elmas & VIP
}

enum PurchaseCurrency {
  coins, // Oyun içi Pati Altını
  gems, // Oyun içi Elmas
  realMoney // Mağaza IAP (Ebeveyn Kilidi ile)
}

class ShopItem {
  final String id;
  final String title;
  final String description;
  final ShopCategory category;
  final PurchaseCurrency currency;
  final int priceAmount; // Altın veya Elmas fiyatı
  final String? realPriceLabel; // Ör: '₺79,99'
  final String? iapProductId; // Google Play / App Store SKU
  final Color accentColor;
  final IconData icon;
  final String? badgeText; // Ör: 'SEZONLUK', 'EN POPÜLER', '2X HIZ'
  final List<String>
      grantsItemIds; // Paket satın alınınca açılan item/cat ID'leri
  final int bonusCoins;
  final int bonusGems;
  final bool grantsVip; // VIP = Tüm kilitler açık + Reklamsız
  final double speedMultiplier; // Aletler için hız çarpanı (1.0 .. 2.5)
  final String?
      equipSlot; // 'brush', 'vacuum', 'uv', 'sprayer', 'filling', 'bracket', 'sticker'

  const ShopItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.currency,
    this.priceAmount = 0,
    this.realPriceLabel,
    this.iapProductId,
    required this.accentColor,
    required this.icon,
    this.badgeText,
    this.grantsItemIds = const [],
    this.bonusCoins = 0,
    this.bonusGems = 0,
    this.grantsVip = false,
    this.speedMultiplier = 1.0,
    this.equipSlot,
  });
}
