import 'package:flutter/material.dart';
import '../data/shop_catalog.dart';
import '../models/dental_models.dart';
import '../models/shop_item.dart';
import '../services/game_state.dart';
import '../services/sound_service.dart';
import '../services/store_service.dart';
import '../theme/app_theme.dart';
import '../widgets/currency_bar.dart';
import '../widgets/dental_tool_graphic.dart';
import '../widgets/parental_gate_dialog.dart';

/// 5 Sekmeli Tam Oyun İçi Mağaza:
/// Paketler & Sezonluk | Özel Aletler | Dolgular | Teller & Sticker | Altın & VIP
class ShopScreen extends StatefulWidget {
  final GameState gameState;

  const ShopScreen({super.key, required this.gameState});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _busy = false;

  static const _tabs = [
    (ShopCategory.bundles, 'Paketler', Icons.card_giftcard_rounded),
    (ShopCategory.themes, 'Temalar', Icons.castle_rounded),
    (ShopCategory.tools, 'Aletler', Icons.build_rounded),
    (ShopCategory.fillings, 'Dolgular', Icons.palette_rounded),
    (ShopCategory.braces, 'Teller', Icons.auto_awesome_rounded),
    (ShopCategory.coins, 'Altın', Icons.monetization_on_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handleItemAction(ShopItem item) async {
    if (_busy) return;

    final alreadyOwned =
        widget.gameState.owns(item.id) && item.category != ShopCategory.coins;

    if (alreadyOwned) {
      if (item.equipSlot != null &&
          (item.category == ShopCategory.tools || item.category == ShopCategory.themes)) {
        widget.gameState.equipItem(item);
        SoundService.instance.playPop();
        _showSnack('${item.title} aktif edildi!', success: true);
      } else {
        _showSnack('Bu ürüne zaten sahipsin!');
      }
      return;
    }

    if (item.currency == PurchaseCurrency.realMoney) {
      final approved = await showParentalGateDialog(
        context,
        itemTitle: item.title,
        priceLabel: item.realPriceLabel ?? '',
      );
      if (!approved || !mounted) return;

      setState(() => _busy = true);
      final result = await StoreService.instance.purchaseRealMoneyItem(
        item: item,
        gameState: widget.gameState,
      );
      if (!mounted) return;
      setState(() => _busy = false);
      _showSnack(result.message, success: result.success);
      return;
    }

    final ok = await widget.gameState.buyWithCurrency(item);
    if (!mounted) return;
    if (ok) {
      _showSnack('${item.title} açıldı ve kullanıma hazır!', success: true);
    } else {
      SoundService.instance.playOops();
      final missing =
          item.currency == PurchaseCurrency.coins ? 'Pati Altını' : 'Elmas';
      _showSnack(
          'Yeterli $missing yok! Level oynayarak kazanabilir veya Altın sekmesine bakabilirsin.');
    }
  }

  void _showSnack(String text, {bool success = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(text, style: const TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: success ? AppTheme.mintGreen : AppTheme.deepInk,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD8EC), Color(0xFFFFF8E8)],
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
                        'Dişçi Mağazası',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.deepInk,
                        ),
                      ),
                    ),
                    CurrencyBar(
                      gameState: widget.gameState,
                      showAudioControls: false,
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.deepInk.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: AppTheme.primaryPink,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.deepInk,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  labelStyle: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w900),
                  tabs: _tabs.map((t) {
                    return Tab(
                      height: 44,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(t.$3, size: 17),
                          const SizedBox(height: 1),
                          Text(t.$2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: widget.gameState,
                  builder: (context, _) {
                    return TabBarView(
                      controller: _tabController,
                      children: _tabs.map((tab) {
                        final items = kShopCatalog
                            .where((i) => i.category == tab.$1)
                            .toList();
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                          itemCount: items.length +
                              (tab.$1 == ShopCategory.bundles ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == items.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final res = await StoreService.instance
                                        .restorePurchases(widget.gameState);
                                    if (mounted)
                                      _showSnack(res.message, success: true);
                                  },
                                  icon: const Icon(Icons.restore_rounded),
                                  label: const Text(
                                    'Satın Alımları Geri Yükle (Ebeveyn)',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              );
                            }
                            final item = items[index];
                            return _ShopItemCard(
                              item: item,
                              owned: widget.gameState.owns(item.id) &&
                                  item.category != ShopCategory.coins,
                              equipped: widget.gameState.isEquipped(item),
                              onAction: () => _handleItemAction(item),
                            );
                          },
                        );
                      }).toList(),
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

class _ShopItemCard extends StatelessWidget {
  final ShopItem item;
  final bool owned;
  final bool equipped;
  final VoidCallback onAction;

  const _ShopItemCard({
    required this.item,
    required this.owned,
    required this.equipped,
    required this.onAction,
  });

  Widget _buildItemVisual(ShopItem item) {
    if (item.id == 'tool_brush_gold') {
      return const DentalToolGraphic(
          tool: DentalTool.toothbrush, size: 48, isGoldBrush: true);
    }
    if (item.id == 'tool_brush_rainbow') {
      return const DentalToolGraphic(
          tool: DentalTool.toothbrush, size: 48, isRainbowBrush: true);
    }
    if (item.id == 'tool_vacuum_turbo') {
      return const DentalToolGraphic(
          tool: DentalTool.germVacuum, size: 48, isTurboVacuum: true);
    }
    if (item.id == 'tool_uv_diamond') {
      return const DentalToolGraphic(
          tool: DentalTool.uvLight, size: 48, isDiamondUv: true);
    }
    if (item.id == 'tool_sprayer_flower') {
      return const DentalToolGraphic(tool: DentalTool.waterSprayer, size: 48);
    }
    return Icon(item.icon, color: item.accentColor, size: 32);
  }

  @override
  Widget build(BuildContext context) {
    final isBundle = item.category == ShopCategory.bundles;

    String buttonLabel;
    Color buttonColor;
    Color buttonShadow;

    if (owned) {
      if (item.category == ShopCategory.tools || item.category == ShopCategory.themes) {
        buttonLabel = equipped ? 'AKTİF' : 'SEÇ';
        buttonColor = equipped ? AppTheme.mintGreen : AppTheme.berryPurple;
        buttonShadow =
            equipped ? const Color(0xFF1F9D55) : const Color(0xFF6332CC);
      } else {
        buttonLabel = 'SAHİPSİN';
        buttonColor = AppTheme.mintGreen;
        buttonShadow = const Color(0xFF1F9D55);
      }
    } else if (item.currency == PurchaseCurrency.realMoney) {
      buttonLabel = item.realPriceLabel ?? 'SATIN AL';
      buttonColor = AppTheme.primaryPink;
      buttonShadow = const Color(0xFFD03870);
    } else if (item.currency == PurchaseCurrency.coins) {
      buttonLabel = '${item.priceAmount} Altın';
      buttonColor = const Color(0xFFFF9F43);
      buttonShadow = const Color(0xFFD67822);
    } else {
      buttonLabel = '${item.priceAmount} Elmas';
      buttonColor = const Color(0xFF00B8B9);
      buttonShadow = const Color(0xFF008788);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: isBundle
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  item.accentColor.withValues(alpha: 0.14),
                ],
              )
            : null,
        color: isBundle ? null : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: owned
              ? AppTheme.mintGreen.withValues(alpha: 0.6)
              : item.accentColor.withValues(alpha: 0.45),
          width: 2.4,
        ),
        boxShadow: [
          BoxShadow(
            color: item.accentColor.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: item.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: item.accentColor.withValues(alpha: 0.5), width: 2),
            ),
            child: _buildItemVisual(item),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.badgeText != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: item.accentColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.badgeText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.deepInk,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF645E80),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          JuicyButton(
            color: buttonColor,
            shadowColor: buttonShadow,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            borderRadius: 16,
            onTap: onAction,
            child: Text(
              buttonLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
