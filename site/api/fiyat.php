<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Cache-Control: public, max-age=20, stale-if-error=86400');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }

// EVDS anahtar dosyası: EVDS_ENV_PATH ortam değişkeni ya da depo kökündeki .env (public_html dışında tutun)
define('EVDS_ENV_PATH', getenv('EVDS_ENV_PATH') ?: dirname(__DIR__, 2) . '/.env');
const CACHE_TTL = 20;
const OUNCE_GRAMS = 31.1035;
const DATA_DIR = __DIR__ . '/../data';
const CACHE_FILE = DATA_DIR . '/fiyat-cache.json';
const HISTORY_FILE = DATA_DIR . '/gecmis.json';
const INTRADAY_FILE = DATA_DIR . '/gun.json';

function respond(array $body, int $status = 200): never {
    http_response_code($status);
    echo json_encode($body, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRESERVE_ZERO_FRACTION);
    exit;
}
function readJson(string $path): ?array {
    if (!is_file($path)) return null;
    $value = json_decode((string) @file_get_contents($path), true);
    return is_array($value) ? $value : null;
}
function atomicJson(string $path, array $data): bool {
    if (!is_dir(dirname($path)) && !@mkdir(dirname($path), 0755, true) && !is_dir(dirname($path))) return false;
    $tmp = @tempnam(dirname($path), '.tmp-');
    if ($tmp === false) return false;
    $ok = @file_put_contents($tmp, json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT), LOCK_EX) !== false;
    if ($ok) { @chmod($tmp, 0644); $ok = @rename($tmp, $path); }
    if (!$ok) @unlink($tmp);
    return $ok;
}
function fetchUrl(string $url, array $headers = []): ?string {
    $ch = curl_init($url);
    curl_setopt_array($ch, [CURLOPT_RETURNTRANSFER => true, CURLOPT_FOLLOWLOCATION => true,
        CURLOPT_CONNECTTIMEOUT => 5, CURLOPT_TIMEOUT => 12, CURLOPT_HTTPHEADER => $headers,
        CURLOPT_USERAGENT => 'Hasgram/1.0 (+https://hasgram.com.tr)']);
    $body = curl_exec($ch); $code = (int) curl_getinfo($ch, CURLINFO_RESPONSE_CODE); curl_close($ch);
    return is_string($body) && $code >= 200 && $code < 300 ? $body : null;
}
function tcmbRates(): ?array {
    $file = DATA_DIR . '/tcmb-kur.json';
    $cached = readJson($file);
    if ($cached && isset($cached['usd_try_buy']) && time() - (int)($cached['_at'] ?? 0) < 1800) { unset($cached['_at']); return $cached; }
    $raw = fetchUrl('https://www.tcmb.gov.tr/kurlar/today.xml');
    if ($raw === null) { if ($cached) { unset($cached['_at']); return $cached; } return null; }
    libxml_use_internal_errors(true); $xml = simplexml_load_string($raw);
    if ($xml === false) return null;
    $out = ['as_of' => (string) $xml['Tarih']];
    foreach (['USD' => 'usd_try', 'EUR' => 'eur_try', 'GBP' => 'gbp_try'] as $code => $key) {
        $nodes = $xml->xpath("//Currency[@CurrencyCode='$code']");
        if (!$nodes) return null;
        $sell = (float) str_replace(',', '.', (string) $nodes[0]->ForexSelling);
        $buy = (float) str_replace(',', '.', (string) $nodes[0]->ForexBuying);
        $out[$key] = $sell > 0 ? $sell : $buy;
        $out[$key . '_buy'] = $buy; $out[$key . '_sell'] = $sell;
    }
    atomicJson($file, $out + ['_at' => time()]);
    return $out;
}
function evdsKey(): ?string {
    if (!is_readable(EVDS_ENV_PATH)) return null;
    foreach (file(EVDS_ENV_PATH, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) ?: [] as $line) {
        if (str_starts_with(trim($line), 'EVDS_API_KEY=')) {
            $value = trim(substr(trim($line), 13), " \t\n\r\0\x0B\"'");
            return $value !== '' ? $value : null;
        }
    }
    return null;
}
function evdsGold(string $key): ?array {
    $end = new DateTimeImmutable('today', new DateTimeZone('Europe/Istanbul'));
    $start = $end->modify('-14 days');
    $path = '/service/evds/series=TP.MK.KUL.YTL&startDate=' . $start->format('d-m-Y') . '&endDate=' . $end->format('d-m-Y') . '&type=json';
    foreach (['https://evds2.tcmb.gov.tr', 'https://evds3.tcmb.gov.tr'] as $base) {
        $raw = fetchUrl($base . $path, ['key: ' . $key, 'Accept: application/json']);
        $json = $raw ? json_decode($raw, true) : null;
        $items = is_array($json) ? ($json['items'] ?? $json['Items'] ?? null) : null;
        if (!is_array($items)) continue;
        for ($i = count($items) - 1; $i >= 0; $i--) {
            $row = $items[$i]; $value = $row['TP_MK_KUL_YTL'] ?? $row['TP.MK.KUL.YTL'] ?? null;
            $number = (float) str_replace(',', '.', (string) $value);
            if ($number > 0) return ['gram_has' => $number, 'as_of' => (string) ($row['Tarih'] ?? $row['DATE'] ?? '')];
        }
    }
    return null;
}
function ticker(string $pair): ?array {
    $raw = fetchUrl('https://api.btcturk.com/api/v2/ticker?pairSymbol=' . rawurlencode($pair));
    $json = $raw ? json_decode($raw, true) : null;
    $row = is_array($json) && ($json['success'] ?? false) ? ($json['data'][0] ?? null) : null;
    if (!is_array($row)) return null;
    $last = (float) ($row['last'] ?? 0); $ask = (float) ($row['ask'] ?? 0);
    $price = $ask > 0 ? $ask : $last;
    $open = (float) ($row['open'] ?? 0);
    $daily = isset($row['daily']) ? (float)$row['daily'] : ($open > 0 ? $price - $open : 0);
    $dailyPercent = isset($row['dailyPercent']) ? (float)$row['dailyPercent'] : ($open > 0 ? ($price / $open - 1) * 100 : 0);
    return ['price'=>$price, 'open'=>$open, 'daily'=>$daily, 'dailyPercent'=>$dailyPercent,
        'high'=>(float)($row['high'] ?? 0), 'low'=>(float)($row['low'] ?? 0), 'timestamp'=>(int)($row['timestamp'] ?? 0),
        'bid'=>(float)($row['bid'] ?? 0), 'ask'=>$ask];
}
function types(float $gram, ?float $openGram = null, ?float $changePct = null): array {
    $defs = [
        ['gram', 'Gram Altın (24 Ayar)', 1.0, .995], ['ceyrek', 'Çeyrek Altın', 1.75, .916],
        ['yarim', 'Yarım Altın', 3.5, .916], ['tam', 'Tam Altın', 7.0, .916],
        ['cumhuriyet', 'Cumhuriyet / Ata Altını', 7.216, .916], ['resat', 'Reşat Altını', 7.216, .916],
        ['gremse', 'Gremse (2,5’lik)', 18.04, .916], ['bilezik22', '22 Ayar Bilezik (1 g)', 1.0, .916],
        ['ayar18', '18 Ayar Altın (1 g)', 1.0, .750], ['ayar14', '14 Ayar Altın (1 g)', 1.0, .585],
    ];
    return array_map(function($d) use ($gram, $openGram, $changePct) {
        $factor = $d[2] * $d[3];
        $row = ['key'=>$d[0], 'name'=>$d[1], 'gram'=>$d[2], 'milyem'=>$d[3],
            'has_gram'=>round($factor, 4), 'has_value'=>round($factor*$gram, 2)];
        if ($openGram !== null && $openGram > 0) {
            $row['change_pct'] = round((float)$changePct, 4);
            $row['prev_value'] = round($factor*$openGram, 2);
        }
        return $row;
    }, $defs);
}
function saveHistory(array $data): void {
    $history = readJson(HISTORY_FILE) ?? [];
    $date = DateTimeImmutable::createFromFormat('d.m.Y', (string) $data['as_of'])?->format('Y-m-d') ?: substr((string)$data['updated_at'], 0, 10);
    $history[$date] = ['date'=>$date, 'gram_has'=>(float)$data['gram_has'], 'source'=>$data['source']];
    ksort($history); if (count($history) > 730) $history = array_slice($history, -730, null, true);
    atomicJson(HISTORY_FILE, $history);
}
function saveIntraday(array $data): void {
    $points = readJson(INTRADAY_FILE) ?? [];
    $now = time();
    $points = array_values(array_filter($points, fn($p) => isset($p['time']) && strtotime((string)$p['time']) >= $now - 86400));
    $last = $points ? end($points) : null;
    if (!$last || $now - strtotime((string)$last['time']) >= 60) {
        $points[] = ['time'=>$data['updated_at'], 'gram_has'=>(float)$data['gram_has']];
    }
    if (count($points) > 1440) $points = array_slice($points, -1440);
    atomicJson(INTRADAY_FILE, $points);
}

/** gold-api.com anlık ons fiyatı (USD). Ücretsiz, ticari kullanım serbest (gold-api.com/terms md. 9). 60 sn önbellek. */
function goldApi(string $sym): ?array {
    $file = DATA_DIR . '/goldapi-' . preg_replace('/\W/', '', $sym) . '.json';
    $c = readJson($file);
    if ($c && time() - (int)($c['_at'] ?? 0) < 60) return $c;
    $raw = fetchUrl('https://api.gold-api.com/price/' . rawurlencode($sym));
    $j = $raw ? json_decode($raw, true) : null;
    $price = is_array($j) ? (float)($j['price'] ?? 0) : 0;
    if ($price <= 0) return ($c && time() - (int)($c['_at'] ?? 0) < 3600) ? $c : null;
    $out = ['price' => $price, 'updated' => (string)($j['updatedAt'] ?? ''), '_at' => time()];
    atomicJson($file, $out);
    return $out;
}

/** Alış/satış listesi: ons fiyatı (gold-api.com) × TCMB döviz alış / satış kuru.
 *  Yani makas TCMB kur makasıdır, kuyumcu makası değildir. Kuyumcu fiyat beslemesi kullanılmaz. */
function marketFeed(?array $xau, ?array $xag, ?array $rates): ?array {
    $out = [];
    $ub = (float)($rates['usd_try_buy'] ?? 0); $us = (float)($rates['usd_try_sell'] ?? 0);
    if ($xau && $ub > 0 && $us > 0) {
        $gb = $xau['price'] * $ub / OUNCE_GRAMS; $ga = $xau['price'] * $us / OUNCE_GRAMS;
        $defs = [['has','Has altın',1.0,1.0,'gram'], ['gram','Gram altın',1.0,.995,'adet'], ['ceyrek','Çeyrek altın',1.75,.916,'adet'],
            ['yarim','Yarım altın',3.5,.916,'adet'], ['tam','Tam altın (teklik)',7.0,.916,'adet'], ['ata','Ata / Cumhuriyet',7.216,.916,'adet'],
            ['resat','Reşat altını',7.216,.916,'adet'], ['gremse','Gremse',18.04,.916,'adet'], ['bilezik22','22 ayar bilezik',1.0,.916,'gram'],
            ['ayar18','18 ayar',1.0,.750,'gram'], ['ayar14','14 ayar',1.0,.585,'gram']];
        foreach ($defs as [$key, $name, $g, $m, $unit]) {
            $out[] = ['key'=>$key, 'name'=>$name, 'unit'=>$unit, 'alis'=>round($gb*$g*$m, 2), 'satis'=>round($ga*$g*$m, 2)];
        }
        $out[] = ['key'=>'ons_usd', 'name'=>'Ons altın ($)', 'unit'=>'dolar', 'alis'=>round($xau['price'], 2), 'satis'=>round($xau['price'], 2)];
    }
    if ($xag && $ub > 0 && $us > 0) {
        $out[] = ['key'=>'gumus', 'name'=>'Gümüş', 'unit'=>'gram', 'alis'=>round($xag['price']*$ub/OUNCE_GRAMS, 2), 'satis'=>round($xag['price']*$us/OUNCE_GRAMS, 2)];
    }
    if ($rates) foreach ([['usd','Dolar'],['eur','Euro'],['gbp','Sterlin']] as [$k, $n]) {
        $b = (float)($rates[$k . '_try_buy'] ?? 0); $sl = (float)($rates[$k . '_try_sell'] ?? 0);
        if ($b > 0 && $sl > 0) $out[] = ['key'=>$k, 'name'=>$n, 'unit'=>'döviz', 'alis'=>round($b, 4), 'satis'=>round($sl, 4)];
    }
    $time = null;
    if ($xau && $xau['updated']) { try { $time = (new DateTimeImmutable($xau['updated']))->setTimezone(new DateTimeZone('Europe/Istanbul'))->format('Y-m-d H:i:s'); } catch (Exception $e) {} }
    return $out ? ['items' => $out, 'time' => $time] : null;
}

/** BtcTurk PAXG/TRY mumları → gram has (gerçek geçmiş). $res: 15, 60, 240 ya da 1D. */
function klines(string $res, int $seconds, int $ttl): ?array {
    $file = DATA_DIR . '/seri-' . preg_replace('/\W/', '', $res) . '-' . $seconds . '.json';
    $cached = readJson($file);
    if ($cached && time() - (int)($cached['_at'] ?? 0) < $ttl) return $cached['points'];
    $to = time(); $from = $to - $seconds;
    $raw = fetchUrl("https://graph-api.btcturk.com/v1/klines/history?symbol=PAXGTRY&resolution={$res}&from={$from}&to={$to}");
    $d = $raw ? json_decode($raw, true) : null;
    if (!is_array($d) || ($d['s'] ?? '') !== 'ok' || empty($d['t'])) return $cached['points'] ?? null;
    $tz = new DateTimeZone('Europe/Istanbul'); $pts = [];
    foreach ($d['t'] as $i => $t) {
        $c = (float)($d['c'][$i] ?? 0); if ($c <= 0) continue;
        $pts[] = ['time' => (new DateTimeImmutable('@' . (int)$t))->setTimezone($tz)->format(DATE_ATOM), 'gram_has' => round($c / OUNCE_GRAMS, 2)];
    }
    atomicJson($file, ['_at' => time(), 'points' => $pts]);
    return $pts;
}
const SERIES = ['1g' => ['15', 86400, 120], '1h' => ['60', 7 * 86400, 600], '1a' => ['240', 31 * 86400, 1800], '3a' => ['1D', 92 * 86400, 3600], '1y' => ['1D', 366 * 86400, 3600]];

function scaled(array $pts, ?array $cached): array { $r = (float)($cached['chart_ratio'] ?? 1); if ($r <= 0 || abs($r - 1) < 1e-6) return $pts; return array_map(fn($p) => ['time' => $p['time'], 'gram_has' => round($p['gram_has'] * $r, 2)], $pts); }
$cached = readJson(CACHE_FILE);
if (isset($_GET['seri'])) {
    $key = (string)$_GET['seri']; if (!isset(SERIES[$key])) respond(['error' => 'Geçersiz seri. 1g, 1h, 1a, 3a, 1y'], 400);
    [$res, $sec, $ttl] = SERIES[$key]; $pts = scaled(klines($res, $sec, $ttl) ?? [], $cached);
    respond(['updated_at' => $cached['updated_at'] ?? null, 'seri' => $key, 'count' => count($pts), 'points' => $pts]);
}
if (isset($_GET['gecmis'])) {
    $pts = scaled(klines('1D', 366 * 86400, 3600) ?? [], $cached);
    if ($pts) { $history = array_map(fn($p) => ['date' => substr($p['time'], 0, 10), 'gram_has' => $p['gram_has']], $pts); }
    else { $history = array_values(readJson(HISTORY_FILE) ?? []); }
    respond(['updated_at' => $cached['updated_at'] ?? null, 'count' => count($history), 'history' => $history]);
}
if (isset($_GET['gun'])) {
    $points = scaled(klines('15', 86400, 120) ?? [], $cached);
    if (!$points) {
        $points = readJson(INTRADAY_FILE) ?? []; $cutoff = time() - 86400;
        $points = array_values(array_filter($points, fn($p) => isset($p['time'], $p['gram_has']) && strtotime((string)$p['time']) >= $cutoff));
    }
    respond(['updated_at' => $cached['updated_at'] ?? null, 'count' => count($points), 'points' => $points]);
}
if ($cached && (time() - (int)($cached['_cached_at'] ?? 0)) < CACHE_TTL) { unset($cached['_cached_at']); respond($cached); }
$lock = DATA_DIR . '/.yenileniyor';
if ($cached && (time() - (int)($cached['_cached_at'] ?? 0)) < 600 && function_exists('fastcgi_finish_request')) {
    $out = $cached; unset($out['_cached_at']);
    http_response_code(200);
    echo json_encode($out, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRESERVE_ZERO_FRACTION);
    fastcgi_finish_request();
    if (is_file($lock) && time() - filemtime($lock) < 30) exit;
    @touch($lock); define('HG_BACKGROUND', true);
}

$rates = tcmbRates(); $gold = null; $source = 'tcmb'; $asOf = $rates['as_of'] ?? ''; $paxg = ticker('PAXGTRY');
$key = evdsKey(); if ($key !== null) $gold = evdsGold($key);
if ($gold) { $gram = $gold['gram_has']; $asOf = $gold['as_of'] ?: $asOf; $ons = $gram * OUNCE_GRAMS; }
else {
    $usdt = ticker('USDTTRY');
    if ($paxg && $usdt) { $source='btcturk'; $ons=$paxg['price']; $gram=$ons/OUNCE_GRAMS; $asOf=(new DateTimeImmutable('@'.(int)($paxg['timestamp']/1000)))->setTimezone(new DateTimeZone('Europe/Istanbul'))->format('d.m.Y'); }
}
$paxgGram = $paxg ? $paxg['price'] / OUNCE_GRAMS : null;
// Ana fiyat uluslararası: gold-api.com ons (USD) × TCMB dolar orta kuru. Yoksa BtcTurk PAXG/TRY.
$xau = goldApi('XAU'); $xag = goldApi('XAG');
$usdMid = $rates ? (((float)($rates['usd_try_buy'] ?? 0) + (float)($rates['usd_try_sell'] ?? 0)) / 2) : 0;
if ($xau && $usdMid > 0) {
    $gram = $xau['price'] * $usdMid / OUNCE_GRAMS; $ons = $gram * OUNCE_GRAMS; $source = 'goldapi';
    $asOf = (new DateTimeImmutable('now', new DateTimeZone('Europe/Istanbul')))->format('d.m.Y');
} elseif ($paxg && $paxg['bid'] > 0 && $paxg['ask'] > 0) {
    $gram = ($paxg['bid'] + $paxg['ask']) / 2 / OUNCE_GRAMS; $ons = $gram * OUNCE_GRAMS; $source = 'btcturk';
    $asOf = (new DateTimeImmutable('@'.(int)($paxg['timestamp']/1000)))->setTimezone(new DateTimeZone('Europe/Istanbul'))->format('d.m.Y');
}
$market = marketFeed($xau, $xag, $rates);
$intlGram = isset($gram) ? $gram : null;
if (isset($gram) && $gram > 0 && !$rates && isset($usdt)) { $rates = ['usd_try'=>$usdt['price'], 'eur_try'=>0, 'gbp_try'=>0]; }
if (isset($gram) && $gram > 0 && $rates) {
    $change = null; $openGram = null;
    $ratio = ($paxgGram && $paxgGram > 0) ? $gram / $paxgGram : 1.0;
    if ($paxg && $paxg['open'] > 0) {
        $openGram = $paxg['open'] / OUNCE_GRAMS * $ratio;
        $change = ['open'=>round($openGram,2), 'daily'=>round($paxg['daily']/OUNCE_GRAMS*$ratio,2),
            'dailyPercent'=>round($paxg['dailyPercent'],4), 'high'=>round($paxg['high']/OUNCE_GRAMS*$ratio,2),
            'low'=>round($paxg['low']/OUNCE_GRAMS*$ratio,2), 'change_source'=>'btcturk'];
    }
    $data = ['updated_at'=>(new DateTimeImmutable('now', new DateTimeZone('Europe/Istanbul')))->format(DATE_ATOM),
        'as_of'=>$asOf, 'source'=>$source, 'rates_source'=>isset($rates['as_of']) ? 'tcmb' : 'btcturk', 'stale'=>false, 'gram_has'=>round($gram,2), 'ons_try'=>round($ons,2),
        'usd_try'=>round((float)$rates['usd_try'],4), 'eur_try'=>round((float)$rates['eur_try'],4), 'gbp_try'=>round((float)$rates['gbp_try'],4),
        'change'=>$change, 'types'=>types($gram, $openGram, $change['dailyPercent'] ?? null),
        'piyasa'=>$market['items'] ?? null, 'piyasa_time'=>$market['time'] ?? null, 'chart_ratio'=>round($ratio, 6), 'gram_intl'=>$intlGram ? round($intlGram, 2) : null];
    if ($xag && $usdMid > 0) { $data['gumus_gram'] = round($xag['price'] * $usdMid / OUNCE_GRAMS, 2); }
    atomicJson(CACHE_FILE, $data + ['_cached_at'=>time()]); saveHistory($data); saveIntraday($data); if (defined('HG_BACKGROUND')) { @unlink($lock); exit; } respond($data);
}
if ($cached) { unset($cached['_cached_at']); $cached['stale']=true; respond($cached); }
respond(['error'=>'Fiyat verisine şu anda ulaşılamıyor.', 'stale'=>true], 503);
