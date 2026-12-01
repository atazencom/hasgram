<?php
function goldOptions(bool $withAyar = false): string {
    $types = ['ceyrek' => 'Çeyrek altın', 'yarim' => 'Yarım altın', 'tam' => 'Tam altın', 'cumhuriyet' => 'Ata / Cumhuriyet', 'resat' => 'Reşat altını', 'gremse' => 'Gremse (2,5’lik)', 'gram' => 'Gram altın (24 ayar)'];
    if ($withAyar) $types += ['bilezik22' => '22 ayar (gram)', 'ayar18' => '18 ayar (gram)', 'ayar14' => '14 ayar (gram)'];
    $o = '';
    foreach ($types as $k => $l) $o .= '<option value="' . $k . '">' . $l . '</option>';
    return $o;
}

function calculatorPanels(string $active = 'money'): void {
    $tabs = ['money' => 'Param kaç altın eder?', 'value' => 'Altınım kaç TL?', 'kar' => 'Kâr / zarar', 'birikim' => 'Birikim planı', 'iscilik' => 'Bilezik ve takı', 'convert' => 'Dönüştür', 'basket' => 'Karışık sepet', 'doviz' => 'Döviz ile', 'gumus' => 'Gümüş'];
    ?>
<div class="tabs wrap" role="tablist"><?php foreach ($tabs as $k => $label): ?><button type="button" role="tab" class="tab<?= $active === $k ? ' active' : '' ?>" data-tab="<?= $k ?>-panel" data-hash="<?= $k ?>"><?= $label ?></button><?php endforeach ?></div>

<section id="money-panel" class="panel<?= $active === 'money' ? ' active' : '' ?>">
  <?php moneyInput('money', 'Bütçen', '10000') ?>
  <p class="calc-note">Satış fiyatıyla (kuyumcudan alırken ödediğin) hesaplanır; alınabilecek tam adet ve artan para gösterilir.</p>
</section>

<section id="value-panel" class="panel<?= $active === 'value' ? ' active' : '' ?>">
  <label class="field"><span class="field-label">Altın türü</span><select id="goldType"><?= goldOptions(true) ?></select></label>
  <label class="field"><span class="field-label">Adet ya da gram</span><span class="input-wrap big"><input id="quantity" inputmode="decimal" value="1"><b>adet</b></span></label>
  <p class="calc-note">Bozdurursan eline geçecek tutar alış fiyatıyla, yeniden almak istersen ödeyeceğin satış fiyatıyla gösterilir.</p>
</section>

<section id="kar-panel" class="panel<?= $active === 'kar' ? ' active' : '' ?>">
  <label class="field"><span class="field-label">Altın türü</span><select id="karType"><?= goldOptions(true) ?></select></label>
  <label class="field"><span class="field-label">Adet ya da gram</span><span class="input-wrap"><input id="karQty" inputmode="decimal" value="5"><b>adet</b></span></label>
  <label class="field"><span class="field-label">Toplam ne kadara aldın?</span><span class="input-wrap"><input id="karPaid" inputmode="decimal" value="40.000"><b>₺</b></span></label>
</section>

<section id="birikim-panel" class="panel<?= $active === 'birikim' ? ' active' : '' ?>">
  <label class="field"><span class="field-label">Hedef</span><select id="birikimType"><?= goldOptions() ?></select></label>
  <label class="field"><span class="field-label">Kaç tane?</span><span class="input-wrap"><input id="birikimQty" inputmode="decimal" value="10"><b>adet</b></span></label>
  <label class="field"><span class="field-label">Ayda ne kadar ayırabilirsin?</span><span class="input-wrap"><input id="birikimMonthly" inputmode="decimal" value="5.000"><b>₺</b></span></label>
  <label class="field"><span class="field-label">Elinde hazır olan (isteğe bağlı)</span><span class="input-wrap"><input id="birikimHave" inputmode="decimal" value="0"><b>₺</b></span></label>
  <p class="calc-note">Bugünkü satış fiyatıyla hesaplanır; fiyat değiştikçe süre de değişir.</p>
</section>

<section id="iscilik-panel" class="panel<?= $active === 'iscilik' ? ' active' : '' ?>">
  <label class="field"><span class="field-label">Ayar</span><select id="iscAyar"><option value="bilezik22">22 ayar</option><option value="ayar18">18 ayar</option><option value="ayar14">14 ayar</option><option value="gram">24 ayar</option></select></label>
  <label class="field"><span class="field-label">Ağırlık</span><span class="input-wrap"><input id="iscGram" inputmode="decimal" value="20"><b>gram</b></span></label>
  <label class="field"><span class="field-label">İşçilik</span><span class="input-wrap"><input id="iscPct" inputmode="decimal" value="8"><b>%</b></span></label>
  <p class="calc-note">Kuyumcunun söylediği işçilik oranını yaz. Bozdururken işçilik genelde geri alınmaz.</p>
</section>

<section id="convert-panel" class="panel<?= $active === 'convert' ? ' active' : '' ?>">
  <label class="field"><span class="field-label">Elindeki</span><select id="convertType"><?= goldOptions(true) ?></select></label>
  <label class="field"><span class="field-label">Adet ya da gram</span><span class="input-wrap big"><input id="convertQty" inputmode="decimal" value="4"><b>birim</b></span></label>
</section>

<section id="basket-panel" class="panel<?= $active === 'basket' ? ' active' : '' ?>">
  <p class="calc-note">Elindeki ya da takılan altınları gir, toplamı anında gör.</p>
  <?php foreach ([['tam', 'Tam altın', 'adet'], ['yarim', 'Yarım altın', 'adet'], ['ceyrek', 'Çeyrek altın', 'adet'], ['cumhuriyet', 'Ata / Cumhuriyet', 'adet'], ['gram', 'Gram altın', 'adet'], ['bilezik22', '22 ayar bilezik', 'gram']] as $i): ?>
  <label class="field"><span class="field-label"><?= $i[1] ?></span><span class="input-wrap"><input data-basket="<?= $i[0] ?>" inputmode="decimal" value="0"><b><?= $i[2] ?></b></span></label>
  <?php endforeach ?>
</section>

<section id="doviz-panel" class="panel<?= $active === 'doviz' ? ' active' : '' ?>">
  <label class="field"><span class="field-label">Para birimi</span><select id="dovizCur"><option value="usd">Dolar</option><option value="eur">Euro</option><option value="gbp">Sterlin</option><option value="chf">İsviçre frangı</option></select></label>
  <label class="field"><span class="field-label">Tutar</span><span class="input-wrap big"><input id="dovizAmt" inputmode="decimal" value="1.000"><b data-cur-sym>$</b></span></label>
  <p class="calc-note">Önce dövizi alış fiyatından TL'ye çevirir, sonra altının satış fiyatıyla böler.</p>
</section>

<section id="gumus-panel" class="panel<?= $active === 'gumus' ? ' active' : '' ?>">
  <label class="field"><span class="field-label">Gümüş</span><span class="input-wrap big"><input id="gumusGram" inputmode="decimal" value="100"><b>gram</b></span></label>
  <label class="field"><span class="field-label">ya da bütçen</span><span class="input-wrap"><input id="gumusTl" inputmode="decimal" value="5.000"><b>₺</b></span></label>
</section>
<?php }

function calculatorResult(): void { ?>
<aside class="result-card" aria-live="polite">
  <span class="eyebrow"><span class="live-dot"></span>Canlı fiyatla sonuç</span>
  <div id="money-results">
    <div id="moneyResult" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>Çeyrek altın</span><b data-result="ceyrek">—</b></div>
      <div class="result-row"><span>Gram altın</span><b data-result="gram">—</b></div>
      <div class="result-row"><span>Yarım altın</span><b data-result="yarim">—</b></div>
      <div class="result-row"><span>Tam altın</span><b data-result="tam">—</b></div>
      <div class="result-row"><span>Ata / Cumhuriyet</span><b data-result="cumhuriyet">—</b></div>
    </div>
  </div>
  <div id="value-results">
    <span class="rlabel">Bozdurursan</span><div id="goldValue" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>Yeniden almak istersen</span><b id="goldBuy">—</b></div>
      <div class="result-row"><span>İçindeki saf altın</span><b id="pureGram">—</b></div>
    </div>
  </div>
  <div id="kar-results">
    <span class="rlabel">Bugün bozdurursan</span><div id="karNow" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>Fark</span><b id="karDiff">—</b></div>
      <div class="result-row"><span>Yüzde</span><b id="karPct">—</b></div>
    </div>
  </div>
  <div id="birikim-results">
    <span class="rlabel">Hedefe ulaşma süresi</span><div id="birikimMonths" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>Hedefin bugünkü tutarı</span><b id="birikimTotal">—</b></div>
      <div class="result-row"><span>Her ay alabileceğin</span><b id="birikimPerMonth">—</b></div>
    </div>
  </div>
  <div id="iscilik-results">
    <span class="rlabel">Yaklaşık fiyat</span><div id="iscTotal" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>İçindeki altın (has fiyatla)</span><b id="iscGold">—</b></div>
      <div class="result-row"><span>İşçilik</span><b id="iscLabor">—</b></div>
      <div class="result-row"><span>Bozdurursan (alış)</span><b id="iscSell">—</b></div>
    </div>
  </div>
  <div id="convert-results">
    <div id="convertResult" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>Bugünkü değeri (alış)</span><b id="convertValue">—</b></div>
      <div class="result-row"><span>Çeyrek karşılığı</span><b id="convertQuarter">—</b></div>
      <div class="result-row"><span>Tam karşılığı</span><b id="convertFull">—</b></div>
      <div class="result-row"><span>Gram altın (24 ayar)</span><b id="convertGram">—</b></div>
    </div>
  </div>
  <div id="basket-results">
    <span class="rlabel">Bozdurursan</span><div id="basketValue" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>Satış fiyatıyla</span><b id="basketBuy">—</b></div>
      <div class="result-row"><span>Saf altın</span><b id="basketPure">—</b></div>
    </div>
  </div>
  <div id="doviz-results">
    <span class="rlabel">TL karşılığı</span><div id="dovizTl" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>Gram altın</span><b id="dovizGram">—</b></div>
      <div class="result-row"><span>Çeyrek</span><b id="dovizCeyrek">—</b></div>
      <div class="result-row"><span>Tam</span><b id="dovizTam">—</b></div>
    </div>
  </div>
  <div id="gumus-results">
    <span class="rlabel">Gümüşün değeri (alış)</span><div id="gumusValue" class="result-main">—</div>
    <div class="result-list">
      <div class="result-row"><span>Satın almak istersen</span><b id="gumusBuy">—</b></div>
      <div class="result-row"><span>Bütçenle alabileceğin</span><b id="gumusCan">—</b></div>
      <div class="result-row"><span>Gram gümüş alış / satış</span><b id="gumusPrice">—</b></div>
    </div>
  </div>
  <p class="calc-note"><span data-age-text>yükleniyor</span></p>
  <?php calcNote() ?>
</aside>
<?php }
