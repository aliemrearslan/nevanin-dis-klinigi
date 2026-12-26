// Stüdyo Kalitesinde Çok Enstrümanlı Web Audio API Ses & Müzik Motoru
// (Sıcak Marimba + Elektrik Piyano Akorları + Pizzicato Bas + Yumuşak Shaker + Gerçekçi 3D Dişçi Aleti Efektleri)
window.DentalAudio = (function () {
  let ctx = null;
  let sfxEnabled = true;
  let musicEnabled = true;
  let bgmTimer = null;
  let bgmStep = 0;
  let masterOut = null;

  // Sürekli çalışan alet ses düğümleri (su püskürtme, matkap, vakum, uv)
  let contNodes = null;
  let contType = null;
  let lastBrushMs = 0;
  let lastTartarMs = 0;
  let lastDropMs = 0;
  let lastMeowMs = 0;

  function ensureCtx() {
    if (!ctx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return null;
      ctx = new AC();
      // Sıcak genel kompresör + çıkış kazancı (asla patlamayan yumuşak ses)
      const comp = ctx.createDynamicsCompressor();
      comp.threshold.value = -16;
      comp.knee.value = 18;
      comp.ratio.value = 4;
      comp.connect(ctx.destination);
      masterOut = comp;
    }
    if (ctx.state === 'suspended') {
      ctx.resume().catch(() => {});
    }
    if (musicEnabled && !bgmTimer) startBgm();
    return ctx;
  }

  function setSettings(sfx, music) {
    sfxEnabled = !!sfx;
    musicEnabled = !!music;
    if (!musicEnabled) stopBgm();
    else if (ctx) startBgm();
  }

  // ==================== SICAK ÇOK ENSTRÜMANLI PİXAR KLİNİK MÜZİĞİ ====================
  // Cmaj7 -> Am7 -> Dm9 -> G13 neşeli, huzurlu çocuk kliniği armonisi!
  const CHORDS = [
    [261.63, 329.63, 392.00, 493.88], // Cmaj7
    [220.00, 261.63, 329.63, 392.00], // Am7
    [293.66, 349.23, 440.00, 523.25], // Dm7
    [196.00, 246.94, 329.63, 349.23], // G13
  ];
  const BASS_LINE = [
    130.81, 0, 196.00, 130.81,
    110.00, 0, 164.81, 110.00,
    146.83, 0, 220.00, 146.83,
    98.00,  0, 146.83, 123.47,
  ];
  // Neşeli marimba melodisi (16 adım)
  const MARIMBA_MELODY = [
    523.25, 0, 659.25, 783.99,
    659.25, 587.33, 523.25, 0,
    587.33, 659.25, 698.46, 880.00,
    783.99, 659.25, 587.33, 0,
  ];

  function playMarimbaNote(c, freq, time, vol) {
    // Gerçek ahşap marimba tınısı: sıcak temel sinüs + hızlı sönen 4. harmonik ahşap tıkı
    const osc1 = c.createOscillator();
    const osc2 = c.createOscillator();
    const g1 = c.createGain();
    const g2 = c.createGain();

    osc1.type = 'sine';
    osc1.frequency.setValueAtTime(freq, time);
    g1.gain.setValueAtTime(0.0001, time);
    g1.gain.linearRampToValueAtTime(vol, time + 0.008);
    g1.gain.exponentialRampToValueAtTime(0.0001, time + 0.36);

    osc2.type = 'triangle';
    osc2.frequency.setValueAtTime(freq * 4.0, time);
    g2.gain.setValueAtTime(0.0001, time);
    g2.gain.linearRampToValueAtTime(vol * 0.22, time + 0.004);
    g2.gain.exponentialRampToValueAtTime(0.0001, time + 0.045);

    osc1.connect(g1); g1.connect(masterOut);
    osc2.connect(g2); g2.connect(masterOut);
    osc1.start(time); osc1.stop(time + 0.38);
    osc2.start(time); osc2.stop(time + 0.055);
  }

  function playRhodesChord(c, freqs, time) {
    freqs.forEach((f) => {
      const osc = c.createOscillator();
      const lpf = c.createBiquadFilter();
      const g = c.createGain();
      osc.type = 'triangle';
      osc.frequency.setValueAtTime(f, time);
      lpf.type = 'lowpass';
      lpf.frequency.setValueAtTime(980, time);
      g.gain.setValueAtTime(0.0001, time);
      g.gain.linearRampToValueAtTime(0.018, time + 0.04);
      g.gain.exponentialRampToValueAtTime(0.0001, time + 1.05);
      osc.connect(lpf); lpf.connect(g); g.connect(masterOut);
      osc.start(time); osc.stop(time + 1.08);
    });
  }

  function playPizzBass(c, freq, time) {
    const osc = c.createOscillator();
    const lpf = c.createBiquadFilter();
    const g = c.createGain();
    osc.type = 'triangle';
    osc.frequency.setValueAtTime(freq, time);
    lpf.type = 'lowpass';
    lpf.frequency.setValueAtTime(420, time);
    lpf.frequency.exponentialRampToValueAtTime(140, time + 0.25);
    g.gain.setValueAtTime(0.0001, time);
    g.gain.linearRampToValueAtTime(0.075, time + 0.01);
    g.gain.exponentialRampToValueAtTime(0.0001, time + 0.28);
    osc.connect(lpf); lpf.connect(g); g.connect(masterOut);
    osc.start(time); osc.stop(time + 0.30);
  }

  function playSoftShaker(c, time, accent) {
    const len = Math.floor(c.sampleRate * 0.045);
    const buf = c.createBuffer(1, len, c.sampleRate);
    const data = buf.getChannelData(0);
    for (let i = 0; i < len; i++) {
      data[i] = (Math.random() * 2 - 1) * Math.exp(-i / (len * 0.35));
    }
    const src = c.createBufferSource();
    src.buffer = buf;
    const hpf = c.createBiquadFilter();
    hpf.type = 'bandpass';
    hpf.frequency.value = 6500;
    hpf.Q.value = 1.4;
    const g = c.createGain();
    g.gain.value = accent ? 0.022 : 0.011;
    src.connect(hpf); hpf.connect(g); g.connect(masterOut);
    src.start(time);
  }

  function startBgm() {
    if (bgmTimer || !musicEnabled) return;
    bgmTimer = setInterval(() => {
      if (!musicEnabled || !ctx || ctx.state !== 'running') return;
      const now = ctx.currentTime + 0.02;
      const idx = bgmStep % 16;

      // Her 4 adımda sıcak elektrik piyano akoru
      if (idx % 4 === 0) {
        playRhodesChord(ctx, CHORDS[Math.floor(idx / 4)], now);
      }
      // Sıcak pizzicato yürüyen bas
      const bf = BASS_LINE[idx];
      if (bf > 0) playPizzBass(ctx, bf, now);

      // Neşeli ahşap marimba melodisi
      const mf = MARIMBA_MELODY[idx];
      if (mf > 0) playMarimbaNote(ctx, mf, now, 0.048);

      // Yumuşak ritmik shaker
      playSoftShaker(ctx, now, idx % 2 === 0);

      bgmStep++;
    }, 280);
  }

  function stopBgm() {
    if (bgmTimer) { clearInterval(bgmTimer); bgmTimer = null; }
  }

  function makeNoiseBuffer(c, seconds) {
    const len = Math.floor(c.sampleRate * seconds);
    const buf = c.createBuffer(1, len, c.sampleRate);
    const d = buf.getChannelData(0);
    for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
    return buf;
  }

  // ==================== GERÇEKÇİ SÜREKLİ ALET SESLERİ ====================
  function startContinuous(type) {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    if (contType === type && contNodes) return;
    stopContinuous();
    contType = type;

    const now = c.currentTime;
    if (type === 'water') {
      // Gerçekçi basınçlı su fışkırma + parlak su sıçrama şırıltısı!
      const src = c.createBufferSource();
      src.buffer = makeNoiseBuffer(c, 1.5);
      src.loop = true;

      const bp = c.createBiquadFilter();
      bp.type = 'bandpass';
      bp.frequency.setValueAtTime(2500, now);
      bp.Q.setValueAtTime(0.85, now);

      const lfo = c.createOscillator();
      lfo.frequency.value = 11.5;
      const lfoGain = c.createGain();
      lfoGain.gain.value = 850;
      lfo.connect(lfoGain);
      lfoGain.connect(bp.frequency);

      const hp = c.createBiquadFilter();
      hp.type = 'highpass';
      hp.frequency.value = 950;

      const g = c.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.30, now + 0.05);

      src.connect(bp); bp.connect(hp); hp.connect(g); g.connect(masterOut);
      src.start(now); lfo.start(now);
      contNodes = { stop: () => { try { g.gain.linearRampToValueAtTime(0.0001, c.currentTime + 0.06); src.stop(c.currentTime + 0.08); lfo.stop(c.currentTime + 0.08); } catch (_) {} } };
    } else if (type === 'drill') {
      // Gerçekçi yüksek devirli dişçi mikromotoru (vızzzz)
      const osc1 = c.createOscillator();
      const osc2 = c.createOscillator();
      osc1.type = 'sawtooth';
      osc1.frequency.setValueAtTime(520, now);
      osc2.type = 'sine';
      osc2.frequency.setValueAtTime(1040, now);

      const bp = c.createBiquadFilter();
      bp.type = 'bandpass';
      bp.frequency.value = 1350;
      bp.Q.value = 2.0;

      const g = c.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.11, now + 0.04);

      osc1.connect(bp); osc2.connect(bp); bp.connect(g); g.connect(masterOut);
      osc1.start(now); osc2.start(now);
      contNodes = { stop: () => { try { g.gain.linearRampToValueAtTime(0.0001, c.currentTime + 0.05); osc1.stop(c.currentTime + 0.07); osc2.stop(c.currentTime + 0.07); } catch (_) {} } };
    } else if (type === 'vacuum') {
      // Güçlü mikrop vakumu (vuuuuuş!)
      const src = c.createBufferSource();
      src.buffer = makeNoiseBuffer(c, 1.2);
      src.loop = true;
      const bp = c.createBiquadFilter();
      bp.type = 'bandpass';
      bp.frequency.value = 650;
      bp.Q.value = 1.6;
      const g = c.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.24, now + 0.05);
      src.connect(bp); bp.connect(g); g.connect(masterOut);
      src.start(now);
      contNodes = { stop: () => { try { g.gain.linearRampToValueAtTime(0.0001, c.currentTime + 0.06); src.stop(c.currentTime + 0.08); } catch (_) {} } };
    } else if (type === 'uv') {
      // Kristal UV ışın sesi
      const osc = c.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(1260, now);
      const lfo = c.createOscillator();
      lfo.frequency.value = 9;
      const lg = c.createGain();
      lg.gain.value = 50;
      lfo.connect(lg); lg.connect(osc.frequency);
      const g = c.createGain();
      g.gain.setValueAtTime(0.001, now);
      g.gain.linearRampToValueAtTime(0.08, now + 0.05);
      osc.connect(g); g.connect(masterOut);
      osc.start(now); lfo.start(now);
      contNodes = { stop: () => { try { g.gain.linearRampToValueAtTime(0.0001, c.currentTime + 0.05); osc.stop(c.currentTime + 0.07); lfo.stop(c.currentTime + 0.07); } catch (_) {} } };
    }
  }

  function stopContinuous() {
    if (contNodes) { contNodes.stop(); contNodes = null; }
    contType = null;
  }

  // ==================== TEKİL & RİTMİK GERÇEKÇİ ALET SESLERİ ====================
  function playWaterDrop() {
    if (!sfxEnabled) return;
    const nowMs = performance.now();
    if (nowMs - lastDropMs < 95) return;
    lastDropMs = nowMs;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const osc = c.createOscillator();
    const g = c.createGain();
    osc.type = 'sine';
    const startF = 720 + Math.random() * 450;
    osc.frequency.setValueAtTime(startF, now);
    osc.frequency.exponentialRampToValueAtTime(startF * 2.15, now + 0.065);
    g.gain.setValueAtTime(0.10, now);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.075);
    osc.connect(g); g.connect(masterOut);
    osc.start(now); osc.stop(now + 0.08);
  }

  function playBrushScrub() {
    if (!sfxEnabled) return;
    const nowMs = performance.now();
    if (nowMs - lastBrushMs < 165) return;
    lastBrushMs = nowMs;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    for (let stroke = 0; stroke < 2; stroke++) {
      const t0 = now + stroke * 0.085;
      const src = c.createBufferSource();
      src.buffer = makeNoiseBuffer(c, 0.085);
      const bp = c.createBiquadFilter();
      bp.type = 'bandpass';
      bp.frequency.setValueAtTime(stroke === 0 ? 1900 : 2500, t0);
      bp.Q.value = 1.4;
      const g = c.createGain();
      g.gain.setValueAtTime(0.001, t0);
      g.gain.linearRampToValueAtTime(0.24, t0 + 0.025);
      g.gain.exponentialRampToValueAtTime(0.001, t0 + 0.08);
      src.connect(bp); bp.connect(g); g.connect(masterOut);
      src.start(t0); src.stop(t0 + 0.085);
    }
  }

  function playTartarTirTir() {
    if (!sfxEnabled) return;
    const nowMs = performance.now();
    if (nowMs - lastTartarMs < 155) return;
    lastTartarMs = nowMs;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    for (let k = 0; k < 4; k++) {
      const t0 = now + k * 0.042;
      const osc = c.createOscillator();
      const g = c.createGain();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(1600 + (k % 2) * 320, t0);
      osc.frequency.exponentialRampToValueAtTime(620, t0 + 0.032);
      g.gain.setValueAtTime(0.14, t0);
      g.gain.exponentialRampToValueAtTime(0.0001, t0 + 0.035);
      osc.connect(g); g.connect(masterOut);
      osc.start(t0); osc.stop(t0 + 0.038);
    }
  }

  function playPop() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const osc = c.createOscillator();
    const g = c.createGain();
    osc.type = 'sine';
    osc.frequency.setValueAtTime(420, now);
    osc.frequency.exponentialRampToValueAtTime(980, now + 0.09);
    g.gain.setValueAtTime(0.20, now);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.11);
    osc.connect(g); g.connect(masterOut);
    osc.start(now); osc.stop(now + 0.12);
  }

  function playSquish() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const osc = c.createOscillator();
    const g = c.createGain();
    osc.type = 'triangle';
    osc.frequency.setValueAtTime(340, now);
    osc.frequency.exponentialRampToValueAtTime(160, now + 0.08);
    osc.frequency.exponentialRampToValueAtTime(520, now + 0.16);
    g.gain.setValueAtTime(0.20, now);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.17);
    osc.connect(g); g.connect(masterOut);
    osc.start(now); osc.stop(now + 0.18);
  }

  // Çift formantlı gerçekçi kedi miyavlama sentezleyici ('greet' | 'tickle' | 'ouch')
  function playMeow(mood) {
    if (!sfxEnabled) return;
    const nowMs = performance.now();
    if (mood !== 'greet' && nowMs - lastMeowMs < 1350) return;
    lastMeowMs = nowMs;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const kind = mood || 'greet';

    const osc = c.createOscillator();
    osc.type = 'sawtooth';

    // Kedi ses teli perdesi (pitch) ve formant filtresi (ağız açılma 'm-i-y-a-a-v' şekli!)
    const f1 = c.createBiquadFilter();
    f1.type = 'bandpass';
    f1.Q.value = 3.6;

    const f2 = c.createBiquadFilter();
    f2.type = 'bandpass';
    f2.Q.value = 4.2;

    const g = c.createGain();
    let dur = 0.42;

    if (kind === 'tickle') {
      // Huylanınca çıkan tatlı, hafif titrek gıdıklanma miyavı ("mrr-iyav!")
      dur = 0.34;
      const jitter = (Math.random() - 0.5) * 60;
      osc.frequency.setValueAtTime(640 + jitter, now);
      osc.frequency.linearRampToValueAtTime(980 + jitter, now + 0.09);
      osc.frequency.linearRampToValueAtTime(760 + jitter, now + 0.18);
      osc.frequency.exponentialRampToValueAtTime(590, now + dur);

      // Minik tatlı vibrato (huylanma titremesi!)
      const vib = c.createOscillator();
      vib.frequency.value = 22;
      const vg = c.createGain();
      vg.gain.value = 28;
      vib.connect(vg); vg.connect(osc.frequency);
      vib.start(now); vib.stop(now + dur + 0.02);

      f1.frequency.setValueAtTime(750, now);
      f1.frequency.linearRampToValueAtTime(1250, now + 0.12);
      f1.frequency.exponentialRampToValueAtTime(680, now + dur);
      f2.frequency.setValueAtTime(1850, now);
      f2.frequency.linearRampToValueAtTime(2650, now + 0.12);
      f2.frequency.exponentialRampToValueAtTime(1500, now + dur);
    } else if (kind === 'ouch') {
      // İrkilme / şaşırma miyavı ("miyav!")
      dur = 0.28;
      osc.frequency.setValueAtTime(580, now);
      osc.frequency.linearRampToValueAtTime(1060, now + 0.06);
      osc.frequency.exponentialRampToValueAtTime(490, now + dur);

      f1.frequency.setValueAtTime(920, now);
      f1.frequency.linearRampToValueAtTime(1420, now + 0.07);
      f1.frequency.exponentialRampToValueAtTime(620, now + dur);
      f2.frequency.setValueAtTime(2100, now);
      f2.frequency.linearRampToValueAtTime(2800, now + 0.07);
      f2.frequency.exponentialRampToValueAtTime(1350, now + dur);
    } else {
      // Karşılama & neşeli tatlı kedi miyavı ("miyaaav~")
      dur = 0.44;
      const jitter = (Math.random() - 0.5) * 45;
      osc.frequency.setValueAtTime(510 + jitter, now);
      osc.frequency.linearRampToValueAtTime(790 + jitter, now + 0.12);
      osc.frequency.linearRampToValueAtTime(720 + jitter, now + 0.26);
      osc.frequency.exponentialRampToValueAtTime(440, now + dur);

      f1.frequency.setValueAtTime(650, now);
      f1.frequency.linearRampToValueAtTime(1180, now + 0.14);
      f1.frequency.exponentialRampToValueAtTime(540, now + dur);
      f2.frequency.setValueAtTime(1600, now);
      f2.frequency.linearRampToValueAtTime(2450, now + 0.14);
      f2.frequency.exponentialRampToValueAtTime(1250, now + dur);
    }

    g.gain.setValueAtTime(0.001, now);
    g.gain.linearRampToValueAtTime(0.28, now + 0.045);
    g.gain.setValueAtTime(0.24, now + dur * 0.58);
    g.gain.exponentialRampToValueAtTime(0.0001, now + dur);

    osc.connect(f1); osc.connect(f2);
    f1.connect(g); f2.connect(g);
    g.connect(masterOut);
    osc.start(now); osc.stop(now + dur + 0.03);
  }

  function playPurr() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const osc = c.createOscillator();
    const amp = c.createOscillator();
    const ampGain = c.createGain();
    const g = c.createGain();
    osc.type = 'sine';
    osc.frequency.value = 110;
    amp.frequency.value = 25;
    ampGain.gain.value = 0.08;
    g.gain.setValueAtTime(0.09, now);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.65);
    amp.connect(ampGain); ampGain.connect(g.gain);
    osc.connect(g); g.connect(masterOut);
    osc.start(now); amp.start(now);
    osc.stop(now + 0.68); amp.stop(now + 0.68);
  }

  function playOops() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const osc = c.createOscillator();
    const g = c.createGain();
    osc.type = 'triangle';
    osc.frequency.setValueAtTime(300, now);
    osc.frequency.linearRampToValueAtTime(165, now + 0.18);
    g.gain.setValueAtTime(0.18, now);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.20);
    osc.connect(g); g.connect(masterOut);
    osc.start(now); osc.stop(now + 0.22);
  }

  function playXrayBeep() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    [920, 1400].forEach((f, i) => {
      const osc = c.createOscillator();
      const g = c.createGain();
      osc.frequency.value = f;
      g.gain.setValueAtTime(0.14, now + i * 0.08);
      g.gain.exponentialRampToValueAtTime(0.0001, now + i * 0.08 + 0.09);
      osc.connect(g); g.connect(masterOut);
      osc.start(now + i * 0.08); osc.stop(now + i * 0.08 + 0.10);
    });
  }

  function playBraceNote(step) {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const scale = [523.25, 587.33, 659.25, 698.46, 783.99, 880, 987.77, 1046.5, 1174.66, 1318.5, 1396.9, 1568];
    const f = scale[step % scale.length];
    playMarimbaNote(c, f, c.currentTime, 0.22);
  }

  // Müzikli Kristal Diş Teli için sihirli arp melodisi!
  function playHarpChime(step) {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const chords = [
      [523.25, 659.25, 783.99, 1046.5],
      [587.33, 739.99, 880.0, 1174.66],
      [659.25, 783.99, 987.77, 1318.5],
      [698.46, 880.0, 1046.5, 1396.9],
    ];
    const notes = chords[step % chords.length];
    notes.forEach((f, idx) => {
      const t0 = now + idx * 0.055;
      const osc = c.createOscillator();
      const g = c.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(f, t0);
      g.gain.setValueAtTime(0.001, t0);
      g.gain.linearRampToValueAtTime(0.14, t0 + 0.015);
      g.gain.exponentialRampToValueAtTime(0.0001, t0 + 0.52);
      osc.connect(g); g.connect(masterOut);
      osc.start(t0); osc.stop(t0 + 0.55);
    });
  }

  function playVictory() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    [523.25, 659.25, 783.99, 1046.5].forEach((f, i) => {
      playMarimbaNote(c, f, now + i * 0.09, 0.20);
    });
  }

  // Sallanan diş çekilirken çıkan eğlenceli yaylı "pıt-boing!" sesi (çocuklar için komik & sevimli!)
  function playBoingPull() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const osc = c.createOscillator();
    const g = c.createGain();
    osc.type = 'sine';
    osc.frequency.setValueAtTime(240, now);
    osc.frequency.exponentialRampToValueAtTime(760, now + 0.12);
    osc.frequency.exponentialRampToValueAtTime(420, now + 0.22);
    osc.frequency.exponentialRampToValueAtTime(920, now + 0.32);
    g.gain.setValueAtTime(0.24, now);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.36);
    osc.connect(g); g.connect(masterOut);
    osc.start(now); osc.stop(now + 0.38);
  }

  // Naneli ferahlık spreyi / yatıştırıcı jel "fıssst!" sesi
  function playSprayMist() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const src = c.createBufferSource();
    src.buffer = makeNoiseBuffer(c, 0.22);
    const hp = c.createBiquadFilter();
    hp.type = 'highpass';
    hp.frequency.setValueAtTime(3400, now);
    const g = c.createGain();
    g.gain.setValueAtTime(0.001, now);
    g.gain.linearRampToValueAtTime(0.22, now + 0.025);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.21);
    src.connect(hp); hp.connect(g); g.connect(masterOut);
    src.start(now); src.stop(now + 0.22);
  }

  // Çarpık diş hizalanırken çıkan sihirli kayma tınısı
  function playStraightenChime() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    [587.33, 739.99, 880.0, 1174.66].forEach((f, i) => {
      playMarimbaNote(c, f, now + i * 0.055, 0.17);
    });
  }

  // Yeni alet açılış kutlama fanfarı
  function playNewToolFanfare() {
    if (!sfxEnabled) return;
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    [523.25, 659.25, 783.99, 987.77, 1046.5].forEach((f, i) => {
      playMarimbaNote(c, f, now + i * 0.075, 0.19);
    });
  }

  return {
    ensureCtx,
    setSettings,
    startContinuous,
    stopContinuous,
    playWaterDrop,
    playBrushScrub,
    playTartarTirTir,
    playPop,
    playSquish,
    playMeow,
    playPurr,
    playOops,
    playXrayBeep,
    playBraceNote,
    playHarpChime,
    playVictory,
    playBoingPull,
    playSprayMist,
    playStraightenChime,
    playNewToolFanfare,
  };
})();
