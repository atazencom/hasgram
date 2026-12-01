<?php
declare(strict_types=1);
require_once __DIR__ . '/seo.php';

const HASGRAM_APP_STORE = 'https://apps.apple.com/tr/app/hasgram-alt%C4%B1n-fiyat%C4%B1-ve-hesap/id6837842254';
const HASGRAM_PLAY_STORE = 'https://play.google.com/store/apps/details?id=tr.com.hasgram.app';

/** App Store + Google Play indirme rozetleri. $cls: ek sınıf (ör. "dark-store"). */
function storeBadges(string $cls = ''): string {
    $c = trim('store ' . $cls);
    return '<a class="' . $c . '" href="' . HASGRAM_APP_STORE . '" target="_blank" rel="noopener">' . icon('apple') . '<span><small>İndirin</small>App Store</span></a>'
         . '<a class="' . $c . '" href="' . HASGRAM_PLAY_STORE . '" target="_blank" rel="noopener">' . icon('play') . '<span><small>İndirin</small>Google Play</span></a>';
}

function icon(string $name): string {
    $paths = [
        'logo'   => '<rect x="3" y="3" width="18" height="18" rx="6"/><path d="M9 7.5v9M9 12.5c0-1.7 1.3-3 3-3s3 1.3 3 3v4"/>',
        'arrow'  => '<path d="M5 12h14M13 6l6 6-6 6"/>',
        'menu'   => '<path d="M4 8h16M4 16h16"/>',
        'close'  => '<path d="M6 6l12 12M18 6 6 18"/>',
        'calc'   => '<rect x="5" y="3" width="14" height="18" rx="3"/><path d="M8.5 7.5h7M8.5 12h.01M12 12h.01M15.5 12h.01M8.5 15.5h.01M12 15.5h.01M15.5 15.5h.01"/>',
        'coins'  => '<ellipse cx="9" cy="7" rx="5" ry="2.5"/><path d="M4 7v4c0 1.4 2.2 2.5 5 2.5s5-1.1 5-2.5V7"/><path d="M10 15.5c.8 1.2 2.8 2 5 2 2.8 0 5-1.1 5-2.5v-4c0-1.4-2.2-2.5-5-2.5"/>',
        'swap'   => '<path d="M7 4 3 8l4 4M3 8h14M17 20l4-4-4-4M21 16H7"/>',
        'ring'   => '<circle cx="12" cy="14" r="6"/><path d="m9 4 3 4 3-4"/>',
        'scale'  => '<path d="M12 4v16M5 20h14M5 8h14M5 8l-2.5 6a3 3 0 0 0 5 0L5 8Zm14 0-2.5 6a3 3 0 0 0 5 0L19 8Z"/>',
        'phone'  => '<rect x="6" y="2.5" width="12" height="19" rx="3"/><path d="M10.5 18.5h3"/>',
        'apple'  => '<path d="M16.5 12.6c0-2.3 1.9-3.4 2-3.5-1.1-1.6-2.8-1.8-3.4-1.8-1.4-.2-2.8.8-3.5.8s-1.8-.8-3-.8c-1.6 0-3 .9-3.8 2.3-1.6 2.8-.4 7 1.2 9.3.8 1.1 1.7 2.4 2.9 2.3 1.2 0 1.6-.7 3-.7s1.8.7 3 .7c1.3 0 2-1.1 2.8-2.3.9-1.3 1.2-2.5 1.3-2.6-.1 0-2.5-.9-2.5-3.7ZM14.3 5.8c.6-.8 1.1-1.8 1-2.8-.9 0-2 .6-2.7 1.4-.6.7-1.1 1.7-1 2.7 1 .1 2-.5 2.7-1.3Z"/>',
        'play'   => '<path d="M5 3.5v17l14-8.5L5 3.5Z"/>',
        'bell'   => '<path d="M6 16V11a6 6 0 1 1 12 0v5l1.5 2h-15L6 16ZM10 20.5a2 2 0 0 0 4 0"/>',
        'target' => '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="4"/><circle cx="12" cy="12" r=".6"/>',
        'book'   => '<path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H20v15H6.5A2.5 2.5 0 0 0 4 20.5v-15ZM4 20.5A2.5 2.5 0 0 0 6.5 23H20v-5"/>',
        'trend'  => '<path d="M3 17 9 11l4 4 8-8"/><path d="M15 7h6v6"/>',
        'wallet' => '<path d="M4 7.5A2.5 2.5 0 0 1 6.5 5H19v14H6.5A2.5 2.5 0 0 1 4 16.5v-9Z"/><path d="M15.5 12h.01M4 8h15"/>',
        'gift'   => '<rect x="3.5" y="9" width="17" height="11" rx="2"/><path d="M12 9v11M3.5 13h17M12 9c-1.5-3-5-3.5-5-1.2C7 9 9 9 12 9Zm0 0c1.5-3 5-3.5 5-1.2C17 9 15 9 12 9Z"/>',
        'dollar' => '<path d="M12 3v18M16.5 7.5C16 6 14.3 5 12 5 9.5 5 7.5 6.3 7.5 8.3c0 4.6 9 2.4 9 7.2 0 2-2 3.5-4.5 3.5-2.4 0-4.2-1-4.8-2.6"/>',
        'moon'   => '<path d="M20 14.5A8 8 0 1 1 9.5 4 6.5 6.5 0 0 0 20 14.5Z"/>',
        'chart'  => '<path d="M4 4v16h16"/><path d="m7 15 4-4 3 3 5-6"/>',
    ];
    $fill = in_array($name, ['apple', 'play'], true);
    return '<svg aria-hidden="true" viewBox="0 0 24 24" fill="' . ($fill ? 'currentColor' : 'none') . '" stroke="' . ($fill ? 'none' : 'currentColor') . '" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">' . ($paths[$name] ?? $paths['arrow']) . '</svg>';
}


/** Son önbellekteki fiyat ve gün içi seri: sayfa ilk açılışta API beklemeden dolu gelsin. */
function initialData(): string {
    $dir = __DIR__ . '/../data';
    $read = function (string $f) use ($dir) { $p = $dir . '/' . $f; if (!is_file($p)) return null; $j = json_decode((string) @file_get_contents($p), true); return is_array($j) ? $j : null; };
    $price = $read('fiyat-cache.json');
    if ($price) { unset($price['_cached_at']); }
    $day = $read('seri-15-86400.json');
    $r = (float)($price['chart_ratio'] ?? 1);
    $pts = array_map(fn($x) => ['time' => $x['time'], 'gram_has' => round($x['gram_has'] * ($r > 0 ? $r : 1), 2)], $day['points'] ?? []);
    $out = ['price' => $price, 'day' => $pts ?: null];
    return json_encode($out, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_HEX_TAG | JSON_PRESERVE_ZERO_FRACTION);
}

function headerPage(string $title, string $description, string $canonical = '', string $schema = ''): void {
    $cfg = hg_page($canonical);
    $pageTitle = $cfg['t'] ?? ($title === 'Hasgram' ? 'Hasgram — Canlı Altın Fiyatları ve Altın Hesaplama' : $title . ' — Hasgram');
    $description = $cfg['d'] ?? $description;
    $schema = hg_schema($canonical, $pageTitle, $description, $schema);
    $canonicalUrl = HG_BASE . ltrim($canonical, '/');
    ob_start();
    $path = '/' . ltrim($canonical, '/');
    $nav = ['/' => 'Fiyatlar', '/hesaplama.php' => 'Hesapla', '/dugun-takisi-hesaplama.php' => 'Düğün takısı', '/uygulama.php' => 'Uygulama', '/sss.php' => 'SSS'];
    ?><!doctype html>
<html lang="tr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title><?= htmlspecialchars($pageTitle) ?></title>
<link rel="icon" type="image/png" sizes="32x32" href="/assets/brand/favicon-32.png">
<link rel="icon" type="image/png" sizes="192x192" href="/assets/brand/icon-192.png">
<link rel="apple-touch-icon" href="/assets/brand/apple-touch-icon.png">
<meta name="description" content="<?= htmlspecialchars($description) ?>">
<?php if (!empty($cfg['noindex'])): ?><meta name="robots" content="noindex, follow">
<?php else: ?><link rel="canonical" href="<?= htmlspecialchars($canonicalUrl) ?>">
<?php endif ?>
<meta name="theme-color" content="#FFFFFF">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Hasgram">
<meta property="og:locale" content="tr_TR">
<meta property="og:url" content="<?= htmlspecialchars($canonicalUrl) ?>">
<meta property="og:title" content="<?= htmlspecialchars($pageTitle) ?>">
<meta property="og:description" content="<?= htmlspecialchars($description) ?>">
<meta property="og:image" content="https://hasgram.com.tr/assets/brand/og-1200x630.jpg">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="Hasgram: bugün altın kaç TL?">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:image" content="https://hasgram.com.tr/assets/brand/og-1200x630.jpg">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="/assets/style.css?v=33">
<script>window.__HG=<?= initialData() ?>;</script>
<link rel="preload" href="/assets/app.js?v=16" as="script">
<?php if ($schema): ?><script type="application/ld+json"><?= $schema ?></script><?php endif ?>
</head>
<body>
<div class="topbar"><header class="site-header">
  <a class="brand" href="/" aria-label="Hasgram ana sayfa"><img class="brand-wm" src="/assets/brand/hasgram.png" alt="Hasgram" width="730" height="121"></a>
  <nav class="main-nav" aria-label="Ana menü">
    <?php foreach ($nav as $href => $label): ?><a href="<?= $href ?>"<?= $href === $path ? ' aria-current="page"' : '' ?>><?= $label ?></a><?php endforeach ?><a class="nav-cta" href="/uygulama.php">Uygulamayı İndir</a>
  </nav>
  <span class="live-chip" data-live><span class="live-dot"></span><span data-age>Canlı</span></span>
  <a class="btn btn-sm head-cta" href="/uygulama.php">Uygulamayı İndir</a>
  <button class="menu-button" aria-label="Menüyü aç" aria-expanded="false"><?= icon('menu') ?></button>
</header>
</div>
<?php if (empty($GLOBALS['noTicker'])): ?><div class="ticker-band"><div class="ticker" aria-label="Canlı altın fiyatları"><div class="ticker-track" data-ticker><span class="ticker-item ticker-skeleton">Fiyatlar yükleniyor</span></div></div></div><?php endif ?>
<main><?php
}

function footerPage(): void { ?></main>
<footer class="ft">
  <div class="ft-in">
    <div class="ft-cta">
      <div>
        <a class="brand" href="/"><img class="brand-wm" src="/assets/brand/hasgram-beyaz.png" alt="Hasgram" width="730" height="121"></a>
        <p>Altını gramı gramına, sade ve anlaşılır hesapla.</p>
      </div>
      <div class="ft-stores">
        <?= storeBadges('dark-store') ?>
      </div>
    </div>
    <div class="ft-cols">
      <div><b>Fiyatlar</b><a href="/#fiyatlar">Altın fiyatları</a><a href="/gram-altin.php">Gram altın fiyatı</a><a href="/ceyrek-altin-fiyati.php">Çeyrek altın fiyatı</a><a href="/22-ayar-bilezik-gram-fiyati.php">22 ayar bilezik</a><a href="/#alis-satis">Alış satış tablosu</a><a href="/#tablo">Ayar rehberi</a><a href="/hesaplama.php#gumus">Gümüş</a></div>
      <div><b>Hesaplar</b><a href="/hesaplama.php">Altın hesaplama</a><a href="/tl-kac-ceyrek.php">TL kaç çeyrek eder?</a><a href="/ceyrek-altin-kac-gram.php">Altınım kaç TL?</a><a href="/hesaplama.php#kar">Kâr / zarar</a><a href="/hesaplama.php#birikim">Birikim planı</a></div>
      <div><b>Özel Günler</b><a href="/dugun-takisi-hesaplama.php">Düğün takısı</a><a href="/zekat-hesaplama.php">Zekât hesaplama</a><a href="/hesaplama.php#iscilik">Bilezik ve takı</a></div>
      <div><b>Hasgram</b><a href="/uygulama.php">Uygulama</a><a href="/hakkinda.php">Hakkında ve yöntem</a><a href="/sss.php">Sık sorulanlar</a><a href="/iletisim.php">İletişim</a><a href="/gizlilik.php">Gizlilik</a></div>
    </div>
    <div class="ft-bottom">
      <span>© <?= date('Y') ?> Hasgram</span>
      <p>Değerler yaklaşıktır; kuyumcu fiyatı işçilik ve alış-satış farkı nedeniyle değişebilir. Hasgram yatırım tavsiyesi vermez.</p>
    </div>
  </div>
</footer>
<script src="/assets/iller.js?v=1" defer></script>
<script src="/assets/app.js?v=16" defer></script>
</body>
</html><?php
    if (ob_get_level() > 0) { $html = (string) ob_get_clean(); echo hg_prefill($html); }
}

function moneyInput(string $id, string $label, string $value = '10000'): void { ?>
<label class="field"><span class="field-label"><?= $label ?></span><span class="input-wrap big"><input inputmode="decimal" id="<?= $id ?>" value="<?= $value ?>" autocomplete="off"><b>₺</b></span></label>
<div class="quick-amounts" data-quick="<?= $id ?>"><button type="button" data-amount="5000">5.000</button><button type="button" data-amount="10000">10.000</button><button type="button" data-amount="25000">25.000</button><button type="button" data-amount="50000">50.000</button><button type="button" data-amount="100000">100.000</button></div>
<?php }

function calcNote(): void { ?><p class="calc-note">Yaklaşık değerdir, kuyumcu fiyatı farklı olabilir.</p><?php }
