// 11 Adet Tamamen Farklı Siluetli Gerçek 3D PBR Dişçi Aleti (Cımbız, Fırça, Su Spreyi, Matkap, Tartar, Vakum, Mala, UV, Macun, Tel, Röntgen)
// + Gerçek Zamanlı Esnek 3D Kırmızı Dişçi Kablosu + 3D Basınçlı Su Jeti & Sıçrama Parçacıkları
window.Tools3D = (function () {
  function buildToolMesh(toolId, opts) {
    const grp = new THREE.Group();
    const chromeMat = new THREE.MeshStandardMaterial({ color: 0xf0f6fc, metalness: 0.85, roughness: 0.20 });
    const darkMetal = new THREE.MeshStandardMaterial({ color: 0x627385, metalness: 0.85, roughness: 0.20 });

    // Tüm aletlerin çalışma ucu (0, 0, 0) noktasındadır; gövde SAĞA (+X) doğru uzanır,
    // arka ucundaki cableAnchor noktasından esnek 3D kırmızı dişçi kablosu bağlanır!
    let anchorX = 1.45;

    if (toolId === 'tweezers') {
      // 3D CIMBIZ: Parlak çelik açık V-çatal kollar (çalışırken kıskaç gibi açılıp kapanır!) + turuncu ergonomik sap
      const gripMat = new THREE.MeshPhysicalMaterial({ color: 0xff8c2b, roughness: 0.30, clearcoat: 0.65 });
      const arm1 = new THREE.Mesh(new THREE.BoxGeometry(0.95, 0.045, 0.06), chromeMat);
      arm1.position.set(0.45, 0.11, 0);
      arm1.rotation.z = -0.18;
      const arm2 = new THREE.Mesh(new THREE.BoxGeometry(0.95, 0.045, 0.06), chromeMat);
      arm2.position.set(0.45, -0.11, 0);
      arm2.rotation.z = 0.18;
      const collar = new THREE.Mesh(new THREE.CylinderGeometry(0.11, 0.12, 0.18, 16), chromeMat);
      collar.rotation.z = Math.PI * 0.5;
      collar.position.set(0.96, 0, 0);
      const handle = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.13, 0.72, 18), gripMat);
      handle.rotation.z = Math.PI * 0.5;
      handle.position.set(1.38, 0, 0);
      grp.add(arm1, arm2, collar, handle);
      grp.userData.arms = [arm1, arm2];
      anchorX = 1.72;
    } else if (toolId === 'toothbrush') {
      // 3D DİŞ FIRÇASI: Uzun fırça sapı + geniş başlık + 15 adet belirgin 3D kıl demeti (asla cımbıza benzemez!)
      const isGold = !!(opts && opts.goldBrush);
      const isRainbow = !!(opts && opts.rainbowBrush);
      const handleMat = isGold
        ? new THREE.MeshStandardMaterial({ color: 0xffc312, metalness: 0.88, roughness: 0.16 })
        : isRainbow
          ? new THREE.MeshPhysicalMaterial({ color: 0xff5e99, roughness: 0.18, clearcoat: 1.0 })
          : new THREE.MeshPhysicalMaterial({ color: 0x1e88e5, roughness: 0.22, clearcoat: 0.88 });

      const head = new THREE.Mesh(new THREE.BoxGeometry(0.56, 0.10, 0.22), handleMat);
      head.position.set(0.24, 0.12, 0);
      const neck = new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.08, 0.60, 14), handleMat);
      neck.rotation.z = Math.PI * 0.5;
      neck.position.set(0.76, 0.10, 0);
      const grip = new THREE.Mesh(new THREE.CylinderGeometry(0.11, 0.13, 0.75, 18), handleMat);
      grip.rotation.z = Math.PI * 0.5;
      grip.position.set(1.40, 0.08, 0);
      grp.add(head, neck, grip);

      // Belirgin çıkıntılı 3D fırça kılları!
      const bCols = isRainbow
        ? [0xff5e99, 0xffd32a, 0x2ed573, 0x45aaf2, 0xa55eea]
        : [0xffffff, 0x80e8ff, 0xffffff, 0x80e8ff, 0xffffff];
      for (let i = 0; i < 5; i++) {
        const bMat = new THREE.MeshStandardMaterial({ color: bCols[i], roughness: 0.55 });
        const tuft = new THREE.Mesh(new THREE.BoxGeometry(0.075, 0.22, 0.18), bMat);
        tuft.position.set(0.02 + i * 0.105, -0.02, 0);
        grp.add(tuft);
      }
      anchorX = 1.75;
    } else if (toolId === 'waterSprayer') {
      // 3D BASINÇLI SU SPREYİ: Nozül (+0.48) -> TAM HEDEF DİŞ (0, 0, 0) noktasına nokta atışı su jeti & çarpma sıçraması!
      const nozzleTip = new THREE.Mesh(
        new THREE.CylinderGeometry(0.048, 0.072, 0.34, 16),
        new THREE.MeshPhysicalMaterial({ color: 0x38c6ff, roughness: 0.15, clearcoat: 1.0 })
      );
      nozzleTip.rotation.z = Math.PI * 0.5;
      nozzleTip.position.set(0.64, 0, 0);

      const midCyl = new THREE.Mesh(
        new THREE.CylinderGeometry(0.125, 0.155, 0.42, 20),
        new THREE.MeshStandardMaterial({ color: 0x9db7c9, metalness: 0.72, roughness: 0.22 })
      );
      midCyl.rotation.z = Math.PI * 0.5;
      midCyl.position.set(1.00, 0, 0);

      const backRing = new THREE.Mesh(new THREE.CylinderGeometry(0.20, 0.20, 0.18, 22), chromeMat);
      backRing.rotation.z = Math.PI * 0.5;
      backRing.position.set(1.28, 0, 0);

      // NOKTA ATIŞI 3D SU JETİ: Nozülden (+0.48) çıkıp DOĞRUDAN (0,0,0) HEDEF DİŞE çarpan berrak mavi su akışı!
      const jetGroup = new THREE.Group();
      const jetCore = new THREE.Mesh(
        new THREE.CylinderGeometry(0.018, 0.042, 0.48, 16, 1, true),
        new THREE.MeshBasicMaterial({
          color: 0x38d9ff,
          transparent: true,
          opacity: 0.90,
          side: THREE.DoubleSide,
          depthWrite: false,
        })
      );
      jetCore.rotation.z = Math.PI * 0.5;
      jetCore.position.set(0.24, 0, 0);

      const jetOuter = new THREE.Mesh(
        new THREE.CylinderGeometry(0.032, 0.095, 0.50, 18, 1, true),
        new THREE.MeshBasicMaterial({
          color: 0x00a8ff,
          transparent: true,
          opacity: 0.42,
          side: THREE.DoubleSide,
          depthWrite: false,
        })
      );
      jetOuter.rotation.z = Math.PI * 0.5;
      jetOuter.position.set(0.24, 0, 0);

      // Tam (0,0,0) diş çarpma noktasında berrak turkuaz su sıçrama halkası (beyaz köpük gibi durmaz!)
      const splashRing = new THREE.Mesh(
        new THREE.TorusGeometry(0.115, 0.022, 10, 24),
        new THREE.MeshBasicMaterial({ color: 0x00d2ff, transparent: true, opacity: 0.88 })
      );
      splashRing.position.set(0, 0, 0.02);

      const splashCore = new THREE.Mesh(
        new THREE.RingGeometry(0.02, 0.085, 20),
        new THREE.MeshBasicMaterial({ color: 0x24c6ff, transparent: true, opacity: 0.65, side: THREE.DoubleSide })
      );
      splashCore.position.set(0, 0, 0.02);

      jetGroup.add(jetCore, jetOuter, splashRing, splashCore);
      jetGroup.visible = false;
      grp.add(nozzleTip, midCyl, backRing, jetGroup);
      grp.userData.waterJet = jetGroup;
      anchorX = 1.38;
    } else if (toolId === 'scaler') {
      // 3D TARTAR KAZIYICI: İnce kıvrımlı paslanmaz çelik kanca uç + turkuaz kalem gövde
      const bodyMat = new THREE.MeshPhysicalMaterial({ color: 0x00bfa5, roughness: 0.22, clearcoat: 0.85 });
      const hookCurve = new THREE.QuadraticBezierCurve3(
        new THREE.Vector3(0, -0.10, 0),
        new THREE.Vector3(0.10, 0.14, 0),
        new THREE.Vector3(0.55, 0.0, 0)
      );
      const hook = new THREE.Mesh(new THREE.TubeGeometry(hookCurve, 14, 0.028, 10, false), chromeMat);
      const collar = new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.10, 0.24, 14), chromeMat);
      collar.rotation.z = Math.PI * 0.5;
      collar.position.set(0.66, 0, 0);
      const handle = new THREE.Mesh(new THREE.CylinderGeometry(0.10, 0.115, 0.85, 18), bodyMat);
      handle.rotation.z = Math.PI * 0.5;
      handle.position.set(1.18, 0, 0);
      grp.add(hook, collar, handle);
      anchorX = 1.58;
    } else if (toolId === 'germVacuum') {
      // 3D MİKROP VAKUMU: Şeffaf mavi huni ağız + mor gövde + dönen 3D emiş girdabı
      const turbo = !!(opts && opts.turboVacuum);
      const nozzle = new THREE.Mesh(
        new THREE.CylinderGeometry(0.22, 0.11, 0.44, 20, 1, true),
        new THREE.MeshPhysicalMaterial({ color: 0x00e5ff, roughness: 0.1, transparent: true, opacity: 0.78, clearcoat: 1.0 })
      );
      nozzle.rotation.z = Math.PI * 0.5;
      nozzle.position.set(0.22, 0, 0);
      const body = new THREE.Mesh(
        new THREE.CylinderGeometry(0.16, 0.18, 0.85, 20),
        new THREE.MeshPhysicalMaterial({ color: turbo ? 0xff5e99 : 0x8c52ff, roughness: 0.22, clearcoat: 0.88 })
      );
      body.rotation.z = Math.PI * 0.5;
      body.position.set(0.84, 0, 0);
      const vortex = new THREE.Group();
      for (let i = 0; i < 3; i++) {
        const ring = new THREE.Mesh(
          new THREE.TorusGeometry(0.16 + i * 0.08, 0.018, 8, 20, Math.PI * 1.4),
          new THREE.MeshBasicMaterial({ color: 0x00f0ff, transparent: true, opacity: 0.82 - i * 0.18 })
        );
        ring.rotation.y = Math.PI * 0.5;
        ring.position.x = -0.06 - i * 0.12;
        vortex.add(ring);
      }
      vortex.visible = false;
      grp.add(nozzle, body, vortex);
      grp.userData.vortex = vortex;
      anchorX = 1.24;
    } else if (toolId === 'drill') {
      // 3D DİŞ MATKABI: 90° açılı gerçek dişçi türbin başlığı + hızla dönen elmas frez ucu + mavi LED!
      const bodyMat = new THREE.MeshPhysicalMaterial({ color: 0x00a8cc, roughness: 0.18, clearcoat: 0.92 });
      const bur = new THREE.Mesh(new THREE.ConeGeometry(0.052, 0.34, 8), chromeMat);
      bur.rotation.z = Math.PI * 0.5;
      bur.position.set(0.16, 0, 0);
      const head = new THREE.Mesh(new THREE.CylinderGeometry(0.11, 0.11, 0.28, 16), chromeMat);
      head.position.set(0.38, 0.02, 0);
      const led = new THREE.Mesh(
        new THREE.SphereGeometry(0.042, 10, 10),
        new THREE.MeshBasicMaterial({ color: 0x00f0ff })
      );
      led.position.set(0.30, 0.12, 0.08);
      const shaft = new THREE.Mesh(new THREE.CylinderGeometry(0.09, 0.12, 0.95, 18), bodyMat);
      shaft.rotation.z = Math.PI * 0.5;
      shaft.position.set(0.92, 0.04, 0);
      grp.add(bur, head, led, shaft);
      grp.userData.bur = bur;
      anchorX = 1.38;
    } else if (toolId === 'fillingApplicator') {
      // 3D DOLGU MALASI: Yassı çelik spatula + ucunda kavanozdan gelen parlak 3D renkli macun topağı!
      const handleMat = new THREE.MeshPhysicalMaterial({ color: 0xff5e99, roughness: 0.22, clearcoat: 0.88 });
      const blade = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.032, 0.20), chromeMat);
      blade.position.set(0.20, 0, 0);
      const neck = new THREE.Mesh(new THREE.CylinderGeometry(0.04, 0.06, 0.36, 12), chromeMat);
      neck.rotation.z = Math.PI * 0.5;
      neck.position.set(0.56, 0, 0);
      const handle = new THREE.Mesh(new THREE.CylinderGeometry(0.10, 0.115, 0.85, 18), handleMat);
      handle.rotation.z = Math.PI * 0.5;
      handle.position.set(1.12, 0, 0);

      const scoopMat = new THREE.MeshPhysicalMaterial({ color: 0xff5e99, roughness: 0.16, clearcoat: 1.0 });
      const scoop = new THREE.Mesh(new THREE.SphereGeometry(0.145, 16, 14), scoopMat);
      scoop.scale.set(1.2, 0.82, 1.15);
      scoop.position.set(0.10, 0.085, 0);
      scoop.visible = false;

      grp.add(blade, neck, handle, scoop);
      grp.userData.scoop = scoop;
      grp.userData.scoopMat = scoopMat;
      anchorX = 1.52;
    } else if (toolId === 'uvLight') {
      const diamond = !!(opts && opts.diamondUv);
      const bodyMat = new THREE.MeshPhysicalMaterial({
        color: diamond ? 0x00d2d3 : 0x5f27cd,
        roughness: 0.18,
        clearcoat: 0.92,
      });
      const lens = new THREE.Mesh(new THREE.SphereGeometry(0.11, 14, 12), new THREE.MeshBasicMaterial({ color: 0x70f3ff }));
      lens.position.set(0.10, 0, 0);
      const body = new THREE.Mesh(new THREE.CylinderGeometry(0.11, 0.14, 1.05, 18), bodyMat);
      body.rotation.z = Math.PI * 0.5;
      body.position.set(0.68, 0, 0);
      const beam = new THREE.Mesh(
        new THREE.ConeGeometry(0.38, 1.15, 22, 1, true),
        new THREE.MeshBasicMaterial({ color: 0x7c4dff, transparent: true, opacity: 0.44, side: THREE.DoubleSide, depthWrite: false })
      );
      beam.rotation.z = -Math.PI * 0.5;
      beam.position.set(-0.56, 0, 0);
      beam.visible = false;
      grp.add(lens, body, beam);
      grp.userData.beam = beam;
      anchorX = 1.18;
    } else if (toolId === 'toothpaste') {
      // 3D DİŞ MACUNU TÜPÜ: Yassı sıkılabilir nane-yeşili tüp + beyaz ağız + renkli macun topağı!
      const tubeMat = new THREE.MeshPhysicalMaterial({ color: 0x4ce0b3, roughness: 0.24, clearcoat: 0.72 });
      const nozzle = new THREE.Mesh(new THREE.ConeGeometry(0.065, 0.22, 14), new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.3 }));
      nozzle.rotation.z = Math.PI * 0.5;
      nozzle.position.set(0.15, 0, 0);
      const dabMat = new THREE.MeshPhysicalMaterial({ color: 0x4ce0b3, roughness: 0.16, clearcoat: 0.96 });
      const dab = new THREE.Mesh(new THREE.SphereGeometry(0.085, 12, 10), dabMat);
      dab.position.set(0.0, 0, 0);
      const tube = new THREE.Mesh(new THREE.CylinderGeometry(0.15, 0.24, 1.05, 18), tubeMat);
      tube.rotation.z = Math.PI * 0.5;
      tube.scale.set(1.0, 1.0, 0.62);
      tube.position.set(0.76, 0, 0);
      const stripe = new THREE.Mesh(new THREE.BoxGeometry(0.65, 0.08, 0.26), new THREE.MeshBasicMaterial({ color: 0xffffff }));
      stripe.position.set(0.76, 0, 0);
      grp.add(nozzle, dab, tube, stripe);
      grp.userData.dabMat = dabMat;
      anchorX = 1.26;
    } else if (toolId === 'bracePlacer') {
      const handleMat = new THREE.MeshPhysicalMaterial({ color: 0x8c52ff, roughness: 0.22, clearcoat: 0.85 });
      const jaw1 = new THREE.Mesh(new THREE.BoxGeometry(0.54, 0.025, 0.04), chromeMat);
      jaw1.position.set(0.28, 0.03, 0);
      const jaw2 = new THREE.Mesh(new THREE.BoxGeometry(0.54, 0.025, 0.04), chromeMat);
      jaw2.position.set(0.28, -0.03, 0);
      const handle = new THREE.Mesh(new THREE.CylinderGeometry(0.095, 0.11, 0.85, 16), handleMat);
      handle.rotation.z = Math.PI * 0.5;
      handle.position.set(0.95, 0, 0);
      const tipHolder = new THREE.Group();
      tipHolder.position.set(0.0, 0, 0);
      grp.add(jaw1, jaw2, handle, tipHolder);
      grp.userData.tipHolder = tipHolder;
      anchorX = 1.36;
    } else if (toolId === 'xrayScanner') {
      // CANLI 3D RÖNTGEN EKRANI: Mavi tarama çerçevesi + hareketli lazer çizgisi!
      const frameMat = new THREE.MeshPhysicalMaterial({ color: 0x00a8ff, roughness: 0.18, clearcoat: 0.95 });
      const ring = new THREE.Mesh(new THREE.TorusGeometry(0.50, 0.062, 16, 36), frameMat);
      const glass = new THREE.Mesh(
        new THREE.CircleGeometry(0.46, 32),
        new THREE.MeshBasicMaterial({ color: 0x00d9ff, transparent: true, opacity: 0.24, side: THREE.DoubleSide })
      );
      const scanLine = new THREE.Mesh(
        new THREE.BoxGeometry(0.84, 0.032, 0.02),
        new THREE.MeshBasicMaterial({ color: 0x70f8ff })
      );
      scanLine.position.set(0, 0, 0.04);
      const handle = new THREE.Mesh(new THREE.CylinderGeometry(0.085, 0.10, 0.80, 16), darkMetal);
      handle.rotation.z = Math.PI * 0.5;
      handle.position.set(0.88, 0, 0);
      grp.add(ring, glass, scanLine, handle);
      grp.userData.scanLine = scanLine;
      anchorX = 1.26;
    } else if (toolId === 'gumGel') {
      // 3D DİŞ ETİ YATIŞTIRICI JEL: Pembe-nane yatıştırıcı jel tüpü + parlayan serin jel damlası!
      const bodyMat = new THREE.MeshPhysicalMaterial({ color: 0xff85b3, roughness: 0.22, clearcoat: 0.88 });
      const tipMat = new THREE.MeshPhysicalMaterial({ color: 0x55efc4, emissive: 0x168066, roughness: 0.12, clearcoat: 1.0 });
      const drop = new THREE.Mesh(new THREE.SphereGeometry(0.085, 14, 12), tipMat);
      drop.position.set(0.0, 0, 0);
      const nozzle = new THREE.Mesh(new THREE.ConeGeometry(0.072, 0.26, 14), chromeMat);
      nozzle.rotation.z = Math.PI * 0.5;
      nozzle.position.set(0.18, 0, 0);
      const tube = new THREE.Mesh(new THREE.CylinderGeometry(0.13, 0.19, 0.96, 18), bodyMat);
      tube.rotation.z = Math.PI * 0.5;
      tube.position.set(0.76, 0, 0);
      const heartRing = new THREE.Mesh(new THREE.TorusGeometry(0.16, 0.025, 10, 20), tipMat);
      heartRing.rotation.y = Math.PI * 0.5;
      heartRing.position.set(0.55, 0, 0);
      grp.add(drop, nozzle, tube, heartRing);
      anchorX = 1.24;
    } else if (toolId === 'toothExtractor') {
      // 3D DİŞ ÇEKME PENSESİ (KERPETEN): Kavisli çelik kıskaç çeneler + sevimli lavanta-mor ergonomik saplar!
      const gripMat = new THREE.MeshPhysicalMaterial({ color: 0x9b59b6, roughness: 0.26, clearcoat: 0.82 });
      const jaw1 = new THREE.Mesh(new THREE.TorusGeometry(0.18, 0.042, 10, 18, Math.PI * 0.72), chromeMat);
      jaw1.position.set(0.18, 0.07, 0);
      jaw1.rotation.z = 0.55;
      const jaw2 = new THREE.Mesh(new THREE.TorusGeometry(0.18, 0.042, 10, 18, Math.PI * 0.72), chromeMat);
      jaw2.position.set(0.18, -0.07, 0);
      jaw2.rotation.z = -2.85;
      const hinge = new THREE.Mesh(new THREE.CylinderGeometry(0.10, 0.10, 0.14, 16), darkMetal);
      hinge.rotation.x = Math.PI * 0.5;
      hinge.position.set(0.46, 0, 0);
      const h1 = new THREE.Mesh(new THREE.CylinderGeometry(0.068, 0.078, 0.96, 14), gripMat);
      h1.rotation.z = Math.PI * 0.5 - 0.16;
      h1.position.set(0.98, 0.12, 0);
      const h2 = new THREE.Mesh(new THREE.CylinderGeometry(0.068, 0.078, 0.96, 14), gripMat);
      h2.rotation.z = Math.PI * 0.5 + 0.16;
      h2.position.set(0.98, -0.12, 0);
      grp.add(jaw1, jaw2, hinge, h1, h2);
      grp.userData.jaws = [jaw1, jaw2];
      anchorX = 1.44;
    } else if (toolId === 'implantPlacer') {
      // 3D YENİ İMPLANT DİŞ YERLEŞTİRİCİ: Altın tutucu uç + ucunda parlayan yepyeni 3D diş!
      const handleMat = new THREE.MeshPhysicalMaterial({ color: 0x00b894, roughness: 0.20, clearcoat: 0.90 });
      const holder = new THREE.Mesh(new THREE.CylinderGeometry(0.055, 0.085, 0.42, 14), chromeMat);
      holder.rotation.z = Math.PI * 0.5;
      holder.position.set(0.36, 0, 0);
      const handle = new THREE.Mesh(new THREE.CylinderGeometry(0.105, 0.12, 0.88, 18), handleMat);
      handle.rotation.z = Math.PI * 0.5;
      handle.position.set(0.98, 0, 0);
      const impMat = new THREE.MeshPhysicalMaterial({ color: 0xffffff, roughness: 0.12, clearcoat: 1.0, metalness: 0.08 });
      const impTooth = new THREE.Mesh(new THREE.BoxGeometry(0.22, 0.26, 0.16), impMat);
      impTooth.position.set(0.02, 0, 0);
      grp.add(holder, handle, impTooth);
      grp.userData.implantTooth = impTooth;
      grp.userData.implantMat = impMat;
      anchorX = 1.42;
    } else if (toolId === 'repairGel') {
      // 3D KIRIK DİŞ ONARIM KALEMİ: Parlak buz mavisi şekillendirme ucu + kristal ışık halkası!
      const bodyMat = new THREE.MeshPhysicalMaterial({ color: 0x0984e3, roughness: 0.18, clearcoat: 0.95 });
      const glowMat = new THREE.MeshBasicMaterial({ color: 0x74f0ff });
      const nib = new THREE.Mesh(new THREE.ConeGeometry(0.055, 0.30, 14), glowMat);
      nib.rotation.z = Math.PI * 0.5;
      nib.position.set(0.14, 0, 0);
      const collar = new THREE.Mesh(new THREE.CylinderGeometry(0.08, 0.10, 0.22, 14), chromeMat);
      collar.rotation.z = Math.PI * 0.5;
      collar.position.set(0.40, 0, 0);
      const body = new THREE.Mesh(new THREE.CylinderGeometry(0.10, 0.115, 0.92, 18), bodyMat);
      body.rotation.z = Math.PI * 0.5;
      body.position.set(0.96, 0, 0);
      grp.add(nib, collar, body);
      anchorX = 1.40;
    } else if (toolId === 'breathSpray') {
      // 3D NANELİ AĞIZ FERAHLIK SPREYİ: Zümrüt nane şişesi + ferahlık sis konisi!
      const bottleMat = new THREE.MeshPhysicalMaterial({ color: 0x26de81, roughness: 0.20, clearcoat: 0.90 });
      const nozzle = new THREE.Mesh(new THREE.CylinderGeometry(0.055, 0.075, 0.24, 14), chromeMat);
      nozzle.rotation.z = Math.PI * 0.5;
      nozzle.position.set(0.46, 0, 0);
      const bottle = new THREE.Mesh(new THREE.CylinderGeometry(0.17, 0.19, 0.72, 20), bottleMat);
      bottle.rotation.z = Math.PI * 0.5;
      bottle.position.set(0.94, 0, 0);
      const mistCone = new THREE.Mesh(
        new THREE.ConeGeometry(0.32, 0.55, 18, 1, true),
        new THREE.MeshBasicMaterial({ color: 0x55efc4, transparent: true, opacity: 0.48, side: THREE.DoubleSide, depthWrite: false })
      );
      mistCone.rotation.z = -Math.PI * 0.5;
      mistCone.position.set(0.12, 0, 0);
      mistCone.visible = false;
      grp.add(nozzle, bottle, mistCone);
      grp.userData.mistCone = mistCone;
      anchorX = 1.30;
    }

    const cableAnchor = new THREE.Object3D();
    cableAnchor.position.set(anchorX, 0, 0);
    grp.add(cableAnchor);
    grp.userData.cableAnchor = cableAnchor;

    // Şık, gerçekçi dişçi aleti ölçeği
    grp.scale.setScalar(0.52);
    grp.rotation.set(0.06, -0.14, -0.12);
    return grp;
  }

  // ==================== GERÇEK ZAMANLI ESNEK 3D PASTEL MERCAN DİŞÇİ KABLOSU ====================
  function createFlexibleCable(scene) {
    const mat = new THREE.MeshPhysicalMaterial({
      color: 0xc9636b,
      roughness: 0.44,
      clearcoat: 0.42,
      clearcoatRoughness: 0.30,
    });
    const mesh = new THREE.Mesh(new THREE.BufferGeometry(), mat);
    mesh.visible = false;
    scene.add(mesh);
    const anchorWorld = new THREE.Vector3();

    function update(toolMesh, tAccum) {
      if (!toolMesh || !toolMesh.visible || !toolMesh.userData.cableAnchor) {
        mesh.visible = false;
        return;
      }
      mesh.visible = true;
      toolMesh.updateMatrixWorld(true);
      toolMesh.userData.cableAnchor.getWorldPosition(anchorWorld);

      const sway = Math.sin(tAccum * 2.4) * 0.06;
      const p0 = anchorWorld.clone();
      const p1 = new THREE.Vector3(p0.x + 0.22, p0.y - 0.14 + sway, p0.z + 0.04);
      const p2 = new THREE.Vector3(p0.x + 0.15 - sway, p0.y - 0.82, p0.z + 0.08);
      const p3 = new THREE.Vector3(0.62, -2.55, 1.32);

      const curve = new THREE.CatmullRomCurve3([p0, p1, p2, p3]);
      if (mesh.geometry) mesh.geometry.dispose();
      mesh.geometry = new THREE.TubeGeometry(curve, 26, 0.056, 12, false);
    }

    return { mesh, update };
  }

  // ==================== 3D PARÇACIK & SU SIÇRAMA FİZİK SİSTEMİ ====================
  function createParticleSystem(scene) {
    const particles = [];
    const sphereGeo = new THREE.SphereGeometry(0.040, 16, 12);
    const shardGeo = new THREE.DodecahedronGeometry(0.042, 0);

    function spawn(pos, kind, colorHex, count) {
      for (let i = 0; i < count; i++) {
        const isWater = kind === 'water';
        const isBubble = kind === 'bubble';
        const isShard = kind === 'shard';
        // SU DAMLALARI: Asla beyaz köpük topu gibi görünmez — berrak turkuaz-mavi ince damla şeklinde aşağı akar!
        const mat = isWater
          ? new THREE.MeshPhysicalMaterial({
              color: colorHex || (i % 2 === 0 ? 0x00b4ff : 0x26d9ff),
              roughness: 0.05,
              clearcoat: 1.0,
              transparent: true,
              opacity: 0.78,
            })
          : isBubble
            ? new THREE.MeshPhysicalMaterial({
                color: colorHex || 0xffffff,
                roughness: 0.08,
                clearcoat: 1.0,
                transparent: true,
                opacity: 0.84,
              })
            : new THREE.MeshBasicMaterial({ color: colorHex || 0xffd32a });

        const mesh = new THREE.Mesh(isShard ? shardGeo : sphereGeo, mat);
        mesh.position.copy(pos);
        if (isWater) {
          // İnce uzun su damlası silueti (beyaz köpük balonu değil, akan su damlası!)
          const ws = 0.42 + Math.random() * 0.36;
          mesh.scale.set(ws * 0.62, ws * 1.45, ws * 0.62);
        } else {
          const s = isBubble ? 0.72 + Math.random() * 0.85 : 0.45 + Math.random() * 0.65;
          mesh.scale.setScalar(s);
        }

        let vx, vy, vz, gravity, decay;
        if (isWater) {
          vx = (Math.random() - 0.5) * 1.4;
          vy = 0.15 + Math.random() * 0.75;
          vz = 0.25 + Math.random() * 0.85;
          gravity = -11.5;
          decay = 2.2 + Math.random() * 0.8;
        } else if (isBubble) {
          vx = (Math.random() - 0.5) * 1.4;
          vy = 0.8 + Math.random() * 1.5;
          vz = (Math.random() - 0.5) * 1.4;
          gravity = 0.6;
          decay = 1.1 + Math.random() * 0.6;
        } else {
          vx = (Math.random() - 0.5) * 3.0;
          vy = 0.8 + Math.random() * 2.2;
          vz = 0.4 + Math.random() * 2.0;
          gravity = isShard ? -8.5 : -2.5;
          decay = 1.6 + Math.random() * 0.7;
        }

        scene.add(mesh);
        particles.push({ mesh, vx, vy, vz, gravity, life: 1.0, decay });
      }
      while (particles.length > 180) {
        const old = particles.shift();
        scene.remove(old.mesh);
        old.mesh.material.dispose();
      }
    }

    function update(dt) {
      for (let i = particles.length - 1; i >= 0; i--) {
        const p = particles[i];
        p.vy += p.gravity * dt;
        p.mesh.position.x += p.vx * dt;
        p.mesh.position.y += p.vy * dt;
        p.mesh.position.z += p.vz * dt;
        p.mesh.rotation.x += 5 * dt;
        p.mesh.rotation.y += 6 * dt;
        p.life -= p.decay * dt;
        if (p.life <= 0) {
          scene.remove(p.mesh);
          p.mesh.material.dispose();
          particles.splice(i, 1);
        } else {
          p.mesh.scale.multiplyScalar(0.985);
        }
      }
    }

    return { spawn, update };
  }

  return { buildToolMesh, createFlexibleCable, createParticleSystem };
})();
