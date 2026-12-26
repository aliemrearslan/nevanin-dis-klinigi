import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/cats_data.dart';
import '../data/levels_data.dart';
import '../data/shop_catalog.dart';
import '../models/cat_patient.dart';
import '../models/dental_models.dart';
import '../models/level_config.dart';
import '../services/game_state.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cat_mouth_painter.dart';
import '../widgets/currency_bar.dart';
import '../widgets/dental_tool_graphic.dart';
import '../widgets/rigged_3d_cat_widget.dart';
import '../widgets/sparkle_overlay.dart';
import '../widgets/tool_dock.dart';
import 'level_complete_dialog.dart';
import 'shop_screen.dart';

/// Verilen LevelConfig'e göre 12–16 gerçekçi dişi ve kademeli tedavi görevlerini oluşturur.
List<ToothState> buildTeethForLevel(LevelConfig level) {
  final rng = math.Random(level.levelNumber * 73 + 19);
  final total = level.totalTeeth;
  final teeth = List.generate(total, (i) {
    final isUpper = i < level.teethPerRow;
    final slot = isUpper ? i : i - level.teethPerRow;
    return ToothState(index: i, isUpper: isUpper, archSlot: slot);
  });

  List<int> shuffledIndices() {
    final list = List.generate(total, (i) => i);
    list.shuffle(rng);
    return list;
  }

  // 1. Çekilecek sallanan çürük dişler (Level 5+) — çekilecek dişleri önce ayır ki diğerleriyle çakışmasın!
  final extractedSet = <int>{};
  if (level.extractCount > 0) {
    final extractPool = shuffledIndices();
    for (int i = 0; i < math.min(level.extractCount, total); i++) {
      final idx = extractPool[i];
      teeth[idx].needsExtraction = true;
      extractedSet.add(idx);
    }
  }

  List<int> healthyPool() =>
      shuffledIndices().where((idx) => !extractedSet.contains(idx)).toList();

  // 2. Yemek artıkları (Cımbız)
  final debrisChoices = [
    DebrisType.fishbone,
    DebrisType.spinach,
    DebrisType.candyPiece
  ];
  final debrisIdx = healthyPool();
  for (int i = 0; i < math.min(level.debrisCount, debrisIdx.length); i++) {
    teeth[debrisIdx[i]].debris = debrisChoices[i % debrisChoices.length];
  }

  // 3. Sarı-kahverengi tartar ve lekeler (Tartar Aleti)
  final plaqueIdx = healthyPool();
  for (int i = 0; i < math.min(level.plaqueCount, plaqueIdx.length); i++) {
    teeth[plaqueIdx[i]].plaqueLevel = 0.78 + rng.nextDouble() * 0.22;
  }

  // 4. Canlı mikroplar (Mikrop Vakumu — Level 4+)
  if (level.enableGerms) {
    final germIdx = healthyPool();
    for (int i = 0; i < math.min(level.germTeethCount, germIdx.length); i++) {
      teeth[germIdx[i]].germCount = level.levelNumber >= 8 ? 2 : 1;
    }
  }

  // 5. Kızarmış / hassas diş etleri (Diş Eti Jeli — Level 4+)
  if (level.enableGumCare) {
    final gumIdx = healthyPool();
    final gumCount = math.min(3, gumIdx.length);
    for (int i = 0; i < gumCount; i++) {
      teeth[gumIdx[i]].hasInflamedGum = true;
    }
  }

  // 6. Kırık diş uçları (Kırık Diş Onarım Jeli — Level 7+)
  final brokenSet = <int>{};
  if (level.brokenCount > 0) {
    final brokenPool = healthyPool();
    for (int i = 0; i < math.min(level.brokenCount, brokenPool.length); i++) {
      final idx = brokenPool[i];
      teeth[idx].isBroken = true;
      brokenSet.add(idx);
    }
  }

  // 7. Belirgin çürük kraterleri & Röntgenle bulunan gizli çürükler (Level 2+ & Level 3+)
  final cavityPool =
      healthyPool().where((idx) => !brokenSet.contains(idx)).toList();
  int used = 0;
  for (int i = 0; i < math.min(level.cavityCount, cavityPool.length); i++) {
    teeth[cavityPool[used++]].hasCavity = true;
  }
  if (level.enableXray) {
    for (int i = 0; i < level.hiddenCavityCount && used < cavityPool.length; i++) {
      teeth[cavityPool[used++]].hasHiddenCavity = true;
    }
  }

  // 8. Ağız Kokusu Bulutları (Naneli Ferahlık Spreyi — Level 8+)
  if (level.enableBreathSpray) {
    final breathPool = healthyPool();
    for (int i = 0; i < math.min(3, breathPool.length); i++) {
      teeth[breathPool[i]].hasBadBreath = true;
    }
  }

  // 9. Sıralı Diş Teli hedefleri (1..N — Level 6+) ve Çarpık Diş açıları!
  int order = 1;
  final bracketIndices = <int>[];
  if (level.bracketCount > 0) {
    if (level.doubleArchBraces) {
      final upperCount =
          math.min(level.teethPerRow, (level.bracketCount / 2).ceil());
      final lowerCount =
          math.min(level.teethPerRow, level.bracketCount - upperCount);
      final upperStart = ((level.teethPerRow - upperCount) / 2).floor();
      final lowerStart = ((level.teethPerRow - lowerCount) / 2).floor();

      for (int s = upperStart; s < upperStart + upperCount; s++) {
        teeth[s].needsBracket = true;
        teeth[s].bracketOrder = order++;
        bracketIndices.add(s);
      }
      for (int s = lowerStart; s < lowerStart + lowerCount; s++) {
        final idx = level.teethPerRow + s;
        teeth[idx].needsBracket = true;
        teeth[idx].bracketOrder = order++;
        bracketIndices.add(idx);
      }
    } else {
      final count = math.min(level.teethPerRow, level.bracketCount);
      final start = ((level.teethPerRow - count) / 2).floor();
      for (int s = start; s < start + count; s++) {
        teeth[s].needsBracket = true;
        teeth[s].bracketOrder = order++;
        bracketIndices.add(s);
      }
    }
  }

  // Çarpık dişleri tel takılacak dişlere ata ki tel taktıkça gözle görülür şekilde düzelsinler!
  if (level.crookedCount > 0) {
    final crookedTargets = bracketIndices.isNotEmpty ? bracketIndices : healthyPool();
    for (int i = 0; i < math.min(level.crookedCount, crookedTargets.length); i++) {
      final idx = crookedTargets[i];
      teeth[idx].crookedAngle = (i.isEven ? 1 : -1) * (0.28 + (i % 3) * 0.05);
    }
  }

  return teeth;
}

class ClinicGameScreen extends StatefulWidget {
  final LevelConfig level;
  final GameState gameState;

  /// Bekleme koltuğundan doğrudan seçilen kedi varsa o kedi muayene edilir!
  final CatPatient? overrideCat;

  const ClinicGameScreen({
    super.key,
    required this.level,
    required this.gameState,
    this.overrideCat,
  });

  @override
  State<ClinicGameScreen> createState() => _ClinicGameScreenState();
}

class _ClinicGameScreenState extends State<ClinicGameScreen>
    with TickerProviderStateMixin {
  late CatPatient _cat;
  late List<ToothState> _teeth;

  DentalTool? _activeTool;
  DentalTool? _hintedTool;
  FillingOption? _loadedFilling;
  BracketOption _selectedBracket = kBracketOptions.first;
  ToothSticker _selectedSticker = ToothSticker.star;
  Color _selectedPasteColor = const Color(0xFF4CE0B3);

  CatMood _mood = CatMood.curious;
  String _floatingToast = '';
  bool _showToast = false;
  Timer? _toastTimer;

  // 3D Canlı Kafa/Göz Takibi & Çene Açılma Animasyonu
  Offset _lookTargetNorm = Offset.zero;
  late final AnimationController _jawAnim;

  // Tam ekran sürükleme koordinatları
  Offset? _dragRootPos;
  bool _isActivelyDragging = false;
  Offset? _heldToolRestPos;

  // Kavanozdan malanın ucuna uçan renkli macun aktarım animasyonu
  Offset? _scoopStartPos;
  Offset? _scoopEndPos;
  Color _scoopColor = const Color(0xFFFF5E99);
  bool _scoopIsRainbow = false;
  late final AnimationController _scoopTransferAnim;

  final List<FlyingDebrisEffect> _flyingDebris = [];

  int _mistakes = 0;
  int _elapsedSeconds = 0;
  Timer? _clockTimer;
  Timer? _moodResetTimer;
  Timer? _hintTimer;
  Timer? _jawOpenTimer;
  bool _completionShown = false;
  int? _lastJarHoverId;

  final ParticleController _particles = ParticleController();
  late final AnimationController _loopAnim;
  late final AnimationController _reactionAnim;
  String _reactionKind = 'none';

  final GlobalKey _rootStackKey = GlobalKey();
  final GlobalKey _canvasKey = GlobalKey();
  final Map<String, GlobalKey> _jarKeys = {};

  @override
  void initState() {
    super.initState();
    _loopAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _reactionAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _scoopTransferAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _jawAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
      value: 0.0,
    );

    _initLevel();
  }

  void _initLevel() {
    _cat = widget.overrideCat ?? getCatById(widget.level.catId);
    _teeth = buildTeethForLevel(widget.level);
    _activeTool = null;
    _loadedFilling = null;
    _selectedBracket = kBracketOptions.first;
    _hintedTool = null;
    _dragRootPos = null;
    _isActivelyDragging = false;
    _heldToolRestPos = null;
    _lookTargetNorm = Offset.zero;
    _flyingDebris.clear();
    _mistakes = 0;
    _elapsedSeconds = 0;
    _completionShown = false;
    _mood = CatMood.curious;

    SoundService.instance.playMeow();
    // Kedi koltukta ağzını 3D animasyonla "Aaaa!" diye kocaman açar!
    _jawAnim.value = 0.0;
    _jawOpenTimer?.cancel();
    _jawOpenTimer = Timer(const Duration(milliseconds: 220), () {
      if (mounted) _jawAnim.animateTo(1.0, curve: Curves.easeOutBack);
    });

    _flashMessage(
        'Tepsiden doğru aleti yukarı çekip kedinin dişlerine sürükle!');

    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_completionShown) {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _moodResetTimer?.cancel();
    _hintTimer?.cancel();
    _toastTimer?.cancel();
    _jawOpenTimer?.cancel();
    _loopAnim.dispose();
    _reactionAnim.dispose();
    _scoopTransferAnim.dispose();
    _jawAnim.dispose();
    _particles.dispose();
    super.dispose();
  }

  // ==================== DURUM HESAPLAMALARI ====================

  int get _remainingHidden => _teeth.where((t) => t.needsXray).length;
  int get _remainingDirt => _teeth
      .where((t) =>
          t.debris != DebrisType.none ||
          t.plaqueLevel > 0.05 ||
          t.germCount > 0)
      .length;
  int get _remainingDrill => _teeth.where((t) => t.needsDrilling).length;
  int get _remainingFillings => _teeth
      .where((t) =>
          t.needsFilling || (widget.level.enableUvLight && t.needsUvCure))
      .length;
  int get _remainingWash => _teeth.where((t) => !t.isRinsed).length;
  int get _remainingBraces =>
      _teeth.where((t) => t.needsBracket && !t.hasBracket).length;

  int? get _nextBracketOrder {
    int? lowest;
    for (final t in _teeth) {
      if (t.needsBracket && !t.hasBracket) {
        if (lowest == null || t.bracketOrder < lowest) {
          lowest = t.bracketOrder;
        }
      }
    }
    return lowest;
  }

  bool get _allCleanAndFilled =>
      _remainingHidden == 0 &&
      _remainingDirt == 0 &&
      _remainingDrill == 0 &&
      _remainingFillings == 0;

  bool get _readyForBraces => _allCleanAndFilled && _remainingWash == 0;

  bool get _allTreatmentDone => _readyForBraces && _remainingBraces == 0;

  void _updateLookTargetFromGlobal(Offset globalPos) {
    final box = _rootStackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || box.size.width <= 0 || box.size.height <= 0) return;
    final local = box.globalToLocal(globalPos);
    final nx = ((local.dx / box.size.width) * 2 - 1).clamp(-1.0, 1.0);
    final ny = ((local.dy / box.size.height) * 2 - 1).clamp(-1.0, 1.0);
    setState(() => _lookTargetNorm = Offset(nx, ny));
  }

  void _flashMessage(String msg) {
    setState(() {
      _floatingToast = msg;
      _showToast = true;
    });
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _showToast = false);
    });
  }

  void _triggerReaction(String kind, CatMood mood, {String? msg}) {
    setState(() {
      _reactionKind = kind;
      _mood = mood;
    });
    if (msg != null) _flashMessage(msg);
    _reactionAnim.forward(from: 0);
    _moodResetTimer?.cancel();
    _moodResetTimer = Timer(const Duration(milliseconds: 950), () {
      if (mounted && !_completionShown) {
        setState(() =>
            _mood = _allTreatmentDone ? CatMood.sparkle : CatMood.curious);
      }
    });
  }

  // ==================== KOORDİNAT DÖNÜŞÜMLERİ ====================

  Offset? _globalToRoot(Offset globalPos) {
    final box = _rootStackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    return box.globalToLocal(globalPos);
  }

  (Offset, Size)? _globalToCatCanvas(Offset globalPos) {
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    return (box.globalToLocal(globalPos), box.size);
  }

  // ==================== TEPSİDEN SÜRÜKLE-AL & KAVANOZ AKTARIMI ====================

  void _onToolTapFromTray(DentalTool tool, Offset globalCenter) {
    SoundService.instance.unlockAudioOnUserGesture();
    HapticFeedback.selectionClick();
    SoundService.instance.playPop();
    final rootPos = _globalToRoot(globalCenter);
    final rootBox =
        _rootStackKey.currentContext?.findRenderObject() as RenderBox?;
    final hoverPos = rootBox != null
        ? Offset(rootBox.size.width * 0.56, rootBox.size.height * 0.68)
        : rootPos;

    setState(() {
      if (_activeTool == tool && !_isActivelyDragging) {
        _activeTool = null;
        _heldToolRestPos = null;
      } else {
        _activeTool = tool;
        _heldToolRestPos = hoverPos;
        if (_hintedTool == tool) _hintedTool = null;
      }
    });

    if (_activeTool == DentalTool.fillingApplicator && _loadedFilling == null) {
      _flashMessage(
          'Sağda açılan renkli kavanozlardan bir macun seçip malaya al!');
    } else if (_activeTool == DentalTool.bracePlacer) {
      _flashMessage(
          'Sağdan braket şeklini seçip #${_nextBracketOrder ?? 1} numaralı dişe sürükle!');
    }
  }

  void _onToolDragStartFromTray(DentalTool tool, Offset globalPos) {
    SoundService.instance.unlockAudioOnUserGesture();
    HapticFeedback.lightImpact();
    final rootPos = _globalToRoot(globalPos);
    SoundService.instance.playPop();
    _updateLookTargetFromGlobal(globalPos);
    setState(() {
      _activeTool = tool;
      _isActivelyDragging = true;
      _dragRootPos = rootPos;
      _heldToolRestPos = rootPos;
      if (_hintedTool == tool) _hintedTool = null;
    });
    _processGlobalToolPosition(globalPos, isTap: true);
  }

  void _onToolDragUpdateFromTray(Offset globalPos) {
    final rootPos = _globalToRoot(globalPos);
    _updateLookTargetFromGlobal(globalPos);
    setState(() {
      _isActivelyDragging = true;
      _dragRootPos = rootPos;
    });
    _processGlobalToolPosition(globalPos, isTap: false);
  }

  void _onToolDragEndFromTray() {
    final keepShelfOpen = _activeTool == DentalTool.fillingApplicator ||
        _activeTool == DentalTool.bracePlacer;
    setState(() {
      _isActivelyDragging = false;
      _dragRootPos = null;
      _lastJarHoverId = null;
      if (!keepShelfOpen) {
        _activeTool = null;
        _heldToolRestPos = null;
      }
    });
  }

  void _onPickFillingFromJar(FillingOption option, Offset jarGlobalPos) {
    HapticFeedback.lightImpact();
    final start = _globalToRoot(jarGlobalPos);
    final rootBox =
        _rootStackKey.currentContext?.findRenderObject() as RenderBox?;
    final target = _dragRootPos ??
        _heldToolRestPos ??
        (rootBox != null
            ? Offset(rootBox.size.width * 0.52, rootBox.size.height * 0.66)
            : const Offset(200, 420));

    SoundService.instance.playFillingDrop();

    setState(() {
      _activeTool = DentalTool.fillingApplicator;
      _heldToolRestPos = target;
      _scoopStartPos = start ?? target;
      _scoopEndPos = target + const Offset(-16, -12);
      _scoopColor = option.primaryColor;
      _scoopIsRainbow = option.isRainbow;
    });

    _scoopTransferAnim.forward(from: 0).then((_) {
      if (!mounted) return;
      setState(() => _loadedFilling = option);
      SoundService.instance.playPop();
      _particles.spawnBurst(
        _scoopEndPos ?? target,
        kind: ParticleKind.sparkle,
        count: 14,
        baseColor: option.primaryColor,
      );
      _flashMessage(
          '${option.name} malaya aktarıldı! Temizlenmiş çürük yuvasına sür!');
    });
  }

  void _onPickBracketFromBox(BracketOption option, Offset podGlobalPos) {
    HapticFeedback.lightImpact();
    final start = _globalToRoot(podGlobalPos);
    final rootBox =
        _rootStackKey.currentContext?.findRenderObject() as RenderBox?;
    final target = _dragRootPos ??
        _heldToolRestPos ??
        (rootBox != null
            ? Offset(rootBox.size.width * 0.52, rootBox.size.height * 0.66)
            : const Offset(200, 420));

    SoundService.instance.playPop();
    setState(() {
      _activeTool = DentalTool.bracePlacer;
      _heldToolRestPos = target;
      _scoopStartPos = start ?? target;
      _scoopEndPos = target + const Offset(-16, -12);
      _scoopColor = option.bandColor;
      _scoopIsRainbow = option.isRainbow;
    });

    _scoopTransferAnim.forward(from: 0).then((_) {
      if (!mounted) return;
      setState(() => _selectedBracket = option);
      _particles.spawnBurst(
        _scoopEndPos ?? target,
        kind: ParticleKind.sparkle,
        count: 10,
        baseColor: option.bandColor,
      );
      _flashMessage(
          '${option.name} maşaya takıldı! #${_nextBracketOrder ?? 1} numaralı dişe koy!');
    });
  }

  void _processGlobalToolPosition(Offset globalPos, {required bool isTap}) {
    if (_activeTool == null) return;

    if (_activeTool == DentalTool.fillingApplicator) {
      for (int i = 0; i < kFillingOptions.length; i++) {
        final opt = kFillingOptions[i];
        final key = _jarKeys[opt.id];
        final box = key?.currentContext?.findRenderObject() as RenderBox?;
        if (box != null) {
          final rect = box.localToGlobal(Offset.zero) & box.size;
          if (rect.inflate(6).contains(globalPos)) {
            if (_lastJarHoverId != i &&
                widget.gameState.isFillingUnlocked(opt)) {
              _lastJarHoverId = i;
              _onPickFillingFromJar(opt, rect.center);
            }
            return;
          }
        }
      }
    }

    final conv = _globalToCatCanvas(globalPos);
    if (conv == null) return;
    final (catLocal, catSize) = conv;
    _applyToolAtCatCanvas(catLocal, catSize, isTap: isTap);
  }

  /// Alet ağız üzerinde aktif sürüklenirken anlık gerçekçi alet seslerini (su, fırç-fırç, tır-tır, matkap, vakum) çalar
  void _playActiveToolAmbientSound(DentalTool tool) {
    switch (tool) {
      case DentalTool.waterSprayer:
        SoundService.instance.playWaterSpray();
        break;
      case DentalTool.toothbrush:
        SoundService.instance.playBrushScrub();
        break;
      case DentalTool.scaler:
        SoundService.instance.playTartarTirTir();
        break;
      case DentalTool.drill:
        SoundService.instance.playDrill();
        break;
      case DentalTool.germVacuum:
        SoundService.instance.playVacuum();
        break;
      case DentalTool.uvLight:
        SoundService.instance.playUvHum();
        break;
      default:
        break;
    }
  }

  void _applyToolAtCatCanvas(Offset localPos, Size canvasSize,
      {required bool isTap}) {
    SoundService.instance.unlockAudioOnUserGesture();
    if (_activeTool == null) {
      if (isTap) {
        SoundService.instance.playMeow();
        _triggerReaction('bounce', CatMood.happy,
            msg: 'Alttaki 3D tepsiden bir alet tutup sürükle!');
      }
      return;
    }

    // Aktif alet ağız alanında sürükleniyorsa gerçekçi alet sesi hemen duyulsun!
    if (!isTap) {
      _playActiveToolAmbientSound(_activeTool!);
    }

    final parallax =
        Offset(_lookTargetNorm.dx * 14.0, _lookTargetNorm.dy * 9.0);
    final rects = computeRiggedToothRects(
      canvasSize,
      widget.level.teethPerRow,
      jawOpen: _jawAnim.value,
      headParallax: parallax,
    );
    final hitBoost =
        _activeTool == DentalTool.germVacuum && widget.gameState.hasTurboVacuum
            ? 16.0
            : 6.0;

    int? hitIndex;
    for (int i = 0; i < rects.length && i < _teeth.length; i++) {
      if (rects[i].inflate(hitBoost).contains(localPos)) {
        hitIndex = i;
        break;
      }
    }

    if (hitIndex == null) return;
    final idx = hitIndex;
    final tooth = _teeth[idx];
    final center = rects[idx].center;

    final catBox = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    final rootCenter = catBox != null
        ? (_globalToRoot(catBox.localToGlobal(center)) ?? center)
        : center;

    switch (_activeTool!) {
      case DentalTool.xrayScanner:
        if (tooth.needsXray) {
          HapticFeedback.mediumImpact();
          setState(() {
            tooth.xrayRevealed = true;
            tooth.hasCavity = true;
          });
          SoundService.instance.playXrayBeep();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.sparkle,
              count: 14,
              baseColor: const Color(0xFF00E5FF));
          _triggerReaction('bounce', CatMood.happy,
              msg: 'Gizli çürük tespit edildi!');
        }
        break;

      case DentalTool.tweezers:
        if (tooth.debris != DebrisType.none) {
          HapticFeedback.lightImpact();
          final removed = tooth.debris;
          setState(() {
            tooth.debris = DebrisType.none;
            _flyingDebris.add(
              FlyingDebrisEffect(
                type: removed,
                start: center,
                velocity: Offset((idx.isEven ? -1 : 1) * 140.0, -240.0),
                createdAt: DateTime.now(),
              ),
            );
            _flyingDebris.removeWhere(
              (f) =>
                  DateTime.now().difference(f.createdAt).inMilliseconds > 800,
            );
          });
          SoundService.instance.playPop();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.sparkle, count: 10);
          _triggerReaction('bounce', CatMood.happy,
              msg: 'Yemek artığı fırlayıp çıktı!');
        } else if (isTap &&
            (tooth.plaqueLevel > 0.05 ||
                tooth.germCount > 0 ||
                tooth.hasCavity)) {
          _wrongToolFeedback(
              'Cımbız bunun için uygun değil, başka bir alet dene!');
        }
        break;

      case DentalTool.scaler:
        if (tooth.plaqueLevel > 0.05) {
          final step = (0.14 / widget.level.plaqueToughness).clamp(0.05, 0.22);
          setState(() {
            tooth.plaqueLevel = (tooth.plaqueLevel - step).clamp(0.0, 1.0);
          });
          SoundService.instance.playTartarTirTir();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.sparkle,
              count: 3,
              baseColor: const Color(0xFFE0AE3A));
          if (tooth.plaqueLevel <= 0.05) {
            HapticFeedback.lightImpact();
            tooth.plaqueLevel = 0.0;
            _particles.spawnBurst(rootCenter,
                kind: ParticleKind.sparkle, count: 14, baseColor: Colors.white);
            _triggerReaction('bounce', CatMood.happy,
                msg: 'Tartar ve lekeler tertemiz kazındı!');
          } else {
            _triggerReaction('tickle', CatMood.wince);
          }
        } else if (isTap &&
            (tooth.debris != DebrisType.none || tooth.germCount > 0)) {
          _wrongToolFeedback('Tartar aleti buna etki etmiyor!');
        }
        break;

      case DentalTool.germVacuum:
        if (tooth.germCount > 0) {
          HapticFeedback.lightImpact();
          setState(() => tooth.germCount = math.max(0, tooth.germCount - 1));
          SoundService.instance.playVacuum();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.sparkle,
              count: 12,
              baseColor: const Color(0xFF7BED9F));
          _triggerReaction('tickle', CatMood.tickled,
              msg: 'Vuuuş! Mikrop vakuma çekildi!');
        } else if (isTap &&
            (tooth.debris != DebrisType.none || tooth.plaqueLevel > 0.05)) {
          _wrongToolFeedback('Vakum yalnızca mikropları çeker!');
        }
        break;

      case DentalTool.drill:
        if (tooth.needsDrilling) {
          if (tooth.debris != DebrisType.none || tooth.germCount > 0) {
            if (isTap)
              _wrongToolFeedback(
                  'Önce bu dişteki yemek artığı ve mikropları temizle!');
            break;
          }
          setState(() {
            tooth.decayCleanProgress =
                (tooth.decayCleanProgress + 0.14).clamp(0.0, 1.0);
          });
          SoundService.instance.playDrill();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.sparkle,
              count: 4,
              baseColor: const Color(0xFF8D6E63));
          if (tooth.decayCleanProgress >= 1.0) {
            HapticFeedback.mediumImpact();
            SoundService.instance.playPop();
            _particles.spawnBurst(rootCenter,
                kind: ParticleKind.sparkle,
                count: 14,
                baseColor: const Color(0xFF74B9FF));
            _triggerReaction('bounce', CatMood.happy,
                msg:
                    'Çürük oyulup temizlendi! Artık Dolgu Malasıyla renkli dolgu yapabilirsin!');
          } else {
            _triggerReaction('tickle', CatMood.wince);
          }
        } else if (isTap) {
          _wrongToolFeedback(
              'Diş Matkabı sadece koyu çürükleri oyup temizler!');
        }
        break;

      case DentalTool.fillingApplicator:
        if (tooth.needsDrilling) {
          if (isTap)
            _wrongToolFeedback(
                'Önce koyu çürüğü Diş Matkabı ile temizlemelisin!');
          break;
        }
        if (_loadedFilling == null) {
          if (isTap) {
            SoundService.instance.playOops();
            _flashMessage(
                'Önce sağdaki kavanozlardan renkli dolgu macunu almalısın!');
          }
          break;
        }
        if (tooth.needsFilling) {
          HapticFeedback.mediumImpact();
          final usedFill = _loadedFilling!;
          setState(() {
            tooth.appliedFilling = usedFill;
            if (!widget.level.enableUvLight) {
              tooth.uvCureProgress = 1.0;
            }
            _loadedFilling = null;
          });
          SoundService.instance.playFillingDrop();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.sparkle,
              count: 16,
              baseColor: usedFill.primaryColor);
          _triggerReaction(
            'bounce',
            CatMood.happy,
            msg: _teeth.any((t) => t.needsFilling)
                ? 'Süper dolgu! Yeni çürük için sağdaki kavanozlardan yine renk al!'
                : widget.level.enableUvLight
                    ? 'Dolgular hazır! Şimdi UV Işığı ile sertleştir!'
                    : 'Tüm çürükler rengarenk doldu!',
          );
        } else if (isTap) {
          _wrongToolFeedback('Bu dişte dolguya hazır temizlenmiş boşluk yok.');
        }
        break;

      case DentalTool.uvLight:
        if (tooth.needsUvCure) {
          final step = 0.14 * widget.gameState.uvSpeedMultiplier;
          setState(() {
            tooth.uvCureProgress =
                (tooth.uvCureProgress + step).clamp(0.0, 1.0);
          });
          SoundService.instance.playUvHum();
          if (tooth.uvCureProgress >= 1.0) {
            HapticFeedback.lightImpact();
            _particles.spawnBurst(rootCenter,
                kind: ParticleKind.sparkle,
                count: 14,
                baseColor: const Color(0xFF00E5FF));
            _triggerReaction('bounce', CatMood.happy,
                msg: 'Dolgu elmas gibi sertleşti!');
          }
        } else if (isTap) {
          _wrongToolFeedback('UV ışığı taze dolguların üzerinde tutulur!');
        }
        break;

      case DentalTool.toothpaste:
        if (!_allCleanAndFilled) {
          if (isTap)
            _wrongToolFeedback('Önce tüm kir, çürük ve dolguları tamamla!');
          break;
        }
        if (!tooth.hasToothpaste) {
          HapticFeedback.selectionClick();
          setState(() {
            tooth.hasToothpaste = true;
            tooth.pasteColor = _selectedPasteColor;
          });
          SoundService.instance.playPasteSqueeze();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.bubble,
              count: 6,
              baseColor: _selectedPasteColor);
        }
        break;

      case DentalTool.toothbrush:
        if (!tooth.hasToothpaste) {
          if (isTap) _wrongToolFeedback('Önce dişlere macun sürmelisin!');
          break;
        }
        if (tooth.needsBrushing) {
          final step = 0.10 * widget.gameState.brushSpeedMultiplier;
          setState(() {
            tooth.brushProgress = (tooth.brushProgress + step).clamp(0.0, 1.0);
            tooth.foamLevel = (tooth.foamLevel + step * 1.1).clamp(0.0, 1.0);
          });
          SoundService.instance.playBrushScrub();
          _particles.spawnBurst(
            rootCenter,
            kind: ParticleKind.bubble,
            count: 3,
            baseColor:
                widget.gameState.isRainbowBrushEquipped ? null : Colors.white,
          );
          if (tooth.brushProgress >= 1.0) {
            _triggerReaction('tickle', CatMood.tickled);
          }
        }
        break;

      case DentalTool.waterSprayer:
        if (tooth.needsRinsing) {
          final step = 0.14 * widget.gameState.sprayerSpeedMultiplier;
          setState(() {
            tooth.foamLevel = (tooth.foamLevel - step).clamp(0.0, 1.0);
            if (tooth.foamLevel <= 0.05) {
              tooth.foamLevel = 0.0;
              tooth.isRinsed = true;
            }
          });
          SoundService.instance.playWaterSpray();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.water,
              count: 4,
              baseColor: const Color(0xFF45AAF2));
          if (tooth.isRinsed) {
            _particles.spawnBurst(rootCenter,
                kind: ParticleKind.sparkle, count: 10, baseColor: Colors.white);
            if (_remainingWash == 0) {
              HapticFeedback.mediumImpact();
              SoundService.instance.playStageClear();
              _triggerReaction('bounce', CatMood.happy,
                  msg: 'Dişler bembeyaz parlıyor! Sıra diş tellerinde!');
            }
          }
        } else if (isTap && !tooth.isRinsed) {
          _wrongToolFeedback('Önce macunlayıp köpürterek fırçala, sonra yıka!');
        }
        break;

      case DentalTool.bracePlacer:
        if (!_readyForBraces) {
          if (isTap)
            _wrongToolFeedback(
                'Önce temizlik, dolgu ve yıkamayı bitirmelisin!');
          break;
        }
        final expected = _nextBracketOrder;
        if (tooth.needsBracket && !tooth.hasBracket) {
          if (tooth.bracketOrder == expected) {
            HapticFeedback.lightImpact();
            setState(() {
              tooth.hasBracket = true;
              tooth.appliedBracket = _selectedBracket;
            });
            SoundService.instance.playBraceNote(tooth.bracketOrder - 1);
            _particles.spawnBurst(rootCenter,
                kind: ParticleKind.sparkle,
                count: 12,
                baseColor: _selectedBracket.bandColor);
            if (_remainingBraces == 0) {
              SoundService.instance.playStageClear();
              SoundService.instance.playPurr();
              _particles.spawnBurst(rootCenter,
                  kind: ParticleKind.heart,
                  count: 16,
                  baseColor: AppTheme.primaryPink);
              _triggerReaction('bounce', CatMood.sparkle,
                  msg: 'Muhteşem! Tüm diş telleri sırayla takıldı!');
            } else {
              _triggerReaction('bounce', CatMood.happy);
            }
          } else if (isTap) {
            _wrongToolFeedback(
                'Sırayla gidelim! Önce #$expected numaralı dişe tak.');
          }
        }
        break;

      case DentalTool.stickerPlacer:
        if (!tooth.isRinsed) {
          if (isTap) _wrongToolFeedback('Önce bu dişi fırçalayıp yıkamalısın!');
          break;
        }
        if (tooth.sticker != _selectedSticker) {
          HapticFeedback.selectionClick();
          setState(() => tooth.sticker = _selectedSticker);
          SoundService.instance.playPop();
          _particles.spawnBurst(rootCenter,
              kind: ParticleKind.sparkle,
              count: 10,
              baseColor: AppTheme.sunnyYellow);
          _triggerReaction('bounce', CatMood.happy);
        }
        break;

      case DentalTool.gumGel:
      case DentalTool.toothExtractor:
      case DentalTool.implantPlacer:
      case DentalTool.repairGel:
      case DentalTool.breathSpray:
        break;
    }
  }

  void _wrongToolFeedback(String msg) {
    HapticFeedback.vibrate();
    _mistakes++;
    SoundService.instance.playOops();
    _triggerReaction('shake', CatMood.oops, msg: msg);
  }

  void _showOptionalHint() {
    DentalTool needed;
    String text;

    if (_teeth.any((t) => t.needsXray)) {
      needed = DentalTool.xrayScanner;
      text = 'Gizli çürük var! Röntgeni sürükleyip dişleri tara.';
    } else if (_teeth.any((t) => t.debris != DebrisType.none)) {
      needed = DentalTool.tweezers;
      text = 'Yemek artıklarını Cımbız ile çekip çıkar!';
    } else if (_teeth.any((t) => t.plaqueLevel > 0.05)) {
      needed = DentalTool.scaler;
      text = 'Sarı-kahverengi tartar lekelerini Tartar Aletiyle kazı!';
    } else if (_teeth.any((t) => t.germCount > 0)) {
      needed = DentalTool.germVacuum;
      text = 'Zıplayan mikropları Mikrop Vakumuyla çek!';
    } else if (_teeth.any((t) => t.needsDrilling)) {
      needed = DentalTool.drill;
      text = 'Koyu çürükleri önce 3D Diş Matkabı ile temizle!';
    } else if (_teeth.any((t) => t.needsFilling)) {
      needed = DentalTool.fillingApplicator;
      text =
          'Dolgu Malasını al, sağdaki kavanozdan macun seçip temiz yuvaya sür!';
    } else if (widget.level.enableUvLight && _teeth.any((t) => t.needsUvCure)) {
      needed = DentalTool.uvLight;
      text = 'Taze dolguları UV Işığıyla parlatıp sertleştir!';
    } else if (_teeth.any((t) => !t.hasToothpaste)) {
      needed = DentalTool.toothpaste;
      text = 'Önce tüm dişlere Diş Macunu sık!';
    } else if (_teeth.any((t) => t.needsBrushing)) {
      needed = DentalTool.toothbrush;
      text = 'Diş Fırçasını ileri-geri sürükleyip köpürt!';
    } else if (_teeth.any((t) => t.needsRinsing)) {
      needed = DentalTool.waterSprayer;
      text = 'Köpükleri Su Spreyi ile yıkayıp durula!';
    } else if (_remainingBraces > 0) {
      needed = DentalTool.bracePlacer;
      text =
          'Diş Teli maşasıyla #${_nextBracketOrder!} numaradan başlayarak sırayla tel tak!';
    } else {
      SoundService.instance.playPurr();
      _flashMessage('Her şey tertemiz! Fotoğraf çekip leveli bitirebilirsin!');
      return;
    }

    SoundService.instance.playPop();
    setState(() => _hintedTool = needed);
    _flashMessage(text);
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _hintedTool = null);
    });
  }

  Future<void> _finishTreatment() async {
    if (_completionShown) return;
    _completionShown = true;
    _clockTimer?.cancel();

    setState(() {
      _mood = CatMood.sparkle;
      _activeTool = null;
      _dragRootPos = null;
      _heldToolRestPos = null;
      _isActivelyDragging = false;
    });

    SoundService.instance.playLevelComplete();
    SoundService.instance.playPurr();

    final box = _rootStackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      final center = Offset(box.size.width / 2, box.size.height * 0.40);
      _particles.spawnBurst(center, kind: ParticleKind.confetti, count: 55);
      _particles.spawnBurst(center,
          kind: ParticleKind.heart, count: 18, baseColor: AppTheme.primaryPink);
    }

    int stars = 3;
    if (_elapsedSeconds > widget.level.targetSeconds * 1.45 || _mistakes >= 7) {
      stars = 1;
    } else if (_elapsedSeconds > widget.level.targetSeconds || _mistakes >= 4) {
      stars = 2;
    }

    final coinsEarned = widget.level.rewardCoins + (stars == 3 ? 40 : 0);
    final gemsEarned = widget.level.rewardGems + (stars == 3 ? 1 : 0);

    await widget.gameState.completeLevel(
      levelNumber: widget.level.levelNumber,
      starsEarned: stars,
      coinsEarned: coinsEarned,
      gemsEarned: gemsEarned,
    );

    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    final hasNext = widget.level.levelNumber < kLevels.length;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => LevelCompleteDialog(
        level: widget.level,
        cat: _cat,
        stars: stars,
        coinsEarned: coinsEarned,
        gemsEarned: gemsEarned,
        elapsedSeconds: _elapsedSeconds,
        hasNextLevel: hasNext,
        onNextLevel: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ClinicGameScreen(
                level: kLevels[widget.level.levelNumber],
                gameState: widget.gameState,
              ),
            ),
          );
        },
        onReplay: () {
          Navigator.of(ctx).pop();
          setState(_initLevel);
        },
        onBackToMap: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _openShop() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShopScreen(gameState: widget.gameState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final floatingToolPos =
        _isActivelyDragging ? _dragRootPos : _heldToolRestPos;

    return Scaffold(
      body: MouseRegion(
        onHover: (e) => _updateLookTargetFromGlobal(e.position),
        child: Stack(
          key: _rootStackKey,
          fit: StackFit.expand,
          children: [
            // 1. 3D Diş Kliniği Odası Arka Planı
            Image.asset(
              'assets/images/clinic_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF9BE7FF),
                      Color(0xFFE6FAFF),
                      Color(0xFFFFF5FA)
                    ],
                  ),
                ),
              ),
            ),

            // 2. Ana Klinik Katmanı
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Üst Oyun HUD Barı
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.14),
                                    blurRadius: 8),
                              ],
                            ),
                            child: const Icon(Icons.arrow_back_rounded,
                                color: AppTheme.primaryPink, size: 20),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            'Lv.${widget.level.levelNumber} • ${_cat.name}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.deepInk,
                            ),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _showOptionalHint,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.sunnyYellow,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.14),
                                    blurRadius: 6),
                              ],
                            ),
                            child: const Icon(Icons.lightbulb_rounded,
                                size: 19, color: AppTheme.deepInk),
                          ),
                        ),
                        const SizedBox(width: 6),
                        CurrencyBar(
                          gameState: widget.gameState,
                          onShopTap: _openShop,
                          showAudioControls: false,
                        ),
                      ],
                    ),
                  ),

                  // Kompakt Klinik Görev Sayaçları
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      alignment: WrapAlignment.center,
                      children: [
                        if (widget.level.enableXray)
                          _MiniCounterBadge(
                              icon: Icons.radar_rounded,
                              count: _remainingHidden,
                              color: const Color(0xFF00A8FF)),
                        _MiniCounterBadge(
                            icon: Icons.bug_report_rounded,
                            count: _remainingDirt,
                            color: const Color(0xFFFF9F43)),
                        _MiniCounterBadge(
                            icon: Icons.build_circle_rounded,
                            count: _remainingDrill,
                            color: const Color(0xFF00A8CC)),
                        _MiniCounterBadge(
                            icon: Icons.palette_rounded,
                            count: _remainingFillings,
                            color: AppTheme.primaryPink),
                        _MiniCounterBadge(
                            icon: Icons.water_drop_rounded,
                            count: _remainingWash,
                            color: const Color(0xFF2E86DE)),
                        _MiniCounterBadge(
                            icon: Icons.auto_awesome_rounded,
                            count: _remainingBraces,
                            color: AppTheme.berryPurple),
                      ],
                    ),
                  ),

                  // GERÇEK ZAMANLI 3D EKLEMLİ, NEFES ALAN, GÖZ TAKİPLİ & ÇENE AÇAN CANLI KEDİ!
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final areaSize =
                            Size(constraints.maxWidth, constraints.maxHeight);

                        Offset? catPointerLocal;
                        if (_isActivelyDragging && _dragRootPos != null) {
                          final rootBox = _rootStackKey.currentContext
                              ?.findRenderObject() as RenderBox?;
                          final catBox = _canvasKey.currentContext
                              ?.findRenderObject() as RenderBox?;
                          if (rootBox != null && catBox != null) {
                            catPointerLocal = catBox.globalToLocal(
                                rootBox.localToGlobal(_dragRootPos!));
                          }
                        }

                        return GestureDetector(
                          key: _canvasKey,
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (d) {
                            _updateLookTargetFromGlobal(d.globalPosition);
                            final rootPos = _globalToRoot(d.globalPosition);
                            setState(() {
                              _dragRootPos = rootPos;
                              _isActivelyDragging = true;
                            });
                            _applyToolAtCatCanvas(d.localPosition, areaSize,
                                isTap: true);
                          },
                          onTapUp: (_) => setState(() {
                            _isActivelyDragging = false;
                            _dragRootPos = null;
                          }),
                          onPanStart: (d) {
                            _updateLookTargetFromGlobal(d.globalPosition);
                            final rootPos = _globalToRoot(d.globalPosition);
                            setState(() {
                              _dragRootPos = rootPos;
                              _isActivelyDragging = true;
                            });
                            _applyToolAtCatCanvas(d.localPosition, areaSize,
                                isTap: true);
                          },
                          onPanUpdate: (d) {
                            _updateLookTargetFromGlobal(d.globalPosition);
                            final rootPos = _globalToRoot(d.globalPosition);
                            setState(() {
                              _dragRootPos = rootPos;
                              _isActivelyDragging = true;
                            });
                            _applyToolAtCatCanvas(d.localPosition, areaSize,
                                isTap: false);
                          },
                          onPanEnd: (_) => setState(() {
                            _isActivelyDragging = false;
                            _dragRootPos = null;
                          }),
                          child: AnimatedBuilder(
                            animation: Listenable.merge([
                              _loopAnim,
                              _reactionAnim,
                              _jawAnim,
                              widget.gameState
                            ]),
                            builder: (_, __) {
                              double dx = 0;
                              double dy =
                                  math.sin(_loopAnim.value * math.pi * 2) * 2.5;
                              double reactScale = 1.0;

                              if (_reactionAnim.isAnimating) {
                                final t = _reactionAnim.value;
                                final decay = 1.0 - t;
                                if (_reactionKind == 'shake') {
                                  dx = math.sin(t * math.pi * 6) * 11.0 * decay;
                                } else if (_reactionKind == 'tickle') {
                                  dx = math.sin(t * math.pi * 8) * 4.0 * decay;
                                  dy -= math.sin(t * math.pi) * 4.0;
                                } else if (_reactionKind == 'bounce') {
                                  dy -= math.sin(t * math.pi) * 12.0;
                                  reactScale =
                                      1.0 + math.sin(t * math.pi) * 0.035;
                                }
                              }

                              // Gerçek 3D Perspektif Kafa Dönüş Matrisi (Yaw + Pitch)!
                              final matrix = Matrix4.identity()
                                ..setEntry(3, 2, 0.0012)
                                ..translate(dx, dy)
                                ..rotateY(_lookTargetNorm.dx * 0.14)
                                ..rotateX(-_lookTargetNorm.dy * 0.09)
                                ..scale(reactScale, reactScale);

                              return Transform(
                                alignment: Alignment.center,
                                transform: matrix,
                                child: CustomPaint(
                                  size: areaSize,
                                  painter: Rigged3DCatPainter(
                                    cat: _cat,
                                    teeth: _teeth,
                                    teethPerRow: widget.level.teethPerRow,
                                    mood: _mood,
                                    animPhase: _loopAnim.value,
                                    jawOpen: _jawAnim.value,
                                    lookTargetNorm: _lookTargetNorm,
                                    activeTool: _isActivelyDragging
                                        ? _activeTool
                                        : null,
                                    pointerLocal: catPointerLocal,
                                    nextBracketOrder: _nextBracketOrder,
                                    germSpeed: widget.level.germSpeed,
                                    isRainbowBrush:
                                        widget.gameState.isRainbowBrushEquipped,
                                    isGoldBrush:
                                        widget.gameState.isGoldBrushEquipped,
                                    showBracketGuides: _readyForBraces &&
                                        _activeTool == DentalTool.bracePlacer,
                                    flyingDebris: _flyingDebris,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  // Alt 3D Metalik Sürükle-Al Klinik Alet Tepsisi
                  AnimatedBuilder(
                    animation: widget.gameState,
                    builder: (_, __) => ToolDock(
                      level: widget.level,
                      gameState: widget.gameState,
                      activeTool: _activeTool,
                      isActivelyDragging: _isActivelyDragging,
                      hintedTool: _hintedTool,
                      loadedFilling: _loadedFilling,
                      selectedBracket: _selectedBracket,
                      selectedPasteColor: _selectedPasteColor,
                      allTreatmentDone: _allTreatmentDone,
                      onToolDragStart: _onToolDragStartFromTray,
                      onToolDragUpdate: _onToolDragUpdateFromTray,
                      onToolDragEnd: _onToolDragEndFromTray,
                      onToolTap: _onToolTapFromTray,
                      onFinishTreatment: _finishTreatment,
                    ),
                  ),
                ],
              ),
            ),

            // 3. Sağ Yandan Kayarak Açılan 3D Renkli Dolgu Kavanozları / Braket Kutusu
            Positioned(
              right: 0,
              top: MediaQuery.of(context).size.height * 0.22,
              child: AnimatedBuilder(
                animation: widget.gameState,
                builder: (_, __) => SideMaterialShelf(
                  activeTool: _activeTool,
                  gameState: widget.gameState,
                  loadedFilling: _loadedFilling,
                  selectedBracket: _selectedBracket,
                  selectedSticker: _selectedSticker,
                  selectedPasteColor: _selectedPasteColor,
                  jarKeys: _jarKeys,
                  onPickFilling: _onPickFillingFromJar,
                  onPickBracket: _onPickBracketFromBox,
                  onPickSticker: (s) {
                    SoundService.instance.playPop();
                    setState(() => _selectedSticker = s);
                  },
                  onPickPasteColor: (c) {
                    SoundService.instance.playPop();
                    setState(() => _selectedPasteColor = c);
                  },
                  onOpenShop: _openShop,
                ),
              ),
            ),

            // 4. Yumuşak Geçici Tepki/Bilgi Balonu
            Positioned(
              top: MediaQuery.of(context).padding.top + 82,
              left: 24,
              right: 24,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _showToast ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: _mood == CatMood.oops
                            ? const Color(0xFFFF4757).withValues(alpha: 0.92)
                            : AppTheme.deepInk.withValues(alpha: 0.84),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 8),
                        ],
                      ),
                      child: Text(
                        _floatingToast,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 5. Kavanozdan Elindeki Dolgu Malasının Ucuna Uçan Macun Animasyonu!
            AnimatedBuilder(
              animation: _scoopTransferAnim,
              builder: (_, __) {
                if (!_scoopTransferAnim.isAnimating ||
                    _scoopStartPos == null ||
                    _scoopEndPos == null) {
                  return const SizedBox.shrink();
                }
                final t =
                    Curves.easeInOutCubic.transform(_scoopTransferAnim.value);
                final pos = Offset.lerp(_scoopStartPos!, _scoopEndPos!, t)! +
                    Offset(0, -math.sin(t * math.pi) * 65.0);
                final size = 26.0 + math.sin(t * math.pi) * 12.0;

                return Positioned(
                  left: pos.dx - size / 2,
                  top: pos.dy - size / 2,
                  child: IgnorePointer(
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _scoopIsRainbow
                            ? const SweepGradient(
                                colors: [
                                  Color(0xFFFF5E99),
                                  Color(0xFFFFD32A),
                                  Color(0xFF2ED573),
                                  Color(0xFF45AAF2),
                                  Color(0xFFA55EEA),
                                ],
                              )
                            : RadialGradient(
                                center: const Alignment(-0.3, -0.3),
                                colors: [Colors.white, _scoopColor],
                              ),
                        boxShadow: [
                          BoxShadow(
                            color: _scoopColor.withValues(alpha: 0.75),
                            blurRadius: 14,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // 6. Elde Tutulan / Sürüklenen Canlı 3D Dişçi Aleti
            if (_activeTool != null &&
                floatingToolPos != null &&
                !(_isActivelyDragging && _activeTool == DentalTool.xrayScanner))
              AnimatedBuilder(
                animation: _loopAnim,
                builder: (_, __) {
                  final scrubWiggle = _isActivelyDragging &&
                          (_activeTool == DentalTool.toothbrush ||
                              _activeTool == DentalTool.scaler ||
                              _activeTool == DentalTool.drill)
                      ? math.sin(_loopAnim.value * math.pi * 32) *
                          (_activeTool == DentalTool.drill ? 0.08 : 0.16)
                      : 0.0;
                  final idleHover = !_isActivelyDragging
                      ? math.sin(_loopAnim.value * math.pi * 4) * 4.0
                      : 0.0;

                  return Positioned(
                    left: floatingToolPos.dx - 16,
                    top: floatingToolPos.dy - 18 + idleHover,
                    child: IgnorePointer(
                      child: Transform.rotate(
                        angle: scrubWiggle,
                        child: DentalToolGraphic(
                          tool: _activeTool!,
                          size: 94,
                          loadedFilling: _loadedFilling,
                          loadedBracket: _selectedBracket,
                          pasteColor: _selectedPasteColor,
                          isGoldBrush: widget.gameState.isGoldBrushEquipped,
                          isRainbowBrush:
                              widget.gameState.isRainbowBrushEquipped,
                          isTurboVacuum: widget.gameState.hasTurboVacuum,
                          isDiamondUv: widget.gameState.uvSpeedMultiplier > 1.0,
                        ),
                      ),
                    ),
                  );
                },
              ),

            // 7. Parçacık, Köpük, Su ve Konfeti Katmanı
            SparkleOverlay(controller: _particles),
          ],
        ),
      ),
    );
  }
}

class _MiniCounterBadge extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;

  const _MiniCounterBadge({
    required this.icon,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final done = count == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: done ? AppTheme.mintGreen : Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: done ? Colors.white : color, width: 1.6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_rounded : icon,
            size: 13,
            color: done ? Colors.white : color,
          ),
          if (!done) ...[
            const SizedBox(width: 3),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppTheme.deepInk,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
