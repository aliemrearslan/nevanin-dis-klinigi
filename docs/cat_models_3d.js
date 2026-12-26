// Gerçekçi 3D PBR Organik Kedi Modelleri — Kafatasının İçine Oyulmuş Gerçek Derin 3D Ağız Boşluğu!
// (Damak kıvrımları, boğaz kemerleri, hareketli küçük dil, oluklu ıslak 3D dil, diş etlerine gömülü 3D porselen dişler
//  ve başlangıçta SARI-MAT başlayıp fırçalandıkça PARLAK BEMBEYAZ olan gerçekçi diş minesi!)
window.CatModels3D = (function () {
  // Gerçekçi, doğal pastel tonlu çok katmanlı kürk dokusu
  function createFurTextures(cat) {
    const size = 256;
    const colorCanvas = document.createElement('canvas');
    colorCanvas.width = size;
    colorCanvas.height = size;
    const ctx = colorCanvas.getContext('2d');

    // Yumuşak, koyu pastel ve mat gerçekçi kürk tonlaması (parlamayan kadifemsi doğal görünüm!)
    const prim = new THREE.Color(cat.furPrimary).lerp(new THREE.Color(0x382f2a), 0.24);
    const lighter = prim.clone().lerp(new THREE.Color(0xe8dcc8), 0.12);
    const darker = prim.clone().lerp(new THREE.Color(0x1f1712), 0.28);

    const baseGrad = ctx.createLinearGradient(0, 0, 0, size);
    baseGrad.addColorStop(0, '#' + lighter.getHexString());
    baseGrad.addColorStop(0.55, '#' + prim.getHexString());
    baseGrad.addColorStop(1, '#' + darker.getHexString());
    ctx.fillStyle = baseGrad;
    ctx.fillRect(0, 0, size, size);

    if (cat.pattern === 'tabby' || cat.pattern === 'stripedGray' || cat.pattern === 'royalGold') {
      ctx.save();
      const secCol = new THREE.Color(cat.furSecondary).lerp(new THREE.Color(0x3a2e26), 0.15);
      ctx.fillStyle = '#' + secCol.getHexString();
      ctx.globalAlpha = cat.pattern === 'tabby' ? 0.52 : 0.38;
      for (let i = -1; i <= 1; i++) {
        ctx.beginPath();
        ctx.ellipse(size * 0.5 + i * 22, size * 0.22, 6.5, 34, i * 0.16, 0, Math.PI * 2);
        ctx.fill();
      }
      for (let side of [-1, 1]) {
        for (let r = 0; r < 3; r++) {
          ctx.beginPath();
          ctx.ellipse(size * 0.5 + side * 86, size * 0.48 + r * 15, 28, 4.5, side * 0.12, 0, Math.PI * 2);
          ctx.fill();
        }
      }
      ctx.restore();
    }

    if (cat.pattern === 'siamese') {
      const grad = ctx.createRadialGradient(size * 0.5, size * 0.52, 12, size * 0.5, size * 0.52, 92);
      grad.addColorStop(0, cat.furSecondary);
      grad.addColorStop(0.52, cat.furSecondary);
      grad.addColorStop(1, 'rgba(0,0,0,0)');
      ctx.fillStyle = grad;
      ctx.fillRect(0, 0, size, size);
    }

    const bumpCanvas = document.createElement('canvas');
    bumpCanvas.width = 128;
    bumpCanvas.height = 128;
    const bctx = bumpCanvas.getContext('2d');
    bctx.fillStyle = '#808080';
    bctx.fillRect(0, 0, 128, 128);

    for (let i = 0; i < 2000; i++) {
      const x = Math.random() * size;
      const y = Math.random() * size;
      const len = 5 + Math.random() * 8;
      const ang = Math.PI * 0.5 + (Math.random() - 0.5) * 0.22;
      const bright = Math.random() > 0.48;
      ctx.strokeStyle = bright ? 'rgba(255,250,242,0.08)' : 'rgba(30,22,16,0.05)';
      ctx.lineWidth = 1.0;
      ctx.beginPath();
      ctx.moveTo(x, y);
      ctx.lineTo(x + Math.cos(ang) * len, y + Math.sin(ang) * len);
      ctx.stroke();

      if (i % 2 === 0) {
        bctx.strokeStyle = bright ? '#909090' : '#707070';
        bctx.lineWidth = 0.7;
        bctx.beginPath();
        bctx.moveTo(x * 0.5, y * 0.5);
        bctx.lineTo(x * 0.5 + Math.cos(ang) * (len * 0.4), y * 0.5 + Math.sin(ang) * (len * 0.4));
        bctx.stroke();
      }
    }

    const map = new THREE.CanvasTexture(colorCanvas);
    const bumpMap = new THREE.CanvasTexture(bumpCanvas);
    map.wrapS = map.wrapT = THREE.RepeatWrapping;
    bumpMap.wrapS = bumpMap.wrapT = THREE.RepeatWrapping;
    return { map, bumpMap };
  }

  function createIrisTexture(irisHex) {
    // Equirectangular küre haritalaması için pürüzsüz, çizgisiz gerçekçi 3D kedi gözü dokusu!
    const w = 512, h = 256;
    const cv = document.createElement('canvas');
    cv.width = w; cv.height = h;
    const ctx = cv.getContext('2d');
    ctx.fillStyle = '#f8f6f0';
    ctx.fillRect(0, 0, w, h);

    // Kürenin ön kutbu (rotation.y = -PI/2 olduğunda) dokunun tam ortasına (w*0.5, h*0.5) denk gelir
    const cx = w * 0.5, cy = h * 0.5;
    const rx = 74, ry = 74;
    const irisCol = new THREE.Color(irisHex);
    const bright = irisCol.clone().lerp(new THREE.Color(0xfffbe0), 0.34);
    const dark = irisCol.clone().lerp(new THREE.Color(0x0c140e), 0.56);

    const grad = ctx.createRadialGradient(cx, cy + 12, 10, cx, cy, rx);
    grad.addColorStop(0, '#' + bright.getHexString());
    grad.addColorStop(0.55, '#' + irisCol.getHexString());
    grad.addColorStop(0.86, '#' + dark.getHexString());
    grad.addColorStop(1, '#12161b');
    ctx.fillStyle = grad;
    ctx.beginPath();
    ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2);
    ctx.fill();

    // Doğal, sevimli parlak siyah kedi gözbebeği (oval)
    ctx.fillStyle = '#090b10';
    ctx.beginPath();
    ctx.ellipse(cx, cy, rx * 0.44, ry * 0.56, 0, 0, Math.PI * 2);
    ctx.fill();

    // Canlı stüdyo ışık yansımaları (catchlights)
    ctx.fillStyle = 'rgba(255,255,255,0.96)';
    ctx.beginPath();
    ctx.ellipse(cx - 20, cy - 22, 16, 12, -0.35, 0, Math.PI * 2);
    ctx.fill();
    ctx.beginPath();
    ctx.arc(cx + 18, cy + 16, 6.5, 0, Math.PI * 2);
    ctx.fill();

    const tex = new THREE.CanvasTexture(cv);
    tex.needsUpdate = true;
    return tex;
  }

  // Derin 3D ağız içi mukoza dokusu (gerçekçi damak & yanak içi damarlı/nemli koyu bordo derinlik!)
  function createOralCavityTexture() {
    const s = 512;
    const cv = document.createElement('canvas');
    cv.width = s; cv.height = s;
    const ctx = cv.getContext('2d');
    const grad = ctx.createRadialGradient(s * 0.5, s * 0.52, 24, s * 0.5, s * 0.5, s * 0.52);
    grad.addColorStop(0, '#120106');
    grad.addColorStop(0.32, '#2c0511');
    grad.addColorStop(0.65, '#591127');
    grad.addColorStop(0.90, '#7c1c38');
    grad.addColorStop(1, '#942848');
    ctx.fillStyle = grad;
    ctx.fillRect(0, 0, s, s);
    // Yumuşak anatomik damak kıvrımı gölgeleri
    ctx.strokeStyle = 'rgba(255, 180, 200, 0.08)';
    ctx.lineWidth = 6;
    for (let r = 0; r < 6; r++) {
      ctx.beginPath();
      ctx.arc(s * 0.5, s * 0.14 + r * 26, 130 - r * 10, 0.25 * Math.PI, 0.75 * Math.PI);
      ctx.stroke();
    }
    return new THREE.CanvasTexture(cv);
  }

  // Gerçekçi 3D Diş Minesi PBR Dokusu (iki yan kenarda belirgin diş arası gölge + ortada parlak porselen bombe!)
  function createToothEnamelTextures() {
    const s = 256;
    const cv = document.createElement('canvas');
    cv.width = s; cv.height = s;
    const ctx = cv.getContext('2d');
    const g = ctx.createLinearGradient(0, 0, 0, s);
    g.addColorStop(0, '#cfc1a6');
    g.addColorStop(0.22, '#f5f0e6');
    g.addColorStop(0.68, '#ffffff');
    g.addColorStop(1, '#e8f2f8');
    ctx.fillStyle = g;
    ctx.fillRect(0, 0, s, s);

    // Dişlerin yan sınırlarını keskin ve belirgin yapan yumuşak interproksimal 3D gölgeleme!
    const hg = ctx.createLinearGradient(0, 0, s, 0);
    hg.addColorStop(0, 'rgba(65, 42, 32, 0.34)');
    hg.addColorStop(0.16, 'rgba(65, 42, 32, 0.08)');
    hg.addColorStop(0.50, 'rgba(255, 255, 255, 0.14)');
    hg.addColorStop(0.84, 'rgba(65, 42, 32, 0.08)');
    hg.addColorStop(1, 'rgba(65, 42, 32, 0.34)');
    ctx.fillStyle = hg;
    ctx.fillRect(0, 0, s, s);

    for (let i = 0; i < 90; i++) {
      const x = Math.random() * s;
      ctx.strokeStyle = i % 2 === 0 ? 'rgba(255,255,255,0.22)' : 'rgba(160,145,125,0.10)';
      ctx.lineWidth = 1.2;
      ctx.beginPath();
      ctx.moveTo(x, 0);
      ctx.lineTo(x + (Math.random() - 0.5) * 6, s);
      ctx.stroke();
    }

    const bcv = document.createElement('canvas');
    bcv.width = 128; bcv.height = 128;
    const bctx = bcv.getContext('2d');
    bctx.fillStyle = '#808080';
    bctx.fillRect(0, 0, 128, 128);
    for (let y = 0; y < 128; y += 6) {
      bctx.fillStyle = y % 12 === 0 ? '#898989' : '#787878';
      bctx.fillRect(0, y, 128, 2);
    }

    const map = new THREE.CanvasTexture(cv);
    const bumpMap = new THREE.CanvasTexture(bcv);
    return { map, bumpMap };
  }

  // Belirgin, kalın, dalgalı 3D diş macunu şeridi (köşe azılarda dahil her dişte capcanlı görünür!)
  function createToothpasteSwirlGeometry() {
    const curve = new THREE.CatmullRomCurve3([
      new THREE.Vector3(-0.078, -0.014, 0.0),
      new THREE.Vector3(-0.032,  0.024, 0.018),
      new THREE.Vector3( 0.028, -0.016, 0.016),
      new THREE.Vector3( 0.076,  0.020, 0.004),
    ]);
    return new THREE.TubeGeometry(curve, 20, 0.030, 12, false);
  }

  // Gerçekçi 3D Islak Dil & Diş Eti Dokusu (doğal papilla pütürleri!)
  function createMucosaBumpTexture() {
    const s = 128;
    const cv = document.createElement('canvas');
    cv.width = s; cv.height = s;
    const ctx = cv.getContext('2d');
    ctx.fillStyle = '#808080';
    ctx.fillRect(0, 0, s, s);
    for (let i = 0; i < 420; i++) {
      ctx.fillStyle = Math.random() > 0.5 ? '#969696' : '#6c6c6c';
      ctx.beginPath();
      ctx.arc(Math.random() * s, Math.random() * s, 1.2 + Math.random() * 1.6, 0, Math.PI * 2);
      ctx.fill();
    }
    const tex = new THREE.CanvasTexture(cv);
    tex.wrapS = tex.wrapT = THREE.RepeatWrapping;
    tex.repeat.set(3, 3);
    return tex;
  }

  // Kafa yüzeyine tam oturan pürüzsüz, etli 3D dudak yastığı (kenar yırtığı bırakmaz!)
  function createCurvedLipRimGeometry(rx, ry, tubeR) {
    const geo = new THREE.TorusGeometry(1.0, tubeR, 20, 64);
    const pos = geo.attributes.position;
    for (let i = 0; i < pos.count; i++) {
      let x = pos.getX(i) * rx;
      let y = pos.getY(i) * ry;
      let z = pos.getZ(i) * 0.72;
      if (y > 0) y *= 0.90;
      z -= (x * x) * 0.34 + (y * y) * 0.14;
      pos.setXYZ(i, x, y, z);
    }
    geo.computeVertexNormals();
    return geo;
  }

  // GERÇEK DERİN AĞIZ OYUKLU YÜKSEK ÇÖZÜNÜRLÜKLÜ (96x72) ORGANİK 3D KEDİ KAFASI!
  function createOrganicCatHeadGeometry(isGarfield, carveMouth) {
    const geo = new THREE.SphereGeometry(1.22, 96, 72);
    const pos = geo.attributes.position;
    for (let i = 0; i < pos.count; i++) {
      let x = pos.getX(i);
      let y = pos.getY(i);
      let z = pos.getZ(i);

      const cheekFactor = Math.exp(-Math.pow((y + 0.24) / 0.52, 2));
      const foreheadNarrow = y > 0.2 ? 1.0 - (y - 0.2) * 0.14 : 1.0;
      x *= (isGarfield ? 1.18 : 1.10) * foreheadNarrow + cheekFactor * (isGarfield ? 0.15 : 0.10);
      y *= 0.96;

      if (z > 0) {
        z *= 0.96;
        const bridge = Math.exp(-(x * x) / 0.08 - Math.pow((y - 0.16) / 0.26, 2));
        z += bridge * 0.14;

        for (const ex of [-0.46, 0.46]) {
          const d2 = Math.pow((x - ex) / 0.30, 2) + Math.pow((y - 0.32) / 0.28, 2);
          z -= Math.exp(-d2) * 0.10;
        }
        for (const cx of [-0.82, 0.82]) {
          const c2 = Math.pow((x - cx) / 0.46, 2) + Math.pow((y + 0.24) / 0.40, 2);
          z += Math.exp(-c2) * (isGarfield ? 0.16 : 0.10);
        }

        // GERÇEK 3D AĞIZ BOŞLUĞU OYUKLUĞU! (Genişletilmiş ağız açılımı — en köşedeki azı dişleri bile %100 görünür!)
        if (carveMouth) {
          const mx = x / 0.76;
          const my = (y + 0.48) / 0.45;
          const r2 = mx * mx + my * my;
          if (r2 < 1.02) {
            const depth = Math.max(0, Math.min(1, (1.02 - r2) / 0.28));
            const smoothDepth = depth * depth * (3 - 2 * depth);
            z -= smoothDepth * 1.64;
          }
        }
      }

      if (y > 0.55) {
        for (const ex of [-0.66, 0.66]) {
          const e2 = Math.pow((x - ex) / 0.42, 2) + Math.pow((z + 0.04) / 0.40, 2);
          y += Math.exp(-e2) * 0.18;
        }
      }

      pos.setXYZ(i, x, y, z);
    }
    geo.computeVertexNormals();
    return geo;
  }

  function createCuppedOrganicEarGeometry(scale) {
    const geo = new THREE.SphereGeometry(0.46 * scale, 28, 24);
    const pos = geo.attributes.position;
    for (let i = 0; i < pos.count; i++) {
      let x = pos.getX(i);
      let y = pos.getY(i);
      let z = pos.getZ(i);
      const yn = (y / (0.46 * scale) + 1.0) * 0.5;
      const widthCurve = Math.pow(1.0 - yn * 0.68, 0.72);
      x *= widthCurve * 1.18;
      y = (yn - 0.15) * 1.05 * scale;
      z *= 0.46 * (1.0 - yn * 0.35);
      if (z > 0 && yn > 0.15 && yn < 0.85) {
        const cup = Math.sin(((yn - 0.15) / 0.70) * Math.PI) * Math.exp(-(x * x) / (0.10 * scale * scale));
        z -= cup * 0.10 * scale;
      }
      x += yn * yn * 0.08 * scale;
      pos.setXYZ(i, x, y, z);
    }
    geo.computeVertexNormals();
    return geo;
  }

  // GERÇEKÇİ ANATOMİK 3D DİŞ GEOMETRİSİ! (Yüksek poligonlu 36x28 kron bombesi, kök boynu, çok tepeli azı çiğneme olukları, gerçekçi ön kesici kenarı!)
  function create3DToothGeometry(type, isUpper) {
    const geo = new THREE.SphereGeometry(0.118, 36, 28);
    const pos = geo.attributes.position;
    const tipSign = isUpper ? -1 : 1;
    for (let i = 0; i < pos.count; i++) {
      let x = pos.getX(i);
      let y = pos.getY(i);
      let z = pos.getZ(i);
      const towardsTip = y * tipSign;

      if (type === 'canine') {
        y *= 1.44;
        const taper = towardsTip > 0 ? Math.max(0.28, 1.0 - towardsTip * 3.8) : 0.90;
        x *= 0.88 * taper;
        z *= 0.88 * taper;
        if (towardsTip > 0.03) z -= towardsTip * 0.14;
      } else if (type === 'molar') {
        x *= 1.18;
        y *= 1.12;
        z *= 1.12;
        const sq = Math.pow(Math.abs(x) / 0.13, 2) + Math.pow(Math.abs(z) / 0.13, 2);
        if (sq > 0.15) {
          x *= 1.06;
          z *= 1.04;
        }
        if (towardsTip > 0.025) {
          const centralGroove = Math.exp(-x * x * 340) * 0.032 + Math.exp(-z * z * 340) * 0.022;
          const cuspBump = Math.exp(-Math.pow(Math.abs(x) - 0.055, 2) * 500) * 0.016;
          y = tipSign * Math.min(Math.abs(y), 0.118) - tipSign * centralGroove + tipSign * cuspBump;
        }
        if (towardsTip < -0.05) { x *= 0.86; z *= 0.88; }
      } else {
        x *= 1.06;
        y *= 1.26;
        z *= 0.78;
        const absX = Math.abs(x);
        if (towardsTip > 0.02) {
          x *= 1.0 + Math.min(0.14, towardsTip * 0.9);
          z *= Math.max(0.42, 1.0 - towardsTip * 3.2);
          y = tipSign * Math.min(Math.abs(y), 0.138 - absX * absX * 1.1);
        }
        if (towardsTip < -0.035) {
          const neck = Math.max(0.76, 1.0 + (towardsTip + 0.035) * 2.2);
          x *= neck;
          z *= neck;
        }
        if (z > 0.02) {
          z += Math.cos(x * 38) * 0.0045;
        }
      }
      pos.setXYZ(i, x, y, z);
    }
    geo.computeVertexNormals();
    return geo;
  }

  // Gerçekçi oluklu 3D ıslak dil geometrisi
  function createGroovedTongueGeometry() {
    const geo = new THREE.SphereGeometry(0.38, 28, 22);
    const pos = geo.attributes.position;
    for (let i = 0; i < pos.count; i++) {
      let x = pos.getX(i);
      let y = pos.getY(i);
      let z = pos.getZ(i);
      x *= 1.26;
      y *= 0.34;
      z *= 1.15;
      // Ortadaki doğal anatomik dil oluğu
      if (y > 0) {
        const groove = Math.exp(-(x * x) / 0.012) * 0.038;
        y -= groove;
      }
      pos.setXYZ(i, x, y, z);
    }
    geo.computeVertexNormals();
    return geo;
  }

  function createDebrisMesh(kind) {
    const grp = new THREE.Group();
    if (kind === 'candyPiece') {
      const stick = new THREE.Mesh(
        new THREE.CylinderGeometry(0.012, 0.012, 0.24, 8),
        new THREE.MeshStandardMaterial({ color: 0xfbf8f2, roughness: 0.35 })
      );
      stick.position.set(-0.04, -0.09, 0);
      stick.rotation.z = -0.35;
      const head = new THREE.Mesh(
        new THREE.SphereGeometry(0.086, 16, 14),
        new THREE.MeshPhysicalMaterial({ color: 0xe65f82, roughness: 0.14, clearcoat: 0.95 })
      );
      head.scale.set(1.0, 1.0, 0.52);
      const swirl = new THREE.Mesh(
        new THREE.TorusGeometry(0.052, 0.015, 8, 18, Math.PI * 1.4),
        new THREE.MeshPhysicalMaterial({ color: 0x5caee6, roughness: 0.18, clearcoat: 0.85 })
      );
      swirl.position.z = 0.035;
      grp.add(stick, head, swirl);
    } else if (kind === 'spinach') {
      const leaf = new THREE.Mesh(
        new THREE.SphereGeometry(0.080, 12, 10),
        new THREE.MeshStandardMaterial({ color: 0x3b8c54, roughness: 0.45 })
      );
      leaf.scale.set(1.3, 0.72, 0.26);
      leaf.rotation.z = 0.42;
      grp.add(leaf);
    } else {
      const cookie = new THREE.Mesh(
        new THREE.CylinderGeometry(0.080, 0.080, 0.036, 16),
        new THREE.MeshStandardMaterial({ color: 0x87542e, roughness: 0.75 })
      );
      cookie.rotation.x = Math.PI * 0.5;
      grp.add(cookie);
      const chipMat = new THREE.MeshStandardMaterial({ color: 0x321a0b, roughness: 0.55 });
      [[-0.03, 0.02], [0.03, -0.02], [0.01, 0.035], [-0.025, -0.03]].forEach(([cx, cy]) => {
        const chip = new THREE.Mesh(new THREE.SphereGeometry(0.016, 8, 6), chipMat);
        chip.position.set(cx, cy, 0.02);
        grp.add(chip);
      });
    }
    return grp;
  }

  function createGermMesh(colorHex) {
    const grp = new THREE.Group();
    const mat = new THREE.MeshStandardMaterial({ color: colorHex, roughness: 0.35 });
    grp.add(new THREE.Mesh(new THREE.SphereGeometry(0.060, 14, 12), mat));
    const spikeGeo = new THREE.ConeGeometry(0.015, 0.052, 6);
    [[1,0,0],[-1,0,0],[0,1,0],[0,-1,0],[0.7,0.7,0.3],[-0.7,0.7,0.3],[0.7,-0.7,0.3],[-0.7,-0.7,0.3]].forEach(([dx, dy, dz]) => {
      const sp = new THREE.Mesh(spikeGeo, mat);
      const v = new THREE.Vector3(dx, dy, dz).normalize();
      sp.position.copy(v).multiplyScalar(0.065);
      sp.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), v);
      grp.add(sp);
    });
    const whiteMat = new THREE.MeshBasicMaterial({ color: 0xffffff });
    const blackMat = new THREE.MeshBasicMaterial({ color: 0x111111 });
    [-0.022, 0.022].forEach((ex) => {
      const eye = new THREE.Mesh(new THREE.SphereGeometry(0.018, 8, 8), whiteMat);
      eye.position.set(ex, 0.01, 0.050);
      const pupil = new THREE.Mesh(new THREE.SphereGeometry(0.009, 8, 8), blackMat);
      pupil.position.set(ex, 0.01, 0.066);
      grp.add(eye, pupil);
    });
    return grp;
  }

  function createBracketMesh(style, colorHex) {
    const grp = new THREE.Group();
    const metalMat = new THREE.MeshStandardMaterial({ color: 0xe6edf4, metalness: 0.88, roughness: 0.16 });
    grp.add(new THREE.Mesh(new THREE.BoxGeometry(0.080, 0.066, 0.034), metalMat));
    const bandMat = new THREE.MeshPhysicalMaterial({ color: colorHex, roughness: 0.18, clearcoat: 0.92 });
    if (style === 'star' || style === 'crown') {
      const star = new THREE.Mesh(new THREE.OctahedronGeometry(0.040, 0), bandMat);
      star.scale.set(1.15, 1.15, 0.45);
      star.position.z = 0.020;
      grp.add(star);
    } else if (style === 'heart') {
      const h1 = new THREE.Mesh(new THREE.SphereGeometry(0.024, 10, 10), bandMat);
      h1.position.set(-0.016, 0.009, 0.018);
      const h2 = new THREE.Mesh(new THREE.SphereGeometry(0.024, 10, 10), bandMat);
      h2.position.set(0.016, 0.009, 0.018);
      const h3 = new THREE.Mesh(new THREE.ConeGeometry(0.030, 0.044, 8), bandMat);
      h3.rotation.z = Math.PI;
      h3.position.set(0, -0.015, 0.018);
      grp.add(h1, h2, h3);
    } else {
      const band = new THREE.Mesh(new THREE.TorusGeometry(0.026, 0.011, 10, 18), bandMat);
      band.position.z = 0.018;
      grp.add(band);
    }
    return grp;
  }

  function createStickerMesh(kind) {
    const grp = new THREE.Group();
    if (kind === 'diamond') {
      const mat = new THREE.MeshPhysicalMaterial({ color: 0x38d9f0, roughness: 0.05, metalness: 0.25, clearcoat: 1.0 });
      const gem = new THREE.Mesh(new THREE.OctahedronGeometry(0.052, 0), mat);
      gem.scale.set(1, 1.22, 0.45);
      grp.add(gem);
    } else if (kind === 'star') {
      const mat = new THREE.MeshStandardMaterial({ color: 0xf4c44e, metalness: 0.72, roughness: 0.18 });
      const st = new THREE.Mesh(new THREE.OctahedronGeometry(0.048, 0), mat);
      st.scale.set(1.18, 1.18, 0.36);
      grp.add(st);
    } else if (kind === 'heart') {
      const mat = new THREE.MeshPhysicalMaterial({ color: 0xe6496b, roughness: 0.14, clearcoat: 1.0 });
      const s1 = new THREE.Mesh(new THREE.SphereGeometry(0.025, 10, 10), mat);
      s1.position.set(-0.016, 0.010, 0);
      const s2 = new THREE.Mesh(new THREE.SphereGeometry(0.025, 10, 10), mat);
      s2.position.set(0.016, 0.010, 0);
      const c = new THREE.Mesh(new THREE.ConeGeometry(0.032, 0.045, 8), mat);
      c.rotation.z = Math.PI;
      c.position.set(0, -0.016, 0);
      grp.add(s1, s2, c);
    } else if (kind === 'butterfly') {
      const wingMat = new THREE.MeshPhysicalMaterial({ color: 0xc56cf0, roughness: 0.14, clearcoat: 1.0 });
      [-1, 1].forEach((side) => {
        const w1 = new THREE.Mesh(new THREE.SphereGeometry(0.026, 10, 10), wingMat);
        w1.scale.set(1.2, 0.85, 0.3);
        w1.position.set(side * 0.026, 0.012, 0);
        const w2 = new THREE.Mesh(new THREE.SphereGeometry(0.018, 10, 10), wingMat);
        w2.scale.set(1.0, 0.8, 0.3);
        w2.position.set(side * 0.020, -0.016, 0);
        grp.add(w1, w2);
      });
      const body = new THREE.Mesh(new THREE.CapsuleGeometry(0.007, 0.030, 6, 8), new THREE.MeshStandardMaterial({ color: 0xffd32a, metalness: 0.6 }));
      grp.add(body);
    } else if (kind === 'unicorn') {
      const horn = new THREE.Mesh(new THREE.ConeGeometry(0.020, 0.068, 10), new THREE.MeshStandardMaterial({ color: 0xffd32a, metalness: 0.85, roughness: 0.15 }));
      horn.position.set(0, 0.012, 0);
      const base = new THREE.Mesh(new THREE.SphereGeometry(0.028, 10, 10), new THREE.MeshPhysicalMaterial({ color: 0xff85c0, roughness: 0.16, clearcoat: 1.0 }));
      base.position.set(0, -0.018, 0);
      grp.add(horn, base);
    } else if (kind === 'crown') {
      const goldMat = new THREE.MeshStandardMaterial({ color: 0xffc312, metalness: 0.88, roughness: 0.14 });
      const band = new THREE.Mesh(new THREE.BoxGeometry(0.072, 0.028, 0.018), goldMat);
      band.position.y = -0.012;
      grp.add(band);
      [-0.024, 0, 0.024].forEach((cx) => {
        const sp = new THREE.Mesh(new THREE.ConeGeometry(0.014, 0.032, 6), goldMat);
        sp.position.set(cx, 0.014, 0);
        grp.add(sp);
      });
    } else {
      const mat = new THREE.MeshPhysicalMaterial({ color: 0xe86e96, roughness: 0.18, clearcoat: 0.92 });
      const pad = new THREE.Mesh(new THREE.SphereGeometry(0.026, 10, 10), mat);
      pad.scale.set(1.12, 0.92, 0.45);
      grp.add(pad);
      [[-0.026, 0.028], [0, 0.034], [0.026, 0.028]].forEach(([tx, ty]) => {
        const toe = new THREE.Mesh(new THREE.SphereGeometry(0.013, 8, 8), mat);
        toe.position.set(tx, ty, 0.004);
        grp.add(toe);
      });
    }
    return grp;
  }

  // ==================== 3D KEDİ GİYDİRME AKSESUARLARI (Güneş Gözlüğü, Taç, Kelebek, Pelerin, Şapka!) ====================
  function buildAccessoryMesh(accId) {
    const grp = new THREE.Group();
    if (!accId || accId === 'none') return grp;

    if (accId === 'acc_bow_classic') {
      const bowMat = new THREE.MeshPhysicalMaterial({ color: 0xff5e99, roughness: 0.25, clearcoat: 0.8 });
      [-0.26, 0.26].forEach((bx) => {
        const loop = new THREE.Mesh(new THREE.SphereGeometry(0.22, 16, 12), bowMat);
        loop.scale.set(1.25, 0.80, 0.48);
        loop.position.set(bx, 1.24, 0.34);
        grp.add(loop);
      });
      const knot = new THREE.Mesh(new THREE.SphereGeometry(0.13, 14, 12), bowMat);
      knot.position.set(0, 1.24, 0.36);
      grp.add(knot);
    } else if (accId === 'acc_doctor_hat') {
      const whiteMat = new THREE.MeshPhysicalMaterial({ color: 0xffffff, roughness: 0.32, clearcoat: 0.4 });
      const cap = new THREE.Mesh(new THREE.CylinderGeometry(0.46, 0.52, 0.32, 22), whiteMat);
      cap.position.set(0, 1.28, 0.14);
      const redMat = new THREE.MeshStandardMaterial({ color: 0xff4757, roughness: 0.3 });
      const c1 = new THREE.Mesh(new THREE.BoxGeometry(0.24, 0.08, 0.04), redMat);
      c1.position.set(0, 1.30, 0.62);
      const c2 = new THREE.Mesh(new THREE.BoxGeometry(0.08, 0.24, 0.04), redMat);
      c2.position.set(0, 1.30, 0.62);
      grp.add(cap, c1, c2);
    } else if (accId === 'acc_sunglasses') {
      const frameMat = new THREE.MeshPhysicalMaterial({ color: 0xff5e99, roughness: 0.18, clearcoat: 0.95 });
      const lensMat = new THREE.MeshPhysicalMaterial({ color: 0x1e272e, metalness: 0.55, roughness: 0.08, clearcoat: 1.0, transparent: true, opacity: 0.88 });
      [-0.45, 0.45].forEach((gx) => {
        const rim = new THREE.Mesh(new THREE.TorusGeometry(0.30, 0.048, 12, 26), frameMat);
        rim.position.set(gx, 0.40, 1.24);
        const lens = new THREE.Mesh(new THREE.CircleGeometry(0.28, 24), lensMat);
        lens.position.set(gx, 0.40, 1.25);
        grp.add(rim, lens);
      });
      const bridge = new THREE.Mesh(new THREE.BoxGeometry(0.28, 0.06, 0.05), frameMat);
      bridge.position.set(0, 0.44, 1.25);
      grp.add(bridge);
    } else if (accId === 'acc_tiara') {
      const goldMat = new THREE.MeshStandardMaterial({ color: 0xffd32a, metalness: 0.88, roughness: 0.14 });
      const gemMat = new THREE.MeshPhysicalMaterial({ color: 0xff4d94, roughness: 0.06, clearcoat: 1.0, emissive: 0x33081a });
      const arc = new THREE.Mesh(new THREE.TorusGeometry(0.56, 0.045, 12, 28, Math.PI), goldMat);
      arc.position.set(0, 1.12, 0.44);
      arc.rotation.x = -0.35;
      grp.add(arc);
      [-0.30, 0, 0.30].forEach((tx, ti) => {
        const peak = new THREE.Mesh(new THREE.ConeGeometry(0.10, ti === 1 ? 0.34 : 0.24, 8), goldMat);
        peak.position.set(tx, 1.32 + (ti === 1 ? 0.08 : 0), 0.44);
        const gem = new THREE.Mesh(new THREE.OctahedronGeometry(0.068, 0), gemMat);
        gem.position.set(tx, 1.28 + (ti === 1 ? 0.06 : 0), 0.50);
        grp.add(peak, gem);
      });
    } else if (accId === 'acc_butterfly') {
      const bGrp = new THREE.Group();
      bGrp.position.set(0.68, 1.18, 0.44);
      bGrp.rotation.z = -0.25;
      const wingMat = new THREE.MeshPhysicalMaterial({ color: 0x00d2d3, roughness: 0.14, clearcoat: 1.0, emissive: 0x082a30 });
      const wingL = new THREE.Mesh(new THREE.SphereGeometry(0.22, 14, 12), wingMat);
      wingL.scale.set(1.2, 0.9, 0.16);
      wingL.position.set(-0.20, 0.04, 0);
      const wingR = new THREE.Mesh(new THREE.SphereGeometry(0.22, 14, 12), wingMat);
      wingR.scale.set(1.2, 0.9, 0.16);
      wingR.position.set(0.20, 0.04, 0);
      const body = new THREE.Mesh(new THREE.CapsuleGeometry(0.045, 0.22, 6, 8), new THREE.MeshStandardMaterial({ color: 0xffd32a, metalness: 0.7 }));
      bGrp.add(wingL, wingR, body);
      grp.userData.butterflyWings = [wingL, wingR];
      grp.add(bGrp);
    } else if (accId === 'acc_cape') {
      const capeMat = new THREE.MeshPhysicalMaterial({ color: 0xe63946, roughness: 0.45, clearcoat: 0.25, side: THREE.DoubleSide });
      const cape = new THREE.Mesh(new THREE.CylinderGeometry(0.92, 1.35, 1.75, 22, 1, true, Math.PI * 0.65, Math.PI * 0.70), capeMat);
      cape.position.set(0, -1.72, -0.30);
      const clasp = new THREE.Mesh(new THREE.SphereGeometry(0.14, 14, 12), new THREE.MeshStandardMaterial({ color: 0xffc312, metalness: 0.88, roughness: 0.16 }));
      clasp.position.set(0, -1.04, 0.96);
      grp.add(cape, clasp);
    }
    return grp;
  }

  // ==================== TAM EKLEMLİ GERÇEKÇİ 3D KEDİ ====================
  function buildCat3D(cat, opts) {
    const withTeeth = !!(opts && opts.withTeeth);
    const teethData = (opts && opts.teethData) || [];
    const teethPerRow = (opts && opts.teethPerRow) || 6;

    const isTom = cat.pattern === 'stripedGray';
    const isGarfield = cat.pattern === 'tabby';
    const isUnicat = cat.pattern === 'unicat';
    const isPanda = cat.pattern === 'panda';
    const isLion = cat.pattern === 'lion';
    const isRobot = cat.pattern === 'robot';

    const root = new THREE.Group();
    const { map: furMap, bumpMap: furBump } = createFurTextures(cat);
    const furMat = isRobot
      ? new THREE.MeshPhysicalMaterial({
          color: new THREE.Color(cat.furPrimary).lerp(new THREE.Color(0x3a4a5c), 0.25),
          metalness: 0.42,
          roughness: 0.42,
          clearcoat: 0.35,
        })
      : new THREE.MeshStandardMaterial({
          map: furMap,
          bumpMap: furBump,
          bumpScale: 0.0045,
          roughness: 0.94,
          metalness: 0.0,
        });
    const muzzleColor = isTom
      ? new THREE.Color(0xb2bac2)
      : isGarfield
        ? new THREE.Color(0xc9ae88)
        : new THREE.Color(cat.furPrimary).lerp(new THREE.Color(0xc8bfb2), 0.48);

    const lightFurMat = new THREE.MeshStandardMaterial({
      color: muzzleColor,
      bumpMap: furBump,
      bumpScale: 0.003,
      roughness: 0.95,
      metalness: 0.0,
    });
    const earMat = (cat.pattern === 'siamese' || isPanda)
      ? new THREE.MeshStandardMaterial({ color: cat.furSecondary, bumpMap: furBump, bumpScale: 0.0045, roughness: 0.92 })
      : furMat;

    // Canlı, hafif ıslak organik diş eti & dil dokusu (clearcoat: 0.75, clearcoatRoughness: 0.25, sıcak pembe #F28BA8)
    const mucosaBump = createMucosaBumpTexture();
    const pinkGumMat = new THREE.MeshPhysicalMaterial({
      color: 0xf28ba8,
      bumpMap: mucosaBump,
      bumpScale: 0.0025,
      roughness: 0.28,
      clearcoat: 0.75,
      clearcoatRoughness: 0.25,
    });

    // 1. GÖVDE, PASTEL HASTA ÖNLÜĞÜ & SALLANAN 3D KUYRUK
    const torsoGroup = new THREE.Group();
    const bodyWidth = isGarfield ? 1.16 : 0.98;
    const torso = new THREE.Mesh(new THREE.SphereGeometry(1.06, 32, 24), furMat);
    torso.scale.set(bodyWidth, 1.12, 0.90);
    torso.position.set(0, -1.70, -0.18);
    torso.castShadow = true;
    torso.receiveShadow = true;
    torsoGroup.add(torso);

    const chestFluff = new THREE.Mesh(new THREE.SphereGeometry(0.64, 22, 18), lightFurMat);
    chestFluff.scale.set(isGarfield ? 1.06 : 0.90, 1.14, 0.65);
    chestFluff.position.set(0, -1.62, 0.50);
    torsoGroup.add(chestFluff);

    let tailPivot = null;

    if (!withTeeth) {
      const pawPadMat = new THREE.MeshStandardMaterial({ color: 0xe6a1b0, roughness: 0.50 });
      [-0.52, 0.52].forEach((px) => {
        const leg = new THREE.Mesh(new THREE.CapsuleGeometry(0.22, 0.66, 10, 14), furMat);
        leg.position.set(px, -2.00, 0.54);
        leg.rotation.x = 0.22;
        leg.castShadow = true;
        torsoGroup.add(leg);

        const paw = new THREE.Mesh(new THREE.SphereGeometry(0.27, 18, 14), lightFurMat);
        paw.scale.set(1.05, 0.68, 1.24);
        paw.position.set(px, -2.42, 0.74);
        torsoGroup.add(paw);

        const toe = new THREE.Mesh(new THREE.SphereGeometry(0.072, 8, 8), pawPadMat);
        toe.position.set(px, -2.46, 0.98);
        torsoGroup.add(toe);
      });

      const collarMat = new THREE.MeshPhysicalMaterial({ color: isTom ? 0x5aa886 : 0xd9738c, roughness: 0.38, clearcoat: 0.45 });
      const collar = new THREE.Mesh(new THREE.TorusGeometry(0.72, 0.08, 12, 28), collarMat);
      collar.rotation.x = Math.PI * 0.46;
      collar.position.set(0, -0.96, 0.06);
      torsoGroup.add(collar);

      const bell = new THREE.Mesh(
        new THREE.SphereGeometry(0.14, 16, 12),
        new THREE.MeshStandardMaterial({ color: 0xe6bf5c, metalness: 0.85, roughness: 0.20 })
      );
      bell.position.set(0, -1.08, 0.76);
      torsoGroup.add(bell);
    } else {
      const jacketMat = new THREE.MeshStandardMaterial({ color: 0x8f5258, roughness: 0.82 });
      const jacket = new THREE.Mesh(
        new THREE.CylinderGeometry(0.84, 1.15, 1.48, 28, 1, true, -Math.PI * 0.48, Math.PI * 0.96),
        jacketMat
      );
      jacket.position.set(0, -1.82, 0.08);
      torsoGroup.add(jacket);

      const shirtStripe = new THREE.Mesh(
        new THREE.BoxGeometry(0.32, 1.42, 0.18),
        new THREE.MeshStandardMaterial({ color: 0xcfc7ba, roughness: 0.85 })
      );
      shirtStripe.position.set(0, -1.82, 0.96);
      torsoGroup.add(shirtStripe);

      const yellowCollarMat = new THREE.MeshStandardMaterial({ color: 0xb8a378, roughness: 0.78 });
      [-1, 1].forEach((side) => {
        const lapel = new THREE.Mesh(new THREE.BoxGeometry(0.46, 0.24, 0.24), yellowCollarMat);
        lapel.position.set(side * 0.34, -1.10, 0.82);
        lapel.rotation.z = -side * 0.28;
        torsoGroup.add(lapel);
      });
    }

    tailPivot = new THREE.Group();
    tailPivot.position.set(0.75, -1.95, -0.45);
    const tailCurve = new THREE.CatmullRomCurve3([
      new THREE.Vector3(0, 0, 0),
      new THREE.Vector3(0.68, 0.18, 0.25),
      new THREE.Vector3(1.08, 0.82, 0.48),
      new THREE.Vector3(1.22, 1.32, 0.45),
    ]);
    const tailMesh = new THREE.Mesh(new THREE.TubeGeometry(tailCurve, 20, 0.17, 12, false), furMat);
    tailMesh.castShadow = true;
    tailPivot.add(tailMesh);
    torsoGroup.add(tailPivot);
    root.add(torsoGroup);

    // 2. DERİN AĞIZ OYUKLU ORGANİK 3D KAFA!
    const headGroup = new THREE.Group();
    root.add(headGroup);

    const skull = new THREE.Mesh(createOrganicCatHeadGeometry(isGarfield, withTeeth), furMat);
    skull.castShadow = true;
    skull.receiveShadow = true;
    headGroup.add(skull);

    // Pürüzsüz, sevimli bıyık yastıkları (burun altında aralıksız sevimli kedi suratı birleşimi!)
    [-0.175, 0.175].forEach((mx) => {
      const pad = new THREE.Mesh(new THREE.SphereGeometry(isGarfield ? 0.23 : 0.21, 24, 18), lightFurMat);
      pad.scale.set(1.24, 0.68, 0.48);
      pad.position.set(mx, withTeeth ? 0.05 : -0.14, withTeeth ? 1.17 : 1.08);
      headGroup.add(pad);
    });

    // 3. KIVRIMLI ORGANİK 3D KULAKLAR
    const ears = [];
    const innerEarMat = new THREE.MeshStandardMaterial({ color: cat.earInner, roughness: 0.68 });
    const earScale = isTom ? 1.08 : 0.96;
    const outerEarGeo = createCuppedOrganicEarGeometry(earScale);
    const innerEarGeo = createCuppedOrganicEarGeometry(earScale * 0.66);

    [-1, 1].forEach((side) => {
      const earPivot = new THREE.Group();
      earPivot.position.set(side * (isPanda ? 0.76 : 0.68), isPanda ? 0.84 : 0.74, -0.04);
      earPivot.rotation.z = -side * 0.26;
      earPivot.rotation.x = 0.06;

      if (isPanda || isLion) {
        // Panda ve Aslan için sevimli yuvarlak 3D kulaklar!
        const roundEar = new THREE.Mesh(new THREE.SphereGeometry(isPanda ? 0.34 : 0.28, 22, 18), earMat);
        roundEar.scale.set(1.0, 1.0, 0.55);
        earPivot.add(roundEar);
        const innerR = new THREE.Mesh(new THREE.SphereGeometry(isPanda ? 0.18 : 0.16, 16, 12), innerEarMat);
        innerR.scale.set(1.0, 1.0, 0.35);
        innerR.position.set(0, 0, 0.13);
        earPivot.add(innerR);
      } else {
        const outer = new THREE.Mesh(outerEarGeo, earMat);
        outer.castShadow = true;
        earPivot.add(outer);

        const inner = new THREE.Mesh(innerEarGeo, innerEarMat);
        inner.position.set(0, 0.06 * earScale, 0.10 * earScale);
        earPivot.add(inner);
      }

      headGroup.add(earPivot);
      ears.push({ pivot: earPivot, side, baseZ: earPivot.rotation.z });
    });

    // ÖZEL 3D YENİ KARAKTER DETAYLARI (Unicat Boynuzu, Panda Göz Lekeleri, Aslan Yelesi, Robot Anteni!)
    if (isUnicat) {
      const hornGrp = new THREE.Group();
      hornGrp.position.set(0, 1.18, 0.42);
      hornGrp.rotation.x = 0.26;
      const hornMat = new THREE.MeshStandardMaterial({ color: 0xffd32a, metalness: 0.85, roughness: 0.14 });
      const horn = new THREE.Mesh(new THREE.ConeGeometry(0.14, 0.78, 18), hornMat);
      horn.position.y = 0.36;
      hornGrp.add(horn);
      const stripeCols = [0xff6b9d, 0x45aaf2, 0x26de81, 0xa55eea];
      stripeCols.forEach((sc, si) => {
        const ring = new THREE.Mesh(new THREE.TorusGeometry(0.12 - si * 0.022, 0.022, 8, 18), new THREE.MeshPhysicalMaterial({ color: sc, roughness: 0.2, clearcoat: 0.9 }));
        ring.rotation.x = Math.PI * 0.5;
        ring.position.y = 0.12 + si * 0.15;
        hornGrp.add(ring);
      });
      headGroup.add(hornGrp);
      // Gökkuşağı pofuduk perçem yelesi
      [0xff6b9d, 0xfed330, 0x45aaf2, 0xa55eea].forEach((mc, mi) => {
        const puff = new THREE.Mesh(new THREE.SphereGeometry(0.19, 14, 12), new THREE.MeshStandardMaterial({ color: mc, roughness: 0.55 }));
        puff.position.set(-0.26 + mi * 0.18, 1.10 - Math.abs(mi - 1.5) * 0.06, 0.30);
        headGroup.add(puff);
      });
    }
    if (isPanda) {
      const patchMat = new THREE.MeshStandardMaterial({ color: 0x1e2228, roughness: 0.82 });
      [-1, 1].forEach((side) => {
        const patch = new THREE.Mesh(new THREE.SphereGeometry(0.36, 20, 16), patchMat);
        patch.scale.set(1.06, 1.24, 0.26);
        patch.position.set(side * 0.45, withTeeth ? 0.38 : 0.32, 0.92);
        patch.rotation.z = side * 0.24;
        headGroup.add(patch);
      });
    }
    if (isLion) {
      const maneMat = new THREE.MeshStandardMaterial({ color: 0xb8531b, roughness: 0.84 });
      for (let m = 0; m < 16; m++) {
        const a = (m / 16) * Math.PI * 2;
        const puff = new THREE.Mesh(new THREE.SphereGeometry(0.42, 16, 12), maneMat);
        puff.position.set(Math.cos(a) * 1.32, Math.sin(a) * 1.18 - 0.06, -0.14);
        headGroup.add(puff);
      }
    }
    if (isRobot) {
      const antStem = new THREE.Mesh(new THREE.CylinderGeometry(0.032, 0.044, 0.48, 12), new THREE.MeshStandardMaterial({ color: 0x4a6fa5, metalness: 0.85, roughness: 0.18 }));
      antStem.position.set(0, 1.38, 0.08);
      const antBulb = new THREE.Mesh(new THREE.SphereGeometry(0.13, 18, 14), new THREE.MeshPhysicalMaterial({ color: 0x00f0ff, emissive: 0x00a8cc, roughness: 0.1, clearcoat: 1.0 }));
      antBulb.position.set(0, 1.66, 0.08);
      headGroup.add(antStem, antBulb);
    }

    // 3D Giydirme Aksesuar Yuvası (Klinikte veya bekleme salonunda canlı değiştirilir!)
    const accessorySlot = new THREE.Group();
    headGroup.add(accessorySlot);

    if (cat.hasCrown) {
      const crownGrp = new THREE.Group();
      crownGrp.position.set(0, 1.24, 0.08);
      const goldMat = new THREE.MeshStandardMaterial({ color: 0xebc354, metalness: 0.85, roughness: 0.18 });
      crownGrp.add(new THREE.Mesh(new THREE.CylinderGeometry(0.44, 0.39, 0.28, 20), goldMat));
      for (let i = 0; i < 5; i++) {
        const a = (i / 5) * Math.PI * 2;
        const spike = new THREE.Mesh(new THREE.ConeGeometry(0.11, 0.30, 8), goldMat);
        spike.position.set(Math.sin(a) * 0.36, 0.25, Math.cos(a) * 0.36);
        crownGrp.add(spike);
      }
      headGroup.add(crownGrp);
    }
    if (cat.hasBow) {
      const bowGrp = new THREE.Group();
      bowGrp.position.set(0, 1.22, 0.22);
      const bowMat = new THREE.MeshPhysicalMaterial({ color: 0xe66a90, roughness: 0.32, clearcoat: 0.6 });
      [-0.30, 0.30].forEach((bx) => {
        const loop = new THREE.Mesh(new THREE.SphereGeometry(0.25, 18, 14), bowMat);
        loop.scale.set(1.24, 0.82, 0.54);
        loop.position.set(bx, 0, 0);
        bowGrp.add(loop);
      });
      bowGrp.add(new THREE.Mesh(new THREE.SphereGeometry(0.14, 14, 12), bowMat));
      headGroup.add(bowGrp);
    }

    // 4. CANLI 3D GÖZLER + GÖZ KAPAKLARI + MUTLU GÜLEN (^^) GÖZ KAVİSLERİ!
    const eyes = [];
    const eyelids = [];
    const happyEyeArcs = [];
    const baseLidClose = isGarfield ? 0.20 : 0.06;
    [{ side: -1, color: cat.leftEyeColor }, { side: 1, color: cat.rightEyeColor }].forEach(({ side, color }) => {
      const socketPos = new THREE.Vector3(side * 0.44, withTeeth ? 0.40 : 0.34, 0.90);
      const eyeR = isGarfield ? 0.28 : 0.27;

      const eyeMat = new THREE.MeshPhysicalMaterial({
        map: createIrisTexture(color),
        roughness: 0.05,
        clearcoat: 1.0,
        clearcoatRoughness: 0.04,
      });
      const eyeball = new THREE.Mesh(new THREE.SphereGeometry(eyeR, 30, 24), eyeMat);
      eyeball.rotation.y = -Math.PI * 0.5;
      const eyePivot = new THREE.Group();
      eyePivot.position.copy(socketPos);
      eyePivot.add(eyeball);
      headGroup.add(eyePivot);
      eyes.push(eyePivot);

      const lidPivot = new THREE.Group();
      lidPivot.position.copy(socketPos);
      const lidGeo = new THREE.SphereGeometry(eyeR + 0.020, 24, 16, 0, Math.PI * 2, 0, Math.PI * 0.62);
      const lid = new THREE.Mesh(lidGeo, furMat);
      lid.rotation.x = -Math.PI * 0.56 + baseLidClose * Math.PI * 0.56;
      lidPivot.add(lid);
      headGroup.add(lidPivot);
      eyelids.push({ mesh: lid, baseClose: baseLidClose });

      // Diş %100 temizlendiğinde gözlerin üstünde beliren sevimli mutlu ^^ kavisleri!
      const happyArc = new THREE.Mesh(
        new THREE.TorusGeometry(0.18, 0.032, 10, 22, Math.PI),
        new THREE.MeshBasicMaterial({ color: 0x2a1b2e })
      );
      happyArc.position.set(socketPos.x, socketPos.y - 0.02, socketPos.z + eyeR + 0.045);
      happyArc.visible = false;
      headGroup.add(happyArc);
      happyEyeArcs.push(happyArc);
    });

    // 5. DOĞAL SATEN 3D BURUN & ZARİF BIYIKLAR (Aşırı parlamayan yumuşak ton!)
    const nose = new THREE.Mesh(
      new THREE.SphereGeometry(isGarfield ? 0.135 : 0.122, 22, 16),
      new THREE.MeshPhysicalMaterial({
        color: new THREE.Color(cat.noseColor).lerp(new THREE.Color(0x4a3538), 0.25),
        roughness: 0.44,
        clearcoat: 0.28,
      })
    );
    nose.scale.set(1.26, 0.82, 0.82);
    nose.position.set(0, withTeeth ? 0.16 : 0.02, 1.24);
    headGroup.add(nose);

    const whiskerMat = new THREE.MeshStandardMaterial({ color: isGarfield ? 0x3b2618 : 0xeef1f5, roughness: 0.38 });
    [-1, 1].forEach((side) => {
      [-1, 0, 1].forEach((row) => {
        const yOff = withTeeth ? 0.02 : -0.11;
        const curve = new THREE.QuadraticBezierCurve3(
          new THREE.Vector3(side * 0.48, yOff + row * 0.055, 1.06),
          new THREE.Vector3(side * 0.94, yOff - 0.01 + row * 0.085, 0.98),
          new THREE.Vector3(side * 1.42, yOff - 0.10 + row * 0.13, 0.72)
        );
        headGroup.add(new THREE.Mesh(new THREE.TubeGeometry(curve, 10, 0.0085, 6, false), whiskerMat));
      });
    });

    // 6. DERİN DETAYLI 3D AĞIZ BOŞLUĞU, DAMAK, BOĞAZ KEMERİ, KÜÇÜK DİL, OLUKLU ISLAK DİL & 3D DİŞLER!
    const upperJawGroup = new THREE.Group();
    const lowerJawPivot = new THREE.Group();
    lowerJawPivot.position.set(0, -0.34, 0.16);
    headGroup.add(upperJawGroup, lowerJawPivot);

    let tongueMesh = new THREE.Mesh();
    let uvulaMesh = null;
    const toothObjects = [];
    const upperWireGroup = new THREE.Group();
    const lowerWireGroup = new THREE.Group();
    upperJawGroup.add(upperWireGroup);
    lowerJawPivot.add(lowerWireGroup);

    if (!withTeeth) {
      const cuteChin = new THREE.Mesh(new THREE.SphereGeometry(0.24, 20, 14), lightFurMat);
      cuteChin.scale.set(1.10, 0.64, 0.82);
      cuteChin.position.set(0, 0.04, 0.82);
      lowerJawPivot.add(cuteChin);

      const smileMat = new THREE.MeshStandardMaterial({ color: 0x3b2220, roughness: 0.45 });
      [-1, 1].forEach((side) => {
        const sCurve = new THREE.QuadraticBezierCurve3(
          new THREE.Vector3(0, -0.16, 1.24),
          new THREE.Vector3(side * 0.12, -0.26, 1.24),
          new THREE.Vector3(side * 0.25, -0.19, 1.18)
        );
        headGroup.add(new THREE.Mesh(new THREE.TubeGeometry(sCurve, 10, 0.018, 6, false), smileMat));
      });
    } else {
      // A) GERÇEK DERİN KOYU BORDO 3D AĞIZ BOŞLUĞU (Genişletilmiş ağız — köşe azı dişleri dahil 100% açıkta!)
      const cavityBowlMat = new THREE.MeshStandardMaterial({
        map: createOralCavityTexture(),
        bumpMap: mucosaBump,
        bumpScale: 0.004,
        color: 0x6e142f,
        roughness: 0.62,
        side: THREE.BackSide,
      });
      const cavityDome = new THREE.Mesh(new THREE.SphereGeometry(1.0, 40, 30), cavityBowlMat);
      cavityDome.scale.set(0.79, 0.47, 0.76);
      cavityDome.position.set(0, -0.48, 0.88);
      headGroup.add(cavityDome);

      // Arka koyu boğaz derinlik kalkanı
      const backDepthMask = new THREE.Mesh(
        new THREE.CircleGeometry(0.70, 32),
        new THREE.MeshBasicMaterial({ color: 0x22030c })
      );
      backDepthMask.scale.set(1.12, 0.68, 1.0);
      backDepthMask.position.set(0, -0.48, 0.24);
      headGroup.add(backDepthMask);

      // B) Gerçekçi 3D Üst Damak Kubbesi + Anatomik Damak Kıvrımları (Palatal Rugae!)
      const palateMat = new THREE.MeshPhysicalMaterial({
        color: 0x781e39,
        bumpMap: mucosaBump,
        bumpScale: 0.003,
        roughness: 0.38,
        clearcoat: 0.42,
      });
      const palate = new THREE.Mesh(new THREE.SphereGeometry(0.58, 28, 18, 0, Math.PI * 2, 0, Math.PI * 0.5), palateMat);
      palate.scale.set(1.16, 0.25, 0.84);
      palate.position.set(0, -0.14, 0.50);
      headGroup.add(palate);

      for (let r = 0; r < 3; r++) {
        const ruga = new THREE.Mesh(new THREE.TorusGeometry(0.30 - r * 0.05, 0.014, 8, 22, Math.PI), palateMat);
        ruga.rotation.x = Math.PI * 0.5;
        ruga.position.set(0, -0.19, 0.48 - r * 0.08);
        headGroup.add(ruga);
      }

      // C) Gerçekçi Koyu Boğaz Boşluğu + Doğal Koyu Bordo Bademcik Kemeri + Hareketli Islak 3D Küçük Dil (Uvula)!
      const throatDark = new THREE.Mesh(
        new THREE.CircleGeometry(0.24, 28),
        new THREE.MeshBasicMaterial({ color: 0x120105 })
      );
      throatDark.scale.set(1.24, 0.96, 1.0);
      throatDark.position.set(0, -0.48, 0.29);
      headGroup.add(throatDark);

      const archMat = new THREE.MeshPhysicalMaterial({ color: 0x4f0d22, roughness: 0.40, clearcoat: 0.40 });
      const throatArch = new THREE.Mesh(new THREE.TorusGeometry(0.27, 0.048, 14, 28, Math.PI), archMat);
      throatArch.position.set(0, -0.48, 0.33);
      headGroup.add(throatArch);

      uvulaMesh = new THREE.Mesh(
        new THREE.SphereGeometry(0.060, 18, 14),
        new THREE.MeshPhysicalMaterial({ color: 0x8f2946, roughness: 0.30, clearcoat: 0.55 })
      );
      uvulaMesh.scale.set(0.82, 1.52, 0.68);
      uvulaMesh.position.set(0, -0.35, 0.39);
      headGroup.add(uvulaMesh);

      // D) Geniş Ağızlı Doğal Koyu-Pastel 3D Dudak Kenarı (Köşe azı dişlerini ASLA örtmez!)
      const lipMat = new THREE.MeshPhysicalMaterial({
        color: 0x8c354c,
        bumpMap: mucosaBump,
        bumpScale: 0.002,
        roughness: 0.52,
        clearcoat: 0.22,
      });
      const outerLip = new THREE.Mesh(createCurvedLipRimGeometry(0.77, 0.45, 0.068), lipMat);
      outerLip.position.set(0, -0.48, 0.93);
      headGroup.add(outerLip);

      // E) Üst Pembe Diş Eti Kemeri (Geniş & önden tam görünen!)
      upperJawGroup.position.set(0, -0.14, 0.52);
      const upperGum = new THREE.Mesh(new THREE.TorusGeometry(0.56, 0.078, 20, 38, Math.PI), pinkGumMat);
      upperGum.rotation.x = Math.PI * 0.5;
      upperGum.scale.set(1.06, 0.48, 1.0);
      upperGum.receiveShadow = true;
      upperJawGroup.add(upperGum);

      // F) Alt Çene & Alt Diş Eti Kemeri + Pütürlü Islak 3D Pembe Dil!
      const chinMesh = new THREE.Mesh(new THREE.SphereGeometry(0.56, 24, 18), lightFurMat);
      chinMesh.scale.set(1.02, 0.28, 0.72);
      chinMesh.position.set(0, -0.50, 0.34);
      lowerJawPivot.add(chinMesh);

      const lowerGum = new THREE.Mesh(new THREE.TorusGeometry(0.54, 0.076, 20, 38, Math.PI), pinkGumMat);
      lowerGum.rotation.x = Math.PI * 0.5;
      lowerGum.position.set(0, -0.12, 0.36);
      lowerGum.scale.set(1.04, 0.48, 1.0);
      lowerGum.receiveShadow = true;
      lowerJawPivot.add(lowerGum);

      tongueMesh = new THREE.Mesh(
        createGroovedTongueGeometry(),
        new THREE.MeshPhysicalMaterial({
          color: 0xf28ba8,
          bumpMap: mucosaBump,
          bumpScale: 0.0045,
          roughness: 0.24,
          clearcoat: 0.75,
          clearcoatRoughness: 0.25,
        })
      );
      tongueMesh.scale.set(0.84, 0.66, 0.78);
      tongueMesh.position.set(0, -0.15, 0.30);
      tongueMesh.rotation.x = -0.28;
      tongueMesh.receiveShadow = true;
      lowerJawPivot.add(tongueMesh);

      // G) 12–16 ADET KESKİN AYRILMIŞ ANATOMİK 3D DİŞ — KÖŞE AZILAR DAHİL HER DİŞTE MACUN, KÖPÜK, TARTAR %100 GÖRÜNÜR!
      if (teethData.length > 0) {
        const enamelTex = createToothEnamelTextures();
        const pasteSwirlGeo = createToothpasteSwirlGeometry();
        const geoUI = create3DToothGeometry('incisor', true);
        const geoUC = create3DToothGeometry('canine', true);
        const geoUM = create3DToothGeometry('molar', true);
        const geoLI = create3DToothGeometry('incisor', false);
        const geoLC = create3DToothGeometry('canine', false);
        const geoLM = create3DToothGeometry('molar', false);
        // Her dişin arasında temiz koyu boşluk kalır — tüm dişler tek tek net seçilir!
        const toothFitScale = Math.min(0.90, 5.5 / Math.max(6, teethPerRow));

        teethData.forEach((td, i) => {
          const isUpper = td.isUpper;
          const slot = td.archSlot;
          const t = teethPerRow <= 1 ? 0.5 : slot / (teethPerRow - 1);
          const angle = (t - 0.5) * 1.24;
          const radiusX = isUpper ? 0.83 : 0.79;
          const radiusZ = isUpper ? 0.19 : 0.18;
          const tx = Math.sin(angle) * radiusX;
          const tz = Math.cos(angle) * radiusZ + (isUpper ? 0.10 : 0.36);
          const ty = isUpper ? -0.105 : -0.005;

          const isMolar = slot === 0 || slot === teethPerRow - 1;
          const isCanine = teethPerRow >= 6 && (slot === 1 || slot === teethPerRow - 2);
          const geo = isUpper
            ? (isCanine ? geoUC : isMolar ? geoUM : geoUI)
            : (isCanine ? geoLC : isMolar ? geoLM : geoLI);

          // Köşe azılar daha kalın (z=0.132) olduğu için tüm yüzey öğeleri azıların TAM ÖNÜNE yerleştirilir!
          const zOff = isMolar ? 0.044 : 0.0;

          const toothMat = new THREE.MeshPhysicalMaterial({
            map: enamelTex.map,
            bumpMap: enamelTex.bumpMap,
            bumpScale: 0.0022,
            color: 0xece2c6,
            roughness: 0.42,
            clearcoat: 0.48,
            clearcoatRoughness: 0.22,
          });

          const toothGroup = new THREE.Group();
          toothGroup.position.set(tx, ty, tz);
          toothGroup.rotation.y = angle * 0.36;
          toothGroup.scale.setScalar(toothFitScale);

          const enamelMesh = new THREE.Mesh(geo, toothMat);
          enamelMesh.castShadow = true;
          enamelMesh.receiveShadow = true;
          enamelMesh.userData = { toothIndex: i };
          toothGroup.add(enamelMesh);

          // Her dişin kökünü gerçekçi saran 3D diş eti yakası (kızarmış iltihaplı diş etinde kırmızı şiş görünür!)
          const gumDir = isUpper ? 1 : -1;
          const collarMat = pinkGumMat.clone();
          const collar = new THREE.Mesh(
            new THREE.TorusGeometry(isMolar ? 0.098 : 0.084, 0.026, 10, 20),
            collarMat
          );
          collar.rotation.x = Math.PI * 0.5;
          collar.scale.set(1.06, 0.84, 1.0);
          collar.position.set(0, gumDir * 0.105, 0);
          toothGroup.add(collar);

          // Diş çekilince açılan koyu pembe 3D boş diş yuvası (yeni implant takılana kadar görünür!)
          const socketRing = new THREE.Mesh(
            new THREE.CircleGeometry(0.074, 18),
            new THREE.MeshBasicMaterial({ color: 0x450b1d, side: THREE.DoubleSide })
          );
          socketRing.position.set(0, gumDir * 0.075, 0.055 + zOff);
          socketRing.visible = false;
          toothGroup.add(socketRing);

          // Kırık diş ucu göstergesi (kırık uçlu koyu zikzak parça — onarım jeliyle kaybolur!)
          const brokenCap = new THREE.Mesh(
            new THREE.DodecahedronGeometry(0.052, 0),
            new THREE.MeshStandardMaterial({ color: 0x5c4632, roughness: 0.92 })
          );
          brokenCap.scale.set(1.35, 0.55, 0.65);
          brokenCap.position.set(0.015, -gumDir * 0.068, 0.075 + zOff);
          brokenCap.visible = false;
          toothGroup.add(brokenCap);

          // Röntgen tarayıcıyla parlayan 3D diş kökü + kırmızı hasta uyarı feneri!
          const xrayRootGroup = new THREE.Group();
          const rootMesh = new THREE.Mesh(
            new THREE.ConeGeometry(0.042, 0.18, 12),
            new THREE.MeshBasicMaterial({ color: 0x00f0ff, transparent: true, opacity: 0.72, wireframe: true })
          );
          rootMesh.position.set(0, gumDir * 0.14, 0.02);
          if (!isUpper) rootMesh.rotation.z = Math.PI;
          const xrayBeacon = new THREE.Mesh(
            new THREE.SphereGeometry(0.056, 14, 12),
            new THREE.MeshBasicMaterial({ color: 0xff2e55, transparent: true, opacity: 0.90 })
          );
          xrayBeacon.position.set(0, 0.01, 0.10 + zOff);
          xrayRootGroup.add(rootMesh, xrayBeacon);
          xrayRootGroup.visible = false;
          toothGroup.add(xrayRootGroup);

          // Ağız kokusu komik yeşil duman bulutu (ferahlık spreyiyle eriyip gider!)
          const breathCloud = new THREE.Group();
          const breathMat = new THREE.MeshBasicMaterial({ color: 0x7bed48, transparent: true, opacity: 0.56 });
          for (let bc = 0; bc < 3; bc++) {
            const puff = new THREE.Mesh(new THREE.SphereGeometry(0.055 + bc * 0.012, 12, 10), breathMat);
            puff.position.set((bc - 1) * 0.055, (bc % 2) * 0.03, 0.15 + zOff + bc * 0.02);
            breathCloud.add(puff);
          }
          breathCloud.visible = false;
          toothGroup.add(breathCloud);

          // Diş yüzeyinde belirgin koyu yeşilimsi-kahve plak lekesi (fırçaladıkça gözle görülür şekilde küçülüp silinir!)
          const plaqueFilmMat = new THREE.MeshStandardMaterial({
            color: 0x998c2e,
            roughness: 0.90,
            transparent: true,
            opacity: 0.62,
          });
          const plaqueFilm = new THREE.Mesh(new THREE.SphereGeometry(0.088, 16, 12), plaqueFilmMat);
          plaqueFilm.scale.set(0.92, 0.78, 0.24);
          plaqueFilm.position.set(0, gumDir * 0.015, 0.082 + zOff);
          toothGroup.add(plaqueFilm);

          // YÜKSEK KONTRASTLI KOYU KAHVE/SİYAH 3D TARTAR KABUKLARI & LEKE BENELERİ!
          const tartarGroup = new THREE.Group();
          const tartarChunks = [];
          const darkTartarMat = new THREE.MeshStandardMaterial({ color: 0x422209, roughness: 0.95 });
          const stainSpotMat = new THREE.MeshStandardMaterial({ color: 0x613610, roughness: 0.92 });
          const chunkConfigs = [
            { x: -0.050, y: gumDir * 0.062, z: 0.084 + zOff, r: 0.032, mat: darkTartarMat },
            { x: -0.018, y: gumDir * 0.068, z: 0.090 + zOff, r: 0.038, mat: darkTartarMat },
            { x:  0.018, y: gumDir * 0.066, z: 0.090 + zOff, r: 0.036, mat: darkTartarMat },
            { x:  0.050, y: gumDir * 0.060, z: 0.084 + zOff, r: 0.032, mat: darkTartarMat },
            { x: -0.026, y: gumDir * 0.010, z: 0.094 + zOff, r: 0.028, mat: stainSpotMat },
            { x:  0.024, y: -gumDir * 0.018, z: 0.092 + zOff, r: 0.025, mat: stainSpotMat },
          ];
          chunkConfigs.forEach((cfg) => {
            const patch = new THREE.Mesh(new THREE.DodecahedronGeometry(cfg.r, 1), cfg.mat);
            patch.position.set(cfg.x, cfg.y, cfg.z);
            patch.scale.set(1.22, 0.72, 0.34);
            tartarGroup.add(patch);
            tartarChunks.push(patch);
          });
          toothGroup.add(tartarGroup);

          // Çok katmanlı 3D koyu çürük oyuğu
          const cavityGroup = new THREE.Group();
          cavityGroup.position.set(0, -gumDir * 0.005, 0.086 + zOff);
          const rimMat = new THREE.MeshStandardMaterial({ color: 0x542e18, roughness: 0.94 });
          const rim = new THREE.Mesh(new THREE.TorusGeometry(0.050, 0.015, 10, 18), rimMat);
          const pitMat = new THREE.MeshStandardMaterial({ color: 0x160702, roughness: 0.98 });
          const pit = new THREE.Mesh(new THREE.SphereGeometry(0.048, 14, 12), pitMat);
          pit.scale.set(1, 1, 0.42);
          cavityGroup.add(rim, pit);
          toothGroup.add(cavityGroup);

          // Kademeli büyüyen 3D Parlak Renkli Dolgu
          const fillingMat = new THREE.MeshPhysicalMaterial({ color: 0xe86e96, roughness: 0.22, clearcoat: 0.95 });
          const fillingMesh = new THREE.Mesh(new THREE.SphereGeometry(0.062, 16, 14), fillingMat);
          fillingMesh.scale.set(1.06, 0.96, 0.48);
          fillingMesh.position.set(0, -gumDir * 0.005, 0.090 + zOff);
          fillingMesh.visible = false;
          toothGroup.add(fillingMesh);

          const uvRing = new THREE.Mesh(
            new THREE.TorusGeometry(0.076, 0.013, 8, 22),
            new THREE.MeshBasicMaterial({ color: 0x26f0ff })
          );
          uvRing.position.set(0, 0, 0.110 + zOff);
          uvRing.visible = false;
          toothGroup.add(uvRing);

          const targetHalo = new THREE.Mesh(
            new THREE.TorusGeometry(0.102, 0.015, 8, 24),
            new THREE.MeshBasicMaterial({ color: 0x1ee6ff, transparent: true, opacity: 0.92 })
          );
          targetHalo.position.set(0, 0, 0.120 + zOff);
          targetHalo.visible = false;
          toothGroup.add(targetHalo);

          const debrisHolder = new THREE.Group();
          debrisHolder.position.set(0, -gumDir * 0.012, 0.118 + zOff);
          if (td.debris && td.debris !== 'none') {
            const dMesh = createDebrisMesh(td.debris);
            dMesh.scale.setScalar(1.22);
            debrisHolder.add(dMesh);
          }
          toothGroup.add(debrisHolder);

          const germsGroup = new THREE.Group();
          const germMeshes = [];
          for (let g = 0; g < (td.germCount || 0); g++) {
            const gm = createGermMesh(g % 2 === 0 ? 0x5cb85c : 0x8d7ae6);
            gm.position.set((g - 0.5) * 0.058, 0, 0.135 + zOff);
            germsGroup.add(gm);
            germMeshes.push(gm);
          }
          toothGroup.add(germsGroup);

          // KÖŞE AZILAR DAHİL HER DİŞİN TAM KRON ORTASINDA PARLAYAN DALGALI 3D DİŞ MACUNU ŞERİDİ!
          const pasteMat = new THREE.MeshPhysicalMaterial({
            color: 0x4ce0b3,
            emissive: 0x124234,
            roughness: 0.14,
            clearcoat: 1.0,
          });
          const pasteMesh = new THREE.Mesh(pasteSwirlGeo, pasteMat);
          pasteMesh.position.set(0, -gumDir * 0.024, 0.118 + zOff);
          pasteMesh.visible = false;
          toothGroup.add(pasteMesh);

          // Köpük grubu üst VE alt dişlerin TAM KRON ORTASINA kilitlenir (asla damağa kaymaz, sağa sola taşmaz!)
          const foamGroup = new THREE.Group();
          foamGroup.position.set(0, -gumDir * 0.028, 0.106 + zOff);
          const foamMat = new THREE.MeshPhysicalMaterial({
            color: 0xffffff,
            roughness: 0.06,
            clearcoat: 1.0,
            transparent: true,
            opacity: 0.84,
          });
          const foamOffsets = [
            [ 0.000,  0.000, 0.018, 0.044],
            [-0.034,  0.022, 0.010, 0.035],
            [ 0.034,  0.022, 0.010, 0.035],
            [-0.032, -0.022, 0.010, 0.034],
            [ 0.032, -0.022, 0.010, 0.034],
            [ 0.000,  0.032, 0.012, 0.032],
          ];
          foamOffsets.forEach(([fx, fy, fz, fr]) => {
            const bubble = new THREE.Mesh(new THREE.SphereGeometry(fr, 16, 12), foamMat);
            bubble.position.set(fx, fy, fz);
            foamGroup.add(bubble);
          });
          foamGroup.visible = false;
          toothGroup.add(foamGroup);

          const bracketHolder = new THREE.Group();
          bracketHolder.position.set(0, 0, 0.108 + zOff);
          toothGroup.add(bracketHolder);

          const stickerHolder = new THREE.Group();
          stickerHolder.position.set(0.032, -gumDir * 0.025, 0.116 + zOff);
          toothGroup.add(stickerHolder);

          const orderRing = new THREE.Mesh(
            new THREE.TorusGeometry(0.082, 0.015, 8, 22),
            new THREE.MeshBasicMaterial({ color: 0xff2e78 })
          );
          orderRing.position.set(0, 0, 0.122 + zOff);
          orderRing.visible = false;
          toothGroup.add(orderRing);

          // %100 temizlenen dişin üzerinden geçen çapraz ışık parlaması (Shine Sweep!)
          const shineMat = new THREE.MeshBasicMaterial({
            color: 0xffffff,
            transparent: true,
            opacity: 0.0,
            side: THREE.DoubleSide,
            depthWrite: false,
          });
          const shineMesh = new THREE.Mesh(new THREE.PlaneGeometry(0.045, 0.26), shineMat);
          shineMesh.rotation.z = -0.58;
          shineMesh.position.set(-0.10, 0, 0.128 + zOff);
          shineMesh.visible = false;
          toothGroup.add(shineMesh);

          // Sallanan diş çekiminde sağa-sola salladıkça dolan dairesel gevşeme halkası!
          const loosenRingMat = new THREE.MeshBasicMaterial({
            color: 0xffd32a,
            transparent: true,
            opacity: 0.92,
            side: THREE.DoubleSide,
          });
          const loosenRing = new THREE.Mesh(new THREE.RingGeometry(0.095, 0.122, 24, 1, 0, 0.01), loosenRingMat);
          loosenRing.position.set(0, 0, 0.126 + zOff);
          loosenRing.visible = false;
          toothGroup.add(loosenRing);

          if (isUpper) upperJawGroup.add(toothGroup);
          else lowerJawPivot.add(toothGroup);

          toothObjects.push({
            index: i,
            data: td,
            baseScale: toothFitScale,
            basePos: toothGroup.position.clone(),
            baseRotY: toothGroup.rotation.y,
            curCrooked: td.crookedAngle || 0,
            popT: 0,
            zOff,
            group: toothGroup,
            enamelMesh,
            toothMat,
            collar,
            collarMat,
            socketRing,
            brokenCap,
            xrayRootGroup,
            xrayBeacon,
            breathCloud,
            breathMat,
            plaqueFilm,
            plaqueFilmMat,
            tartarGroup,
            tartarChunks,
            cavityGroup,
            cavityRimMat: rimMat,
            cavityPitMat: pitMat,
            fillingMesh,
            fillingMat,
            uvRing,
            targetHalo,
            debrisHolder,
            germsGroup,
            germMeshes,
            pasteMesh,
            pasteMat,
            foamGroup,
            foamMat,
            bracketHolder,
            stickerHolder,
            orderRing,
            shineMesh,
            shineMat,
            shineT: 0,
            loosenRing,
            loosenRingMat,
            implantPopT: 0,
          });
        });
      }
    }

    return {
      root,
      headGroup,
      torsoGroup,
      tailPivot,
      uvulaMesh,
      ears,
      eyes,
      eyelids,
      happyEyeArcs,
      upperJawGroup,
      lowerJawPivot,
      tongueMesh,
      toothObjects,
      upperWireGroup,
      lowerWireGroup,
      accessorySlot,
      cat,
    };
  }

  return { buildCat3D, createDebrisMesh, createBracketMesh, createStickerMesh, buildAccessoryMesh };
})();
