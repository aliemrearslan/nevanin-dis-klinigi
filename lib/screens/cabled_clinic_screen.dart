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
import '../widgets/currency_bar.dart';
import '../widgets/dental_tool_graphic.dart';
import 'clinic_game_screen.dart';
import 'level_complete_dialog.dart';
import 'shop_screen.dart';

/// Örnek referans kalitesinde, 3–4 yaş çocuklar için adım adım kablolu dişçi kliniği!
/// - Gerçek Pixar/Nano Banana kedi karakteri koltukta otururken yumuşakça net ağız yakınına zoom yapar.
/// - Altta karmaşık alet tepsisi YOKTUR: Her adımın aleti sağdan esnek kırmızı dişçi kablosuyla
///   sırayla ekrana gelir, işi bitince geri çekilir ve sıradaki kablolu alet gelir!
/// - Çocuk duraksarsa sevimli beyaz çizgi-film eli (👆) tam dokunulacak dişi gösterir.
class CabledClinicScreen extends StatefulWidget {
  final LevelConfig level;
  final GameState gameState;
  final CatPatient? overrideCat;
  final DentalTool? initialQaTool;

  const CabledClinicScreen({
    super.key,
    required this.level,
    required this.gameState,
    this.overrideCat,
    this.initialQaTool,
  });

  @override
  State<CabledClinicScreen> createState() => _CabledClinicScreenState();
}

enum _ClinicStep {
  xray,
  tweezers,
  scaler,
  vacuum,
  drill,
  filling,
  uvLight,
  toothpaste,
  toothbrush,
  waterSprayer,
  braces,
  stickers,
}

class _WaterDrop {
  Offset pos;
  Offset vel;
  double size;
  double life;
  _WaterDrop({
    required this.pos,
    required this.vel,
    required this.size,
    this.life = 1.0,
  });
}

class _FlyingDebris {
  Offset pos;
  Offset vel;
  double rot;
  DebrisType type;
  double life;
  _FlyingDebris({
    required this.pos,
    required this.vel,
    required this.type,
    this.rot = 0,
    this.life = 1.0,
  });
}

class _SparkleDot {
  Offset position;
  Offset velocity;
  Color color;
  double size;
  double life;
  _SparkleDot({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    this.life = 1.0,
  });
}

class _FlyingPasteScoop {
  final Offset start;
  final Offset end;
  final FillingOption filling;
  double progress = 0;
  _FlyingPasteScoop({
    required this.start,
    required this.end,
    required this.filling,
  });
}

class _CabledClinicScreenState extends State<CabledClinicScreen>
    with TickerProviderStateMixin {
  late CatPatient _cat;
  late List<ToothState> _teeth;
  late List<_ClinicStep> _stepQueue;
  int _stepIndex = 0;

  late final AnimationController _loopCtrl;
  late final AnimationController _zoomCtrl;
  late final AnimationController _toolSlideCtrl;
  late final AnimationController _reactCtrl;

  // Kablolu aktif aletin konumu (ekran koordinatları)
  Offset _toolPos = Offset.zero;
  bool _toolPosInitialized = false;
  bool _isDraggingTool = false;
  DateTime _lastInteraction = DateTime.now();

  // Seçili yan malzemeler
  FillingOption? _loadedFilling;
  late BracketOption _selectedBracket;
  Color _selectedPasteColor = const Color(0xFF4CE0B3);
  _FlyingPasteScoop? _flyingScoop;

  // Sürüklenebilir sticker durumu
  ToothSticker? _draggingSticker;
  Offset _stickerDragPos = Offset.zero;

  // Efektler
  final List<_WaterDrop> _waterDrops = [];
  final List<_FlyingDebris> _flyingDebris = [];
  final List<_SparkleDot> _sparkles = [];
  final math.Random _rng = math.Random();

  // Klinik istatistikleri
  late DateTime _startedAt;
  int _mistakes = 0;
  bool _isFinished = false;
  bool _showFullCatPeek = false;
  double _shakeIntensity = 0;
  double _bounceIntensity = 0;
  bool _stepTransitioning = false;

  // Son hesaplanan diş konumları (dokunma/sürükleme eşleştirmesi için)
  final Map<int, Offset> _toothCenters = {};
  double _toothHitRadius = 28;
  Size _canvasSize = Size.zero;

  _ClinicStep get _currentStep =>
      _stepQueue[_stepIndex.clamp(0, _stepQueue.length - 1)];

  DentalTool get _currentTool => _toolForStep(_currentStep);

  DentalTool _toolForStep(_ClinicStep step) {
    switch (step) {
      case _ClinicStep.xray:
        return DentalTool.xrayScanner;
      case _ClinicStep.tweezers:
        return DentalTool.tweezers;
      case _ClinicStep.scaler:
        return DentalTool.scaler;
      case _ClinicStep.vacuum:
        return DentalTool.germVacuum;
      case _ClinicStep.drill:
        return DentalTool.drill;
      case _ClinicStep.filling:
        return DentalTool.fillingApplicator;
      case _ClinicStep.uvLight:
        return DentalTool.uvLight;
      case _ClinicStep.toothpaste:
        return DentalTool.toothpaste;
      case _ClinicStep.toothbrush:
        return DentalTool.toothbrush;
      case _ClinicStep.waterSprayer:
        return DentalTool.waterSprayer;
      case _ClinicStep.braces:
        return DentalTool.bracePlacer;
      case _ClinicStep.stickers:
        return DentalTool.bracePlacer;
    }
  }

  String _stepBadgeTitle(_ClinicStep step) {
    switch (step) {
      case _ClinicStep.xray:
        return 'Röntgen Tara';
      case _ClinicStep.tweezers:
        return 'Şeker & Yemekleri Al';
      case _ClinicStep.scaler:
        return 'Lekeleri Temizle';
      case _ClinicStep.vacuum:
        return 'Mikropları Çek';
      case _ClinicStep.drill:
        return 'Çürükleri Temizle';
      case _ClinicStep.filling:
        return 'Renkli Dolgu Yap';
      case _ClinicStep.uvLight:
        return 'UV Işıkla Kurut';
      case _ClinicStep.toothpaste:
        return 'Diş Macunu Sür';
      case _ClinicStep.toothbrush:
        return 'Fırçala & Köpürt';
      case _ClinicStep.waterSprayer:
        return 'Su ile Yıka';
      case _ClinicStep.braces:
        return 'Diş Teli Tak';
      case _ClinicStep.stickers:
        return 'Etiket Sürükle & Bitir!';
    }
  }

  @override
  void initState() {
    super.initState();
    _cat = widget.overrideCat ?? getCatById(widget.level.catId);
    _selectedBracket = kBracketOptions.first;
    _resetSession(playZoom: true);

    _loopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )
      ..addListener(_tick)
      ..repeat();

    _zoomCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _toolSlideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _reactCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    if (widget.initialQaTool != null) {
      // QA ekran görüntüsü için anında yakınlaşmış ve ilgili adımda aç
      _zoomCtrl.value = 1.0;
      _toolSlideCtrl.value = 1.0;
      _jumpToQaTool(widget.initialQaTool!);
    } else {
      Future<void>.delayed(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        SoundService.instance.playMeow();
        _zoomCtrl.forward().whenComplete(() {
          if (mounted) _toolSlideCtrl.forward();
        });
      });
    }
  }

  void _jumpToQaTool(DentalTool tool) {
    final idx = _stepQueue.indexWhere((s) => _toolForStep(s) == tool);
    if (idx >= 0) {
      _stepIndex = idx;
      if (tool == DentalTool.waterSprayer) {
        // Su spreyi önizlemesinde birkaç diş köpüklü görünsün
        for (final t in _teeth) {
          t.debris = DebrisType.none;
          t.plaqueLevel = 0;
          t.germCount = 0;
          t.hasToothpaste = true;
          t.brushProgress = 1.0;
          t.foamLevel = 0.85;
        }
      } else if (tool == DentalTool.fillingApplicator) {
        for (final t in _teeth) {
          t.debris = DebrisType.none;
          t.plaqueLevel = 0;
          if (t.hasCavity) t.decayCleanProgress = 1.0;
        }
      }
    }
  }

  void _resetSession({bool playZoom = false}) {
    _teeth = buildTeethForLevel(widget.level);
    _stepQueue = _buildStepQueue();
    _stepIndex = 0;
    _loadedFilling = null;
    _flyingScoop = null;
    _draggingSticker = null;
    _waterDrops.clear();
    _flyingDebris.clear();
    _sparkles.clear();
    _mistakes = 0;
    _isFinished = false;
    _stepTransitioning = false;
    _startedAt = DateTime.now();
    _lastInteraction = DateTime.now();
    _toolPosInitialized = false;
    if (!playZoom && mounted) {
      _toolSlideCtrl.forward(from: 0);
      setState(() {});
    }
  }

  List<_ClinicStep> _buildStepQueue() {
    final q = <_ClinicStep>[];
    if (widget.level.enableXray && _teeth.any((t) => t.hasHiddenCavity)) {
      q.add(_ClinicStep.xray);
    }
    if (_teeth.any((t) => t.debris != DebrisType.none)) {
      q.add(_ClinicStep.tweezers);
    }
    if (_teeth.any((t) => t.plaqueLevel > 0.05)) {
      q.add(_ClinicStep.scaler);
    }
    if (widget.level.enableGerms && _teeth.any((t) => t.germCount > 0)) {
      q.add(_ClinicStep.vacuum);
    }
    if (_teeth.any((t) => t.hasCavity || t.hasHiddenCavity)) {
      q.add(_ClinicStep.drill);
      q.add(_ClinicStep.filling);
      if (widget.level.enableUvLight) {
        q.add(_ClinicStep.uvLight);
      }
    }
    q.add(_ClinicStep.toothpaste);
    q.add(_ClinicStep.toothbrush);
    q.add(_ClinicStep.waterSprayer);
    if (_teeth.any((t) => t.needsBracket)) {
      q.add(_ClinicStep.braces);
    }
    q.add(_ClinicStep.stickers);
    return q;
  }

  @override
  void dispose() {
    _loopCtrl.dispose();
    _zoomCtrl.dispose();
    _toolSlideCtrl.dispose();
    _reactCtrl.dispose();
    super.dispose();
  }

  Offset _defaultToolRestPos(Size size) {
    // Örnek ekran #2'deki gibi sağ ağız kenarında bekleyen kablolu alet konumu!
    return Offset(size.width * 0.80, size.height * 0.56);
  }

  void _tick() {
    const dt = 1.0 / 60.0;
    bool changed = false;

    if (_shakeIntensity > 0) {
      _shakeIntensity = math.max(0, _shakeIntensity - dt * 2.8);
      changed = true;
    }
    if (_bounceIntensity > 0) {
      _bounceIntensity = math.max(0, _bounceIntensity - dt * 2.6);
      changed = true;
    }

    // Uçan dolgu macunu malaya aktarım animasyonu
    if (_flyingScoop != null) {
      _flyingScoop!.progress += dt * 3.0;
      if (_flyingScoop!.progress >= 1.0) {
        final filled = _flyingScoop!.filling;
        _flyingScoop = null;
        _loadedFilling = filled;
        SoundService.instance.playPop();
        _spawnSparkles(_toolPos, filled.primaryColor, 10);
      }
      changed = true;
    }

    // Su spreyi basılı tutulurken sürekli belirgin mavi damlalar fışkırsın!
    if (_isDraggingTool && _currentStep == _ClinicStep.waterSprayer) {
      final tip = _toolTipFromPos(_toolPos);
      for (int i = 0; i < 3; i++) {
        _waterDrops.add(
          _WaterDrop(
            pos: tip + Offset(-8 - _rng.nextDouble() * 14, (_rng.nextDouble() - 0.5) * 14),
            vel: Offset(-120 - _rng.nextDouble() * 140, -60 + _rng.nextDouble() * 130),
            size: 5.5 + _rng.nextDouble() * 6.5,
          ),
        );
      }
      changed = true;
    }

    // Su damlalarını hareket ettir
    for (int i = _waterDrops.length - 1; i >= 0; i--) {
      final d = _waterDrops[i];
      d.vel += const Offset(0, 380 * dt);
      d.pos += d.vel * dt;
      d.life -= dt * 1.9;
      if (d.life <= 0) _waterDrops.removeAt(i);
      changed = true;
    }

    // Fırlayan yemek artıkları
    for (int i = _flyingDebris.length - 1; i >= 0; i--) {
      final f = _flyingDebris[i];
      f.vel += const Offset(0, 620 * dt);
      f.pos += f.vel * dt;
      f.rot += dt * 7.5;
      f.life -= dt * 1.4;
      if (f.life <= 0) _flyingDebris.removeAt(i);
      changed = true;
    }

    // Pırıltılar
    for (int i = _sparkles.length - 1; i >= 0; i--) {
      final s = _sparkles[i];
      s.position += s.velocity * dt;
      s.life -= dt * 1.6;
      if (s.life <= 0) _sparkles.removeAt(i);
      changed = true;
    }

    // Alet bırakıldıysa yumuşakça sağ kenardaki bekleme noktasına süzülsün
    if (!_isDraggingTool && _toolPosInitialized && _canvasSize != Size.zero) {
      final rest = _defaultToolRestPos(_canvasSize);
      final delta = rest - _toolPos;
      if (delta.distance > 0.8) {
        _toolPos += delta * 0.14;
        changed = true;
      }
    }

    if (changed && mounted) setState(() {});
  }

  Offset _toolTipFromPos(Offset handlePos) {
    // Sağdan uzanan kablolu aletin çalışma ucu sol-üsttedir!
    return handlePos + const Offset(-42, -8);
  }

  void _spawnSparkles(Offset at, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final a = _rng.nextDouble() * math.pi * 2;
      final spd = 45 + _rng.nextDouble() * 110;
      _sparkles.add(
        _SparkleDot(
          position: at,
          velocity: Offset(math.cos(a) * spd, math.sin(a) * spd - 35),
          color: i.isEven ? color : Colors.white,
          size: 6 + _rng.nextDouble() * 7,
        ),
      );
    }
  }

  int? _nextBracketOrder() {
    int? lowest;
    for (final t in _teeth) {
      if (t.needsBracket && !t.hasBracket) {
        if (lowest == null || t.bracketOrder < lowest) lowest = t.bracketOrder;
      }
    }
    return lowest;
  }

  bool _toothNeedsCurrentStep(ToothState t) {
    switch (_currentStep) {
      case _ClinicStep.xray:
        return t.hasHiddenCavity && !t.xrayRevealed;
      case _ClinicStep.tweezers:
        return t.debris != DebrisType.none;
      case _ClinicStep.scaler:
        return t.plaqueLevel > 0.05;
      case _ClinicStep.vacuum:
        return t.germCount > 0;
      case _ClinicStep.drill:
        return t.hasCavity && t.decayCleanProgress < 1.0;
      case _ClinicStep.filling:
        return t.hasCavity && t.appliedFilling == null;
      case _ClinicStep.uvLight:
        return t.hasCavity && t.appliedFilling != null && t.uvCureProgress < 1.0;
      case _ClinicStep.toothpaste:
        return !t.hasToothpaste;
      case _ClinicStep.toothbrush:
        return t.brushProgress < 1.0;
      case _ClinicStep.waterSprayer:
        return !t.isRinsed;
      case _ClinicStep.braces:
        return t.needsBracket && !t.hasBracket && t.bracketOrder == _nextBracketOrder();
      case _ClinicStep.stickers:
        return false;
    }
  }

  Offset? _firstTargetToothPos() {
    for (final t in _teeth) {
      if (_toothNeedsCurrentStep(t)) {
        final pos = _toothCenters[t.index];
        if (pos != null) return pos;
      }
    }
    return null;
  }

  bool _isCurrentStepDone() {
    if (_currentStep == _ClinicStep.stickers) return false;
    return !_teeth.any(_toothNeedsCurrentStep);
  }

  void _advanceToNextStep({bool skipped = false}) {
    if (_stepTransitioning) return;
    if (_stepIndex >= _stepQueue.length - 1) {
      _completeLevel();
      return;
    }

    if (skipped) {
      // Atlanan adımın dişlerini otomatik tamamla ki sonraki adım temiz çalışsın
      for (final t in _teeth) {
        switch (_currentStep) {
          case _ClinicStep.xray:
            if (t.hasHiddenCavity) {
              t.xrayRevealed = true;
              t.hasCavity = true;
            }
            break;
          case _ClinicStep.tweezers:
            t.debris = DebrisType.none;
            break;
          case _ClinicStep.scaler:
            t.plaqueLevel = 0;
            break;
          case _ClinicStep.vacuum:
            t.germCount = 0;
            break;
          case _ClinicStep.drill:
            if (t.hasCavity) t.decayCleanProgress = 1.0;
            break;
          case _ClinicStep.filling:
            if (t.hasCavity && t.appliedFilling == null) {
              t.appliedFilling = kFillingOptions.first;
              if (!widget.level.enableUvLight) t.uvCureProgress = 1.0;
            }
            break;
          case _ClinicStep.uvLight:
            if (t.hasCavity) t.uvCureProgress = 1.0;
            break;
          case _ClinicStep.toothpaste:
            t.hasToothpaste = true;
            t.pasteColor = _selectedPasteColor;
            break;
          case _ClinicStep.toothbrush:
            t.brushProgress = 1.0;
            t.foamLevel = 1.0;
            break;
          case _ClinicStep.waterSprayer:
            t.foamLevel = 0;
            t.isRinsed = true;
            break;
          case _ClinicStep.braces:
            if (t.needsBracket) {
              t.hasBracket = true;
              t.appliedBracket = _selectedBracket;
            }
            break;
          case _ClinicStep.stickers:
            break;
        }
      }
    }

    _stepTransitioning = true;
    _isDraggingTool = false;
    SoundService.instance.playStageClear();
    _bounceIntensity = 1.0;

    // Mevcut kablolu aleti sağa geri çek -> sıradaki kablolu aleti sağdan getir!
    _toolSlideCtrl.reverse().whenComplete(() {
      if (!mounted) return;
      setState(() {
        _stepIndex = (_stepIndex + 1).clamp(0, _stepQueue.length - 1);
        _loadedFilling = null;
        _toolPos = _defaultToolRestPos(_canvasSize);
        _lastInteraction = DateTime.now();
        _stepTransitioning = false;
      });
      _toolSlideCtrl.forward();
    });
  }

  void _applyCurrentToolAt(Offset fingerPos, {required bool isTap}) {
    if (_stepTransitioning || _currentStep == _ClinicStep.stickers) return;
    _lastInteraction = DateTime.now();

    final tip = _toolTipFromPos(fingerPos);

    // Sürekli alet sesleri
    if (_currentStep == _ClinicStep.waterSprayer) {
      SoundService.instance.playWaterSpray();
    } else if (_currentStep == _ClinicStep.drill && !isTap) {
      SoundService.instance.playDrill();
    } else if (_currentStep == _ClinicStep.vacuum && !isTap) {
      SoundService.instance.playVacuum();
    } else if (_currentStep == _ClinicStep.uvLight && !isTap) {
      SoundService.instance.playUvHum();
    }

    // En yakın dişi bul
    ToothState? hitTooth;
    Offset? hitPos;
    double bestDist = _toothHitRadius * 1.38;
    for (final t in _teeth) {
      final c = _toothCenters[t.index];
      if (c == null) continue;
      final d = (c - tip).distance;
      if (d < bestDist) {
        bestDist = d;
        hitTooth = t;
        hitPos = c;
      }
    }
    if (hitTooth == null || hitPos == null) return;

    final t = hitTooth;
    final pos = hitPos;

    switch (_currentStep) {
      case _ClinicStep.xray:
        if (t.hasHiddenCavity && !t.xrayRevealed) {
          t.xrayRevealed = true;
          t.hasCavity = true;
          SoundService.instance.playXrayBeep();
          _spawnSparkles(pos, const Color(0xFF00E5FF), 14);
          _bounceIntensity = 0.8;
        }
        break;

      case _ClinicStep.tweezers:
        if (t.debris != DebrisType.none) {
          _flyingDebris.add(
            _FlyingDebris(
              pos: pos,
              vel: Offset((t.index.isEven ? -1 : 1) * 140.0, -260.0),
              type: t.debris,
            ),
          );
          t.debris = DebrisType.none;
          SoundService.instance.playPop();
          HapticFeedback.lightImpact();
          _spawnSparkles(pos, const Color(0xFFFFD32A), 12);
          _bounceIntensity = 0.85;
        }
        break;

      case _ClinicStep.scaler:
        if (t.plaqueLevel > 0.05) {
          SoundService.instance.playTartarTirTir();
          final step = (0.14 / widget.level.plaqueToughness).clamp(0.06, 0.22);
          t.plaqueLevel = (t.plaqueLevel - step).clamp(0.0, 1.0);
          _spawnSparkles(pos, const Color(0xFFE6B422), 3);
          if (t.plaqueLevel <= 0.05) {
            t.plaqueLevel = 0;
            SoundService.instance.playPop();
            _spawnSparkles(pos, Colors.white, 12);
            _bounceIntensity = 0.85;
          }
        }
        break;

      case _ClinicStep.vacuum:
        if (t.germCount > 0) {
          t.germCount = math.max(0, t.germCount - 1);
          SoundService.instance.playVacuum();
          _spawnSparkles(pos, const Color(0xFF4CD137), 12);
          _bounceIntensity = 0.75;
        }
        break;

      case _ClinicStep.drill:
        if (t.hasCavity && t.decayCleanProgress < 1.0) {
          SoundService.instance.playDrill();
          t.decayCleanProgress = (t.decayCleanProgress + 0.14).clamp(0.0, 1.0);
          _shakeIntensity = 0.35;
          _spawnSparkles(pos, const Color(0xFF8D6E63), 3);
          if (t.decayCleanProgress >= 1.0) {
            SoundService.instance.playPop();
            _spawnSparkles(pos, const Color(0xFF536DFE), 14);
            _bounceIntensity = 0.9;
          }
        }
        break;

      case _ClinicStep.filling:
        if (t.hasCavity && t.appliedFilling == null) {
          if (_loadedFilling == null) {
            if (isTap) {
              _mistakes++;
              SoundService.instance.playOops();
              _shakeIntensity = 0.5;
            }
            return;
          }
          t.appliedFilling = _loadedFilling;
          if (!widget.level.enableUvLight) t.uvCureProgress = 1.0;
          final col = _loadedFilling!.primaryColor;
          _loadedFilling = null;
          SoundService.instance.playFillingDrop();
          _spawnSparkles(pos, col, 16);
          _bounceIntensity = 0.95;
        }
        break;

      case _ClinicStep.uvLight:
        if (t.hasCavity && t.appliedFilling != null && t.uvCureProgress < 1.0) {
          SoundService.instance.playUvHum();
          t.uvCureProgress =
              (t.uvCureProgress + 0.14 * widget.gameState.uvSpeedMultiplier)
                  .clamp(0.0, 1.0);
          _spawnSparkles(pos, const Color(0xFF00E5FF), 3);
          if (t.uvCureProgress >= 1.0) {
            SoundService.instance.playPop();
            _spawnSparkles(pos, Colors.white, 12);
          }
        }
        break;

      case _ClinicStep.toothpaste:
        if (!t.hasToothpaste) {
          t.hasToothpaste = true;
          t.pasteColor = _selectedPasteColor;
          SoundService.instance.playPasteSqueeze();
          _spawnSparkles(pos, _selectedPasteColor, 6);
        }
        break;

      case _ClinicStep.toothbrush:
        if (t.brushProgress < 1.0) {
          SoundService.instance.playBrushScrub();
          final step = 0.11 * widget.gameState.brushSpeedMultiplier;
          t.brushProgress = (t.brushProgress + step).clamp(0.0, 1.0);
          t.foamLevel = (t.foamLevel + step * 1.15).clamp(0.0, 1.0);
          _spawnSparkles(pos, Colors.white, 3);
        }
        break;

      case _ClinicStep.waterSprayer:
        if (!t.isRinsed) {
          final step = 0.16 * widget.gameState.sprayerSpeedMultiplier;
          t.foamLevel = (t.foamLevel - step).clamp(0.0, 1.0);
          if (t.foamLevel <= 0.05) {
            t.foamLevel = 0;
            t.isRinsed = true;
            _spawnSparkles(pos, const Color(0xFF67E8FF), 12);
          }
        }
        break;

      case _ClinicStep.braces:
        final expected = _nextBracketOrder();
        if (t.needsBracket && !t.hasBracket) {
          if (t.bracketOrder == expected) {
            t.hasBracket = true;
            t.appliedBracket = _selectedBracket;
            SoundService.instance.playBraceNote(t.bracketOrder - 1);
            HapticFeedback.lightImpact();
            _spawnSparkles(pos, _selectedBracket.bandColor, 14);
            _bounceIntensity = 0.9;
          } else if (isTap) {
            _mistakes++;
            SoundService.instance.playOops();
            _shakeIntensity = 0.6;
          }
        }
        break;

      case _ClinicStep.stickers:
        break;
    }

    setState(() {});
    if (_isCurrentStepDone()) {
      Future<void>.delayed(const Duration(milliseconds: 260), () {
        if (mounted && _isCurrentStepDone()) _advanceToNextStep();
      });
    }
  }

  void _dropStickerAt(Offset dropPos, ToothSticker sticker) {
    ToothState? best;
    Offset? bestPos;
    double bestDist = _toothHitRadius * 1.45;
    for (final t in _teeth) {
      final c = _toothCenters[t.index];
      if (c == null) continue;
      final d = (c - dropPos).distance;
      if (d < bestDist) {
        bestDist = d;
        best = t;
        bestPos = c;
      }
    }
    if (best != null && bestPos != null) {
      setState(() {
        best!.sticker = sticker;
      });
      SoundService.instance.playPop();
      _spawnSparkles(bestPos, const Color(0xFFFFD32A), 14);
      _bounceIntensity = 0.9;
    }
  }

  Future<void> _completeLevel() async {
    if (_isFinished) return;
    _isFinished = true;
    SoundService.instance.playLevelComplete();
    SoundService.instance.playPurr();

    final elapsed = DateTime.now().difference(_startedAt).inSeconds.clamp(1, 999);
    int stars = 3;
    if (elapsed > widget.level.targetSeconds * 1.5 || _mistakes >= 7) {
      stars = 1;
    } else if (elapsed > widget.level.targetSeconds || _mistakes >= 4) {
      stars = 2;
    }
    final coins = widget.level.rewardCoins + (stars == 3 ? 40 : 0);
    final gems = widget.level.rewardGems + (stars == 3 ? 1 : 0);

    await widget.gameState.completeLevel(
      levelNumber: widget.level.levelNumber,
      starsEarned: stars,
      coinsEarned: coins,
      gemsEarned: gems,
    );

    if (!mounted) return;
    final hasNext = widget.level.levelNumber < kLevels.length;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => LevelCompleteDialog(
        level: widget.level,
        cat: _cat,
        stars: stars,
        coinsEarned: coins,
        gemsEarned: gems,
        elapsedSeconds: elapsed,
        hasNextLevel: hasNext,
        onNextLevel: () {
          Navigator.of(ctx).pop();
          final next = kLevels[widget.level.levelNumber];
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => CabledClinicScreen(
                level: next,
                gameState: widget.gameState,
              ),
            ),
          );
        },
        onReplay: () {
          Navigator.of(ctx).pop();
          _resetSession();
        },
        onBackToMap: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _openShop() {
    SoundService.instance.playPop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShopScreen(gameState: widget.gameState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC8F7F2),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          _canvasSize = size;
          if (!_toolPosInitialized && size.width > 0) {
            _toolPos = _defaultToolRestPos(size);
            _toolPosInitialized = true;
          }

          return AnimatedBuilder(
            animation: Listenable.merge([_loopCtrl, _zoomCtrl, _toolSlideCtrl]),
            builder: (context, _) {
              final zoomCurve = Curves.easeOutCubic.transform(_zoomCtrl.value);
              final effectiveZoom = _showFullCatPeek ? 0.22 : zoomCurve;
              final breath = math.sin(_loopCtrl.value * math.pi * 2);
              final shakeX = math.sin(_loopCtrl.value * math.pi * 24) * 9 * _shakeIntensity;
              final bounceY = -math.sin(_bounceIntensity * math.pi) * 14;

              // Kedi kafası koltuk başlığına doğal oturur, yakınlaştıkça ağız ekranın tam ortasını doldurur!
              final catBoxSize =
                  size.width * (0.96 + effectiveZoom * 0.56); // 0.96 -> 1.52x
              final catLeft = (size.width - catBoxSize) / 2 + shakeX;
              final mouthCenterNormY =
                  (_cat.mouthNormalizedRect.top + _cat.mouthNormalizedRect.bottom) * 0.5;
              final targetMouthScreenY = size.height * (0.55 + (1 - effectiveZoom) * 0.04);
              final catTop = targetMouthScreenY - catBoxSize * mouthCenterNormY + bounceY + breath * 2.5;

              final mouthRect = Rect.fromLTRB(
                catLeft + _cat.mouthNormalizedRect.left * catBoxSize,
                catTop + _cat.mouthNormalizedRect.top * catBoxSize,
                catLeft + _cat.mouthNormalizedRect.right * catBoxSize,
                catTop + _cat.mouthNormalizedRect.bottom * catBoxSize,
              );

              _computeToothCenters(mouthRect);

              // Çocuk 1.2 saniyedir dokunmuyorsa örnekteki gibi sevimli beyaz el rehberi belirir!
              final idleSecs =
                  DateTime.now().difference(_lastInteraction).inMilliseconds / 1000.0;
              final showHandGuide = !_isDraggingTool &&
                  !_stepTransitioning &&
                  _currentStep != _ClinicStep.stickers &&
                  _toolSlideCtrl.value > 0.95 &&
                  (idleSecs > 1.2 || widget.initialQaTool == DentalTool.tweezers);

              final targetToothPos = _firstTargetToothPos();

              // Kablolu aletin sağdan giriş animasyonu
              final slideT = Curves.easeOutBack.transform(_toolSlideCtrl.value.clamp(0.0, 1.0));
              final toolDrawPos = Offset(
                _toolPos.dx + (1.0 - slideT) * (size.width * 0.45),
                _toolPos.dy + math.sin(_loopCtrl.value * math.pi * 2) * (_isDraggingTool ? 0 : 4.5),
              );

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (d) {
                  SoundService.instance.unlockAudioOnUserGesture();
                  if (_currentStep == _ClinicStep.stickers) return;
                  setState(() {
                    _isDraggingTool = true;
                    _toolPos = d.localPosition + const Offset(28, 12);
                  });
                  _applyCurrentToolAt(_toolPos, isTap: true);
                },
                onPanUpdate: (d) {
                  if (_currentStep == _ClinicStep.stickers) return;
                  setState(() {
                    _isDraggingTool = true;
                    _toolPos = d.localPosition + const Offset(28, 12);
                  });
                  _applyCurrentToolAt(_toolPos, isTap: false);
                },
                onPanEnd: (_) {
                  setState(() => _isDraggingTool = false);
                },
                onTapDown: (d) {
                  SoundService.instance.unlockAudioOnUserGesture();
                  if (_currentStep == _ClinicStep.stickers) return;
                  setState(() {
                    _toolPos = d.localPosition + const Offset(28, 12);
                  });
                  _applyCurrentToolAt(_toolPos, isTap: true);
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. Pastel Klinik Arka Planı (Pixar klinik odası + sol altta örnekteki sarı musluklu tükürük lavabosu!)
                    Image.asset(
                      'assets/images/clinic_bg.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: const Color(0xFFC8F7F2)),
                    ),
                    CustomPaint(
                      size: size,
                      painter: _ClinicPropsPainter(size: size),
                    ),

                    // 1.5 Kedinin yumuşak gövdesi + referanstaki gibi sarı yakalı şık hasta önlüğü (uçan kafa hissi YOK!)
                    IgnorePointer(
                      child: CustomPaint(
                        size: size,
                        painter: _CatTorsoBibPainter(
                          cat: _cat,
                          catRect: Rect.fromLTWH(catLeft, catTop, catBoxSize, catBoxSize),
                        ),
                      ),
                    ),

                    // 2. Gerçek Pixar/Nano Banana Kedi (Koltukta oturur + yumuşakça net ağız yakınına zoom!)
                    Positioned(
                      left: catLeft,
                      top: catTop,
                      width: catBoxSize,
                      height: catBoxSize,
                      child: Image.asset(
                        _cat.imageAsset,
                        fit: BoxFit.contain,
                      ),
                    ),

                    // 3. Kedi Ağzının İçindeki Net, Parlak 3D Dişler + Çürükler + Lolipoplar + Köpük + Teller + Etiketler!
                    IgnorePointer(
                      child: CustomPaint(
                        size: size,
                        painter: _ReferenceTeethPainter(
                          mouthRect: mouthRect,
                          teeth: _teeth,
                          teethPerRow: widget.level.teethPerRow,
                          toothCenters: _toothCenters,
                          currentStep: _currentStep,
                          nextBracketOrder: _nextBracketOrder(),
                          animPhase: _loopCtrl.value,
                          xrayActive: _currentStep == _ClinicStep.xray && _isDraggingTool,
                          enableUvLight: widget.level.enableUvLight,
                          rainbowFoam: widget.gameState.isRainbowBrushEquipped,
                          goldFoam: widget.gameState.isGoldBrushEquipped,
                        ),
                      ),
                    ),

                    // 4. Uçan Yemek Artıkları + Belirgin Mavi Su Spreyi Damlaları + Pırıltılar!
                    IgnorePointer(
                      child: CustomPaint(
                        size: size,
                        painter: _EffectsPainter(
                          waterDrops: _waterDrops,
                          flyingDebris: _flyingDebris,
                          sparkles: _sparkles,
                          isSpraying: (_isDraggingTool || widget.initialQaTool == DentalTool.waterSprayer) &&
                              _currentStep == _ClinicStep.waterSprayer,
                          sprayOrigin: _toolTipFromPos(toolDrawPos),
                          isUvActive: _isDraggingTool && _currentStep == _ClinicStep.uvLight,
                          uvOrigin: _toolTipFromPos(toolDrawPos),
                          animPhase: _loopCtrl.value,
                        ),
                      ),
                    ),

                    // 5. SAĞDAN ESNEK KIRMIZI KABLOYLA GELEN SIRALI DİŞÇİ ALETİ! (Altta tepsi YOK!)
                    if (_currentStep != _ClinicStep.stickers)
                      IgnorePointer(
                        child: CustomPaint(
                          size: size,
                          painter: _CabledHandpiecePainter(
                            tool: _currentTool,
                            toolPos: toolDrawPos,
                            canvasSize: size,
                            animPhase: _loopCtrl.value,
                            isWorking: _isDraggingTool ||
                                widget.initialQaTool == DentalTool.waterSprayer,
                            loadedFillingColor: _loadedFilling?.primaryColor,
                            pasteColor: _selectedPasteColor,
                            bracketColor: _selectedBracket.bandColor,
                            isGoldBrush: widget.gameState.isGoldBrushEquipped,
                            isRainbowBrush: widget.gameState.isRainbowBrushEquipped,
                          ),
                        ),
                      ),

                    // 6. Uçan Dolgu Macunu Topağı (Kavanozdan malaya aktarım animasyonu)
                    if (_flyingScoop != null)
                      _buildFlyingScoopWidget(_flyingScoop!),

                    // 7. Sevimli Beyaz Çizgi-Film Rehber Eli (👆) — 3-4 yaş çocuklara tam hedefi gösterir!
                    if (showHandGuide && targetToothPos != null)
                      _buildCartoonHandGuide(
                        from: _currentStep == _ClinicStep.filling && _loadedFilling == null
                            ? Offset(56, size.height * 0.44)
                            : targetToothPos + const Offset(48, 36),
                        to: _currentStep == _ClinicStep.filling && _loadedFilling == null
                            ? Offset(48, size.height * 0.42)
                            : targetToothPos + const Offset(10, 12),
                        phase: _loopCtrl.value,
                      ),

                    // 8. Sol Yandan Açılan Malzeme Rafı (Dolgu Kavanozları / Diş Teli / Sürüklenebilir Etiketler!)
                    if (_currentStep == _ClinicStep.filling ||
                        _currentStep == _ClinicStep.braces ||
                        _currentStep == _ClinicStep.toothpaste ||
                        _currentStep == _ClinicStep.stickers)
                      _buildSideMaterialRack(size),

                    // Sürüklenen Etiket Gölgesi
                    if (_draggingSticker != null)
                      Positioned(
                        left: _stickerDragPos.dx - 24,
                        top: _stickerDragPos.dy - 24,
                        child: IgnorePointer(
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 10),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _stickerEmoji(_draggingSticker!),
                                style: const TextStyle(fontSize: 28),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // 9. Etiket Adımında Alt Ortada Büyük Neşeli "Tedavi Tamam! Bitir" Düğmesi
                    if (_currentStep == _ClinicStep.stickers)
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: MediaQuery.of(context).padding.bottom + 22,
                        child: JuicyButton(
                          color: const Color(0xFF2ED573),
                          shadowColor: const Color(0xFF1A9E50),
                          onTap: _completeLevel,
                          child: const Text(
                            '📸 Tedavi Tamam! Fotoğraf Çek & Bitir',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),

                    // 10. Örnek Ekranlardaki Gibi Sade, Temiz Üst Bar (← Geri, Adım Noktaları, ↻ Yenile, ⏭️ İleri)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  _BlueRoundBtn(
                                    icon: Icons.arrow_back_rounded,
                                    tooltip: 'Bekleme Salonu',
                                    onTap: () {
                                      SoundService.instance.playPop();
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _BlueRoundBtn(
                                    icon: _showFullCatPeek
                                        ? Icons.zoom_in_rounded
                                        : Icons.pets_rounded,
                                    color: const Color(0xFFFF5E99),
                                    tooltip: _showFullCatPeek ? 'Ağza Yakınlaş' : 'Tam Kedi',
                                    onTap: () {
                                      SoundService.instance.playPop();
                                      setState(() => _showFullCatPeek = !_showFullCatPeek);
                                    },
                                  ),
                                  const Spacer(),
                                  CurrencyBar(
                                    gameState: widget.gameState,
                                    onShopTap: _openShop,
                                    showAudioControls: false,
                                  ),
                                  const SizedBox(width: 6),
                                  _BlueRoundBtn(
                                    icon: Icons.refresh_rounded,
                                    tooltip: 'Yeniden Başla',
                                    onTap: () {
                                      SoundService.instance.playPop();
                                      _resetSession();
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                  _BlueRoundBtn(
                                    icon: Icons.fast_forward_rounded,
                                    tooltip: 'Sonraki Alet',
                                    onTap: () {
                                      SoundService.instance.playPop();
                                      _advanceToNextStep(skipped: true);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              // Sade adım göstergesi
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF5D78FF),
                                    width: 2.2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${_stepIndex + 1}/${_stepQueue.length} • ${_stepBadgeTitle(_currentStep)}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.deepInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _computeToothCenters(Rect mouthRect) {
    _toothCenters.clear();
    final perRow = widget.level.teethPerRow;
    // Dişleri pembe dudakların tam içine oturtan dar ve kavisli yay!
    final usableW = mouthRect.width * 0.76;
    final startX = mouthRect.center.dx - usableW * 0.5;
    final stepX = perRow <= 1 ? 0.0 : usableW / (perRow - 1);
    _toothHitRadius = (stepX * 0.56).clamp(18.0, 34.0);

    for (final t in _teeth) {
      final frac = perRow <= 1 ? 0.5 : t.archSlot / (perRow - 1);
      final arch = math.sin(frac * math.pi); // 0 kenarda, 1 ortada
      final cx = startX + t.archSlot * stepX;
      final cy = t.isUpper
          ? mouthRect.top + mouthRect.height * (0.24 + (1 - arch) * 0.11)
          : mouthRect.bottom - mouthRect.height * (0.22 + (1 - arch) * 0.13);
      _toothCenters[t.index] = Offset(cx, cy);
    }
  }

  Widget _buildFlyingScoopWidget(_FlyingPasteScoop scoop) {
    final t = Curves.easeOutCubic.transform(scoop.progress.clamp(0.0, 1.0));
    final x = scoop.start.dx + (scoop.end.dx - scoop.start.dx) * t;
    final y = scoop.start.dy +
        (scoop.end.dy - scoop.start.dy) * t -
        math.sin(t * math.pi) * 85;
    return Positioned(
      left: x - 16,
      top: y - 16,
      child: IgnorePointer(
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: scoop.filling.primaryColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: scoop.filling.primaryColor.withValues(alpha: 0.7),
                blurRadius: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartoonHandGuide({
    required Offset from,
    required Offset to,
    required double phase,
  }) {
    final p = (math.sin(phase * math.pi * 2 - math.pi / 2) + 1) * 0.5;
    final ease = Curves.easeInOut.transform(p);
    final pos = Offset.lerp(from, to, ease)!;
    final scale = 1.0 - (ease > 0.85 ? (ease - 0.85) * 0.8 : 0.0);
    return Positioned(
      left: pos.dx - 26,
      top: pos.dy - 26,
      child: IgnorePointer(
        child: Transform.scale(
          scale: scale,
          child: Transform.rotate(
            angle: -0.45,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text('👆', style: TextStyle(fontSize: 38)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSideMaterialRack(Size size) {
    return Positioned(
      left: 0,
      top: size.height * 0.24,
      child: Container(
        width: 72,
        constraints: BoxConstraints(maxHeight: size.height * 0.52),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.96),
              const Color(0xFFE3F4FF).withValues(alpha: 0.94),
            ],
          ),
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(26),
            bottomRight: Radius.circular(26),
          ),
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: AppTheme.deepInk.withValues(alpha: 0.18),
              blurRadius: 14,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _buildRackChildren(size),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRackChildren(Size size) {
    if (_currentStep == _ClinicStep.filling) {
      return kFillingOptions.map((f) {
        final unlocked = widget.gameState.isFillingUnlocked(f);
        final selected = _loadedFilling?.id == f.id;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: GestureDetector(
            onTapDown: (d) {
              if (!unlocked) {
                _openShop();
                return;
              }
              SoundService.instance.playFillingDrop();
              setState(() {
                _flyingScoop = _FlyingPasteScoop(
                  start: d.globalPosition,
                  end: _toolTipFromPos(_toolPos),
                  filling: f,
                );
              });
            },
            child: FillingJarGraphic(
              option: f,
              selected: selected,
              locked: !unlocked,
              size: 52,
            ),
          ),
        );
      }).toList();
    }

    if (_currentStep == _ClinicStep.braces) {
      return kBracketOptions.map((b) {
        final unlocked = widget.gameState.isBracketUnlocked(b);
        final selected = _selectedBracket.id == b.id;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: GestureDetector(
            onTap: () {
              if (!unlocked) {
                _openShop();
                return;
              }
              SoundService.instance.playPop();
              setState(() => _selectedBracket = b);
            },
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFFFF2B2) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? const Color(0xFFFFC312) : b.bandColor,
                  width: selected ? 3 : 2,
                ),
              ),
              child: Center(
                child: unlocked
                    ? Icon(Icons.auto_awesome_rounded, color: b.bandColor, size: 26)
                    : const Icon(Icons.lock_rounded, color: Colors.grey, size: 22),
              ),
            ),
          ),
        );
      }).toList();
    }

    if (_currentStep == _ClinicStep.toothpaste) {
      const colors = [Color(0xFF4CE0B3), Color(0xFFFF7EB3), Color(0xFF54A0FF)];
      return colors.map((c) {
        final selected = _selectedPasteColor == c;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: GestureDetector(
            onTap: () {
              SoundService.instance.playPasteSqueeze();
              setState(() => _selectedPasteColor = c);
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? const Color(0xFFFFD32A) : Colors.white,
                  width: selected ? 4 : 2.5,
                ),
              ),
            ),
          ),
        );
      }).toList();
    }

    // SÜRÜKLENEBİLİR ETİKETLER! ("etiketler sürülerek yapıştırılsın")
    const stickers = [
      ToothSticker.star,
      ToothSticker.diamond,
      ToothSticker.heart,
      ToothSticker.paw,
    ];
    return stickers.map((st) {
      final unlocked = st == ToothSticker.star || widget.gameState.hasStickersUnlocked;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: GestureDetector(
          onPanStart: (d) {
            if (!unlocked) {
              _openShop();
              return;
            }
            SoundService.instance.playPop();
            setState(() {
              _draggingSticker = st;
              _stickerDragPos = d.globalPosition;
            });
          },
          onPanUpdate: (d) {
            if (_draggingSticker != null) {
              setState(() => _stickerDragPos = d.globalPosition);
            }
          },
          onPanEnd: (_) {
            final stDrag = _draggingSticker;
            final drop = _stickerDragPos;
            setState(() => _draggingSticker = null);
            if (stDrag != null) _dropStickerAt(drop, stDrag);
          },
          onTap: () {
            if (!unlocked) _openShop();
          },
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: unlocked ? const Color(0xFFFFD32A) : Colors.grey.shade300,
                width: 2.5,
              ),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
              ],
            ),
            child: Center(
              child: unlocked
                  ? Text(_stickerEmoji(st), style: const TextStyle(fontSize: 26))
                  : const Icon(Icons.lock_rounded, color: Colors.grey, size: 22),
            ),
          ),
        ),
      );
    }).toList();
  }

  String _stickerEmoji(ToothSticker s) {
    switch (s) {
      case ToothSticker.star:
        return '⭐';
      case ToothSticker.diamond:
        return '💎';
      case ToothSticker.heart:
        return '❤️';
      case ToothSticker.paw:
        return '🐾';
      case ToothSticker.crown:
        return '👑';
      case ToothSticker.none:
        return '';
    }
  }
}

class _BlueRoundBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  const _BlueRoundBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = const Color(0xFF5D78FF),
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

/// Kedinin çenesinin altından koltuğa uzanan yumuşak tüylü gövde + referanstaki gibi sarı yakalı şık hasta önlüğü!
class _CatTorsoBibPainter extends CustomPainter {
  final CatPatient cat;
  final Rect catRect;

  _CatTorsoBibPainter({required this.cat, required this.catRect});

  @override
  void paint(Canvas canvas, Size size) {
    final neckY = catRect.top + catRect.height * 0.80;
    final cx = catRect.center.dx;
    final torsoW = catRect.width * 0.56;

    // Yumuşak tüylü omuzlar ve gövde
    final bodyPath = Path()
      ..moveTo(cx - torsoW * 0.42, neckY)
      ..quadraticBezierTo(cx - torsoW * 0.62, neckY + 95, cx - torsoW * 0.68, size.height + 20)
      ..lineTo(cx + torsoW * 0.68, size.height + 20)
      ..quadraticBezierTo(cx + torsoW * 0.62, neckY + 95, cx + torsoW * 0.42, neckY)
      ..close();

    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [cat.furPrimary, Color.lerp(cat.furPrimary, cat.furSecondary, 0.45)!],
        ).createShader(Rect.fromLTWH(cx - torsoW, neckY, torsoW * 2, 260)),
    );

    // Referanstaki gibi kırmızı ceket + beyaz göğüs şeridi + sarı şık yaka!
    final jacketPath = Path()
      ..moveTo(cx - torsoW * 0.36, neckY + 14)
      ..quadraticBezierTo(cx - torsoW * 0.54, neckY + 100, cx - torsoW * 0.56, size.height + 20)
      ..lineTo(cx + torsoW * 0.56, size.height + 20)
      ..quadraticBezierTo(cx + torsoW * 0.54, neckY + 100, cx + torsoW * 0.36, neckY + 14)
      ..close();
    canvas.drawPath(
      jacketPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEF5350), Color(0xFFC62828)],
        ).createShader(Rect.fromLTWH(cx - torsoW, neckY, torsoW * 2, 260)),
    );

    // Orta beyaz göğüs bandı
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, neckY + 140), width: torsoW * 0.22, height: 260),
      Paint()..color = const Color(0xFFF9FBFF),
    );

    // Sarı şık yaka kulakçıkları
    for (final side in [-1.0, 1.0]) {
      final collar = Path()
        ..moveTo(cx, neckY + 26)
        ..lineTo(cx + side * torsoW * 0.34, neckY + 10)
        ..quadraticBezierTo(
          cx + side * torsoW * 0.42,
          neckY + 38,
          cx + side * torsoW * 0.14,
          neckY + 46,
        )
        ..close();
      canvas.drawPath(collar, Paint()..color = const Color(0xFFFFCA28));
    }
  }

  @override
  bool shouldRepaint(covariant _CatTorsoBibPainter oldDelegate) =>
      oldDelegate.catRect != catRect;
}

/// Örnek ekranlardaki gibi sol alttaki sevimli sarı musluklu & turkuaz kaseli dişçi tükürük lavabosu!
class _ClinicPropsPainter extends CustomPainter {
  final Size size;
  _ClinicPropsPainter({required this.size});

  @override
  void paint(Canvas canvas, Size s) {
    // Sol alt köşede pembe dolap + turkuaz kase + sarı kıvrımlı musluk
    final baseY = s.height * 0.86;
    final pinkTop = Paint()..color = const Color(0xFFFF88B5);
    final pinkFront = Paint()..color = const Color(0xFFE86699);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-12, baseY, 108, 120),
        const Radius.circular(18),
      ),
      pinkFront,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-12, baseY - 10, 114, 24),
        const Radius.circular(12),
      ),
      pinkTop,
    );

    // Sarı kıvrımlı musluk
    final faucet = Path()
      ..moveTo(14, baseY - 4)
      ..lineTo(14, baseY - 62)
      ..quadraticBezierTo(14, baseY - 84, 34, baseY - 84)
      ..quadraticBezierTo(52, baseY - 84, 52, baseY - 66);
    canvas.drawPath(
      faucet,
      Paint()
        ..color = const Color(0xFFFFC130)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );

    // Turkuaz lavabo kasesi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(26, baseY - 40, 62, 34),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFF1BB7C7),
    );
    canvas.drawOval(
      Rect.fromLTWH(24, baseY - 48, 66, 18),
      Paint()..color = const Color(0xFF0F889B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Örnek referans kalitesinde pürüzsüz, parlak 3D-gölgeli 12-16 diş, lolipop/kurabiye artıkları,
/// diş eti tartar lekeleri, belirgin koyu çürük çatlakları, renkli dolgular, köpük ve diş telleri!
class _ReferenceTeethPainter extends CustomPainter {
  final Rect mouthRect;
  final List<ToothState> teeth;
  final int teethPerRow;
  final Map<int, Offset> toothCenters;
  final _ClinicStep currentStep;
  final int? nextBracketOrder;
  final double animPhase;
  final bool xrayActive;
  final bool enableUvLight;
  final bool rainbowFoam;
  final bool goldFoam;

  _ReferenceTeethPainter({
    required this.mouthRect,
    required this.teeth,
    required this.teethPerRow,
    required this.toothCenters,
    required this.currentStep,
    required this.nextBracketOrder,
    required this.animPhase,
    required this.xrayActive,
    required this.enableUvLight,
    required this.rainbowFoam,
    required this.goldFoam,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stepX = teethPerRow <= 1
        ? mouthRect.width * 0.18
        : (mouthRect.width * 0.76) / (teethPerRow - 1);
    final toothW = (stepX * 0.90).clamp(18.0, 36.0);
    final toothH = (mouthRect.height * 0.28).clamp(22.0, 42.0);

    // ÖNEMLİ: Tüm diş katmanını kedinin pembe dudaklarının içine yumuşakça kırp!
    // Böylece hiçbir diş kenardan tüylerin veya dudakların dışına asla taşmaz!
    final clipOval = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            mouthRect.left + mouthRect.width * 0.05,
            mouthRect.top + mouthRect.height * 0.08,
            mouthRect.right - mouthRect.width * 0.05,
            mouthRect.bottom - mouthRect.height * 0.06,
          ),
          topLeft: Radius.circular(mouthRect.width * 0.28),
          topRight: Radius.circular(mouthRect.width * 0.28),
          bottomLeft: Radius.circular(mouthRect.width * 0.44),
          bottomRight: Radius.circular(mouthRect.width * 0.44),
        ),
      );

    canvas.save();
    canvas.clipPath(clipOval);

    // Röntgen aktifse koyu mavi ışın filtresi
    if (xrayActive) {
      canvas.drawRect(
        mouthRect.inflate(8),
        Paint()..color = const Color(0xAA041E3A),
      );
    }

    for (final t in teeth) {
      final c = toothCenters[t.index];
      if (c == null) continue;
      final isMolar = t.archSlot == 0 || t.archSlot == teethPerRow - 1;
      final isCanine =
          teethPerRow >= 6 && (t.archSlot == 1 || t.archSlot == teethPerRow - 2);
      final w = isMolar ? toothW * 0.96 : toothW;
      final h = isCanine ? toothH * 1.06 : isMolar ? toothH * 0.88 : toothH;

      _drawSingleTooth(canvas, t, c, w, h, isMolar, isCanine);
    }

    // Ortodontik kavisli 3D diş telleri
    _drawArchWire(canvas, true);
    _drawArchWire(canvas, false);
    canvas.restore();
  }

  void _drawSingleTooth(
    Canvas canvas,
    ToothState t,
    Offset c,
    double w,
    double h,
    bool isMolar,
    bool isCanine,
  ) {
    final rect = Rect.fromCenter(center: c, width: w, height: h);
    final path = Path();
    if (t.isUpper) {
      if (isCanine) {
        path
          ..moveTo(rect.left, rect.top)
          ..lineTo(rect.right, rect.top)
          ..quadraticBezierTo(rect.right, rect.bottom * 0.99, rect.center.dx, rect.bottom + 4)
          ..quadraticBezierTo(rect.left, rect.bottom * 0.99, rect.left, rect.top)
          ..close();
      } else {
        path.addRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: const Radius.circular(6),
            topRight: const Radius.circular(6),
            bottomLeft: Radius.circular(w * 0.36),
            bottomRight: Radius.circular(w * 0.36),
          ),
        );
      }
    } else {
      if (isCanine) {
        path
          ..moveTo(rect.left, rect.bottom)
          ..lineTo(rect.right, rect.bottom)
          ..quadraticBezierTo(rect.right, rect.top, rect.center.dx, rect.top - 4)
          ..quadraticBezierTo(rect.left, rect.top, rect.left, rect.bottom)
          ..close();
      } else {
        path.addRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: Radius.circular(w * 0.36),
            topRight: Radius.circular(w * 0.36),
            bottomLeft: const Radius.circular(6),
            bottomRight: const Radius.circular(6),
          ),
        );
      }
    }

    // Gölge + Parlak porselen mine gradyanı
    canvas.drawPath(
      path.shift(const Offset(0, 2.5)),
      Paint()..color = Colors.black.withValues(alpha: 0.16),
    );

    final enamelTop = xrayActive
        ? const Color(0xFF4BE8FF)
        : Color.lerp(Colors.white, const Color(0xFFFFF1B8), t.plaqueLevel * 0.85)!;
    final enamelBot = xrayActive
        ? const Color(0xFF007EA7)
        : Color.lerp(const Color(0xFFEAF2F8), const Color(0xFFE5C97B), t.plaqueLevel * 0.85)!;

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [enamelTop, enamelBot],
        ).createShader(rect),
    );

    // İnce mine konturu + parlama şeridi
    canvas.drawPath(
      path,
      Paint()
        ..color = xrayActive ? const Color(0xFF80F6FF) : const Color(0xFFD6E0EA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    if (!xrayActive) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(rect.left + w * 0.32, rect.center.dy - h * 0.12),
          width: w * 0.18,
          height: h * 0.42,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.72),
      );
    }

    // Arka azı dişlerinde referanstaki gibi minik '+' çiğneme oluğu!
    if (isMolar && !xrayActive) {
      final plusP = Paint()
        ..color = const Color(0xFFD2C4B4)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      final py = t.isUpper ? rect.bottom - h * 0.28 : rect.top + h * 0.28;
      canvas.drawLine(Offset(c.dx - 4, py), Offset(c.dx + 4, py), plusP);
      canvas.drawLine(Offset(c.dx, py - 3.5), Offset(c.dx, py + 3.5), plusP);
    }

    // Referanstaki gibi diş eti hizasında kahverengi-sarı tartar lekeleri!
    if (t.plaqueLevel > 0.05 && !xrayActive) {
      canvas.save();
      canvas.clipPath(path);
      final stainY = t.isUpper ? rect.top : rect.bottom - h * (0.28 * t.plaqueLevel + 0.10);
      final stainRect = Rect.fromLTWH(
        rect.left - 2,
        stainY,
        w + 4,
        h * (0.34 * t.plaqueLevel + 0.10),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(stainRect, const Radius.circular(10)),
        Paint()..color = const Color(0xFFB5671D).withValues(alpha: 0.82 * t.plaqueLevel),
      );
      canvas.restore();
    }

    // Referanstaki gibi belirgin koyu geometrik çürük çatlağı -> Matkap sonrası temiz mavi yuva!
    final showHidden = xrayActive && t.hasHiddenCavity && !t.xrayRevealed;
    if ((t.hasCavity && t.appliedFilling == null) || showHidden) {
      final r = w * 0.28;
      final crack = Path()
        ..moveTo(c.dx - r * 0.8, c.dy - r * 0.5)
        ..lineTo(c.dx + r * 0.6, c.dy - r * 0.8)
        ..lineTo(c.dx + r * 0.9, c.dy + r * 0.3)
        ..lineTo(c.dx + r * 0.1, c.dy + r * 0.9)
        ..lineTo(c.dx - r * 0.7, c.dy + r * 0.4)
        ..close();

      if (showHidden) {
        canvas.drawPath(crack, Paint()..color = const Color(0xFFFF2E55));
      } else if (t.decayCleanProgress < 1.0) {
        canvas.drawPath(
          crack,
          Paint()
            ..color = Color.lerp(
              const Color(0xFF4A3121),
              const Color(0xFF90A4AE),
              t.decayCleanProgress,
            )!,
        );
        canvas.drawCircle(
          c,
          r * 0.55 * (1 - t.decayCleanProgress * 0.6),
          Paint()..color = const Color(0xFF1F1108),
        );
      } else {
        // Matkapla temizlenmiş, dolguya hazır parlak mavi yuva!
        canvas.drawCircle(
          c,
          r * 0.92,
          Paint()..color = const Color(0xFFDCE8FF),
        );
        canvas.drawCircle(
          c,
          r * 0.92,
          Paint()
            ..color = const Color(0xFF536DFE)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
    }

    // Parlak renkli dolgu!
    if (t.appliedFilling != null) {
      final fr = w * 0.29;
      canvas.drawCircle(c, fr, Paint()..color = t.appliedFilling!.primaryColor);
      canvas.drawCircle(
        c + Offset(-fr * 0.3, -fr * 0.3),
        fr * 0.32,
        Paint()..color = Colors.white.withValues(alpha: 0.65),
      );
      if (enableUvLight && t.uvCureProgress < 1.0) {
        canvas.drawCircle(
          c,
          fr + 3,
          Paint()
            ..color = const Color(0xFF00E5FF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
      }
    }

    // Referanstaki gibi sevimli takılmış lolipop, çikolatalı kurabiye, ıspanak, balık kılçığı!
    if (t.debris != DebrisType.none && !xrayActive) {
      _drawDebris(canvas, c, w, t.debris);
    }

    // Zıplayan mikroplar
    if (t.germCount > 0 && !xrayActive) {
      for (int g = 0; g < t.germCount; g++) {
        final gx = c.dx + math.cos(animPhase * math.pi * 2 + g * 2.1 + t.index) * 6;
        final gy = c.dy + math.sin(animPhase * math.pi * 2 + g * 1.7 + t.index) * 5;
        final col = g.isEven ? const Color(0xFF4CD137) : const Color(0xFF9C88FF);
        canvas.drawCircle(Offset(gx, gy), 7.5, Paint()..color = col);
        canvas.drawCircle(Offset(gx - 2.5, gy - 1), 2.2, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(gx + 2.5, gy - 1), 2.2, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(gx - 2.5, gy - 1), 1.1, Paint()..color = Colors.black);
        canvas.drawCircle(Offset(gx + 2.5, gy - 1), 1.1, Paint()..color = Colors.black);
      }
    }

    // Diş Macunu şeridi
    if (t.hasToothpaste && t.brushProgress < 0.85 && !xrayActive) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: w * 0.68, height: 8.5),
          const Radius.circular(5),
        ),
        Paint()..color = t.pasteColor,
      );
    }

    // Parlak 3D Köpük Kabarcıkları!
    if (t.foamLevel > 0.04 && !xrayActive) {
      final fCol = rainbowFoam
          ? const Color(0xFFFFD6EC)
          : goldFoam
              ? const Color(0xFFFFF4C2)
              : Colors.white;
      final s = t.foamLevel;
      for (int b = 0; b < 5; b++) {
        final ang = b * 1.25 + t.index;
        final bp = c + Offset(math.cos(ang) * w * 0.24, math.sin(ang) * h * 0.20);
        final br = (6.5 + (b % 2) * 3.5) * s;
        canvas.drawCircle(bp, br, Paint()..color = fCol.withValues(alpha: 0.92));
        canvas.drawCircle(
          bp + Offset(-br * 0.28, -br * 0.28),
          br * 0.28,
          Paint()..color = const Color(0xFFE0F7FF),
        );
      }
    }

    // Braket & Sıralı Numara Rehberi
    if (t.hasBracket && t.appliedBracket != null) {
      final bCol = t.appliedBracket!.bandColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: 13, height: 11),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFDCE6F2),
      );
      canvas.drawCircle(c, 4.5, Paint()..color = bCol);
    } else if (currentStep == _ClinicStep.braces &&
        t.needsBracket &&
        t.bracketOrder == nextBracketOrder) {
      final pulse = 1.0 + math.sin(animPhase * math.pi * 4) * 0.16;
      canvas.drawCircle(
        c,
        12 * pulse,
        Paint()..color = const Color(0xFFFF2E78).withValues(alpha: 0.88),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '${t.bracketOrder}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    }

    // Yapıştırılmış Sticker!
    if (t.sticker != ToothSticker.none) {
      final em = t.sticker == ToothSticker.star
          ? '⭐'
          : t.sticker == ToothSticker.diamond
              ? '💎'
              : t.sticker == ToothSticker.heart
                  ? '❤️'
                  : '🐾';
      final tp = TextPainter(
        text: TextSpan(text: em, style: const TextStyle(fontSize: 16)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _drawDebris(Canvas canvas, Offset c, double w, DebrisType type) {
    if (type == DebrisType.candyPiece) {
      // Referanstaki renkli lolipop!
      canvas.drawLine(
        c + const Offset(0, 6),
        c + const Offset(-7, 19),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(c, 9.5, Paint()..color = const Color(0xFFFF4785));
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: 6.5),
        0,
        math.pi * 1.4,
        false,
        Paint()
          ..color = const Color(0xFF45AAF2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    } else if (type == DebrisType.spinach) {
      // Yeşil yaprak parçası
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(0.45);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 17, height: 11),
        Paint()..color = const Color(0xFF27AE60),
      );
      canvas.restore();
    } else {
      // Çikolatalı kurabiye / balık kılçığı
      canvas.drawCircle(c, 9.5, Paint()..color = const Color(0xFF6F4221));
      canvas.drawCircle(c + const Offset(-3, -2), 2, Paint()..color = const Color(0xFF3E2210));
      canvas.drawCircle(c + const Offset(3, 2), 2, Paint()..color = const Color(0xFF3E2210));
      canvas.drawCircle(c + const Offset(2, -3), 1.6, Paint()..color = const Color(0xFF3E2210));
    }
  }

  void _drawArchWire(Canvas canvas, bool isUpper) {
    final pts = <Offset>[];
    Color wireCol = const Color(0xFFD6E2EE);
    for (final t in teeth) {
      if (t.isUpper == isUpper && t.hasBracket) {
        final c = toothCenters[t.index];
        if (c != null) {
          pts.add(c);
          if (t.appliedBracket != null) wireCol = t.appliedBracket!.wireColor;
        }
      }
    }
    if (pts.length < 2) return;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = wireCol
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ReferenceTeethPainter oldDelegate) => true;
}

/// Örnek ekran #1'deki gibi parlak basınçlı mavi su spreyi bulutu, 💧 damlaları ve pırıltılar!
class _EffectsPainter extends CustomPainter {
  final List<_WaterDrop> waterDrops;
  final List<_FlyingDebris> flyingDebris;
  final List<_SparkleDot> sparkles;
  final bool isSpraying;
  final Offset sprayOrigin;
  final bool isUvActive;
  final Offset uvOrigin;
  final double animPhase;

  _EffectsPainter({
    required this.waterDrops,
    required this.flyingDebris,
    required this.sparkles,
    required this.isSpraying,
    required this.sprayOrigin,
    required this.isUvActive,
    required this.uvOrigin,
    required this.animPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ÖRNEK EKRAN #1'DEKİ GİBİ BELİRGİN BASINÇLI MAVİ SU JETİ + SİS BULUTU!
    if (isSpraying) {
      final jetPath = Path()
        ..moveTo(sprayOrigin.dx, sprayOrigin.dy)
        ..lineTo(sprayOrigin.dx - 78, sprayOrigin.dy - 26)
        ..lineTo(sprayOrigin.dx - 78, sprayOrigin.dy + 26)
        ..close();
      canvas.drawPath(
        jetPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              const Color(0xFF00B8FF).withValues(alpha: 0.92),
              const Color(0xFF8BE9FF).withValues(alpha: 0.35),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(sprayOrigin.dx - 82, sprayOrigin.dy - 28, 84, 56)),
      );
      // Basınçlı su püskürtme merkezi beyaz-mavi sis bulutu
      final mistCenter = sprayOrigin + const Offset(-42, 0);
      canvas.drawCircle(
        mistCenter,
        24 + math.sin(animPhase * math.pi * 12) * 4,
        Paint()
          ..color = const Color(0xFF9AF0FF).withValues(alpha: 0.42)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }

    // UV Lazer konisi
    if (isUvActive) {
      final uvPath = Path()
        ..moveTo(uvOrigin.dx, uvOrigin.dy)
        ..lineTo(uvOrigin.dx - 70, uvOrigin.dy - 30)
        ..lineTo(uvOrigin.dx - 70, uvOrigin.dy + 30)
        ..close();
      canvas.drawPath(
        uvPath,
        Paint()..color = const Color(0xFF7C4DFF).withValues(alpha: 0.42),
      );
    }

    // Parlak gözyaşı şeklinde 💧 su damlacıkları!
    for (final d in waterDrops) {
      canvas.save();
      canvas.translate(d.pos.dx, d.pos.dy);
      canvas.rotate(math.atan2(d.vel.dy, d.vel.dx));
      final r = d.size;
      final drop = Path()
        ..moveTo(r * 1.2, 0)
        ..quadraticBezierTo(0, -r * 0.85, -r, 0)
        ..quadraticBezierTo(0, r * 0.85, r * 1.2, 0)
        ..close();
      canvas.drawPath(
        drop,
        Paint()..color = const Color(0xFF1CC5FF).withValues(alpha: d.life.clamp(0.0, 1.0)),
      );
      canvas.drawCircle(
        Offset(-r * 0.25, -r * 0.18),
        r * 0.26,
        Paint()..color = Colors.white.withValues(alpha: 0.85 * d.life.clamp(0.0, 1.0)),
      );
      canvas.restore();
    }

    // Havada fırlayan yemek artıkları
    for (final f in flyingDebris) {
      canvas.save();
      canvas.translate(f.pos.dx, f.pos.dy);
      canvas.rotate(f.rot);
      canvas.drawCircle(
        Offset.zero,
        9,
        Paint()
          ..color = (f.type == DebrisType.spinach
                  ? const Color(0xFF27AE60)
                  : f.type == DebrisType.candyPiece
                      ? const Color(0xFFFF4785)
                      : const Color(0xFF6F4221))
              .withValues(alpha: f.life.clamp(0.0, 1.0)),
      );
      canvas.restore();
    }

    // Pırıltılar
    for (final s in sparkles) {
      final alpha = s.life.clamp(0.0, 1.0);
      canvas.drawCircle(
        s.position,
        s.size * 0.48 * alpha,
        Paint()..color = s.color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EffectsPainter oldDelegate) => true;
}

/// Örnek ekranlardaki gibi sağ alt köşeden esnek kırmızı/mercan dişçi kablosuyla uzanan
/// şık, 3D gölgeli aktif dişçi aleti!
class _CabledHandpiecePainter extends CustomPainter {
  final DentalTool tool;
  final Offset toolPos;
  final Size canvasSize;
  final double animPhase;
  final bool isWorking;
  final Color? loadedFillingColor;
  final Color pasteColor;
  final Color bracketColor;
  final bool isGoldBrush;
  final bool isRainbowBrush;

  _CabledHandpiecePainter({
    required this.tool,
    required this.toolPos,
    required this.canvasSize,
    required this.animPhase,
    required this.isWorking,
    required this.loadedFillingColor,
    required this.pasteColor,
    required this.bracketColor,
    required this.isGoldBrush,
    required this.isRainbowBrush,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. ESNEK KIRMIZI / MERCAN DİŞÇİ KABLOSU (Sağ alt köşeden aletin arkasına kıvrılarak bağlanır!)
    final cableStart = toolPos + const Offset(28, 6);
    final cableEnd = Offset(size.width * 0.86, size.height + 30);
    final midSway = math.sin(animPhase * math.pi * 2) * 8;
    final c1 = Offset(cableStart.dx + 68 + midSway, cableStart.dy + 34);
    final c2 = Offset(size.width * 0.66 - midSway, size.height * 0.84);

    final cablePath = Path()
      ..moveTo(cableStart.dx, cableStart.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, cableEnd.dx, cableEnd.dy);

    // Kablo gölgesi
    canvas.drawPath(
      cablePath.shift(const Offset(0, 6)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round,
    );
    // Ana mercan-kırmızı esnek hortum
    canvas.drawPath(
      cablePath,
      Paint()
        ..color = const Color(0xFFD94A5A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round,
    );
    // Üst parlak 3D hortum ışığı
    canvas.drawPath(
      cablePath.shift(const Offset(-2, -3)),
      Paint()
        ..color = const Color(0xFFFF7A88).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );

    // 2. KABLO UCUNDAKİ ŞIK, 3D GÖLGELİ DİŞÇİ BAŞLIĞI!
    canvas.save();
    canvas.translate(toolPos.dx, toolPos.dy);
    final wobble = isWorking && (tool == DentalTool.toothbrush || tool == DentalTool.scaler)
        ? math.sin(animPhase * math.pi * 24) * 0.14
        : 0.0;
    canvas.rotate(0.18 + wobble);

    // Gümüş/Metalik kafa gövdesi (örnekteki su püskürtücü / el aleti silueti!)
    final bodyColor = _bodyColorForTool(tool);
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-18, -17, 54, 34),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      bodyRect.shift(const Offset(0, 4)),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(bodyColor, Colors.white, 0.38)!,
            bodyColor,
            Color.lerp(bodyColor, Colors.black, 0.22)!,
          ],
        ).createShader(bodyRect.outerRect),
    );

    // Metalik yaka halkası
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(20, -20, 14, 40),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF9EB4C4),
    );

    // Alete özel fonksiyonel çalışma ucu (sol tarafa uzanır, ucu ~(-42, -8))
    switch (tool) {
      case DentalTool.waterSprayer:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-44, -6, 28, 12),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFF47C5FF),
        );
        break;
      case DentalTool.tweezers:
        final metal = Paint()
          ..color = const Color(0xFFE6EEF6)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(-16, -6), const Offset(-46, -12), metal);
        canvas.drawLine(const Offset(-16, 6), const Offset(-46, 2), metal);
        break;
      case DentalTool.scaler:
        final hook = Path()
          ..moveTo(-16, 0)
          ..lineTo(-38, -2)
          ..quadraticBezierTo(-48, -4, -44, -14);
        canvas.drawPath(
          hook,
          Paint()
            ..color = const Color(0xFFE6EEF6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.2
            ..strokeCap = StrokeCap.round,
        );
        break;
      case DentalTool.germVacuum:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-44, -12, 28, 24),
            const Radius.circular(8),
          ),
          Paint()..color = const Color(0xFF70EFFF).withValues(alpha: 0.85),
        );
        break;
      case DentalTool.drill:
        canvas.drawLine(
          const Offset(-16, 0),
          const Offset(-46, -4),
          Paint()
            ..color = const Color(0xFFDCE6F2)
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          const Offset(-46, -4),
          4.5,
          Paint()..color = const Color(0xFF00F0FF),
        );
        break;
      case DentalTool.fillingApplicator:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-46, -5, 30, 10),
            const Radius.circular(5),
          ),
          Paint()..color = const Color(0xFFE6EEF6),
        );
        if (loadedFillingColor != null) {
          canvas.drawCircle(
            const Offset(-44, -5),
            11,
            Paint()..color = loadedFillingColor!,
          );
          canvas.drawCircle(
            const Offset(-47, -8),
            3.5,
            Paint()..color = Colors.white.withValues(alpha: 0.7),
          );
        }
        break;
      case DentalTool.uvLight:
        canvas.drawCircle(
          const Offset(-28, -2),
          12,
          Paint()..color = const Color(0xFF70F3FF),
        );
        break;
      case DentalTool.toothpaste:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-38, -7, 22, 14),
            const Radius.circular(5),
          ),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          const Offset(-42, -2),
          7,
          Paint()..color = pasteColor,
        );
        break;
      case DentalTool.toothbrush:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-48, -10, 32, 12),
            const Radius.circular(5),
          ),
          Paint()..color = isGoldBrush ? const Color(0xFFFFC312) : const Color(0xFF2E86DE),
        );
        final bristleColors = isRainbowBrush
            ? [
                const Color(0xFFFF5E99),
                const Color(0xFFFFD32A),
                const Color(0xFF2ED573),
                const Color(0xFF45AAF2),
              ]
            : [Colors.white, const Color(0xFFD6F4FF), Colors.white, const Color(0xFFD6F4FF)];
        for (int i = 0; i < 4; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(-46 + i * 7.0, 1, 5.5, 11),
              const Radius.circular(2),
            ),
            Paint()..color = bristleColors[i],
          );
        }
        break;
      case DentalTool.bracePlacer:
        canvas.drawLine(
          const Offset(-16, -4),
          const Offset(-42, -6),
          Paint()
            ..color = const Color(0xFFE6EEF6)
            ..strokeWidth = 3.5,
        );
        canvas.drawCircle(const Offset(-44, -6), 6, Paint()..color = bracketColor);
        break;
      case DentalTool.xrayScanner:
        canvas.drawCircle(
          const Offset(-36, -4),
          20,
          Paint()..color = const Color(0xFF00E5FF).withValues(alpha: 0.30),
        );
        canvas.drawCircle(
          const Offset(-36, -4),
          20,
          Paint()
            ..color = const Color(0xFF00A8FF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
        break;
      case DentalTool.stickerPlacer:
        canvas.drawCircle(const Offset(-36, -4), 10, Paint()..color = const Color(0xFFFFD32A));
        break;
      case DentalTool.gumGel:
      case DentalTool.toothExtractor:
      case DentalTool.implantPlacer:
      case DentalTool.repairGel:
      case DentalTool.breathSpray:
        canvas.drawCircle(const Offset(-36, -4), 9, Paint()..color = const Color(0xFF55EFC4));
        break;
    }

    canvas.restore();
  }

  Color _bodyColorForTool(DentalTool t) {
    switch (t) {
      case DentalTool.waterSprayer:
        return const Color(0xFF9BB2C4);
      case DentalTool.tweezers:
        return const Color(0xFFFF9F43);
      case DentalTool.scaler:
        return const Color(0xFF00C4C7);
      case DentalTool.germVacuum:
        return const Color(0xFF8C52FF);
      case DentalTool.drill:
        return const Color(0xFF00A8CC);
      case DentalTool.fillingApplicator:
        return const Color(0xFFFF5E99);
      case DentalTool.uvLight:
        return const Color(0xFF5F27CD);
      case DentalTool.toothpaste:
        return const Color(0xFF4CE0B3);
      case DentalTool.toothbrush:
        return isGoldBrush ? const Color(0xFFFFC312) : const Color(0xFF2E86DE);
      case DentalTool.bracePlacer:
        return const Color(0xFF8C52FF);
      case DentalTool.xrayScanner:
        return const Color(0xFF00A8FF);
      case DentalTool.stickerPlacer:
        return const Color(0xFFFFD32A);
      case DentalTool.gumGel:
        return const Color(0xFFFF85B3);
      case DentalTool.toothExtractor:
        return const Color(0xFF9B59B6);
      case DentalTool.implantPlacer:
        return const Color(0xFF00B894);
      case DentalTool.repairGel:
        return const Color(0xFF0984E3);
      case DentalTool.breathSpray:
        return const Color(0xFF26DE81);
    }
  }

  @override
  bool shouldRepaint(covariant _CabledHandpiecePainter oldDelegate) => true;
}
