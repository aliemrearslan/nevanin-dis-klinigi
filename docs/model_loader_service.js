// Merkezi .GLB + Draco 3D Model Yükleyici, Otomatik Box3 Ölçekleme/Hizalama, Önbellek ve Güvenli Yedek (Fallback) Servisi
window.ModelLoaderService = (function () {
  const glbCache = new Map();       // url -> { scene, animations }
  const missingUrls = new Set();    // url -> eksik olduğu loglanmış dosyalar (tekrar hata vermez)
  const pendingLoads = new Map();   // url -> Promise

  let gltfLoader = null;
  let dracoLoader = null;

  function getModelsBasePath() {
    if (window.PATI_MODELS_BASE) return window.PATI_MODELS_BASE;
    // Flutter WebView: assets/3d/index.html -> ../models
    // GitHub Pages PWA: docs/index.html -> ./models
    return window.PATI_IS_PWA ? './models' : '../models';
  }

  function ensureLoader() {
    if (gltfLoader) return gltfLoader;
    if (!window.THREE || !THREE.GLTFLoader) return null;
    gltfLoader = new THREE.GLTFLoader();
    if (THREE.DRACOLoader) {
      dracoLoader = new THREE.DRACOLoader();
      dracoLoader.setDecoderPath('./vendor/draco/');
      gltfLoader.setDRACOLoader(dracoLoader);
    }
    return gltfLoader;
  }

  // Kritik: Dışarıdan gelen her .glb modelinin boyutunu hedef yüksekliğe orantılı ölçekler
  // ve en alt noktasını (box.min.y) tam 0 hizasına çekerek tezgâh/zemin üstüne sıfır oturtur!
  function normalizeModel(rootObj, targetHeight) {
    const wrapper = new THREE.Group();
    wrapper.add(rootObj);
    wrapper.updateMatrixWorld(true);

    const box = new THREE.Box3().setFromObject(rootObj);
    const size = new THREE.Vector3();
    const center = new THREE.Vector3();
    box.getSize(size);
    box.getCenter(center);

    const h = Math.max(0.001, size.y);
    const scale = targetHeight / h;
    rootObj.scale.multiplyScalar(scale);
    rootObj.updateMatrixWorld(true);

    const scaledBox = new THREE.Box3().setFromObject(rootObj);
    const scaledCenter = new THREE.Vector3();
    scaledBox.getCenter(scaledCenter);

    rootObj.position.x -= scaledCenter.x;
    rootObj.position.z -= scaledCenter.z;
    rootObj.position.y -= scaledBox.min.y; // En alt nokta tam y = 0!

    wrapper.traverse((child) => {
      if (child.isMesh) {
        child.castShadow = true;
        child.receiveShadow = true;
        if (child.material) {
          const mats = Array.isArray(child.material) ? child.material : [child.material];
          mats.forEach((m) => {
            if ('envMapIntensity' in m) m.envMapIntensity = 1.05;
          });
        }
      }
    });

    wrapper.updateMatrixWorld(true);
    return wrapper;
  }

  // Kilitli kediler için kaba kahverengi kilit kutusu yerine zarif yarı-saydam silüet efekti
  function applyLockedSilhouette(obj, locked) {
    if (!locked) return;
    obj.traverse((child) => {
      if (child.isMesh && child.material) {
        const cloneMat = (m) => {
          const cm = m.clone();
          cm.transparent = true;
          cm.opacity = Math.min(cm.opacity !== undefined ? cm.opacity : 1.0, 0.52);
          if (cm.color) {
            cm.color = cm.color.clone().lerp(new THREE.Color(0x9fb5c4), 0.45);
          }
          return cm;
        };
        child.material = Array.isArray(child.material)
          ? child.material.map(cloneMat)
          : cloneMat(child.material);
      }
    });
  }

  function loadGltfRaw(url, displayPath) {
    if (glbCache.has(url)) {
      return Promise.resolve(glbCache.get(url));
    }
    if (missingUrls.has(url)) {
      return Promise.resolve(null);
    }
    if (pendingLoads.has(url)) {
      return pendingLoads.get(url);
    }

    const loader = ensureLoader();
    if (!loader) {
      missingUrls.add(url);
      return Promise.resolve(null);
    }

    const p = new Promise((resolve) => {
      try {
        loader.load(
          url,
          (gltf) => {
            const entry = {
              scene: gltf.scene || (gltf.scenes && gltf.scenes[0]),
              animations: gltf.animations || [],
            };
            if (entry.scene) {
              glbCache.set(url, entry);
              resolve(entry);
            } else {
              missingUrls.add(url);
              resolve(null);
            }
          },
          undefined,
          () => {
            if (!missingUrls.has(url)) {
              missingUrls.add(url);
              console.info(
                `[ModelLoaderService] Eksik .glb dosyası: ${displayPath} — geçici 3D placeholder gösteriliyor.`
              );
            }
            resolve(null);
          }
        );
      } catch (_) {
        missingUrls.add(url);
        resolve(null);
      }
    }).finally(() => {
      pendingLoads.delete(url);
    });

    pendingLoads.set(url, p);
    return p;
  }

  // ==================== KEDİ .GLB YÜKLEYİCİ + GÜVENLİ PLACEHOLDER ====================
  function buildCatPlaceholder(cat, targetHeight) {
    // Mevcut stilize 3D kedi oluşturucusu varsa onu kullan, yoksa temiz modern kapsül placeholder çiz
    if (window.CatModels3D && typeof CatModels3D.buildCat3D === 'function') {
      const rig = CatModels3D.buildCat3D(cat, { withTeeth: false });
      const normalized = normalizeModel(rig.root, targetHeight);
      return { object: normalized, rig, mixer: null, isFallback: true };
    }
    const g = new THREE.Group();
    const fur = new THREE.MeshStandardMaterial({
      color: cat.furPrimary || '#ff9f43',
      roughness: 0.48,
      metalness: 0.05,
    });
    const body = new THREE.Mesh(new THREE.SphereGeometry(0.45, 24, 18), fur);
    body.scale.set(0.95, 1.15, 0.85);
    body.position.y = 0.52;
    const head = new THREE.Mesh(new THREE.SphereGeometry(0.38, 24, 18), fur);
    head.position.y = 1.12;
    g.add(body, head);
    return { object: normalizeModel(g, targetHeight), rig: null, mixer: null, isFallback: true };
  }

  async function loadCatModel(cat, opts) {
    const options = opts || {};
    const cfg = (window.CAT_MODELS_CONFIG && window.CAT_MODELS_CONFIG[cat.id]) || {
      file: `${cat.id}.glb`,
      targetHeight: 1.45,
    };
    const targetHeight = options.targetHeight || cfg.targetHeight || 1.45;
    const base = getModelsBasePath();
    const url = `${base}/cats/${cfg.file}`;
    const displayPath = `assets/models/cats/${cfg.file}`;

    const entry = await loadGltfRaw(url, displayPath);
    if (entry && entry.scene) {
      const cloned = entry.scene.clone(true);
      const normalized = normalizeModel(cloned, targetHeight);
      if (options.locked) applyLockedSilhouette(normalized, true);

      let mixer = null;
      if (entry.animations && entry.animations.length > 0 && THREE.AnimationMixer) {
        mixer = new THREE.AnimationMixer(cloned);
        const idleClip =
          entry.animations.find((a) => /idle|breath|stand/i.test(a.name)) ||
          entry.animations[0];
        if (idleClip) mixer.clipAction(idleClip).play();
      }
      return { object: normalized, rig: null, mixer, isFallback: false, file: cfg.file };
    }

    const fb = buildCatPlaceholder(cat, targetHeight);
    if (options.locked) applyLockedSilhouette(fb.object, true);
    fb.file = cfg.file;
    return fb;
  }

  // ==================== 6 SLOTLU 3D KLİNİK DEKORASYON YÜKLEYİCİ + STİLİZE YEDEKLER ====================
  function buildClinicSlotFallback(slotId, level) {
    const grp = new THREE.Group();
    const woodMat = new THREE.MeshStandardMaterial({ color: 0xd9b38c, roughness: 0.45 });
    const whiteMat = new THREE.MeshPhysicalMaterial({ color: 0xfffdf9, roughness: 0.28, clearcoat: 0.45 });
    const goldMat = new THREE.MeshStandardMaterial({ color: 0xf4c430, metalness: 0.82, roughness: 0.20 });
    const mintMat = new THREE.MeshPhysicalMaterial({ color: 0x7fd8c4, roughness: 0.32, clearcoat: 0.35 });
    const pinkMat = new THREE.MeshPhysicalMaterial({ color: 0xffa6c1, roughness: 0.45 });
    const glassMat = new THREE.MeshPhysicalMaterial({
      color: 0xb8f3ff,
      roughness: 0.08,
      transparent: true,
      opacity: 0.46,
      clearcoat: 1.0,
    });
    const animatedParts = [];

    if (slotId === 'muayene_tezgahi') {
      // Tezgâh üstü yükseltme eklentileri (Lv1 Peluş Minderler, Lv2 Ahşap+LED Şerit, Lv3 VIP Altın Süsleme!)
      const pillowCols = level === 1 ? [0xffc2d4, 0xb8e8dc, 0xffe4a8] : level === 2 ? [0x8ee4d1, 0xffd1e0, 0x99d6ff] : [0xffe082, 0xffb3c6, 0xa8e6cf];
      for (let i = 0; i < 4; i++) {
        const x = (i - 1) * 2.15;
        const cushion = new THREE.Mesh(
          new THREE.CylinderGeometry(0.68, 0.72, 0.14, 24),
          new THREE.MeshStandardMaterial({ color: pillowCols[i % pillowCols.length], roughness: 0.85 })
        );
        cushion.position.set(x, 0.07, 0);
        grp.add(cushion);
        if (level >= 3) {
          const trim = new THREE.Mesh(new THREE.TorusGeometry(0.70, 0.032, 10, 28), goldMat);
          trim.rotation.x = Math.PI * 0.5;
          trim.position.set(x, 0.11, 0);
          grp.add(trim);
        }
      }
      if (level >= 2) {
        const ledMat = new THREE.MeshBasicMaterial({ color: level >= 3 ? 0xffe066 : 0x74f5e4 });
        const ledBar = new THREE.Mesh(new THREE.BoxGeometry(8.6, 0.055, 0.06), ledMat);
        ledBar.position.set(1.05, -0.05, 1.04);
        grp.add(ledBar);
      }
      if (level >= 3) {
        const crownPlaque = new THREE.Mesh(new THREE.BoxGeometry(0.62, 0.24, 0.06), goldMat);
        crownPlaque.position.set(0, -0.24, 1.05);
        grp.add(crownPlaque);
      }
    } else if (slotId === 'kose_akvaryum') {
      // Lv1 Küçük Fanus -> Lv2 Işıklı Tropikal Akvaryum -> Lv3 Dev Mercan Akvaryumu!
      const standH = level === 1 ? 0.92 : level === 2 ? 0.96 : 1.0;
      const standW = level === 1 ? 0.82 : level === 2 ? 1.15 : 1.48;
      const stand = new THREE.Mesh(new THREE.BoxGeometry(standW, standH, 0.72), level >= 3 ? whiteMat : woodMat);
      stand.position.y = standH * 0.5;
      grp.add(stand);

      if (level === 1) {
        const bowl = new THREE.Mesh(new THREE.SphereGeometry(0.36, 22, 18), glassMat);
        bowl.position.y = standH + 0.34;
        const fish = new THREE.Mesh(new THREE.SphereGeometry(0.08, 12, 10), new THREE.MeshStandardMaterial({ color: 0xff8c24, roughness: 0.3 }));
        fish.scale.set(1.5, 0.9, 0.7);
        fish.position.set(0, standH + 0.36, 0);
        grp.add(bowl, fish);
        animatedParts.push({ type: 'fish', mesh: fish, centerY: standH + 0.36, radius: 0.14, speed: 1.8 });
      } else {
        const tankW = level === 2 ? 1.06 : 1.38;
        const tankH = level === 2 ? 0.78 : 1.08;
        const water = new THREE.Mesh(
          new THREE.BoxGeometry(tankW - 0.08, tankH - 0.08, 0.58),
          new THREE.MeshPhysicalMaterial({ color: level === 3 ? 0x26d9ff : 0x5ce1e6, transparent: true, opacity: 0.42, roughness: 0.1 })
        );
        water.position.y = standH + tankH * 0.5;
        const glassBox = new THREE.Mesh(new THREE.BoxGeometry(tankW, tankH, 0.64), glassMat);
        glassBox.position.y = standH + tankH * 0.5;
        const cap = new THREE.Mesh(new THREE.BoxGeometry(tankW + 0.06, 0.08, 0.68), level === 3 ? goldMat : whiteMat);
        cap.position.y = standH + tankH + 0.04;
        const led = new THREE.Mesh(new THREE.BoxGeometry(tankW - 0.14, 0.04, 0.18), new THREE.MeshBasicMaterial({ color: 0xc2ffff }));
        led.position.y = standH + tankH - 0.02;
        grp.add(water, glassBox, cap, led);

        // Renkli mercanlar & yüzen tropikal balıklar!
        const coralCols = [0xff6b9d, 0xffb142, 0x2ed573, 0xa55eea];
        const coralCount = level === 3 ? 4 : 2;
        for (let c = 0; c < coralCount; c++) {
          const coral = new THREE.Mesh(
            new THREE.ConeGeometry(0.10, 0.28 + (c % 2) * 0.14, 8),
            new THREE.MeshStandardMaterial({ color: coralCols[c], roughness: 0.65 })
          );
          coral.position.set((c - (coralCount - 1) * 0.5) * 0.28, standH + 0.16, -0.05);
          grp.add(coral);
        }
        const fishCols = [0xff8c24, 0xffd32a, 0xff5e99];
        const fishCount = level === 3 ? 3 : 2;
        for (let f = 0; f < fishCount; f++) {
          const fish = new THREE.Mesh(
            new THREE.SphereGeometry(0.075, 12, 10),
            new THREE.MeshStandardMaterial({ color: fishCols[f], roughness: 0.25 })
          );
          fish.scale.set(1.6, 0.85, 0.6);
          const cy = standH + 0.34 + f * 0.22;
          fish.position.set(0, cy, 0);
          grp.add(fish);
          animatedParts.push({ type: 'fish', mesh: fish, centerY: cy, radius: tankW * 0.28, speed: 1.3 + f * 0.5 });
        }
      }
    } else if (slotId === 'bitki_dekor') {
      // Lv1 Küçük Saksı -> Lv2 Büyük Monstera -> Lv3 Işıklı Botanik Köşesi!
      const potR = level === 1 ? 0.32 : level === 2 ? 0.42 : 0.48;
      const potH = level === 1 ? 0.52 : level === 2 ? 0.66 : 0.72;
      const pot = new THREE.Mesh(
        new THREE.CylinderGeometry(potR, potR * 0.74, potH, 18),
        level === 3 ? whiteMat : new THREE.MeshStandardMaterial({ color: 0xe6a57e, roughness: 0.55 })
      );
      pot.position.y = potH * 0.5;
      grp.add(pot);

      const leafMat = new THREE.MeshStandardMaterial({ color: level >= 2 ? 0x3bb273 : 0x52c480, roughness: 0.48 });
      const leafCount = level === 1 ? 5 : level === 2 ? 9 : 13;
      for (let i = 0; i < leafCount; i++) {
        const a = (i / leafCount) * Math.PI * 2;
        const tier = i % 3;
        const leaf = new THREE.Mesh(new THREE.SphereGeometry(level >= 2 ? 0.34 : 0.24, 12, 10), leafMat);
        leaf.scale.set(0.75, 1.45, 0.16);
        leaf.position.set(Math.cos(a) * (0.28 + tier * 0.12), potH + 0.35 + tier * 0.28, Math.sin(a) * (0.28 + tier * 0.12));
        leaf.rotation.set(Math.sin(a) * 0.5, a, Math.cos(a) * 0.45);
        grp.add(leaf);
      }
      if (level >= 3) {
        // Altın saksı bandı + parlayan botanik peri ışıkları!
        const band = new THREE.Mesh(new THREE.TorusGeometry(potR + 0.01, 0.032, 10, 24), goldMat);
        band.rotation.x = Math.PI * 0.5;
        band.position.y = potH * 0.72;
        grp.add(band);
        for (let b = 0; b < 6; b++) {
          const a = (b / 6) * Math.PI * 2;
          const bulb = new THREE.Mesh(new THREE.SphereGeometry(0.055, 10, 10), new THREE.MeshBasicMaterial({ color: 0xfff3a8 }));
          bulb.position.set(Math.cos(a) * 0.46, potH + 0.55 + (b % 2) * 0.45, Math.sin(a) * 0.46);
          grp.add(bulb);
          animatedParts.push({ type: 'pulse', mesh: bulb, phase: b });
        }
      }
    } else if (slotId === 'duvar_ekipman') {
      // Lv1 Diploma & Ödül Çerçeveleri -> Lv2 Işıklı Dijital Röntgen Panosu -> Lv3 Akıllı Ekran & Modern Klinik Duvarı!
      if (level === 1) {
        [-0.58, 0.58].forEach((dx, idx) => {
          const frame = new THREE.Mesh(new THREE.BoxGeometry(0.95, 1.15, 0.08), woodMat);
          frame.position.set(dx, 0.65, 0);
          const paper = new THREE.Mesh(new THREE.PlaneGeometry(0.78, 0.98), new THREE.MeshBasicMaterial({ color: idx === 0 ? 0xfffdf5 : 0xeaf6f2 }));
          paper.position.set(dx, 0.65, 0.05);
          const medal = new THREE.Mesh(new THREE.CircleGeometry(0.16, 18), goldMat);
          medal.position.set(dx, 0.55, 0.06);
          grp.add(frame, paper, medal);
        });
      } else {
        const w = level === 2 ? 1.85 : 2.35;
        const h = level === 2 ? 1.25 : 1.48;
        const bezel = new THREE.Mesh(new THREE.BoxGeometry(w, h, 0.10), level === 3 ? goldMat : whiteMat);
        bezel.position.y = h * 0.5;
        const screenCv = document.createElement('canvas');
        screenCv.width = 256; screenCv.height = 160;
        const ctx = screenCv.getContext('2d');
        ctx.fillStyle = level === 2 ? '#0e3c5c' : '#1b2b48';
        ctx.fillRect(0, 0, 256, 160);
        ctx.strokeStyle = '#5ce1e6';
        ctx.lineWidth = 4;
        ctx.strokeRect(8, 8, 240, 144);
        ctx.fillStyle = '#74f5e4';
        ctx.font = 'bold 22px -apple-system, sans-serif';
        ctx.textAlign = 'center';
        ctx.fillText(level === 2 ? '🩻 DİJİTAL RÖNTGEN' : '✨ AKILLI KLİNİK PRO', 128, 44);
        ctx.font = '56px sans-serif';
        ctx.fillText(level === 2 ? '🦷  🦷' : '🦷  ⭐  😺', 128, 114);
        const screen = new THREE.Mesh(
          new THREE.PlaneGeometry(w - 0.16, h - 0.16),
          new THREE.MeshBasicMaterial({ map: new THREE.CanvasTexture(screenCv) })
        );
        screen.position.set(0, h * 0.5, 0.06);
        grp.add(bezel, screen);
      }
    } else if (slotId === 'tavan_aydinlatma') {
      // Lv1 Modern Yuvarlak LED -> Lv2 Sıcak Klinik Avizesi -> Lv3 Akıllı Yıldız/Diş Temalı Stüdyo Işığı!
      const rod = new THREE.Mesh(new THREE.CylinderGeometry(0.04, 0.04, 0.55, 12), level === 3 ? goldMat : whiteMat);
      rod.position.y = 0.55;
      grp.add(rod);
      if (level === 1) {
        const ring = new THREE.Mesh(new THREE.TorusGeometry(0.58, 0.08, 12, 32), whiteMat);
        ring.rotation.x = Math.PI * 0.5;
        ring.position.y = 0.25;
        const glow = new THREE.Mesh(new THREE.CircleGeometry(0.54, 24), new THREE.MeshBasicMaterial({ color: 0xfff8de, side: THREE.DoubleSide }));
        glow.rotation.x = Math.PI * 0.5;
        glow.position.y = 0.22;
        grp.add(ring, glow);
      } else if (level === 2) {
        const dome = new THREE.Mesh(new THREE.SphereGeometry(0.55, 22, 16, 0, Math.PI * 2, 0, Math.PI * 0.5), goldMat);
        dome.position.y = 0.18;
        grp.add(dome);
        [-0.65, 0, 0.65].forEach((bx) => {
          const orb = new THREE.Mesh(new THREE.SphereGeometry(0.16, 16, 14), new THREE.MeshBasicMaterial({ color: 0xfff4c2 }));
          orb.position.set(bx, 0.14, 0);
          grp.add(orb);
        });
      } else {
        const ringOuter = new THREE.Mesh(new THREE.TorusGeometry(0.85, 0.075, 14, 36), goldMat);
        ringOuter.rotation.x = Math.PI * 0.5;
        ringOuter.position.y = 0.24;
        const starCore = new THREE.Mesh(new THREE.OctahedronGeometry(0.28, 0), new THREE.MeshBasicMaterial({ color: 0xfff6b8 }));
        starCore.position.y = 0.22;
        grp.add(ringOuter, starCore);
        animatedParts.push({ type: 'spin', mesh: starCore, speed: 1.2 });
        for (let s = 0; s < 5; s++) {
          const a = (s / 5) * Math.PI * 2;
          const orb = new THREE.Mesh(new THREE.SphereGeometry(0.11, 12, 10), new THREE.MeshBasicMaterial({ color: 0x74f5e4 }));
          orb.position.set(Math.cos(a) * 0.85, 0.20, Math.sin(a) * 0.85);
          grp.add(orb);
        }
      }
    } else if (slotId === 'oyuncak_standi') {
      // Lv1 Küçük Ödül Sepeti -> Lv2 Kedi Tırmalama Kulesi -> Lv3 Lüks Kedi Oyun Parkı!
      if (level === 1) {
        const basket = new THREE.Mesh(new THREE.CylinderGeometry(0.46, 0.36, 0.42, 18), woodMat);
        basket.position.y = 0.21;
        const ball1 = new THREE.Mesh(new THREE.SphereGeometry(0.15, 14, 12), pinkMat);
        ball1.position.set(-0.14, 0.46, 0.06);
        const ball2 = new THREE.Mesh(new THREE.SphereGeometry(0.14, 14, 12), mintMat);
        ball2.position.set(0.16, 0.45, -0.05);
        grp.add(basket, ball1, ball2);
      } else {
        const base = new THREE.Mesh(new THREE.BoxGeometry(level === 3 ? 1.35 : 0.95, 0.14, 0.88), pinkMat);
        base.position.y = 0.07;
        const post = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.12, level === 3 ? 1.65 : 1.20, 14), woodMat);
        post.position.set(0, level === 3 ? 0.90 : 0.68, 0);
        const topBed = new THREE.Mesh(new THREE.CylinderGeometry(0.42, 0.44, 0.14, 20), whiteMat);
        topBed.position.set(0, level === 3 ? 1.72 : 1.30, 0);
        grp.add(base, post, topBed);

        if (level === 3) {
          const house = new THREE.Mesh(new THREE.BoxGeometry(0.68, 0.62, 0.64), mintMat);
          house.position.set(-0.34, 0.45, 0);
          const door = new THREE.Mesh(new THREE.CircleGeometry(0.19, 18), new THREE.MeshBasicMaterial({ color: 0x34495e }));
          door.position.set(-0.34, 0.42, 0.33);
          const pom = new THREE.Mesh(new THREE.SphereGeometry(0.11, 12, 10), goldMat);
          pom.position.set(0.42, 1.35, 0.12);
          grp.add(house, door, pom);
          animatedParts.push({ type: 'pulse', mesh: pom, phase: 1.5 });
        }
      }
    }

    grp.traverse((c) => {
      if (c.isMesh) {
        c.castShadow = true;
        c.receiveShadow = true;
      }
    });

    return { object: grp, animatedParts, isFallback: true };
  }

  async function loadClinicSlotModel(slotCfg, level) {
    if (!slotCfg || level <= 0) return null;
    const tier = (slotCfg.tiers || []).find((t) => t.level === level);
    const file = (tier && tier.file) || `${slotCfg.id}_lv${level}.glb`;
    const base = getModelsBasePath();
    const url = `${base}/clinic/${file}`;
    const displayPath = `assets/models/clinic/${file}`;

    const entry = await loadGltfRaw(url, displayPath);
    if (entry && entry.scene) {
      const cloned = entry.scene.clone(true);
      const normalized = normalizeModel(cloned, slotCfg.targetHeight || 1.6);
      let mixer = null;
      if (entry.animations && entry.animations.length > 0 && THREE.AnimationMixer) {
        mixer = new THREE.AnimationMixer(cloned);
        mixer.clipAction(entry.animations[0]).play();
      }
      return { object: normalized, mixer, animatedParts: [], isFallback: false, file };
    }

    return buildClinicSlotFallback(slotCfg.id, level);
  }

  // ==================== 3D DİŞÇİ ALETİ .GLB YÜKLEYİCİ + METALİK STİLİZE YEDEK ====================
  async function loadToolModel(toolId, fallbackBuilder) {
    const base = getModelsBasePath();
    const url = `${base}/tools/${toolId}.glb`;
    const displayPath = `assets/models/tools/${toolId}.glb`;
    const entry = await loadGltfRaw(url, displayPath);
    if (entry && entry.scene) {
      const cloned = entry.scene.clone(true);
      const norm = normalizeModel(cloned, 0.55);
      const anchor = new THREE.Object3D();
      anchor.position.set(1.25, 0, 0);
      norm.add(anchor);
      norm.userData.cableAnchor = anchor;
      norm.scale.setScalar(0.52);
      return { object: norm, isFallback: false, file: `${toolId}.glb` };
    }
    const mesh = typeof fallbackBuilder === 'function' ? fallbackBuilder() : new THREE.Group();
    return { object: mesh, isFallback: true, file: `${toolId}.glb` };
  }

  return {
    loadCatModel,
    loadClinicSlotModel,
    loadToolModel,
    normalizeModel,
    applyLockedSilhouette,
  };
})();
