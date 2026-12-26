// Neva'nın Diş Kliniği — 60 FPS Object-Pooled Parçacık + Hazır Dosya/ASMR Sentetik Ses + Haptic FeedbackManager
window.FeedbackManager = (function () {
  const MAX_POOL = 100;
  let sfxEnabled = true;
  let lastLightHapticMs = 0;

  // Ses dosyası önbelleği: assets/audio/{key}.mp3 (veya .wav) varsa oynatır, yoksa yumuşak ASMR Web Audio yedeği!
  const AUDIO_KEYS = [
    'brush_foam',
    'drill_loop',
    'tweezer_pop',
    'tooth_pull',
    'xray_scan',
    'uv_cure',
    'tooth_sparkle',
    'cat_purr',
    'win_fanfare',
  ];
  const fileStatus = {}; // key -> 'loading' | 'ready' | 'missing'
  const fileElements = {}; // key -> HTMLAudioElement
  let activeLoopEl = null;
  let activeLoopKey = null;

  function getAudioBase() {
    if (window.PATI_AUDIO_BASE) return window.PATI_AUDIO_BASE;
    return window.PATI_IS_PWA ? './audio' : '../audio';
  }

  function tryPreloadAudioFile(key) {
    if (fileStatus[key]) return;
    if (typeof Audio === 'undefined') {
      fileStatus[key] = 'missing';
      return;
    }
    fileStatus[key] = 'loading';
    const base = getAudioBase();
    const audio = new Audio();
    audio.preload = 'auto';
    audio.addEventListener('canplaythrough', () => {
      fileStatus[key] = 'ready';
      fileElements[key] = audio;
    }, { once: true });
    audio.addEventListener('error', () => {
      // .mp3 yoksa .wav dene, o da yoksa sentetik ASMR yedeğe geç
      if (audio.src.endsWith('.mp3')) {
        audio.src = `${base}/${key}.wav`;
      } else {
        fileStatus[key] = 'missing';
      }
    });
    audio.src = `${base}/${key}.mp3`;
  }

  // ==================== HAPTIC (TİTREŞİM) GERİ BİLDİRİMİ ====================
  function notifyHaptic(style) {
    try {
      if (window.FlutterBridge && window.FlutterBridge.postMessage) {
        window.FlutterBridge.postMessage(JSON.stringify({ type: 'haptic', style }));
        return;
      }
    } catch (_) {}
    try {
      if (navigator && typeof navigator.vibrate === 'function') {
        navigator.vibrate(style === 'medium' ? 26 : 10);
      }
    } catch (_) {}
  }

  function hapticLight() {
    const now = performance.now();
    if (now - lastLightHapticMs < 95) return; // 80–120ms aralıklı çok hafif dokunsal titreşim
    lastLightHapticMs = now;
    notifyHaptic('light');
  }

  function hapticMedium() {
    notifyHaptic('medium');
  }

  // ==================== ASMR SENTETİK SES YEDEKLERİ (WEB AUDIO) ====================
  function playSyntheticAsmr(key) {
    if (!sfxEnabled || !window.DentalAudio) return;
    const DA = window.DentalAudio;
    const c = DA.ensureCtx && DA.ensureCtx();
    if (!c) return;
    const now = c.currentTime;

    if (key === 'brush_foam') {
      // Yumuşak fırçalama + minik köpük pıtırtıları!
      DA.playBrushScrub();
      for (let i = 0; i < 2; i++) {
        const osc = c.createOscillator();
        const g = c.createGain();
        osc.type = 'sine';
        const f = 920 + Math.random() * 680;
        const t0 = now + i * 0.045;
        osc.frequency.setValueAtTime(f, t0);
        osc.frequency.exponentialRampToValueAtTime(f * 1.55, t0 + 0.035);
        g.gain.setValueAtTime(0.045, t0);
        g.gain.exponentialRampToValueAtTime(0.0001, t0 + 0.04);
        osc.connect(g); g.connect(c.destination);
        osc.start(t0); osc.stop(t0 + 0.045);
      }
    } else if (key === 'tooth_sparkle') {
      // Temiz kristal "ding-ting!" parıltı çınlaması!
      [1318.5, 1760.0, 2093.0].forEach((f, idx) => {
        const t0 = now + idx * 0.055;
        const osc = c.createOscillator();
        const g = c.createGain();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(f, t0);
        g.gain.setValueAtTime(0.0001, t0);
        g.gain.linearRampToValueAtTime(0.11, t0 + 0.01);
        g.gain.exponentialRampToValueAtTime(0.0001, t0 + 0.42);
        osc.connect(g); g.connect(c.destination);
        osc.start(t0); osc.stop(t0 + 0.45);
      });
    } else if (key === 'tweezer_pop') {
      DA.playPop();
    } else if (key === 'tooth_pull') {
      DA.playBoingPull();
    } else if (key === 'xray_scan') {
      DA.playXrayBeep();
    } else if (key === 'cat_purr') {
      DA.playPurr();
    } else if (key === 'win_fanfare') {
      DA.playNewToolFanfare();
    } else if (key === 'drill_loop') {
      DA.startContinuous('drill');
    } else if (key === 'uv_cure') {
      DA.startContinuous('uv');
    }
  }

  function playSound(key) {
    if (!sfxEnabled) return;
    if (!fileStatus[key]) tryPreloadAudioFile(key);
    if (fileStatus[key] === 'ready' && fileElements[key]) {
      try {
        const clone = fileElements[key].cloneNode();
        clone.volume = 0.72;
        clone.play().catch(() => playSyntheticAsmr(key));
        return;
      } catch (_) {}
    }
    playSyntheticAsmr(key);
  }

  function startLoop(key) {
    if (!sfxEnabled) return;
    if (activeLoopKey === key) return;
    stopLoop();
    activeLoopKey = key;
    if (!fileStatus[key]) tryPreloadAudioFile(key);
    if (fileStatus[key] === 'ready' && fileElements[key]) {
      try {
        const el = fileElements[key];
        el.loop = true;
        el.volume = 0.45;
        el.currentTime = 0;
        el.play().catch(() => playSyntheticAsmr(key));
        activeLoopEl = el;
        return;
      } catch (_) {}
    }
    playSyntheticAsmr(key);
  }

  function stopLoop() {
    if (activeLoopEl) {
      try { activeLoopEl.pause(); activeLoopEl.currentTime = 0; } catch (_) {}
      activeLoopEl = null;
    }
    activeLoopKey = null;
    if (window.DentalAudio) window.DentalAudio.stopContinuous();
  }

  function setSfxEnabled(enabled) {
    sfxEnabled = !!enabled;
    if (!sfxEnabled) stopLoop();
  }

  // ==================== 60 FPS OBJECT POOLING PARÇACIK HAVUZU (MAKS 100 PARÇACIK) ====================
  function createPooledParticleSystem(scene) {
    const sphereGeo = new THREE.SphereGeometry(0.044, 14, 10);
    const shardGeo = new THREE.DodecahedronGeometry(0.038, 0);
    const starGeo = new THREE.OctahedronGeometry(0.056, 0); // 4 köşeli elmas yıldız parıltısı!
    const confettiGeo = new THREE.PlaneGeometry(0.095, 0.055);

    const pool = [];
    for (let i = 0; i < MAX_POOL; i++) {
      const mat = new THREE.MeshPhysicalMaterial({
        color: 0xffffff,
        roughness: 0.12,
        clearcoat: 1.0,
        transparent: true,
        opacity: 0.9,
        side: THREE.DoubleSide,
      });
      const mesh = new THREE.Mesh(sphereGeo, mat);
      mesh.visible = false;
      scene.add(mesh);
      pool.push({
        active: false,
        kind: 'sparkle',
        mesh,
        mat,
        vx: 0, vy: 0, vz: 0,
        gravity: -4,
        life: 0,
        maxLife: 1,
        decay: 1.5,
        baseSx: 1, baseSy: 1, baseSz: 1,
        spinX: 0, spinY: 0, spinZ: 0,
      });
    }

    let cursor = 0;

    function acquire() {
      // Önce pasif slot ara; tüm 100 slot doluysa en yaşlı slotu sıfır GC ile yeniden kullan!
      for (let k = 0; k < MAX_POOL; k++) {
        const idx = (cursor + k) % MAX_POOL;
        if (!pool[idx].active) {
          cursor = (idx + 1) % MAX_POOL;
          return pool[idx];
        }
      }
      const p = pool[cursor];
      cursor = (cursor + 1) % MAX_POOL;
      return p;
    }

    function spawn(pos, kind, colorHex, count) {
      const n = Math.min(count || 1, 24);
      for (let i = 0; i < n; i++) {
        const p = acquire();
        p.active = true;
        p.kind = kind || 'sparkle';
        p.mesh.visible = true;
        p.mesh.position.copy(pos);
        p.mesh.rotation.set(Math.random() * 6, Math.random() * 6, Math.random() * 6);

        const isWater = kind === 'water';
        const isFoam = kind === 'bubble' || kind === 'foam';
        const isShard = kind === 'shard' || kind === 'dust';
        const isConfetti = kind === 'confetti';
        const isStar = kind === 'star' || kind === 'sparkle';

        p.mesh.geometry = isShard
          ? shardGeo
          : isConfetti
            ? confettiGeo
            : isStar
              ? starGeo
              : sphereGeo;

        const col = colorHex || (isWater ? 0x00b8ff : isFoam ? 0xffffff : 0xffd32a);
        p.mat.color.set(col);
        p.mat.emissive.set(isStar || isConfetti ? col : 0x000000);
        p.mat.emissiveIntensity = isStar ? 0.65 : isConfetti ? 0.35 : 0.0;
        p.mat.roughness = isWater ? 0.05 : isFoam ? 0.08 : isShard ? 0.72 : 0.15;
        p.mat.clearcoat = isWater || isFoam ? 1.0 : 0.35;
        p.mat.opacity = isWater ? 0.80 : isFoam ? 0.88 : 0.96;

        if (isWater) {
          const ws = 0.44 + Math.random() * 0.34;
          p.baseSx = ws * 0.58; p.baseSy = ws * 1.48; p.baseSz = ws * 0.58;
          p.vx = (Math.random() - 0.5) * 1.3;
          p.vy = 0.15 + Math.random() * 0.7;
          p.vz = 0.25 + Math.random() * 0.85;
          p.gravity = -11.0;
          p.decay = 2.2 + Math.random() * 0.7;
        } else if (isFoam) {
          const fs = 0.78 + Math.random() * 0.92;
          p.baseSx = fs; p.baseSy = fs; p.baseSz = fs;
          p.vx = (Math.random() - 0.5) * 1.15;
          p.vy = 0.45 + Math.random() * 1.25;
          p.vz = 0.20 + Math.random() * 0.95;
          p.gravity = 0.45;
          p.decay = 1.05 + Math.random() * 0.55;
        } else if (isConfetti) {
          const cs = 0.9 + Math.random() * 0.7;
          p.baseSx = cs; p.baseSy = cs; p.baseSz = cs;
          p.vx = (Math.random() - 0.5) * 3.8;
          p.vy = 1.6 + Math.random() * 2.6;
          p.vz = (Math.random() - 0.5) * 2.2;
          p.gravity = -3.4;
          p.decay = 0.55 + Math.random() * 0.35;
        } else if (isStar) {
          // 4 köşeli keskin elmas yıldız parıltısı!
          const ss = 0.55 + Math.random() * 0.72;
          p.baseSx = ss * 0.52; p.baseSy = ss * 1.38; p.baseSz = ss * 0.52;
          p.vx = (Math.random() - 0.5) * 2.6;
          p.vy = 0.7 + Math.random() * 2.0;
          p.vz = 0.45 + Math.random() * 1.6;
          p.gravity = -1.8;
          p.decay = 1.45 + Math.random() * 0.65;
        } else {
          const ds = 0.45 + Math.random() * 0.55;
          p.baseSx = ds; p.baseSy = ds; p.baseSz = ds;
          p.vx = (Math.random() - 0.5) * 2.6;
          p.vy = 0.5 + Math.random() * 1.8;
          p.vz = 0.35 + Math.random() * 1.6;
          p.gravity = -8.5;
          p.decay = 1.7 + Math.random() * 0.6;
        }

        p.life = 1.0;
        p.spinX = (Math.random() - 0.5) * 9;
        p.spinY = (Math.random() - 0.5) * 9;
        p.spinZ = (Math.random() - 0.5) * 7;
        p.mesh.scale.set(p.baseSx, p.baseSy, p.baseSz);
      }
    }

    function update(dt) {
      for (let i = 0; i < MAX_POOL; i++) {
        const p = pool[i];
        if (!p.active) continue;
        p.vy += p.gravity * dt;
        p.mesh.position.x += p.vx * dt;
        p.mesh.position.y += p.vy * dt;
        p.mesh.position.z += p.vz * dt;
        p.mesh.rotation.x += p.spinX * dt;
        p.mesh.rotation.y += p.spinY * dt;
        p.mesh.rotation.z += p.spinZ * dt;
        p.life -= p.decay * dt;
        if (p.life <= 0) {
          p.active = false;
          p.mesh.visible = false;
        } else {
          const fade = Math.min(1, p.life * 1.35);
          p.mesh.scale.set(p.baseSx * fade, p.baseSy * fade, p.baseSz * fade);
          p.mat.opacity = fade * (p.kind === 'water' ? 0.80 : 0.92);
        }
      }
    }

    function getActiveCount() {
      let c = 0;
      for (let i = 0; i < MAX_POOL; i++) if (pool[i].active) c++;
      return c;
    }

    return { spawn, update, getActiveCount, maxPool: MAX_POOL };
  }

  return {
    AUDIO_KEYS,
    playSound,
    startLoop,
    stopLoop,
    setSfxEnabled,
    hapticLight,
    hapticMedium,
    createPooledParticleSystem,
  };
})();
