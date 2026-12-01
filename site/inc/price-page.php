<?php
/* Tek altın türü için fiyat sayfası şablonu.
 * Gerekli değişkenler: $ppCanonical, $ppHeading, $ppEyebrow, $ppIntro, $ppKey (piyasa anahtarı), $ppUnit ('gram'|'adet'),
 * $ppQty (tablo miktarları), $ppActive (hesaplayıcı sekmesi), $ppBody (açıklama HTML), $ppRelated ([[url, yazı], ...]). */
require_once __DIR__ . '/layout.php'; require_once __DIR__ . '/calculators.php';
headerPage($ppHeading, '', $ppCanonical);
$ppC = hg_cache(); $ppIt = null;
foreach ((array) ($ppC['piyasa'] ?? []) as $x) if (is_array($x) && ($x['key'] ?? '') === $ppKey) $ppIt = $x;
$ppUpd = hg_updated_text();
$ppLabel = $ppUnit === 'gram' ? 'gram' : 'adet';
?>
<div class="container">
  <header class="page-head"><span class="eyebrow"><?= $ppEyebrow ?></span><h1><?= $ppHeading ?></h1><p><?= $ppIntro ?></p>
    <?php if ($ppUpd): ?><p class="pp-upd">Son güncelleme: <time datetime="<?= htmlspecialchars((string) ($ppC['updated_at'] ?? '')) ?>"><?= $ppUpd ?></time> · fiyatlar sayfa açıkken kendiliğinden yenilenir.</p><?php endif ?>
  </header>
  <div class="pp-cards">
    <div class="pp-card"><span>Satış (alırken)</span><b data-mk="<?= $ppKey ?>:satis">—</b><small>1 <?= $ppLabel ?></small></div>
    <div class="pp-card"><span>Alış (bozdururken)</span><b data-mk="<?= $ppKey ?>:alis">—</b><small>1 <?= $ppLabel ?></small></div>
  </div>
  <div class="calc-layout"><div class="calc-card"><?php calculatorPanels($ppActive); ?></div><?php calculatorResult(); ?></div>
  <article class="seo-copy">
    <?php if ($ppIt): ?>
    <h2><?= $ppUnit === 'gram' ? 'Gramına göre yaklaşık değer' : 'Adedine göre yaklaşık değer' ?></h2>
    <p>Aşağıdaki tablo son fiyatla hesaplanmıştır<?= $ppUpd ? ' (' . $ppUpd . ')' : '' ?>. İşçilik ve kuyumcu makası dahil değildir.</p>
    <div class="table-wrap"><table class="gold-table pp-table"><thead><tr><th>Miktar</th><th>Alırken (satış)</th><th>Bozdururken (alış)</th></tr></thead><tbody>
    <?php foreach ($ppQty as $q): ?><tr><td><?= hg_num((float) $q, 0) ?> <?= $ppLabel ?></td><td><?= hg_num($q * (float) $ppIt['satis'], 0) ?> ₺</td><td><?= hg_num($q * (float) $ppIt['alis'], 0) ?> ₺</td></tr><?php endforeach ?>
    </tbody></table></div>
    <?php endif ?>
    <?= $ppBody ?>
    <h2>İlgili hesaplar</h2>
    <ul class="pp-links"><?php foreach ($ppRelated as [$u, $t]): ?><li><a href="<?= $u ?>"><?= $t ?></a></li><?php endforeach ?></ul>
    <p class="calc-note">Değerler yaklaşıktır, yatırım tavsiyesi değildir. Fiyatların nasıl hesaplandığını <a href="/hakkinda.php">Hakkında ve Yöntem</a> sayfasında anlatıyoruz.</p>
  </article>
</div>
<?php footerPage();
