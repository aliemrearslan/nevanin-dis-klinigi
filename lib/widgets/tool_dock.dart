import 'package:flutter/material.dart';
import '../data/shop_catalog.dart';
import '../models/dental_models.dart';
import '../models/level_config.dart';
import '../services/game_state.dart';
import '../theme/app_theme.dart';
import 'dental_tool_graphic.dart';

/// Düz butonlar yerine gerçek 3D metalik dişçi alet tepsisi.
/// Her alet doğrudan tepsiden parmakla tutulup kaldırılarak kedinin ağzına sürüklenir!
class ToolDock extends StatelessWidget {
  final LevelConfig level;
  final GameState gameState;
  final DentalTool? activeTool;
  final bool isActivelyDragging;
  final DentalTool? hintedTool;
  final FillingOption? loadedFilling;
  final BracketOption selectedBracket;
  final Color selectedPasteColor;
  final bool allTreatmentDone;

  final void Function(DentalTool tool, Offset globalPos) onToolDragStart;
  final void Function(Offset globalPos) onToolDragUpdate;
  final VoidCallback onToolDragEnd;
  final void Function(DentalTool tool, Offset globalCenter) onToolTap;
  final VoidCallback onFinishTreatment;

  const ToolDock({
    super.key,
    required this.level,
    required this.gameState,
    required this.activeTool,
    required this.isActivelyDragging,
    required this.hintedTool,
    required this.loadedFilling,
    required this.selectedBracket,
    required this.selectedPasteColor,
    required this.allTreatmentDone,
    required this.onToolDragStart,
    required this.onToolDragUpdate,
    required this.onToolDragEnd,
    required this.onToolTap,
    required this.onFinishTreatment,
  });

  List<(DentalTool, String)> _availableTools() {
    return [
      if (level.enableXray) (DentalTool.xrayScanner, 'Röntgen'),
      (DentalTool.tweezers, 'Cımbız'),
      (DentalTool.scaler, 'Tartar'),
      if (level.enableGerms) (DentalTool.germVacuum, 'Vakum'),
      (DentalTool.drill, 'Diş Matkabı'),
      (DentalTool.fillingApplicator, 'Dolgu Malası'),
      if (level.enableUvLight) (DentalTool.uvLight, 'UV Işık'),
      (DentalTool.toothpaste, 'Macun'),
      (DentalTool.toothbrush, 'Fırça'),
      (DentalTool.waterSprayer, 'Su Spreyi'),
      (DentalTool.bracePlacer, 'Diş Teli'),
      (DentalTool.stickerPlacer, 'Sticker'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tools = _availableTools();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (allTreatmentDone)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: JuicyButton(
              color: AppTheme.mintGreen,
              shadowColor: const Color(0xFF1A944E),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              onTap: onFinishTreatment,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Tedavi Tamam! Fotoğraf Çek',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Gerçekçi 3D Paslanmaz Çelik / Pastel Klinik Alet Tepsisi
        Container(
          margin: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFDCE7F3), Color(0xFFB7C9DF)],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white, width: 3.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2D2A4A).withValues(alpha: 0.24),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            height: 88,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFC5D5E8),
                  Color(0xFFEBF3FB),
                  Color(0xFFF8FBFF)
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemCount: tools.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, idx) {
                final (tool, tooltipName) = tools[idx];
                final isPicked = activeTool == tool;
                final isLifted = isPicked && isActivelyDragging;
                final isHinted = hintedTool == tool;

                return _PhysicalTrayTool(
                  tool: tool,
                  tooltipName: tooltipName,
                  isPicked: isPicked,
                  isLifted: isLifted,
                  isHinted: isHinted,
                  gameState: gameState,
                  loadedFilling: tool == DentalTool.fillingApplicator
                      ? loadedFilling
                      : null,
                  loadedBracket:
                      tool == DentalTool.bracePlacer ? selectedBracket : null,
                  pasteColor:
                      tool == DentalTool.toothpaste ? selectedPasteColor : null,
                  onDragStart: (pos) => onToolDragStart(tool, pos),
                  onDragUpdate: onToolDragUpdate,
                  onDragEnd: onToolDragEnd,
                  onTap: (center) => onToolTap(tool, center),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _PhysicalTrayTool extends StatelessWidget {
  final DentalTool tool;
  final String tooltipName;
  final bool isPicked;
  final bool isLifted;
  final bool isHinted;
  final GameState gameState;
  final FillingOption? loadedFilling;
  final BracketOption? loadedBracket;
  final Color? pasteColor;
  final ValueChanged<Offset> onDragStart;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback onDragEnd;
  final ValueChanged<Offset> onTap;

  const _PhysicalTrayTool({
    required this.tool,
    required this.tooltipName,
    required this.isPicked,
    required this.isLifted,
    required this.isHinted,
    required this.gameState,
    required this.loadedFilling,
    required this.loadedBracket,
    required this.pasteColor,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (d) {
        final box = context.findRenderObject() as RenderBox?;
        final center = box != null
            ? box.localToGlobal(Offset(box.size.width / 2, box.size.height / 2))
            : d.globalPosition;
        onTap(center);
      },
      // Sola/sağa kaydırınca tepsi akıcı kayar; yukarı çekince alet anında kalkıp tüm ekranda 2D sürüklenir!
      onVerticalDragStart: (d) => onDragStart(d.globalPosition),
      onVerticalDragUpdate: (d) => onDragUpdate(d.globalPosition),
      onVerticalDragEnd: (_) => onDragEnd(),
      onVerticalDragCancel: onDragEnd,
      child: Tooltip(
        message: tooltipName,
        child: SizedBox(
          width: 68,
          height: 80,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Tepsi üzerindeki gerçekçi temas gölgesi (alet kalkınca silikleşir)
              Positioned(
                bottom: 9,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: isLifted ? 32 : 46,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isHinted
                        ? AppTheme.sunnyYellow.withValues(alpha: 0.70)
                        : isPicked
                            ? AppTheme.primaryPink.withValues(alpha: 0.28)
                            : Colors.black
                                .withValues(alpha: isLifted ? 0.06 : 0.16),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isHinted
                        ? [
                            BoxShadow(
                              color:
                                  AppTheme.sunnyYellow.withValues(alpha: 0.8),
                              blurRadius: 12,
                              spreadRadius: 3,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),

              // Fiziksel 3D Alet (tepsiden kaldırılıp sürükleniyorsa tepsideki hayalet silüet kalır!)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: isLifted ? 0.22 : 1.0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutBack,
                  transform: Matrix4.identity()
                    ..translate(0.0, isPicked && !isLifted ? -10.0 : 0.0)
                    ..scale(isPicked && !isLifted ? 1.14 : 1.0),
                  child: DentalToolGraphic(
                    tool: tool,
                    size: 62,
                    loadedFilling: loadedFilling,
                    loadedBracket: loadedBracket,
                    pasteColor: pasteColor,
                    isGoldBrush: gameState.isGoldBrushEquipped,
                    isRainbowBrush: gameState.isRainbowBrushEquipped,
                    isTurboVacuum: gameState.hasTurboVacuum,
                    isDiamondUv: gameState.uvSpeedMultiplier > 1.0,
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

/// Sağ yandan yumuşak yaylanma animasyonuyla kayarak açılan 3D Malzeme Rafı:
/// - Dolgu Malası seçiliyken: Renk Renk 3D Dolgu Macunu Kavanozları!
/// - Diş Teli seçiliyken: 3D Şekilli Braket Kutusu!
/// - Diş Macunu seçiliyken: 3D Aroma Kapsülleri!
class SideMaterialShelf extends StatelessWidget {
  final DentalTool? activeTool;
  final GameState gameState;
  final FillingOption? loadedFilling;
  final BracketOption selectedBracket;
  final ToothSticker selectedSticker;
  final Color selectedPasteColor;
  final Map<String, GlobalKey> jarKeys;

  final void Function(FillingOption option, Offset jarGlobalPos) onPickFilling;
  final void Function(BracketOption option, Offset podGlobalPos) onPickBracket;
  final ValueChanged<ToothSticker> onPickSticker;
  final ValueChanged<Color> onPickPasteColor;
  final VoidCallback onOpenShop;

  const SideMaterialShelf({
    super.key,
    required this.activeTool,
    required this.gameState,
    required this.loadedFilling,
    required this.selectedBracket,
    required this.selectedSticker,
    required this.selectedPasteColor,
    required this.jarKeys,
    required this.onPickFilling,
    required this.onPickBracket,
    required this.onPickSticker,
    required this.onPickPasteColor,
    required this.onOpenShop,
  });

  bool get _visible =>
      activeTool == DentalTool.fillingApplicator ||
      activeTool == DentalTool.bracePlacer ||
      activeTool == DentalTool.toothpaste ||
      activeTool == DentalTool.stickerPlacer;

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: _visible ? Offset.zero : const Offset(1.35, 0),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: _visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 220),
        child: IgnorePointer(
          ignoring: !_visible,
          child: Container(
            width: 78,
            constraints: const BoxConstraints(maxHeight: 340),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.92),
                  const Color(0xFFE6F3FF).withValues(alpha: 0.90),
                ],
              ),
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(28)),
              border: Border.all(color: Colors.white, width: 2.8),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.deepInk.withValues(alpha: 0.20),
                  blurRadius: 16,
                  offset: const Offset(-4, 6),
                ),
              ],
            ),
            child: _buildShelfItems(context),
          ),
        ),
      ),
    );
  }

  Widget _buildShelfItems(BuildContext context) {
    if (activeTool == DentalTool.fillingApplicator) {
      return SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: kFillingOptions.map((opt) {
            final unlocked = gameState.isFillingUnlocked(opt);
            final selected = loadedFilling?.id == opt.id;
            final key = jarKeys.putIfAbsent(opt.id, () => GlobalKey());

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: GestureDetector(
                key: key,
                onTap: () {
                  if (!unlocked) {
                    onOpenShop();
                    return;
                  }
                  final box =
                      key.currentContext?.findRenderObject() as RenderBox?;
                  final pos = box != null
                      ? box.localToGlobal(
                          Offset(box.size.width / 2, box.size.height / 2))
                      : Offset.zero;
                  onPickFilling(opt, pos);
                },
                child: AnimatedScale(
                  scale: selected ? 1.12 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  child: FillingJarGraphic(
                    option: opt,
                    size: 56,
                    locked: !unlocked,
                    selected: selected,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }

    if (activeTool == DentalTool.bracePlacer) {
      return SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: kBracketOptions.map((opt) {
            final unlocked = gameState.isBracketUnlocked(opt);
            final selected = selectedBracket.id == opt.id;
            final key = jarKeys.putIfAbsent(opt.id, () => GlobalKey());

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: GestureDetector(
                key: key,
                onTap: () {
                  if (!unlocked) {
                    onOpenShop();
                    return;
                  }
                  final box =
                      key.currentContext?.findRenderObject() as RenderBox?;
                  final pos = box != null
                      ? box.localToGlobal(
                          Offset(box.size.width / 2, box.size.height / 2))
                      : Offset.zero;
                  onPickBracket(opt, pos);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.3, -0.3),
                      colors: [
                        Colors.white,
                        opt.bandColor.withValues(alpha: 0.28)
                      ],
                    ),
                    border: Border.all(
                      color: selected ? const Color(0xFFFFD32A) : Colors.white,
                      width: selected ? 3.2 : 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: opt.bandColor.withValues(alpha: 0.32),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    unlocked
                        ? _iconForBracketStyle(opt.style)
                        : Icons.lock_rounded,
                    color: unlocked ? opt.bandColor : Colors.grey,
                    size: 26,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }

    if (activeTool == DentalTool.toothpaste) {
      const flavors = [
        Color(0xFF4CE0B3),
        Color(0xFFFF7EB3),
        Color(0xFF54A0FF),
      ];
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: flavors.map((c) {
          final sel = selectedPasteColor.toARGB32() == c.toARGB32();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: GestureDetector(
              onTap: () => onPickPasteColor(c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.35, -0.35),
                    colors: [Colors.white, c],
                  ),
                  border: Border.all(
                    color: sel ? AppTheme.sunnyYellow : Colors.white,
                    width: sel ? 3.2 : 2.0,
                  ),
                  boxShadow: [
                    BoxShadow(color: c.withValues(alpha: 0.45), blurRadius: 8),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    }

    // Sticker Rafı
    final stickers = [
      (ToothSticker.star, Icons.star_rounded, const Color(0xFFFFD32A), true),
      (
        ToothSticker.diamond,
        Icons.diamond_rounded,
        const Color(0xFF00D2D3),
        gameState.hasStickersUnlocked
      ),
      (
        ToothSticker.paw,
        Icons.pets_rounded,
        const Color(0xFFFF5E99),
        gameState.hasStickersUnlocked
      ),
      (
        ToothSticker.heart,
        Icons.favorite_rounded,
        const Color(0xFFFF4757),
        gameState.hasStickersUnlocked
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: stickers.map((s) {
        final sel = selectedSticker == s.$1;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: GestureDetector(
            onTap: () => s.$4 ? onPickSticker(s.$1) : onOpenShop(),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color:
                      sel ? AppTheme.sunnyYellow : s.$3.withValues(alpha: 0.5),
                  width: sel ? 3 : 2,
                ),
              ),
              child: Icon(s.$4 ? s.$2 : Icons.lock_rounded,
                  color: s.$4 ? s.$3 : Colors.grey, size: 24),
            ),
          ),
        );
      }).toList(),
    );
  }

  IconData _iconForBracketStyle(BracketStyle style) {
    switch (style) {
      case BracketStyle.classic:
        return Icons.grid_view_rounded;
      case BracketStyle.star:
        return Icons.star_rounded;
      case BracketStyle.heart:
        return Icons.favorite_rounded;
      case BracketStyle.rainbow:
        return Icons.looks_rounded;
      case BracketStyle.crown:
        return Icons.emoji_events_rounded;
      case BracketStyle.snowflake:
        return Icons.ac_unit_rounded;
    }
  }
}
