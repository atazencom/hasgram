<?php
declare(strict_types=1);
// İl bazında altın fiyatları. Veri harici bir toplayıcı tarafından data/iller.json'a yazılır; dosya yoksa boş yanıt döner.
// Yanıtta yalnızca her ilin birincil kaynağının fiyatı ve türü (oda/piyasa) döner; kaynak adı/adresi dönmez.
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Cache-Control: public, max-age=120');

$file = __DIR__ . '/../data/iller.json';
$raw = is_file($file) ? json_decode((string) file_get_contents($file), true) : null;
if (!is_array($raw) || !isset($raw['iller'])) {
    http_response_code(503);
    echo json_encode(['error' => 'il_fiyat_yok', 'iller' => new stdClass()]);
    exit;
}

$out = [];
foreach ($raw['iller'] as $slug => $il) {
    $src = $il['kaynaklar'][0] ?? null;
    if (!$src || empty($src['fiyatlar'])) continue;
    $out[$slug] = [
        'il' => $il['il'],
        'plaka' => $il['plaka'],
        'tur' => $src['tur'],
        'guncelleme' => $src['guncelleme'],
        'eski' => (bool) ($src['eski'] ?? false),
        'fiyatlar' => $src['fiyatlar'],
    ];
}
$one = isset($_GET['il']) ? preg_replace('/[^a-z]/', '', strtolower((string) $_GET['il'])) : '';
if ($one !== '') {
    if (!isset($out[$one])) { http_response_code(404); echo json_encode(['error' => 'il_yok']); exit; }
    echo json_encode(['olusturma' => $raw['olusturma'] ?? null] + $out[$one], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}
echo json_encode(['olusturma' => $raw['olusturma'] ?? null, 'iller' => $out], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
