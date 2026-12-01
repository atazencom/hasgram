<?php require __DIR__ . '/inc/layout.php';
$faq = [
    ['Çeyrek altın kaç gram?', 'Çeyrek altın 1,75 gram ağırlığında ve 22 ayardır (0,916 milyem). İçindeki saf altın yaklaşık 1,603 gramdır.'],
    ['Kuyumcudaki fiyat neden farklı?', 'Burada gördüğünüz değer altının içindeki saf altının karşılığıdır. Kuyumcu buna işçilik ve alış-satış farkı ekler; bu fark ürüne ve dükkâna göre değişir.'],
    ['Fiyatlar ne sıklıkla güncelleniyor?', 'Sayfa açıkken fiyatlar 15 saniyede bir yenilenir. Sağ üstte son güncellemeden bu yana geçen süre yazar.'],
];
$schema = json_encode(['@context' => 'https://schema.org', '@graph' => [
    ['@type' => 'WebSite', 'name' => 'Hasgram', 'url' => 'https://hasgram.com.tr/', 'description' => 'Canlı altın fiyatları ve altın hesaplama araçları'],
    ['@type' => 'FAQPage', 'mainEntity' => array_map(fn($f) => ['@type' => 'Question', 'name' => $f[0], 'acceptedAnswer' => ['@type' => 'Answer', 'text' => $f[1]]], $faq)],
]], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
$GLOBALS['noTicker'] = true;
headerPage('Hasgram', 'Bugün gram, çeyrek, yarım, tam ve cumhuriyet altını kaç TL? Canlı fiyatlar ve paranla kaç çeyrek alacağını gösteren hesaplama.', '', $schema);
// [tür anahtarı, ad, not, piyasa anahtarı]
$cards = [['gram', 'Gram altın', '24 ayar', 'gram'], ['ceyrek', 'Çeyrek altın', '1,75 g', 'ceyrek'], ['yarim', 'Yarım altın', '3,50 g', 'yarim'], ['tam', 'Tam altın', '7,00 g', 'tam'], ['cumhuriyet', 'Ata / Cumhuriyet', '7,216 g', 'ata'], ['gremse', 'Gremse', '18,04 g', 'gremse'], ['bilezik22', '22 ayar bilezik', 'gram', 'bilezik22'], ['ayar14', '14 ayar', 'gram', 'ayar14'], ['gumus', 'Gümüş', 'gram', 'gumus']];
$market = [
    'Altın' => [['has', 'Has altın', 'gram'], ['gram', 'Gram altın', '1 g'], ['ceyrek', 'Çeyrek', 'adet'], ['yarim', 'Yarım', 'adet'], ['tam', 'Tam (teklik)', 'adet'], ['ata', 'Ata / Cumhuriyet', 'adet'], ['resat', 'Reşat', 'adet'], ['gremse', 'Gremse', 'adet']],
    'Ayar' => [['bilezik22', '22 ayar bilezik', 'gram'], ['ayar18', '18 ayar', 'gram'], ['ayar14', '14 ayar', 'gram']],
    'Gümüş ve ons' => [['gumus', 'Gümüş', 'gram'], ['ons_usd', 'Ons altın', 'dolar']],
    'Döviz' => [['usd', 'Dolar', ''], ['eur', 'Euro', ''], ['gbp', 'Sterlin', '']],
];
function artOf(string $k): string { return match ($k) { 'gram' => 'bar', 'bilezik22', 'ayar14', 'ayar18' => 'ring', 'gumus' => 'silver', default => 'coin' }; }
$table = [['gram', 'Gram altın', '1 g', '24 ayar · 995'], ['ceyrek', 'Çeyrek altın', '1,75 g', '22 ayar · 916'], ['yarim', 'Yarım altın', '3,50 g', '22 ayar · 916'], ['tam', 'Tam altın', '7,00 g', '22 ayar · 916'], ['cumhuriyet', 'Cumhuriyet / Ata', '7,216 g', '22 ayar · 916'], ['resat', 'Reşat altını', '7,216 g', '22 ayar · 916'], ['gremse', 'Gremse (2,5’lik)', '18,04 g', '22 ayar · 916'], ['bilezik22', '22 ayar bilezik', '1 g', '22 ayar · 916'], ['ayar18', '18 ayar takı', '1 g', '18 ayar · 750'], ['ayar14', '14 ayar takı', '1 g', '14 ayar · 585']];
?>
<div class="container">

<section class="p-hero">
  <div class="p-hero-copy">
    <h1>Bugün Altın<br>Kaç TL?</h1>
    <p class="p-lead"><mark class="mk-pink">Canlı alış ve satış</mark> fiyatlarını izle, paranla <mark class="mk-yellow">kaç çeyrek</mark> alacağını saniyesinde hesapla. Çeyrek, gram, ata, bilezik ve gümüş tek yerde.</p>
    <p class="p-lead">Kayıt yok, ücret yok. Tamamen <mark class="mk-green">ücretsiz.</mark></p>
    <div class="p-actions">
      <a class="btn" href="#hesapla">Param Kaç Çeyrek Eder?</a>
      <a class="btn-link" href="#alis-satis">Alış Satış Tablosu <?= icon('arrow') ?></a>
    </div>
  </div>

  <div class="p-hero-art" aria-hidden="false">
    <div class="coin-stack" aria-hidden="true"><i class="c1"></i><i class="c2"></i><i class="c3"></i></div>
    <div class="phone">
      <div class="phone-notch"></div>
      <div class="phone-body live-card is-loading" data-flash>
        <div class="ph-top"><span class="ph-hi">Has Altın · Gram</span><span class="age" data-age-text>yükleniyor</span></div>
        <div class="big-number" data-num="gram_has" aria-live="polite">—</div>
        <div class="change-line" data-change-main></div>
        <div class="as-line">Alış <b data-mk="has:alis">—</b><span>Satış <b data-mk="has:satis">—</b></span></div>
        <div class="range-tabs" role="tablist" aria-label="Grafik aralığı">
          <button role="tab" data-range="1g" class="active">1G</button><button role="tab" data-range="1h">1H</button><button role="tab" data-range="1a">1A</button><button role="tab" data-range="3a">3A</button><button role="tab" data-range="1y">1Y</button>
        </div>
        <div class="chart" data-chart><div class="chart-skeleton"></div></div>
        <div class="day-range" data-day-range>
          <span>En düşük <b data-low>—</b></span>
          <div class="range-bar"><i data-range-dot></i></div>
          <span>En yüksek <b data-high>—</b></span>
        </div>
        <div class="ph-list">
          <div><span>Çeyrek</span><b data-mk="ceyrek:satis">—</b></div>
          <div><span>Gram Altın</span><b data-mk="gram:satis">—</b></div>
          <div><span>Gümüş</span><b data-mk="gumus:satis">—</b></div>
        </div>
      </div>
    </div>
  </div>
</section>

<div class="p-strip">
  <div class="p-quotes">
    <?php foreach ([['ceyrek', 'Çeyrek'], ['gram', 'Gram'], ['usd', 'Dolar'], ['gumus', 'Gümüş']] as $q): ?>
    <div class="pq" data-flash><span class="pq-name"><?= $q[1] ?></span><span class="pq-v">Alış <b data-mk="<?= $q[0] ?>:alis">—</b></span><span class="pq-v">Satış <b data-mk="<?= $q[0] ?>:satis">—</b></span></div>
    <?php endforeach ?>
  </div>
  <div class="p-stores">
    <?= storeBadges() ?>
  </div>
</div>

</div>

<div class="ticker-band"><div class="ticker" aria-label="Canlı altın fiyatları"><div class="ticker-track" data-ticker><span class="ticker-item ticker-skeleton">Fiyatlar yükleniyor</span></div></div></div>

<div class="container">

<section class="p-section p-intro">
  <div class="p-intro-copy">
    <h2 class="h2">Kuyumcu Tabelasının<br>Sadeliği, Hesap Makinesinin Hızı.</h2>
    <p class="p-text"><mark class="mk-yellow">Hasgram</mark> altının bugünkü fiyatını gösterir, gerisini senin yerine hesaplar. Alış ve satış değerini ayrı ayrı görürsün.</p>
    <p class="p-text"><a href="/hakkinda.php"><mark class="mk-pink">Fiyatın nasıl hesaplandığı açıkça yazar.</mark></a></p>
  </div>
  <div class="p-intro-art" aria-hidden="true">
    <img class="art-kulce" src="/assets/img/uretim/kulce.webp" alt="" width="640" height="631" loading="lazy" decoding="async">
    <img class="art-ceyrek" src="/assets/img/uretim/ceyrek.webp" alt="" width="513" height="520" loading="lazy" decoding="async">
    <img class="art-gumus" src="/assets/img/uretim/gumus.webp" alt="" width="400" height="385" loading="lazy" decoding="async">
  </div>
</section>

<section class="p-trio">
  <div><span class="ti ti-3d"><img src="/assets/img/uretim/ikon-izle.webp" alt="" width="200" height="200" loading="lazy" decoding="async"></span><h3>İzle</h3><p>Gram, çeyrek, ata, bilezik ve gümüşün canlı alış ve satış fiyatı.</p></div>
  <div><span class="ti ti-3d"><img src="/assets/img/uretim/ikon-hesapla.webp" alt="" width="200" height="200" loading="lazy" decoding="async"></span><h3>Hesapla</h3><p>Paran kaç çeyrek eder, altının bugün kaç TL, kâr mı zarar mı.</p></div>
  <div><span class="ti ti-3d"><img src="/assets/img/uretim/ikon-biriktir.webp" alt="" width="200" height="200" loading="lazy" decoding="async"></span><h3>Biriktir</h3><p>Ayda ne kadar ayırırsan hedefine kaç ayda ulaşacağını gör.</p></div>
</section>

<section class="p-section" id="fiyatlar">
  <h2 class="h2">Altın Fiyatları</h2>
  <p class="p-text">Büyük rakam <mark class="mk-pink">satış</mark> (alırken ödediğin), altındaki <mark class="mk-green">alış</mark> (bozdururken aldığın) fiyattır.</p>
  <div class="city-bar">
    <label class="city-pick"><span>Şehrin</span><select data-city aria-label="Şehir seç"><option value="">Türkiye geneli</option></select></label>
    <button type="button" class="city-geo" data-geo><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6.2-7-11.5A7 7 0 0 1 19 9.5C19 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.5"/></svg>Konumumu kullan</button>
    <span class="city-note" data-city-note>Türkiye geneli fiyatlar gösteriliyor.</span>
  </div>
  <div class="price-grid">
    <?php foreach ($cards as $i => $c): ?>
    <article class="price-card is-loading" data-card="<?= $c[0] ?>">
      <div class="pc-head"><span class="art art-<?= artOf($c[0]) ?>" aria-hidden="true"></span><span class="name"><?= $c[1] ?> <small><?= $c[2] ?></small></span><span class="badge" data-badge="<?= $c[0] ?>"></span></div>
      <div class="value" data-num="mk:<?= $c[3] ?>:satis">—</div>
      <div class="pc-foot"><span>Alış <b data-mk="<?= $c[3] ?>:alis">—</b></span><span class="delta" data-delta="<?= $c[0] ?>"></span></div>
      <?php if ($c[0] !== 'gumus'): ?><div class="spark" data-spark="<?= $c[0] ?>"></div><?php else: ?><div class="spark spark-empty"></div><?php endif ?>
    </article>
    <?php endforeach ?>
  </div>
  <div class="fx-row" data-fx>
    <div><span>Dolar</span><b data-num-plain="usd_try">—</b></div>
    <div><span>Euro</span><b data-num-plain="eur_try">—</b></div>
    <div><span>Sterlin</span><b data-num-plain="gbp_try">—</b></div>
    <div><span>Ons Altın</span><b data-num-plain="ons_try">—</b></div>
  </div>
  <?php calcNote() ?>
</section>

<section class="p-split" id="hesapla">
  <div class="p-split-art">
    <div class="phone">
      <div class="phone-notch"></div>
      <div class="phone-body calc-phone">
        <div class="ph-title">Hesapla</div>
        <label class="field"><span class="field-label">Bütçen</span><span class="input-wrap huge"><input id="money" inputmode="decimal" value="25.000" autocomplete="off" aria-label="Bütçe (TL)"><b>₺</b></span></label>
        <div class="quick-amounts" data-quick="money"><button type="button" data-amount="10000">10.000</button><button type="button" data-amount="25000">25.000</button><button type="button" data-amount="50000">50.000</button><button type="button" data-amount="100000">100.000</button></div>
        <div class="qr-row big" data-buy="ceyrek"><span>Çeyrek</span><b class="count">—</b><small class="left">—</small></div>
        <div class="qr-row" data-buy="gram"><span>Gram (24 Ayar)</span><b class="count">—</b><small class="left">—</small></div>
        <div class="qr-row" data-buy="yarim"><span>Yarım</span><b class="count">—</b><small class="left">—</small></div>
        <div class="qr-row" data-buy="tam"><span>Tam</span><b class="count">—</b><small class="left">—</small></div>
        <div class="qr-row" data-buy="cumhuriyet"><span>Cumhuriyet</span><b class="count">—</b><small class="left">—</small></div>
      </div>
    </div>
  </div>
  <div class="p-split-copy">
    <h2 class="h2">Param Ne Kadar<br>Altın Eder?</h2>
    <p class="p-text">Telefondaki kutuya bütçeni yaz. Kaç çeyrek, kaç gram alacağını ve <mark class="mk-yellow">ne kadar para artacağını</mark> anında gör.</p>
    <p class="p-text">Hesap <mark class="mk-pink">satış fiyatıyla</mark> yapılır; kuyumcuda ödeyeceğin tutara en yakın sonuç.</p>
    <a class="btn" href="/hesaplama.php">Tüm Hesaplar</a>
  </div>
</section>

<section class="p-section" id="alis-satis">
  <h2 class="h2">Alış Ve Satış Fiyatları</h2>
  <p class="p-text">Altın ve gümüş uluslararası ons fiyatından, <mark class="mk-green">dolar alış ve satış kuruyla</mark> hesaplanır. Kuyumcu fiyatı işçilik ve makas nedeniyle farklı olabilir.</p>
  <div class="board">
    <div class="board-head">
      <div class="seg" role="tablist"><?php $gi = 0; foreach ($market as $group => $rows): ?><button type="button" role="tab" data-mtab="<?= $gi ?>"<?= $gi === 0 ? ' class="active"' : '' ?>><?= $group ?></button><?php $gi++; endforeach ?></div>
      <span class="board-time"><span class="live-dot"></span><span data-mk-time>yükleniyor</span></span>
    </div>
    <?php $gi = 0; foreach ($market as $group => $rows): ?>
    <table class="gold-table market" data-mgroup="<?= $gi ?>"<?= $gi ? ' hidden' : '' ?>>
      <thead><tr><th><?= $group ?></th><th>Alış</th><th>Satış</th><th>Makas</th></tr></thead>
      <tbody>
      <?php foreach ($rows as $r): ?>
        <tr data-mrow="<?= $r[0] ?>"><td><?= $r[1] ?><?php if ($r[2]): ?> <small><?= $r[2] ?></small><?php endif ?></td><td data-a>—</td><td data-s>—</td><td data-m>—</td></tr>
      <?php endforeach ?>
      </tbody>
    </table>
    <?php $gi++; endforeach ?>
  </div>
</section>

<section class="p-split reverse">
  <div class="p-split-art">
    <div class="phone">
      <div class="phone-notch"></div>
      <div class="phone-body">
        <div class="ph-title">Altınlarım</div>
        <span class="ph-label">Toplam Değer</span>
        <div class="ps-number" data-num="demo_total">—</div>
        <div class="ps-change" data-change-demo></div>
        <div class="ph-list">
          <div><span>5 Çeyrek</span><b data-demo="ceyrek5">—</b></div>
          <div><span>1 Tam</span><b data-demo="tam1">—</b></div>
          <div><span>20 g Bilezik</span><b data-demo="bilezik20">—</b></div>
        </div>
        <div class="ph-goal"><span>Düğün Hedefi · 10 Çeyrek</span><div class="goal-bar"><i style="width:60%"></i></div><small>6 / 10 çeyrek</small></div>
      </div>
    </div>
  </div>
  <div class="p-split-copy">
    <h2 class="h2">Altınların<br>Tek Yerde.</h2>
    <p class="p-text">Elindeki çeyrekleri, bilezikleri bir kez gir; <mark class="mk-yellow">toplam değerini her gün</mark> gör.</p>
    <p class="p-text">Düğünde takılanları deftere yaz, birikim hedefi koy, fiyat istediğin seviyeye gelince <mark class="mk-pink">haber al.</mark></p>
    <div class="p-stores">
      <?= storeBadges('dark-store') ?>
    </div>
  </div>
</section>

<section class="p-section" id="tablo">
  <h2 class="h2">Hangi Altında Ne Kadar Saf Altın Var?</h2>
  <p class="p-text">Son sütun içindeki saf altının has fiyatla bugünkü karşılığıdır; <mark class="mk-pink">işçilik dahil değildir.</mark></p>
  <div class="table-wrap">
    <table class="gold-table">
      <thead><tr><th>Altın</th><th>Ağırlık</th><th>Ayar · milyem</th><th>Saf altın</th><th>Bugünkü değer</th></tr></thead>
      <tbody>
      <?php foreach ($table as $r): ?>
        <tr data-row="<?= $r[0] ?>"><td><?= $r[1] ?></td><td><?= $r[2] ?></td><td><?= $r[3] ?></td><td data-has>—</td><td data-val>—</td></tr>
      <?php endforeach ?>
      </tbody>
    </table>
  </div>
</section>

<section class="p-section split">
  <div>
    <h2 class="h2">Diğer Hesaplar</h2>
    <nav class="tool-grid">
      <?php foreach ([['/tl-kac-ceyrek.php', 'coins', 'TL kaç çeyrek eder?', 'Bütçenle kaç tane alırsın'], ['/ceyrek-altin-kac-gram.php', 'scale', 'Altınım kaç TL?', 'Bugünkü karşılığı'], ['/hesaplama.php#donustur', 'swap', 'Dönüştür', '4 çeyrek kaç tam eder'], ['/dugun-takisi-hesaplama.php', 'gift', 'Düğün takısı', 'Takılanların toplamı'], ['/hesaplama.php#kar', 'trend', 'Kâr / zarar', 'Aldığın altın ne ediyor'], ['/hesaplama.php#birikim', 'target', 'Birikim planı', 'Kaç ayda 10 çeyrek'], ['/hesaplama.php#iscilik', 'ring', 'Bilezik ve takı', 'İşçilikle toplam fiyat'], ['/hesaplama.php#doviz', 'dollar', 'Döviz ile altın', 'Dolar kaç gram eder'], ['/hesaplama.php#gumus', 'wallet', 'Gümüş', 'Gram gümüş hesabı'], ['/zekat-hesaplama.php', 'moon', 'Altın zekâtı', 'Nisap ve %2,5']] as $t): ?>
      <a href="<?= $t[0] ?>"><span class="ti"><?= icon($t[1]) ?></span><span class="tt"><b><?= $t[2] ?></b><small><?= $t[3] ?></small></span></a>
      <?php endforeach ?>
    </nav>
  </div>
  <div>
    <h2 class="h2">Sık Sorulanlar</h2>
    <div class="faq">
      <?php foreach ($faq as $f): ?><details><summary><?= $f[0] ?></summary><p><?= $f[1] ?></p></details><?php endforeach ?>
      <a class="text-link" href="/sss.php">Tüm sorular →</a>
    </div>
  </div>
</section>

</div>
<?php footerPage();
