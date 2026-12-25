import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

/// Harici ses dosyası gerektirmeden saf Dart PCM WAV sentezleyici ile
/// gerçekçi dişçi aleti sesleri (su püskürtme, fırçalama fırç-fırç, tartar tır-tır,
/// matkap vızıltısı, vakum emme, macun sıkma, kedi miyav/mırlama ve neşeli müzik) üretir.
class SoundService {
  SoundService._internal();
  static final SoundService instance = SoundService._internal();

  bool sfxEnabled = true;
  bool musicEnabled = true;

  bool _audioReady = false;
  AudioPlayer? _musicPlayer;
  final List<AudioPlayer> _sfxPool = [];
  int _poolIndex = 0;

  final Map<String, Uint8List> _cache = {};
  bool _musicPlaying = false;
  final Map<String, DateTime> _lastPlayedAt = {};

  static const int _sampleRate = 22050;

  // Sıralı diş teli takarken yükselen neşeli Do Majör gam frekansları
  static const List<double> _scaleFreqs = [
    523.25, // C5
    587.33, // D5
    659.25, // E5
    698.46, // F5
    783.99, // G5
    880.00, // A5
    987.77, // B5
    1046.50, // C6
    1174.66, // D6
    1318.51, // E6
    1396.91, // F6
    1567.98, // G6
  ];

  Future<void> init() async {
    if (_audioReady) return;
    try {
      final music = AudioPlayer();
      await music.setReleaseMode(ReleaseMode.loop);
      await music.setVolume(0.20);
      final pool = List.generate(6, (_) => AudioPlayer());
      for (final p in pool) {
        await p.setReleaseMode(ReleaseMode.stop);
      }
      _musicPlayer = music;
      _sfxPool
        ..clear()
        ..addAll(pool);
      _audioReady = true;
    } catch (_) {
      _audioReady = false;
    }
  }

  /// Web/Chrome tarayıcılarında ilk kullanıcı tıklamasında otomatik oynatma kilidini açar
  void unlockAudioOnUserGesture() {
    if (!_audioReady) return;
    if (musicEnabled && !_musicPlaying) {
      startBackgroundMusic();
    }
  }

  Future<void> setMusicEnabled(bool enabled) async {
    musicEnabled = enabled;
    if (enabled) {
      await startBackgroundMusic();
    } else {
      await stopBackgroundMusic();
    }
  }

  Future<void> startBackgroundMusic() async {
    if (!_audioReady || !musicEnabled || _musicPlaying || _musicPlayer == null) {
      return;
    }
    try {
      final bytes = _cache.putIfAbsent('bgm', _generateCheerfulLoop);
      await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer!.setVolume(0.18);
      await _musicPlayer!.play(BytesSource(bytes, mimeType: 'audio/wav'));
      _musicPlaying = true;
    } catch (_) {
      _musicPlaying = false;
    }
  }

  Future<void> stopBackgroundMusic() async {
    _musicPlaying = false;
    if (!_audioReady || _musicPlayer == null) return;
    try {
      await _musicPlayer!.stop();
    } catch (_) {}
  }

  bool _canPlayThrottled(String key, int minGapMs) {
    final now = DateTime.now();
    final prev = _lastPlayedAt[key];
    if (prev != null && now.difference(prev).inMilliseconds < minGapMs) {
      return false;
    }
    _lastPlayedAt[key] = now;
    return true;
  }

  Future<void> _playCached(
    String key,
    Uint8List Function() builder, {
    double volume = 0.85,
  }) async {
    if (!_audioReady || !sfxEnabled || _sfxPool.isEmpty) return;
    try {
      final bytes = _cache.putIfAbsent(key, builder);
      final player = _sfxPool[_poolIndex % _sfxPool.length];
      _poolIndex++;
      await player.stop();
      await player.setVolume(volume);
      await player.play(BytesSource(bytes, mimeType: 'audio/wav'));
    } catch (_) {}
  }

  // ==================== GERÇEKÇİ DİŞÇİ ALETİ SESLERİ ====================

  /// Cımbız / seçim "tık-pop" sesi
  void playPop() => _playCached('pop', () => _synthSweep(440, 920, 0.11, wave: _Wave.sine), volume: 0.78);

  /// Diş Macunu sıkma ("pfft-blup") sesi
  void playPasteSqueeze() {
    if (!_canPlayThrottled('paste', 160)) return;
    _playCached('paste', _generatePasteSquish, volume: 0.82);
  }

  /// Tartar temizleyici belirgin "tır-tır-tır-tır" kazıma sesi!
  void playTartarTirTir() {
    if (!_canPlayThrottled('tartar', 190)) return;
    _playCached('tartar', _generateTartarTirTir, volume: 0.90);
  }

  /// Diş fırçalama gerçekçi "fırç-fırç-fırç" kıl sürtünme ve köpük sesi!
  void playBrushScrub() {
    if (!_canPlayThrottled('brush', 210)) return;
    _playCached('brush', _generateToothbrushScrub, volume: 0.88);
  }

  /// Eski çağrılarla uyumluluk için alias
  void playScrub() => playBrushScrub();

  /// Su püskürtücü gerçekçi basınçlı su fışkırma ve şırıltı sesi!
  void playWaterSpray() {
    if (!_canPlayThrottled('water', 220)) return;
    _playCached('water', _generateRealisticWaterSpray, volume: 0.90);
  }

  /// Diş matkabı / mikromotor gerçekçi "vızzz-tır-tır" sesi!
  void playDrill() {
    if (!_canPlayThrottled('drill', 180)) return;
    _playCached('drill', _generateDrillBuzz, volume: 0.78);
  }

  /// Mikrop vakumu güçlü "vuuuuş-şlup!" emme sesi!
  void playVacuum() {
    if (!_canPlayThrottled('vacuum', 200)) return;
    _playCached('vacuum', _generateVacuumSuction, volume: 0.86);
  }

  /// Röntgen tarama bip-bip sesi
  void playXrayBeep() {
    if (!_canPlayThrottled('xray', 240)) return;
    _playCached(
      'xray',
      () => _synthNotes([
        (920.0, 0.07),
        (1380.0, 0.13),
      ]),
      volume: 0.80,
    );
  }

  /// Dolgu macunu aktarma & sıvama ("blup!") sesi
  void playFillingDrop() => _playCached('fill', _generatePasteSquish, volume: 0.85);

  /// UV Lazer ışığı parlayan kristal vızıltı sesi
  void playUvHum() {
    if (!_canPlayThrottled('uv', 200)) return;
    _playCached('uv', _generateUvShimmer, volume: 0.72);
  }

  /// Sıralı diş teli takarken her dişte yükselen neşeli nota + metalik tık
  void playBraceNote(int stepIndex) {
    final idx = stepIndex.clamp(0, _scaleFreqs.length - 1);
    final freq = _scaleFreqs[idx];
    _playCached(
      'brace_$idx',
      () => _synthNotes([(freq, 0.14), (freq * 1.25, 0.10)]),
      volume: 0.82,
    );
  }

  void playMeow() => _playCached('meow', _generateMeow, volume: 0.78);

  void playPurr() => _playCached('purr', _generatePurr, volume: 0.72);

  void playOops() => _playCached('oops', () => _synthSweep(300, 165, 0.19, wave: _Wave.triangle), volume: 0.70);

  void playCashRegister() => _playCached(
        'cash',
        () => _synthNotes([
          (1046.5, 0.07),
          (1318.5, 0.07),
          (1568.0, 0.18),
        ]),
        volume: 0.82,
      );

  void playStageClear() => _playCached(
        'stage',
        () => _synthNotes([
          (523.25, 0.09),
          (659.25, 0.09),
          (783.99, 0.11),
          (1046.50, 0.22),
        ]),
        volume: 0.84,
      );

  void playLevelComplete() => _playCached(
        'win',
        () => _synthNotes([
          (523.25, 0.10),
          (659.25, 0.10),
          (783.99, 0.10),
          (1046.50, 0.15),
          (987.77, 0.09),
          (1046.50, 0.34),
        ]),
        volume: 0.88,
      );

  // ==================== GERÇEKÇİ PCM WAV SENTEZLEYİCİLER ====================

  /// Tartar temizleyici: Belirgin hızlı "tır-tır-tır-tır" mekanik kazıma + taş çıtırtısı!
  Uint8List _generateTartarTirTir() {
    const seconds = 0.24;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    final rng = math.Random(101);
    double prevNoise = 0;

    for (int i = 0; i < count; i++) {
      final t = i / count;
      final sec = i / _sampleRate;
      // 4 hızlı keskin "tır" darbesi (yaklaşık 17 Hz ritmik darbe!)
      final pulsePhase = (sec * 18.0) % 1.0;
      final pulseEnv = math.exp(-pulsePhase * 5.2);
      // Kazıma çıtırtısı (yüksek geçişli gürültü) + metalik rezonans
      final raw = rng.nextDouble() * 2 - 1;
      final hpNoise = raw - prevNoise * 0.65;
      prevNoise = raw;

      final scrapeTone = math.sin(2 * math.pi * (1450 + 380 * pulsePhase) * sec) * 0.35 +
          math.sin(2 * math.pi * 620 * sec) * 0.25;
      final grit = hpNoise * 0.72;
      final env = math.sin(math.pi * t);
      final v = (grit + scrapeTone) * (0.28 + 0.72 * pulseEnv) * env * 0.88;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  /// Diş fırçalama: Gerçekçi ileri-geri "fırç-fırç" kıl sürtünmesi + köpük pıtırtısı!
  Uint8List _generateToothbrushScrub() {
    const seconds = 0.26;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    final rng = math.Random(42);
    double lp = 0;
    double bp = 0;

    for (int i = 0; i < count; i++) {
      final t = i / count;
      final sec = i / _sampleRate;
      // İleri-geri iki kıl darbesi ("fırç - fırç")
      final stroke = math.sin(math.pi * 2 * t).abs();
      final strokeEnv = math.pow(stroke, 0.7).toDouble();

      // Fırça kılı sürtünmesi için orta-yüksek bant geçiren gürültü
      final noise = rng.nextDouble() * 2 - 1;
      lp = lp * 0.55 + noise * 0.45;
      bp = lp - bp * 0.45;

      // Arada patlayan minik sabun köpüğü baloncukları
      final bubble = math.sin(2 * math.pi * (820 + 540 * ((sec * 11) % 1.0)) * sec) * 0.16;
      final env = math.sin(math.pi * t);
      final v = (bp * 1.15 + bubble) * strokeEnv * env * 0.85;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  /// Su püskürtücü: Gerçekçi basınçlı su fışkırma + su damlası şırıltısı!
  Uint8List _generateRealisticWaterSpray() {
    const seconds = 0.28;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    final rng = math.Random(77);
    double lp1 = 0;
    double lp2 = 0;

    for (int i = 0; i < count; i++) {
      final t = i / count;
      final sec = i / _sampleRate;
      final noise = rng.nextDouble() * 2 - 1;

      // Su akışı (yumuşak şelale/sprey spektrumu)
      lp1 = lp1 * 0.74 + noise * 0.26;
      lp2 = lp2 * 0.88 + lp1 * 0.12;
      final spray = (lp1 * 0.85 + (noise - lp1) * 0.35);

      // Şırıldayan su damlası frekans kaymaları (gerçek su sesi hissi!)
      final dropCycle1 = (sec * 13.0) % 1.0;
      final dropCycle2 = (sec * 19.0 + 0.4) % 1.0;
      final drop1 = math.sin(2 * math.pi * (520 + 780 * dropCycle1) * sec) *
          math.exp(-dropCycle1 * 6.5) *
          0.26;
      final drop2 = math.sin(2 * math.pi * (680 + 920 * dropCycle2) * sec) *
          math.exp(-dropCycle2 * 7.5) *
          0.20;

      final env = math.sin(math.pi * t);
      final v = (spray * 0.95 + lp2 * 0.55 + drop1 + drop2) * env * 0.92;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  /// Diş matkabı / mikromotor: "vızzzz-tır-tır" dönen elmas uç sesi
  Uint8List _generateDrillBuzz() {
    const seconds = 0.20;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    final rng = math.Random(19);
    for (int i = 0; i < count; i++) {
      final t = i / count;
      final sec = i / _sampleRate;
      final rattle = 0.72 + 0.28 * math.sin(2 * math.pi * 34 * sec);
      final whine = math.sin(2 * math.pi * (540 + 45 * math.sin(2 * math.pi * 24 * sec)) * sec) * 0.55 +
          math.sin(2 * math.pi * 1080 * sec) * 0.25 +
          math.sin(2 * math.pi * 1620 * sec) * 0.12;
      final grit = (rng.nextDouble() * 2 - 1) * 0.18;
      final env = math.sin(math.pi * t);
      final v = (whine + grit) * rattle * env * 0.78;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  /// Mikrop vakumu: Hava emme "vuuuuş-şlup" sesi
  Uint8List _generateVacuumSuction() {
    const seconds = 0.26;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    final rng = math.Random(33);
    double lp = 0;
    double phase = 0;
    for (int i = 0; i < count; i++) {
      final t = i / count;
      final freq = 260 + 480 * t; // Emme sırasında yükselen vakum tonu
      phase += 2 * math.pi * freq / _sampleRate;
      final noise = rng.nextDouble() * 2 - 1;
      lp = lp * 0.70 + noise * 0.30;
      final whoosh = lp * 0.80 + math.sin(phase) * 0.35;
      final env = math.sin(math.pi * t);
      samples[i] = (whoosh * env * 0.85 * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  /// Macun & Dolgu yumuşak "blup-pfft" sıkma sesi
  Uint8List _generatePasteSquish() {
    const seconds = 0.18;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    double phase = 0;
    for (int i = 0; i < count; i++) {
      final t = i / count;
      final freq = 260 + 520 * math.sin(math.pi * t);
      phase += 2 * math.pi * freq / _sampleRate;
      final env = math.sin(math.pi * t);
      final v = (math.sin(phase) * 0.72 + math.sin(phase * 2) * 0.22) * env * 0.80;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  /// UV ışığı parıltılı kristal tınısı
  Uint8List _generateUvShimmer() {
    const seconds = 0.22;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    for (int i = 0; i < count; i++) {
      final t = i / count;
      final sec = i / _sampleRate;
      final shimmer = 0.7 + 0.3 * math.sin(2 * math.pi * 16 * sec);
      final v = (math.sin(2 * math.pi * 880 * sec) * 0.45 +
              math.sin(2 * math.pi * 1318.5 * sec) * 0.35 +
              math.sin(2 * math.pi * 1760 * sec) * 0.20) *
          shimmer *
          math.sin(math.pi * t) *
          0.72;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  Uint8List _synthSweep(double startHz, double endHz, double seconds, {_Wave wave = _Wave.sine}) {
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    double phase = 0;
    for (int i = 0; i < count; i++) {
      final t = i / count;
      final freq = startHz + (endHz - startHz) * t;
      phase += 2 * math.pi * freq / _sampleRate;
      final env = math.sin(math.pi * t);
      final v = _sampleWave(phase, wave) * env * 0.72;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  Uint8List _synthNotes(List<(double, double)> notes) {
    final totalSamples = notes.fold<int>(0, (sum, n) => sum + (_sampleRate * n.$2).round());
    final samples = Int16List(totalSamples);
    int offset = 0;
    for (final (freq, dur) in notes) {
      final count = (_sampleRate * dur).round();
      for (int i = 0; i < count; i++) {
        final t = i / count;
        final timeSec = i / _sampleRate;
        final env = math.exp(-t * 3.0) * math.min(1.0, t * 18.0);
        final v = (math.sin(2 * math.pi * freq * timeSec) * 0.75 +
                math.sin(2 * math.pi * freq * 2 * timeSec) * 0.25) *
            env *
            0.74;
        samples[offset + i] = (v * 32767).round().clamp(-32768, 32767);
      }
      offset += count;
    }
    return _encodeWav(samples);
  }

  Uint8List _generateMeow() {
    const seconds = 0.36;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    double phase = 0;
    for (int i = 0; i < count; i++) {
      final t = i / count;
      final freq = t < 0.35
          ? 520 + (960 - 520) * (t / 0.35)
          : 960 - (960 - 470) * ((t - 0.35) / 0.65);
      phase += 2 * math.pi * freq / _sampleRate;
      final env = math.sin(math.pi * t);
      final v = (math.sin(phase) * 0.65 + math.sin(phase * 2) * 0.25 + math.sin(phase * 3) * 0.10) *
          env *
          0.68;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  Uint8List _generatePurr() {
    const seconds = 0.45;
    final count = (_sampleRate * seconds).round();
    final samples = Int16List(count);
    for (int i = 0; i < count; i++) {
      final t = i / count;
      final sec = i / _sampleRate;
      final rumble = math.sin(2 * math.pi * 26 * sec);
      final carrier = math.sin(2 * math.pi * 138 * sec);
      final env = math.sin(math.pi * t);
      final v = carrier * (0.5 + 0.5 * rumble) * env * 0.58;
      samples[i] = (v * 32767).round().clamp(-32768, 32767);
    }
    return _encodeWav(samples);
  }

  Uint8List _generateCheerfulLoop() {
    const melody = [
      (523.25, 0.24),
      (659.25, 0.24),
      (783.99, 0.24),
      (659.25, 0.24),
      (880.00, 0.24),
      (783.99, 0.24),
      (659.25, 0.48),
      (587.33, 0.24),
      (698.46, 0.24),
      (880.00, 0.24),
      (698.46, 0.24),
      (783.99, 0.24),
      (659.25, 0.24),
      (523.25, 0.48),
    ];
    return _synthNotes(melody);
  }

  double _sampleWave(double phase, _Wave wave) {
    switch (wave) {
      case _Wave.sine:
        return math.sin(phase);
      case _Wave.triangle:
        final p = (phase / (2 * math.pi)) % 1.0;
        return 4 * (p < 0.5 ? p : 1 - p) - 1;
    }
  }

  Uint8List _encodeWav(Int16List samples) {
    final byteLength = samples.length * 2;
    final buffer = ByteData(44 + byteLength);
    buffer.setUint8(0, 0x52);
    buffer.setUint8(1, 0x49);
    buffer.setUint8(2, 0x46);
    buffer.setUint8(3, 0x46);
    buffer.setUint32(4, 36 + byteLength, Endian.little);
    buffer.setUint8(8, 0x57);
    buffer.setUint8(9, 0x41);
    buffer.setUint8(10, 0x56);
    buffer.setUint8(11, 0x45);
    buffer.setUint8(12, 0x66);
    buffer.setUint8(13, 0x6D);
    buffer.setUint8(14, 0x74);
    buffer.setUint8(15, 0x20);
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, 1, Endian.little);
    buffer.setUint32(24, _sampleRate, Endian.little);
    buffer.setUint32(28, _sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    buffer.setUint8(36, 0x64);
    buffer.setUint8(37, 0x61);
    buffer.setUint8(38, 0x74);
    buffer.setUint8(39, 0x61);
    buffer.setUint32(40, byteLength, Endian.little);

    for (int i = 0; i < samples.length; i++) {
      buffer.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return buffer.buffer.asUint8List();
  }
}

enum _Wave { sine, triangle }
