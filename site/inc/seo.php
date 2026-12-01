<?php
declare(strict_types=1);

/* SEO katmanı: sayfa başlıkları/açıklamaları, ortak JSON-LD grafiği ve sunucu tarafı fiyat ön doldurma.
 * Sayfa anahtarı = canonical yol ('' = ana sayfa). Kaynak adı arayüzde yazılmaz (proje kararı). */

const HG_BASE = 'https://hasgram.com.tr/';

function hg_pages(): array {
    $calc = ['Altın Hesaplama', 'hesaplama.php'];
    return [
        '' => ['t' => 'Canlı Altın Fiyatları: Gram, Çeyrek, Bilezik | Hasgram',
            'd' => 'Gram altın, çeyrek, yarım, tam, ata, 22 ayar bilezik ve gümüşün canlı alış-satış fiyatı. Paranın kaç çeyrek ettiğini ücretsiz, kayıtsız hesapla.'],
        'hesaplama.php' => ['t' => 'Altın Hesaplama: TL, Gram, Çeyrek, Kâr-Zarar | Hasgram',
            'd' => 'Altınım kaç TL, param kaç çeyrek eder, kârda mıyım? Gram, çeyrek, bilezik ve gümüşü canlı fiyatla çevir; kâr-zarar ve birikim planını hesapla.',
            'crumbs' => [$calc], 'app' => 'Altın Hesaplama'],
        'tl-kac-ceyrek.php' => ['t' => 'TL Kaç Çeyrek Altın Eder? Paranla Altın Hesapla | Hasgram',
            'd' => 'Bütçeni yaz, güncel fiyatla kaç çeyrek, yarım, tam veya gram altın alabileceğini ve artan tutarı gör. Has değer formülüyle ücretsiz hesaplama.',
            'crumbs' => [$calc, ['TL Kaç Çeyrek Eder?', 'tl-kac-ceyrek.php']], 'app' => 'TL Kaç Çeyrek Altın Hesaplama'],
        'ceyrek-altin-kac-gram.php' => ['t' => 'Çeyrek Altın Kaç Gram? 1,75 g ve Has Karşılığı | Hasgram',
            'd' => 'Çeyrek altın 1,75 gram, 22 ayar (0,916 milyem) ve yaklaşık 1,603 gram has altın içerir. Yarım, tam ve ata ağırlık tablosu ile güncel TL değeri.',
            'crumbs' => [$calc, ['Çeyrek Altın Kaç Gram?', 'ceyrek-altin-kac-gram.php']], 'app' => 'Çeyrek Altın Gram ve TL Hesaplama'],
        'dugun-takisi-hesaplama.php' => ['t' => 'Düğün Takısı Hesaplama: Çeyrek, Bilezik, Tam | Hasgram',
            'd' => 'Düğünde takılan çeyrek, yarım, tam, ata ve 22 ayar bilezikleri tek sepette topla; toplam has gramı ve bugünkü yaklaşık TL değerini hemen gör.',
            'crumbs' => [$calc, ['Düğün Takısı Hesaplama', 'dugun-takisi-hesaplama.php']], 'app' => 'Düğün Takısı Hesaplama'],
        'zekat-hesaplama.php' => ['t' => 'Altın Zekâtı Nasıl Hesaplanır? Nisap 80,18 g | Hasgram',
            'd' => 'Altın zekâtı hesaplama: has gram toplamını bul, 80,18 gram nisabı aşıyorsa yüzde 2,5 zekâtı güncel fiyatla TL olarak gör. Çeyrek ve bilezik örnekleriyle.',
            'crumbs' => [$calc, ['Altın Zekâtı Hesaplama', 'zekat-hesaplama.php']], 'app' => 'Altın Zekâtı Hesaplama'],
        'gram-altin.php' => ['t' => 'Gram Altın Kaç TL? Canlı Gram Altın Fiyatı | Hasgram',
            'd' => 'Gram altın bugün kaç TL? Canlı alış ve satış fiyatı, gün içi en düşük ve en yüksek değer, 24 ayar milyem açıklaması ve gram altın hesaplama.',
            'crumbs' => [['Gram Altın Fiyatı', 'gram-altin.php']]],
        'ceyrek-altin-fiyati.php' => ['t' => 'Çeyrek Altın Fiyatı Bugün: Canlı Alış Satış | Hasgram',
            'd' => 'Çeyrek altın fiyatı bugün ne kadar? Canlı alış ve satış değeri, çeyreğin gram ve has altın karşılığı, kaç çeyrek alınır hesabı tek sayfada.',
            'crumbs' => [['Çeyrek Altın Fiyatı', 'ceyrek-altin-fiyati.php']]],
        '22-ayar-bilezik-gram-fiyati.php' => ['t' => '22 Ayar Bilezik Gram Fiyatı Bugün Kaç TL? | Hasgram',
            'd' => '22 ayar bilezik gram fiyatı canlı alış-satış değeriyle. Bilezik gramını yaz, has karşılığını ve işçilik hariç yaklaşık TL değerini hemen hesapla.',
            'crumbs' => [['22 Ayar Bilezik Gram Fiyatı', '22-ayar-bilezik-gram-fiyati.php']]],
        'uygulama.php' => ['t' => 'Hasgram Altın Takip Uygulaması: Cüzdan, Alarm, Bütçe',
            'd' => 'Altınlarını kaydet, fiyat alarmı kur, düğün takı defteri tut, bütçeni planla. Hesap açmadan; kayıtların yalnızca telefonunda kalır. iOS ve Android.',
            'crumbs' => [['Uygulama', 'uygulama.php']]],
        'sss.php' => ['t' => 'Altın Hakkında Sık Sorulan Sorular: Ayar, Milyem | Hasgram',
            'd' => 'Çeyrek kaç gram, 22 ayar ile 24 ayar farkı, milyem nedir, kuyumcu fiyatı neden farklı? Altın hesaplama ve fiyatlar hakkında açık, kısa yanıtlar.',
            'crumbs' => [['Sık Sorulan Sorular', 'sss.php']]],
        'hakkinda.php' => ['t' => 'Hakkında ve Yöntem: Fiyatlar Nasıl Hesaplanır? | Hasgram',
            'd' => 'Hasgram nedir, fiyatlar ne sıklıkla yenilenir, has altın ve ürün değerleri nasıl hesaplanır, işçilik neden dahil değildir? Yöntemimizi açıkça anlatıyoruz.',
            'crumbs' => [['Hakkında ve Yöntem', 'hakkinda.php']], 'type' => 'AboutPage'],
        'iletisim.php' => ['t' => 'İletişim: Soru, Hata Bildirimi ve Öneri | Hasgram',
            'd' => 'Hasgram web sitesi ve uygulaması hakkında soru, hata bildirimi ve önerileriniz için iletişim bilgileri. Fiyat ve hesaplama hatalarını bize bildirin.',
            'crumbs' => [['İletişim', 'iletisim.php']], 'type' => 'ContactPage'],
        'gizlilik.php' => ['t' => 'Gizlilik Politikası: Veriler Telefonda Kalır | Hasgram',
            'd' => 'Hasgram web sitesi ve mobil uygulaması gizlilik politikası: hangi veriler işlenir, nerede saklanır, PIN ve bildirimler nasıl çalışır, KVKK hakları.',
            'crumbs' => [['Gizlilik Politikası', 'gizlilik.php']]],
        '404.php' => ['t' => 'Sayfa Bulunamadı | Hasgram', 'd' => 'Aradığınız sayfa bulunamadı. Canlı altın fiyatlarına ve hesaplama araçlarına buradan ulaşabilirsiniz.', 'noindex' => true],
    ];
}

function hg_page(string $canonical): ?array { return hg_pages()[$canonical] ?? null; }

function hg_cache(): ?array {
    static $c = false;
    if ($c === false) {
        $p = __DIR__ . '/../data/fiyat-cache.json';
        $j = is_file($p) ? json_decode((string) @file_get_contents($p), true) : null;
        $c = is_array($j) ? $j : null;
    }
    return $c;
}

/** Ortak JSON-LD: Organization + WebSite + sayfa + yol + sayfaya özel düğümler. */
function hg_schema(string $canonical, string $title, string $description, string $extra = ''): string {
    $cfg = hg_page($canonical) ?? [];
    $url = HG_BASE . $canonical;
    $org = ['@type' => 'Organization', '@id' => HG_BASE . '#org', 'name' => 'Hasgram', 'url' => HG_BASE,
        'logo' => ['@type' => 'ImageObject', 'url' => HG_BASE . 'assets/brand/icon-192.png', 'width' => 192, 'height' => 192]];
    $site = ['@type' => 'WebSite', '@id' => HG_BASE . '#website', 'name' => 'Hasgram', 'url' => HG_BASE,
        'description' => 'Canlı altın fiyatları ve altın hesaplama araçları', 'inLanguage' => 'tr-TR', 'publisher' => ['@id' => HG_BASE . '#org']];
    $page = ['@type' => $cfg['type'] ?? 'WebPage', '@id' => $url . '#webpage', 'url' => $url, 'name' => $title, 'description' => $description,
        'isPartOf' => ['@id' => HG_BASE . '#website'], 'inLanguage' => 'tr-TR',
        'primaryImageOfPage' => ['@type' => 'ImageObject', 'url' => HG_BASE . 'assets/brand/og-1200x630.jpg']];
    if (($cfg['type'] ?? '') === 'ContactPage' || ($cfg['type'] ?? '') === 'AboutPage') $page['mainEntity'] = ['@id' => HG_BASE . '#org'];
    $cache = hg_cache();
    if ($cache && !empty($cache['updated_at']) && in_array($canonical, ['', 'gram-altin.php', 'ceyrek-altin-fiyati.php', '22-ayar-bilezik-gram-fiyati.php'], true)) {
        $page['dateModified'] = (string) $cache['updated_at'];
    }
    $graph = [$org, $site, $page];
    if (!empty($cfg['crumbs'])) {
        $items = [['@type' => 'ListItem', 'position' => 1, 'name' => 'Ana Sayfa', 'item' => HG_BASE]];
        foreach ($cfg['crumbs'] as $i => [$n, $u]) $items[] = ['@type' => 'ListItem', 'position' => $i + 2, 'name' => $n, 'item' => HG_BASE . $u];
        $graph[] = ['@type' => 'BreadcrumbList', '@id' => $url . '#breadcrumb', 'itemListElement' => $items];
        $graph[2]['breadcrumb'] = ['@id' => $url . '#breadcrumb'];
    }
    if (!empty($cfg['app'])) {
        $graph[] = ['@type' => 'WebApplication', '@id' => $url . '#app', 'name' => $cfg['app'], 'url' => $url, 'description' => $description,
            'applicationCategory' => 'FinanceApplication', 'operatingSystem' => 'Web', 'browserRequirements' => 'Requires JavaScript',
            'inLanguage' => 'tr-TR', 'isAccessibleForFree' => true, 'offers' => ['@type' => 'Offer', 'price' => '0', 'priceCurrency' => 'TRY'],
            'provider' => ['@id' => HG_BASE . '#org'], 'isPartOf' => ['@id' => HG_BASE . '#website']];
    }
    if ($extra !== '') {
        $x = json_decode($extra, true);
        if (is_array($x)) {
            $nodes = isset($x['@graph']) ? $x['@graph'] : [$x];
            foreach ($nodes as $n) {
                if (!is_array($n)) continue;
                unset($n['@context']);
                $t = $n['@type'] ?? '';
                if (in_array($t, ['WebSite', 'WebApplication'], true)) continue; // ortak düğümler yukarıda
                $graph[] = $n;
            }
        }
    }
    return json_encode(['@context' => 'https://schema.org', '@graph' => $graph], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_HEX_TAG);
}

function hg_num(float $v, int $d): string { return number_format($v, $d, ',', '.'); }

/** JS çalıştırmayan tarayıcılar ve arama botları için önbellekteki son fiyatları HTML'e yazar; JS sonra canlı günceller. */
function hg_prefill(string $html): string {
    $c = hg_cache();
    if (!$c) return $html;
    $mk = [];
    foreach ((array) ($c['piyasa'] ?? []) as $it) if (is_array($it) && isset($it['key'])) $mk[$it['key']] = $it;
    $types = [];
    foreach ((array) ($c['types'] ?? []) as $t) if (is_array($t) && isset($t['key'])) $types[$t['key']] = $t;
    $val = function (string $key) use ($c, $mk, $types): ?float {
        if (str_starts_with($key, 'type:')) return isset($types[substr($key, 5)]) ? (float) $types[substr($key, 5)]['has_value'] : null;
        if (str_starts_with($key, 'mk:')) { [, $k, $f] = array_pad(explode(':', $key), 3, ''); return isset($mk[$k][$f]) ? (float) $mk[$k][$f] : null; }
        return isset($c[$key]) && is_numeric($c[$key]) ? (float) $c[$key] : null;
    };
    $html = preg_replace_callback('/(<[^>]*\sdata-num="([^"]+)"[^>]*>)—</u', function ($m) use ($val) {
        $v = $val($m[2]); if ($v === null) return $m[0];
        return $m[1] . hg_num($v, ($v >= 1000 && floor($v) == $v) ? 0 : 2) . ' ₺<';
    }, $html) ?? $html;
    $html = preg_replace_callback('/(<[^>]*\sdata-num-plain="([^"]+)"[^>]*>)—</u', function ($m) use ($val) {
        $v = $val($m[2]); if (!$v) return $m[0];
        return $m[1] . hg_num($v, $m[2] === 'ons_try' ? 0 : ($m[2] === 'gram_intl' ? 2 : 4)) . ' ₺<';
    }, $html) ?? $html;
    $html = preg_replace_callback('/(<[^>]*\sdata-mk="([a-z0-9_]+):(alis|satis)"[^>]*>)—</u', function ($m) use ($mk) {
        $v = (float) ($mk[$m[2]][$m[3]] ?? 0); if ($v <= 0) return $m[0];
        return $m[1] . hg_num($v, $v < 100 ? 2 : 0) . ' ₺<';
    }, $html) ?? $html;
    $html = preg_replace_callback('/<tr data-mrow="([a-z0-9_]+)">(.*?)<\/tr>/us', function ($m) use ($mk) {
        $it = $mk[$m[1]] ?? null; if (!$it) return $m[0];
        $dec = $it['satis'] < 100 ? (($it['unit'] ?? '') === 'döviz' ? 3 : 2) : 0; $cur = ($it['unit'] ?? '') === 'dolar' ? ' $' : ' ₺';
        $sp = $it['alis'] > 0 && $it['satis'] > $it['alis'] ? '%' . hg_num(($it['satis'] - $it['alis']) / $it['satis'] * 100, 1) : '—';
        $row = str_replace(['<td data-a>—</td>', '<td data-s>—</td>', '<td data-m>—</td>'],
            ['<td data-a>' . hg_num((float) $it['alis'], $dec) . $cur . '</td>', '<td data-s>' . hg_num((float) $it['satis'], $dec) . $cur . '</td>', '<td data-m>' . $sp . '</td>'], $m[2]);
        return '<tr data-mrow="' . $m[1] . '">' . $row . '</tr>';
    }, $html) ?? $html;
    $html = preg_replace_callback('/<tr data-row="([a-z0-9_]+)">(.*?)<\/tr>/us', function ($m) use ($types) {
        $t = $types[$m[1]] ?? null; if (!$t) return $m[0];
        $row = str_replace(['<td data-has>—</td>', '<td data-val>—</td>'],
            ['<td data-has>' . hg_num((float) $t['has_gram'], 3) . ' g</td>', '<td data-val>' . hg_num((float) $t['has_value'], 2) . ' ₺</td>'], $m[2]);
        return '<tr data-row="' . $m[1] . '">' . $row . '</tr>';
    }, $html) ?? $html;
    if (!empty($c['piyasa_time'])) $html = str_replace('<span data-mk-time>yükleniyor</span>', '<span data-mk-time>Güncelleme ' . htmlspecialchars(substr((string) $c['piyasa_time'], 11, 5)) . '</span>', $html);
    return $html;
}

/** Sunucuda tarih: "22 Kasım 2026 05:12" biçimi. */
function hg_updated_text(): string {
    $c = hg_cache(); if (!$c || empty($c['updated_at'])) return '';
    try { $d = new DateTimeImmutable((string) $c['updated_at']); } catch (Exception $e) { return ''; }
    $ay = ['', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
    return $d->format('j') . ' ' . $ay[(int) $d->format('n')] . ' ' . $d->format('Y H:i');
}
