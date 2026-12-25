// Neva'nın Diş Kliniği — Standalone iOS "Ana Ekrana Ekle" (PWA) & Web Native Kabuğu
// ENA Oyun Geliştirme — Flutter köprüsü yoksa (Safari/Chrome) tüm mağaza, leveller, ebeveyn kilidi,
// yerel kayıt ve HUD deneyimini %100 yerli hızda sağlar.
(function () {
  if (window.FlutterBridge) return; // Native iOS/Android Flutter uygulamasındayken devreye girmez

  const STORAGE_KEY = 'neva_dis_klinigi_pwa_v1';

  const CATS = [
    { id: 'cat_boncuk', name: 'Tom', breed: 'Gri Tom Kedi', bio: 'Konuşkan, neşeli ve kocaman yeşil gözlü Gri Tom!', pattern: 'stripedGray', furPrimary: '#7c8794', furSecondary: '#47515e', earInner: '#f5a9b8', leftEyeColor: '#2ecc71', rightEyeColor: '#2ecc71', noseColor: '#4d4652', hasCrown: false, hasBow: false, unlockLevel: 1, coinPrice: 0, gemPrice: 0, priceLabel: 'Açık' },
    { id: 'cat_pamuk', name: 'Garfield', breed: 'Turuncu Garfield', bio: 'Lazanyayı çok sever ama sonra fırçalamayı unutur!', pattern: 'tabby', furPrimary: '#ff8c24', furSecondary: '#3e200c', earInner: '#ffa5b8', leftEyeColor: '#f5b700', rightEyeColor: '#f5b700', noseColor: '#ff7a96', hasCrown: false, hasBow: false, unlockLevel: 1, coinPrice: 0, gemPrice: 0, priceLabel: 'Açık' },
    { id: 'cat_kartopu', name: 'Kar Topu', breed: 'Van Kedisi', bio: 'Bir gözü masmavi, bir gözü kehribar!', pattern: 'solidWhite', furPrimary: '#fdfefe', furSecondary: '#b8c6d4', earInner: '#ffb6c1', leftEyeColor: '#0984e3', rightEyeColor: '#f39c12', noseColor: '#ff85a2', hasCrown: false, hasBow: false, unlockLevel: 0, coinPrice: 350, gemPrice: 0, priceLabel: '350 Altın' },
    { id: 'cat_moka', name: 'Moka', breed: 'Siyam Kedisi', bio: 'Zarif, sakin ve yıldızlı diş tellerinin hayranı!', pattern: 'siamese', furPrimary: '#f5e6ca', furSecondary: '#6f4e37', earInner: '#d9a79c', leftEyeColor: '#3498db', rightEyeColor: '#3498db', noseColor: '#4a3222', hasCrown: false, hasBow: false, unlockLevel: 0, coinPrice: 550, gemPrice: 0, priceLabel: '550 Altın' },
    { id: 'cat_prenses', name: 'Prenses Pati', breed: 'İran Kedisi', bio: 'Pembe fiyonklu, pofuduk tüylü ve elmas sticker tutkunu!', pattern: 'fluffyPersian', furPrimary: '#ffdce5', furSecondary: '#ff9eb8', earInner: '#ff6b9d', leftEyeColor: '#9b59b6', rightEyeColor: '#9b59b6', noseColor: '#ff4d79', hasCrown: false, hasBow: true, unlockLevel: 0, coinPrice: 0, gemPrice: 12, realPriceLabel: '₺39,99', priceLabel: '12 Elmas' },
    { id: 'cat_kral', name: 'Kral Miyav', breed: 'Altın Kral Kedi', bio: 'Altın tacı ve kraliyet gülüşüyle kliniğin yıldızı!', pattern: 'royalGold', furPrimary: '#ffd86f', furSecondary: '#e09f1f', earInner: '#ff9f9f', leftEyeColor: '#1abc9c', rightEyeColor: '#1abc9c', noseColor: '#e84393', hasCrown: true, hasBow: false, unlockLevel: 0, coinPrice: 0, gemPrice: 25, realPriceLabel: '₺49,99', priceLabel: '25 Elmas' },
    { id: 'cat_unicat', name: 'Unicat', breed: 'Sihirli Unicorn Kedi', bio: 'Altın tek boynuzu ve gökkuşağı yelesiyle büyülü misafir!', pattern: 'unicat', furPrimary: '#f3d9ff', furSecondary: '#ff85c0', earInner: '#ffb8e0', leftEyeColor: '#9b59b6', rightEyeColor: '#00d2d3', noseColor: '#ff6b9d', hasCrown: false, hasBow: false, unlockLevel: 0, coinPrice: 0, gemPrice: 20, realPriceLabel: '₺49,99', priceLabel: '20 Elmas' },
    { id: 'cat_panda', name: 'Minik Panda', breed: 'Bambu Pandası', bio: 'Tatlı bambular yedi, pofuduk kulaklarıyla seni bekliyor!', pattern: 'panda', furPrimary: '#faf9f6', furSecondary: '#23272e', earInner: '#3a3f4b', leftEyeColor: '#2d3436', rightEyeColor: '#2d3436', noseColor: '#23272e', hasCrown: false, hasBow: false, unlockLevel: 0, coinPrice: 650, gemPrice: 0, realPriceLabel: '₺49,99', priceLabel: '650 Altın' },
    { id: 'cat_lion', name: 'Aslan Kral', breed: 'Yavru Altın Aslan', bio: 'Kocaman yelesi ve cesur gülümsemesiyle muayeneye hazır!', pattern: 'lion', furPrimary: '#f6b93b', furSecondary: '#b3541e', earInner: '#ffc078', leftEyeColor: '#e67e22', rightEyeColor: '#e67e22', noseColor: '#7b341e', hasCrown: false, hasBow: false, unlockLevel: 0, coinPrice: 0, gemPrice: 24, realPriceLabel: '₺59,99', priceLabel: '24 Elmas' },
    { id: 'cat_robot', name: 'Robot Miyav', breed: 'Uzay Robotu', bio: 'Işıklı anteni ve neon gözleriyle gelecekten gelen dost!', pattern: 'robot', furPrimary: '#b8d4e8', furSecondary: '#4a6fa5', earInner: '#00e5ff', leftEyeColor: '#00e5ff', rightEyeColor: '#00e5ff', noseColor: '#2c3e50', hasCrown: false, hasBow: false, unlockLevel: 0, coinPrice: 0, gemPrice: 28, realPriceLabel: '₺59,99', priceLabel: '28 Elmas' },
  ];

  const LEVELS = [
    { levelNumber: 1, title: 'İlk Muayene', catId: 'cat_boncuk', teethPerRow: 6, debrisCount: 3, plaqueCount: 4, cavityCount: 2, bracketCount: 4, enableXray: false, enableUvLight: false, enableGerms: false, germSpeed: 1.0, plaqueToughness: 1.0, targetSeconds: 95, rewardCoins: 120, rewardGems: 2 },
    { levelNumber: 2, title: 'Lazanya Günü', catId: 'cat_pamuk', teethPerRow: 6, debrisCount: 4, plaqueCount: 5, cavityCount: 3, bracketCount: 5, enableXray: false, enableUvLight: false, enableGerms: true, germSpeed: 1.0, plaqueToughness: 1.1, targetSeconds: 105, rewardCoins: 150, rewardGems: 2 },
    { levelNumber: 3, title: 'Gizli Röntgen', catId: 'cat_kartopu', teethPerRow: 6, debrisCount: 4, plaqueCount: 6, cavityCount: 3, bracketCount: 6, enableXray: true, enableUvLight: false, enableGerms: true, germSpeed: 1.1, plaqueToughness: 1.2, targetSeconds: 115, rewardCoins: 180, rewardGems: 3 },
    { levelNumber: 4, title: 'UV Işık Zamanı', catId: 'cat_moka', teethPerRow: 6, debrisCount: 5, plaqueCount: 6, cavityCount: 4, bracketCount: 6, enableXray: true, enableUvLight: true, enableGerms: true, germSpeed: 1.2, plaqueToughness: 1.3, targetSeconds: 125, rewardCoins: 210, rewardGems: 3 },
    { levelNumber: 5, title: 'Prenses Gülüşü', catId: 'cat_prenses', teethPerRow: 7, debrisCount: 5, plaqueCount: 7, cavityCount: 4, bracketCount: 7, enableXray: true, enableUvLight: true, enableGerms: true, germSpeed: 1.3, plaqueToughness: 1.4, targetSeconds: 135, rewardCoins: 240, rewardGems: 4 },
    { levelNumber: 6, title: 'Kraliyet Bakımı', catId: 'cat_kral', teethPerRow: 7, debrisCount: 6, plaqueCount: 8, cavityCount: 4, bracketCount: 8, enableXray: true, enableUvLight: true, enableGerms: true, germSpeed: 1.4, plaqueToughness: 1.5, targetSeconds: 145, rewardCoins: 280, rewardGems: 4 },
    { levelNumber: 7, title: 'Unicorn Sihri', catId: 'cat_unicat', teethPerRow: 7, debrisCount: 6, plaqueCount: 9, cavityCount: 5, bracketCount: 8, enableXray: true, enableUvLight: true, enableGerms: true, germSpeed: 1.5, plaqueToughness: 1.6, targetSeconds: 155, rewardCoins: 320, rewardGems: 5 },
    { levelNumber: 8, title: 'Bambu Tartarı', catId: 'cat_panda', teethPerRow: 8, debrisCount: 7, plaqueCount: 10, cavityCount: 5, bracketCount: 10, enableXray: true, enableUvLight: true, enableGerms: true, germSpeed: 1.6, plaqueToughness: 1.7, targetSeconds: 165, rewardCoins: 360, rewardGems: 5 },
    { levelNumber: 9, title: 'Aslan Kükremesi', catId: 'cat_lion', teethPerRow: 8, debrisCount: 7, plaqueCount: 11, cavityCount: 6, bracketCount: 10, enableXray: true, enableUvLight: true, enableGerms: true, germSpeed: 1.7, plaqueToughness: 1.85, targetSeconds: 175, rewardCoins: 420, rewardGems: 6 },
    { levelNumber: 10, title: 'Usta Dişçi Finali', catId: 'cat_robot', teethPerRow: 8, debrisCount: 8, plaqueCount: 12, cavityCount: 6, bracketCount: 12, enableXray: true, enableUvLight: true, enableGerms: true, germSpeed: 1.85, plaqueToughness: 2.0, targetSeconds: 190, rewardCoins: 500, rewardGems: 10 },
  ];

  const SHOP_ITEMS = [
    { id: 'bundle_vip_all', cat: 'bundles', title: 'Hepsi Açık Aile Mega Paketi (VIP)', desc: 'TÜM 10 karakter, TÜM temalar, aksesuarlar, özel aletler & reklamsız!', badge: 'EN POPÜLER', currency: 'real', priceLabel: '₺149,99', grantsVip: true, bonusCoins: 5000, bonusGems: 100, icon: '👑' },
    { id: 'bundle_star_friends', cat: 'bundles', title: 'Süper Dostlar Paketi', desc: 'Unicat + Minik Panda + Aslan Kral + Robot Miyav + 1.200 Altın!', badge: '4 YENİ HASTA', currency: 'real', priceLabel: '₺99,99', grants: ['cat_unicat','cat_panda','cat_lion','cat_robot'], bonusCoins: 1200, bonusGems: 15, icon: '🦄' },
    { id: 'theme_classic', cat: 'themes', title: 'Klasik Pastel Fayans Kliniği', desc: 'Ferah koyu-pastel seramik fayans ve sıcak bekleme salonu.', badge: 'ÜCRETSİZ', currency: 'coins', price: 0, slot: 'theme', icon: '🏥' },
    { id: 'theme_unicorn', cat: 'themes', title: 'Unicorn & Gökkuşağı Kliniği', desc: 'Pembe-lila fayanslar ve gökkuşağı kemeri!', badge: 'ODA TEMASI', currency: 'real', priceLabel: '₺39,99', slot: 'theme', icon: '🌈' },
    { id: 'theme_space', cat: 'themes', title: 'Uzay & Gezegen Kliniği', desc: 'Yıldızlı galaksi duvarları, neon fayans ve Satürn gezegeni!', badge: 'UZAY ODASI', currency: 'real', priceLabel: '₺49,99', slot: 'theme', icon: '🚀' },
    { id: 'theme_castle', cat: 'themes', title: 'Prenses Şatosu Kliniği', desc: 'Altın sütunlar, kraliyet fayansları ve kadife koltuk!', badge: 'KRALİYET', currency: 'real', priceLabel: '₺59,99', slot: 'theme', icon: '🏰' },
    { id: 'acc_sunglasses', cat: 'themes', title: 'Yıldız Güneş Gözlüğü', desc: 'Kedine havalı güneş gözlüğü tak!', badge: 'AKSESUAR', currency: 'coins', price: 250, slot: 'accessory', icon: '🕶️' },
    { id: 'acc_tiara', cat: 'themes', title: 'Elmas Prenses Tacı', desc: 'Parıltılı pembe elmas taşlı kraliyet tacı!', badge: 'AKSESUAR', currency: 'coins', price: 350, slot: 'accessory', icon: '👑' },
    { id: 'acc_butterfly', cat: 'themes', title: 'Canlı Kelebek Toka', desc: 'Kedi kulağında parlayan büyülü kelebek!', badge: 'AKSESUAR', currency: 'gems', price: 12, slot: 'accessory', icon: '🦋' },
    { id: 'acc_cape', cat: 'themes', title: 'Süper Kahraman Pelerini', desc: 'Kırmızı-altın süper kahraman pelerini!', badge: 'SÜPER STİL', currency: 'gems', price: 16, slot: 'accessory', icon: '🦸' },
    { id: 'tool_brush_bubble', cat: 'tools', title: 'Baloncuklu Şeker Fırçası', desc: 'Fırçalarken rengârenk sabun baloncukları ve yıldızlar saçar!', badge: 'BALONCUK', currency: 'real', priceLabel: '₺34,99', slot: 'brush', icon: '🫧' },
    { id: 'tool_sprayer_butterfly', cat: 'tools', title: 'Sihirli Kelebek Su Püskürtücü', desc: 'Gökkuşağı damlaları ve parıltılı kıvılcımlarla durulama!', badge: 'GÖKKUŞAĞI', currency: 'real', priceLabel: '₺34,99', slot: 'sprayer', icon: '🦋' },
    { id: 'tool_brush_gold', cat: 'tools', title: 'Altın Turbo Fırça', desc: 'Dişleri 2 kat hızlı köpürtür ve altın parıltı saçar!', badge: '2X HIZ', currency: 'coins', price: 350, slot: 'brush', icon: '🪥' },
    { id: 'paste_rainbow_pack', cat: 'fillings', title: '3 Renkli Simli Macun Seti', desc: 'Çilek, çikolata-nane ve gökkuşağı simli macunlar!', badge: '3 MACUN', currency: 'coins', price: 320, icon: '🌈' },
    { id: 'fill_rainbow', cat: 'fillings', title: 'Gökkuşağı Dolgu Seti', desc: 'Simli gökkuşağı rengi özel dolgu!', currency: 'coins', price: 300, icon: '🎨' },
    { id: 'fill_gold', cat: 'fillings', title: 'Kraliyet Altın Dolgu', desc: 'Işıl ışıl parlayan saf altın dolgu!', currency: 'coins', price: 420, icon: '⭐' },
    { id: 'brace_crystal_music', cat: 'braces', title: 'Müzikli Kristal Diş Teli', desc: 'Her brakette sihirli arp melodisi çalar!', badge: 'MÜZİKLİ ARP', currency: 'gems', price: 14, icon: '🎵' },
    { id: 'sticker_jewel_pack', cat: 'braces', title: 'Diş Mücevheri Koleksiyonu', desc: 'Elmas, kelebek, unicorn ve taç diş taşları!', badge: 'MÜCEVHER', currency: 'gems', price: 12, icon: '💎' },
    { id: 'coins_small', cat: 'coins', title: 'Pati Altını Kesesi', desc: '+800 Pati Altını + 5 Elmas', currency: 'real', priceLabel: '₺24,99', bonusCoins: 800, bonusGems: 5, icon: '🪙' },
    { id: 'coins_mega', cat: 'coins', title: 'Kral Miyav Mega Kasası', desc: '+10.000 Altın + 120 Elmas', badge: 'EN İYİ DEĞER', currency: 'real', priceLabel: '₺119,99', bonusCoins: 10000, bonusGems: 120, icon: '💰' },
  ];

  // Yerel kayıt durumu (localStorage)
  let state = {
    coins: 250,
    gems: 12,
    freeTrialTickets: 2,
    highestUnlockedLevel: 1,
    isVip: false,
    sfxEnabled: true,
    musicEnabled: true,
    lastDailyDate: null,
    levelStars: {},
    ownedIds: ['cat_boncuk', 'cat_pamuk', 'theme_classic', 'acc_bow_classic', 'acc_doctor_hat', 'fill_strawberry', 'fill_sky', 'fill_lemon', 'fill_mint', 'fill_lavender', 'brace_classic_pink', 'brace_classic_blue'],
    equippedThemeId: 'theme_classic',
    equippedAccessoryId: 'none',
    equippedBrushId: 'default',
    equippedSprayerId: 'default',
  };

  try {
    const saved = localStorage.getItem(STORAGE_KEY);
    if (saved) state = Object.assign(state, JSON.parse(saved));
  } catch (_) {}

  function saveState() {
    try { localStorage.setItem(STORAGE_KEY, JSON.stringify(state)); } catch (_) {}
  }

  function owns(id) { return state.isVip || state.ownedIds.includes(id); }
  function isCatUnlocked(cat) { return state.isVip || state.ownedIds.includes(cat.id) || cat.unlockLevel === 1; }
  function totalStars() { return Object.values(state.levelStars || {}).reduce((a, b) => a + b, 0); }

  let inClinic = false;
  let activeLevel = null;
  let activeCat = null;

  function buildTeethForLevel(level) {
    const total = level.teethPerRow * 2;
    const teeth = [];
    for (let i = 0; i < total; i++) {
      teeth.push({
        index: i,
        isUpper: i < level.teethPerRow,
        archSlot: i % level.teethPerRow,
        debris: 'none',
        plaqueLevel: 0,
        germCount: 0,
        hasHiddenCavity: false,
        xrayRevealed: false,
        hasCavity: false,
        decayCleanProgress: 0,
        uvCureProgress: 0,
        hasToothpaste: false,
        brushProgress: 0,
        foamLevel: 0,
        isRinsed: false,
        needsBracket: false,
        bracketOrder: 0,
        hasBracket: false,
      });
    }
    const debrisKinds = ['candyPiece', 'fishbone', 'spinach'];
    for (let k = 0; k < Math.min(level.debrisCount, total); k++) {
      const idx = (k * 3 + level.levelNumber) % total;
      teeth[idx].debris = debrisKinds[k % debrisKinds.length];
    }
    for (let k = 0; k < Math.min(level.plaqueCount, total); k++) {
      const idx = (k * 2 + 1) % total;
      teeth[idx].plaqueLevel = 0.85;
    }
    for (let k = 0; k < Math.min(level.cavityCount, total); k++) {
      const idx = (k * 4 + 2) % total;
      if (level.enableXray && k === 0) teeth[idx].hasHiddenCavity = true;
      else teeth[idx].hasCavity = true;
    }
    if (level.enableGerms) {
      for (let k = 0; k < Math.min(3, total); k++) teeth[(k * 5) % total].germCount = 2;
    }
    let order = 1;
    for (let k = 0; k < Math.min(level.bracketCount, total); k++) {
      teeth[k].needsBracket = true;
      teeth[k].bracketOrder = order++;
    }
    return teeth;
  }

  function sync3D() {
    if (!window.Pati3D) return;
    window.Pati3D.syncAppState({
      cats: CATS,
      unlockedCatIds: CATS.filter(isCatUnlocked).map((c) => c.id),
      unlockedFillings: ['fill_strawberry','fill_sky','fill_lemon','fill_mint','fill_lavender','fill_rainbow','fill_gold','fill_galaxy','fill_ice'].filter((id) => !['fill_rainbow','fill_gold','fill_galaxy','fill_ice'].includes(id) || owns(id)),
      unlockedBrackets: ['brace_classic_pink','brace_classic_blue','brace_star','brace_heart','brace_rainbow','brace_crown','brace_snowflake','brace_crystal_music'].filter((id) => ['brace_classic_pink','brace_classic_blue'].includes(id) || owns(id)),
      unlockedAccessoryIds: ['acc_bow_classic','acc_doctor_hat','acc_sunglasses','acc_tiara','acc_butterfly','acc_cape'].filter(owns),
      equippedThemeId: state.equippedThemeId,
      equippedAccessoryId: state.equippedAccessoryId,
      stickersUnlocked: owns('sticker_jewel_pack') || state.isVip,
      jewelPack: owns('sticker_jewel_pack'),
      rainbowPastePack: owns('paste_rainbow_pack'),
      crystalMusicBraces: owns('brace_crystal_music'),
      goldBrush: state.equippedBrushId === 'tool_brush_gold' && owns('tool_brush_gold'),
      rainbowBrush: state.equippedBrushId === 'tool_brush_rainbow' && owns('tool_brush_rainbow'),
      bubbleBrush: state.equippedBrushId === 'tool_brush_bubble' && owns('tool_brush_bubble'),
      butterflySprayer: state.equippedSprayerId === 'tool_sprayer_butterfly' && owns('tool_sprayer_butterfly'),
      brushSpeed: state.equippedBrushId === 'tool_brush_bubble' ? 2.0 : state.equippedBrushId === 'tool_brush_gold' ? 1.8 : 1.0,
      sprayerSpeed: state.equippedSprayerId === 'tool_sprayer_butterfly' ? 2.0 : 1.0,
      sfxEnabled: state.sfxEnabled,
      musicEnabled: state.musicEnabled,
    });
    renderHud();
  }

  function startClinic(level, cat) {
    activeLevel = level;
    activeCat = cat;
    inClinic = true;
    renderHud();
    window.Pati3D.startClinic({ cat, level, teeth: buildTeethForLevel(level) });
  }

  // ==================== PWA CSS + NATIVE HUD + SPLASH + MODALLAR ====================
  const style = document.createElement('style');
  style.textContent = `
    #pwa-hud { position:fixed; top:0; left:0; right:0; z-index:40; padding:calc(8px + env(safe-area-inset-top, 0px)) 10px 4px; pointer-events:none; font-family:-apple-system,BlinkMacSystemFont,sans-serif; }
    .pwa-row { display:flex; align-items:center; gap:6px; pointer-events:auto; }
    .pwa-btn { width:40px; height:40px; border-radius:50%; border:2.5px solid #fff; display:flex; align-items:center; justify-content:center; font-size:18px; color:#fff; box-shadow:0 4px 10px rgba(0,0,0,0.22); cursor:pointer; flex-shrink:0; }
    .pwa-pill { background:rgba(255,255,255,0.95); border-radius:18px; padding:5px 10px; font-weight:900; font-size:13px; color:#2d2a4a; display:flex; align-items:center; gap:5px; box-shadow:0 3px 10px rgba(0,0,0,0.14); border:2px solid #ffe08a; cursor:pointer; }
    .pwa-header { margin:6px auto 0; width:fit-content; background:rgba(255,255,255,0.94); border:2.5px solid #e06488; border-radius:22px; padding:5px 18px; text-align:center; box-shadow:0 6px 16px rgba(0,0,0,0.14); }
    .pwa-header h1 { margin:0; font-size:19px; font-weight:900; color:#e06488; letter-spacing:0.3px; }
    .pwa-header p { margin:1px 0 0; font-size:11px; font-weight:800; color:#4e7a85; }
    #ena-badge { position:fixed; right:10px; bottom:calc(6px + env(safe-area-inset-bottom, 0px)); z-index:45; background:rgba(22,20,38,0.78); color:#fff; border-radius:18px; padding:4px 11px 4px 6px; display:flex; align-items:center; gap:6px; font-size:11px; font-weight:800; border:1px solid rgba(255,255,255,0.25); pointer-events:none; font-family:-apple-system,sans-serif; }
    #ena-badge .dot { width:20px; height:20px; border-radius:50%; background:linear-gradient(135deg,#ff6b9d,#8c52ff); display:flex; align-items:center; justify-content:center; font-size:11px; font-weight:900; }
    #ena-splash { position:fixed; inset:0; z-index:999; background:radial-gradient(circle at 50% 40%, #2a2448, #141126); display:flex; flex-direction:column; align-items:center; justify-content:center; color:#fff; font-family:-apple-system,sans-serif; transition:opacity 0.6s ease; }
    #ena-splash .logo { width:92px; height:92px; border-radius:28px; background:linear-gradient(135deg,#ff6b9d,#a55eea,#45aaf2); display:flex; align-items:center; justify-content:center; font-size:46px; box-shadow:0 12px 34px rgba(255,107,157,0.45); animation:enaPop 0.9s cubic-bezier(0.22,1.4,0.36,1); }
    @keyframes enaPop { from { transform:scale(0.4); opacity:0; } to { transform:scale(1); opacity:1; } }
    #pwa-modal-bg { position:fixed; inset:0; z-index:80; background:rgba(15,15,32,0.62); display:none; align-items:center; justify-content:center; padding:18px; font-family:-apple-system,sans-serif; }
    #pwa-modal { background:#fffaf2; border-radius:28px; border:3px solid #ff6b9d; width:100%; max-width:400px; max-height:84vh; overflow-y:auto; padding:18px; color:#2d2a4a; box-shadow:0 14px 36px rgba(0,0,0,0.35); }
    .m-btn { width:100%; padding:11px 14px; border:none; border-radius:16px; color:#fff; font-weight:900; font-size:14px; cursor:pointer; margin-top:8px; box-shadow:0 4px 0 rgba(0,0,0,0.22); }
    .shop-tabs { display:flex; gap:5px; overflow-x:auto; margin:10px 0; padding-bottom:4px; }
    .shop-tab { padding:6px 11px; border-radius:14px; border:none; font-weight:900; font-size:12px; cursor:pointer; background:#efe7f6; color:#2d2a4a; flex-shrink:0; }
    .shop-tab.active { background:#ff5e99; color:#fff; }
    .shop-card { display:flex; align-items:center; gap:10px; background:#fff; border-radius:18px; padding:10px; margin-bottom:8px; border:2px solid #f0e4f6; }
    #ios-install-tip { position:fixed; left:50%; bottom:calc(88px + env(safe-area-inset-bottom, 0px)); transform:translateX(-50%); z-index:55; background:rgba(28,36,56,0.94); color:#fff; padding:9px 14px; border-radius:18px; font-size:11.5px; font-weight:800; max-width:90vw; display:none; align-items:center; gap:8px; border:1.5px solid #55efc4; font-family:-apple-system,sans-serif; }
  `;
  document.head.appendChild(style);

  const hud = document.createElement('div');
  hud.id = 'pwa-hud';
  document.body.appendChild(hud);

  const badge = document.createElement('div');
  badge.id = 'ena-badge';
  badge.innerHTML = '<div class="dot">E</div><span>ENA Oyun Geliştirme</span>';
  document.body.appendChild(badge);

  const modalBg = document.createElement('div');
  modalBg.id = 'pwa-modal-bg';
  modalBg.innerHTML = '<div id="pwa-modal"></div>';
  modalBg.addEventListener('click', (e) => { if (e.target === modalBg) closeModal(); });
  document.body.appendChild(modalBg);

  const tip = document.createElement('div');
  tip.id = 'ios-install-tip';
  tip.innerHTML = '<span>📲 iPhone Ana Ekranına Ekle: Paylaş (⬆️) → <b>Ana Ekrana Ekle</b></span><button style="background:#55efc4;color:#111;border:none;border-radius:10px;padding:4px 8px;font-weight:900;cursor:pointer">Tamam</button>';
  tip.querySelector('button').onclick = () => { tip.style.display = 'none'; localStorage.setItem('ios_tip_seen', '1'); };
  document.body.appendChild(tip);

  const isIosSafari = /iPad|iPhone|iPod/.test(navigator.userAgent) && !window.navigator.standalone;
  if (isIosSafari && !localStorage.getItem('ios_tip_seen')) {
    setTimeout(() => { tip.style.display = 'flex'; }, 3500);
  }

  // ENA Oyun Geliştirme Açılış Animasyonu
  const splash = document.createElement('div');
  splash.id = 'ena-splash';
  splash.innerHTML = `
    <div class="logo">🦷</div>
    <h2 style="margin:18px 0 4px;font-size:26px;font-weight:900;letter-spacing:0.6px;color:#ffd32a">ENA Oyun Geliştirme</h2>
    <p style="margin:0;font-size:15px;font-weight:700;color:#d6e4f0">Neva'nın Diş Kliniği</p>
  `;
  document.body.appendChild(splash);
  setTimeout(() => {
    splash.style.opacity = '0';
    setTimeout(() => splash.remove(), 650);
  }, 1900);

  function openModal(html) {
    document.getElementById('pwa-modal').innerHTML = html;
    modalBg.style.display = 'flex';
  }
  function closeModal() { modalBg.style.display = 'none'; }

  function showParentalGate(title, price, onApprove) {
    const a = 4 + Math.floor(Math.random() * 5);
    const b = 3 + Math.floor(Math.random() * 5);
    const ans = a + b;
    openModal(`
      <div style="text-align:center">
        <div style="font-size:34px">🔒</div>
        <h3 style="margin:6px 0">Ebeveyn Onayı Gerekli</h3>
        <p style="font-size:13px;color:#555">${title} <b>(${price})</b></p>
        <p style="font-size:16px;font-weight:900;margin:12px 0">Devam etmek için çözün: ${a} + ${b} = ?</p>
        <input id="pg-in" type="number" inputmode="numeric" style="width:120px;padding:10px;font-size:18px;text-align:center;border-radius:14px;border:2px solid #8c52ff;font-weight:900" />
        <button class="m-btn" id="pg-ok" style="background:#2ed573">Onayla & Aç</button>
        <button class="m-btn" id="pg-cancel" style="background:#95a5a6">Vazgeç</button>
      </div>
    `);
    document.getElementById('pg-ok').onclick = () => {
      if (parseInt(document.getElementById('pg-in').value, 10) === ans) { closeModal(); onApprove(); }
      else { alert('Yanlış cevap! Lütfen tekrar deneyin.'); }
    };
    document.getElementById('pg-cancel').onclick = closeModal;
  }

  let activeShopTab = 'bundles';
  function openShop() {
    const tabs = [['bundles','Paketler'],['themes','Temalar'],['tools','Aletler'],['fillings','Dolgular'],['braces','Teller'],['coins','Altın']];
    const items = SHOP_ITEMS.filter((i) => i.cat === activeShopTab);
    openModal(`
      <div style="display:flex;justify-content:space-between;align-items:center">
        <h3 style="margin:0;font-size:19px">🏪 Dişçi Mağazası</h3>
        <button id="sh-x" style="border:none;background:#eee;border-radius:50%;width:32px;height:32px;font-weight:900;cursor:pointer">✕</button>
      </div>
      <div class="shop-tabs">${tabs.map(([k,l]) => `<button class="shop-tab ${activeShopTab===k?'active':''}" data-tab="${k}">${l}</button>`).join('')}</div>
      <div>${items.map((it) => {
        const isOwned = owns(it.id) && it.cat !== 'coins';
        const isEq = (it.slot === 'theme' && state.equippedThemeId === it.id) || (it.slot === 'accessory' && state.equippedAccessoryId === it.id) || (it.slot === 'brush' && state.equippedBrushId === it.id) || (it.slot === 'sprayer' && state.equippedSprayerId === it.id);
        const btnText = isOwned ? (it.slot ? (isEq ? 'AKTİF' : 'SEÇ') : 'SAHİPSİN') : (it.currency === 'real' ? it.priceLabel : it.currency === 'coins' ? `${it.price} Altın` : `${it.price} Elmas`);
        const btnCol = isOwned ? (isEq ? '#2ed573' : '#8c52ff') : (it.currency === 'real' ? '#ff5e99' : it.currency === 'coins' ? '#ff9f43' : '#00b8b9');
        return `<div class="shop-card">
          <div style="font-size:28px;width:42px;text-align:center">${it.icon}</div>
          <div style="flex:1"><div style="font-weight:900;font-size:13.5px">${it.title}</div><div style="font-size:11px;color:#666">${it.desc}</div></div>
          <button data-buy="${it.id}" style="border:none;border-radius:12px;padding:8px 10px;background:${btnCol};color:#fff;font-weight:900;font-size:11.5px;cursor:pointer">${btnText}</button>
        </div>`;
      }).join('')}</div>
    `);
    document.getElementById('sh-x').onclick = closeModal;
    document.querySelectorAll('[data-tab]').forEach((b) => { b.onclick = () => { activeShopTab = b.dataset.tab; openShop(); }; });
    document.querySelectorAll('[data-buy]').forEach((b) => {
      b.onclick = () => {
        const it = SHOP_ITEMS.find((x) => x.id === b.dataset.buy);
        if (!it) return;
        const already = owns(it.id) && it.cat !== 'coins';
        if (already) {
          if (it.slot === 'theme') state.equippedThemeId = it.id;
          if (it.slot === 'accessory') state.equippedAccessoryId = it.id;
          if (it.slot === 'brush') state.equippedBrushId = it.id;
          if (it.slot === 'sprayer') state.equippedSprayerId = it.id;
          saveState(); sync3D(); openShop(); return;
        }
        const grant = () => {
          if (!state.ownedIds.includes(it.id)) state.ownedIds.push(it.id);
          if (it.grants) it.grants.forEach((g) => { if (!state.ownedIds.includes(g)) state.ownedIds.push(g); });
          if (it.grantsVip) { state.isVip = true; CATS.forEach((c) => state.ownedIds.push(c.id)); }
          state.coins += (it.bonusCoins || 0);
          state.gems += (it.bonusGems || 0);
          if (it.slot === 'theme') state.equippedThemeId = it.id;
          if (it.slot === 'accessory') state.equippedAccessoryId = it.id;
          if (it.slot === 'brush') state.equippedBrushId = it.id;
          if (it.slot === 'sprayer') state.equippedSprayerId = it.id;
          saveState(); sync3D(); openShop();
        };
        if (it.currency === 'real') { showParentalGate(it.title, it.priceLabel, grant); return; }
        if (it.currency === 'coins') {
          if (state.coins < it.price) { alert('Yeterli Pati Altını yok!'); return; }
          state.coins -= it.price; grant();
        } else {
          if (state.gems < it.price) { alert('Yeterli Elmas yok!'); return; }
          state.gems -= it.price; grant();
        }
      };
    });
  }

  function openUnlockCat(cat) {
    openModal(`
      <div style="text-align:center">
        <div style="display:inline-block;background:#ff5e99;color:#fff;font-size:11px;font-weight:900;padding:4px 12px;border-radius:12px">ÖZEL KEDİ HASTA</div>
        <h2 style="margin:10px 0 2px">${cat.name}</h2>
        <div style="font-size:12.5px;font-weight:800;color:#8c52ff">${cat.breed}</div>
        <p style="font-size:13px;color:#555;margin:8px 0 12px">${cat.bio}</p>
        ${state.freeTrialTickets > 0 ? `<button id="uc-try" class="m-btn" style="background:#2ed573">🎟️ 1 Kez Ücretsiz Dene! (Kalan: ${state.freeTrialTickets})</button>` : ''}
        ${cat.coinPrice > 0 ? `<button id="uc-coin" class="m-btn" style="background:#ff9f43">${cat.coinPrice} Pati Altını ile Aç</button>` : ''}
        ${cat.gemPrice > 0 ? `<button id="uc-gem" class="m-btn" style="background:#00b8b9">${cat.gemPrice} Elmas ile Aç</button>` : ''}
        ${cat.realPriceLabel ? `<button id="uc-real" class="m-btn" style="background:#ff5e99">Hemen Aç (${cat.realPriceLabel})</button>` : ''}
        ${!state.isVip ? `<button id="uc-vip" class="m-btn" style="background:#8c52ff">👑 HEPSİNİ AÇ • Aile Mega Paketi (₺149,99)</button>` : ''}
        <button id="uc-close" class="m-btn" style="background:#b2bec3">Kapat</button>
      </div>
    `);
    const tryBtn = document.getElementById('uc-try');
    if (tryBtn) tryBtn.onclick = () => {
      state.freeTrialTickets--; saveState(); closeModal();
      const lvl = LEVELS[Math.min(state.highestUnlockedLevel - 1, LEVELS.length - 1)];
      startClinic(lvl, cat);
    };
    const coinBtn = document.getElementById('uc-coin');
    if (coinBtn) coinBtn.onclick = () => {
      if (state.coins < cat.coinPrice) { alert('Yeterli Altın yok!'); return; }
      state.coins -= cat.coinPrice; state.ownedIds.push(cat.id); saveState(); sync3D(); closeModal();
    };
    const gemBtn = document.getElementById('uc-gem');
    if (gemBtn) gemBtn.onclick = () => {
      if (state.gems < cat.gemPrice) { alert('Yeterli Elmas yok!'); return; }
      state.gems -= cat.gemPrice; state.ownedIds.push(cat.id); saveState(); sync3D(); closeModal();
    };
    const realBtn = document.getElementById('uc-real');
    if (realBtn) realBtn.onclick = () => showParentalGate(cat.name, cat.realPriceLabel, () => { state.ownedIds.push(cat.id); saveState(); sync3D(); });
    const vipBtn = document.getElementById('uc-vip');
    if (vipBtn) vipBtn.onclick = () => showParentalGate('Hepsi Açık Aile Mega Paketi', '₺149,99', () => {
      state.isVip = true; state.coins += 5000; state.gems += 100; CATS.forEach((c) => state.ownedIds.push(c.id)); saveState(); sync3D();
    });
    document.getElementById('uc-close').onclick = closeModal;
  }

  function openLevels() {
    openModal(`
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px">
        <h3 style="margin:0">🗺️ 10 Level Haritası</h3>
        <button id="lv-x" style="border:none;background:#eee;border-radius:50%;width:32px;height:32px;font-weight:900;cursor:pointer">✕</button>
      </div>
      ${LEVELS.map((l) => {
        const open = state.isVip || l.levelNumber <= state.highestUnlockedLevel;
        const st = state.levelStars[l.levelNumber] || 0;
        return `<div class="shop-card" style="opacity:${open?1:0.55}">
          <div style="font-size:20px;font-weight:900;width:32px;text-align:center">${open ? l.levelNumber : '🔒'}</div>
          <div style="flex:1"><div style="font-weight:900;font-size:13.5px">${l.title}</div><div style="font-size:11px;color:#666">${'⭐'.repeat(st)}${'☆'.repeat(3-st)} • ${l.teethPerRow*2} Diş</div></div>
          ${open ? `<button data-lvl="${l.levelNumber}" style="border:none;border-radius:12px;padding:8px 12px;background:#2ed573;color:#fff;font-weight:900;cursor:pointer">Oyna</button>` : ''}
        </div>`;
      }).join('')}
    `);
    document.getElementById('lv-x').onclick = closeModal;
    document.querySelectorAll('[data-lvl]').forEach((b) => {
      b.onclick = () => {
        const l = LEVELS.find((x) => x.levelNumber === parseInt(b.dataset.lvl, 10));
        const c = CATS.find((x) => x.id === l.catId) || CATS[0];
        closeModal(); startClinic(l, c);
      };
    });
  }

  function renderHud() {
    if (inClinic) {
      hud.innerHTML = `
        <div class="pwa-row">
          <button class="pwa-btn" id="b-back" style="background:#5d78ff">←</button>
          <button class="pwa-btn" id="b-zoom" style="background:#ff5e99">🐾</button>
          <div style="flex:1"></div>
          <div class="pwa-pill" id="b-cur">🪙 ${state.coins} &nbsp; 💎 ${state.gems}</div>
          <button class="pwa-btn" id="b-rst" style="background:#5d78ff">↻</button>
          <button class="pwa-btn" id="b-skp" style="background:#5d78ff">⏭</button>
        </div>
      `;
      document.getElementById('b-back').onclick = () => { inClinic = false; window.Pati3D.goWaiting(); renderHud(); };
      document.getElementById('b-zoom').onclick = () => window.Pati3D.toggleZoom();
      document.getElementById('b-cur').onclick = openShop;
      document.getElementById('b-rst').onclick = () => window.Pati3D.restartClinic();
      document.getElementById('b-skp').onclick = () => window.Pati3D.skipStep();
    } else {
      hud.innerHTML = `
        <div class="pwa-row">
          <button class="pwa-btn" id="b-gift" style="background:#ffd32a;color:#2d2a4a">🎁</button>
          <button class="pwa-btn" id="b-map" style="background:#8c52ff">🗺️</button>
          <button class="pwa-btn" id="b-shop" style="background:#ff5e99">🏪</button>
          <div style="flex:1"></div>
          <div class="pwa-pill" id="b-cur">🪙 ${state.coins} &nbsp; 💎 ${state.gems}</div>
          <button class="pwa-btn" id="b-snd" style="background:${state.musicEnabled?'#ff5e99':'#95a5a6'}">${state.musicEnabled?'🔊':'🔇'}</button>
        </div>
        <div class="pwa-header">
          <h1>NEVA'NIN DİŞ KLİNİĞİ</h1>
          <p>Bekleme Salonu • Level ${state.isVip ? 10 : state.highestUnlockedLevel} • ⭐ ${totalStars()}</p>
        </div>
      `;
      document.getElementById('b-gift').onclick = () => {
        const today = new Date().toISOString().slice(0, 10);
        if (state.lastDailyDate === today) { alert('Bugünkü hediyeni zaten aldın! Yarın tekrar gel.'); return; }
        state.lastDailyDate = today; state.coins += 150; state.gems += 3; saveState(); renderHud();
        alert('🎁 Günlük Hediye Açıldı! +150 Altın & +3 Elmas!');
      };
      document.getElementById('b-map').onclick = openLevels;
      document.getElementById('b-shop').onclick = openShop;
      document.getElementById('b-cur').onclick = openShop;
      document.getElementById('b-snd').onclick = () => { state.musicEnabled = !state.musicEnabled; state.sfxEnabled = state.musicEnabled; saveState(); sync3D(); };
    }
  }

  // FlutterBridge Shim — 3D motorun mesajlarını doğrudan PWA kabuğunda yakalar!
  window.FlutterBridge = {
    postMessage: function (raw) {
      try {
        const msg = JSON.parse(raw);
        if (msg.type === 'ready') {
          sync3D();
        } else if (msg.type === 'tapWaitingCat') {
          const cat = CATS.find((c) => c.id === msg.catId);
          if (!cat) return;
          if (isCatUnlocked(cat)) {
            const lvl = LEVELS[Math.min(state.highestUnlockedLevel - 1, LEVELS.length - 1)];
            startClinic(lvl, cat);
          } else {
            openUnlockCat(cat);
          }
        } else if (msg.type === 'openShop') {
          openShop();
        } else if (msg.type === 'selectAccessory') {
          const id = msg.accessoryId;
          if (owns(id)) {
            state.equippedAccessoryId = state.equippedAccessoryId === id ? 'none' : id;
            saveState(); sync3D();
          } else {
            openShop();
          }
        } else if (msg.type === 'finishClinic' && activeLevel) {
          const stars = msg.mistakes >= 6 ? 1 : msg.mistakes >= 3 ? 2 : 3;
          const prev = state.levelStars[activeLevel.levelNumber] || 0;
          if (stars > prev) state.levelStars[activeLevel.levelNumber] = stars;
          const cEarn = activeLevel.rewardCoins + (stars === 3 ? 40 : 0);
          const gEarn = activeLevel.rewardGems + (stars === 3 ? 1 : 0);
          state.coins += cEarn; state.gems += gEarn;
          if (activeLevel.levelNumber >= state.highestUnlockedLevel && activeLevel.levelNumber < LEVELS.length) {
            state.highestUnlockedLevel = activeLevel.levelNumber + 1;
          }
          saveState();
          openModal(`
            <div style="text-align:center">
              <div style="font-size:44px">${'⭐'.repeat(stars)}</div>
              <h2 style="margin:6px 0;color:#2ed573">Harika Tedavi!</h2>
              <p style="font-weight:800;color:#555">${activeCat.name} ışıl ışıl gülümsüyor!</p>
              <div style="font-size:17px;font-weight:900;margin:10px 0">🪙 +${cEarn} Altın &nbsp; 💎 +${gEarn} Elmas</div>
              ${activeLevel.levelNumber < LEVELS.length ? `<button id="fc-next" class="m-btn" style="background:#2ed573">Sonraki Level ▶</button>` : ''}
              <button id="fc-home" class="m-btn" style="background:#5d78ff">Bekleme Salonuna Dön</button>
            </div>
          `);
          const nb = document.getElementById('fc-next');
          if (nb) nb.onclick = () => { closeModal(); const nl = LEVELS[activeLevel.levelNumber]; startClinic(nl, CATS.find((c) => c.id === nl.catId) || CATS[0]); };
          document.getElementById('fc-home').onclick = () => { closeModal(); inClinic = false; window.Pati3D.goWaiting(); renderHud(); };
        }
      } catch (_) {}
    },
  };

  if ('serviceWorker' in navigator) {
    window.addEventListener('load', () => {
      navigator.serviceWorker.register('./sw.js').catch(() => {});
    });
  }
})();
