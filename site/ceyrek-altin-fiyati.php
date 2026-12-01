<?php
$ppCanonical = 'ceyrek-altin-fiyati.php';
$ppHeading = 'Çeyrek altın fiyatı bugün';
$ppEyebrow = 'Canlı çeyrek altın fiyatı';
$ppIntro = 'Çeyrek altının bugünkü alış ve satış değeri, 1 ile 20 adet arası yaklaşık tutarlar ve kaç çeyrek alınır hesabı.';
$ppKey = 'ceyrek'; $ppUnit = 'adet'; $ppActive = 'money';
$ppQty = [1, 2, 5, 10, 20];
$ppBody = '<h2>Çeyrek altın kaç gram, içinde ne kadar has altın var?</h2>
<p>Çeyrek altın <strong>1,75 gram</strong> ağırlığında ve <strong>22 ayar (0,916 milyem)</strong> saflıktadır. Bu yüzden bir çeyreğin içinde yaklaşık <strong>1,603 gram has altın</strong> bulunur (1,75 × 0,916). Ayrıntılı ağırlık tablosu <a href="/ceyrek-altin-kac-gram.php">çeyrek altın kaç gram</a> sayfasındadır.</p>
<h2>Çeyrek altın fiyatı nasıl hesaplanır?</h2>
<p>Çeyreğin değeri has altın içeriği üzerinden hesaplanır: <strong>çeyrek altın = has altın gram fiyatı × 1,75 × 0,916</strong>. Yarım altın bunun iki katı (3,50 g), tam altın dört katı (7,00 g) ağırlıktadır; ata / cumhuriyet altını ise 7,216 gramdır.</p>
<h2>Kuyumcudaki çeyrek fiyatı neden farklı olabilir?</h2>
<p>Burada gösterilen değer has altın karşılığına dayanır. Kuyumcular çeyrek satarken üretim (darp) farkını ve kendi makaslarını ekler; eski tarihli ya da kulpu takılmış çeyreklerde bozdururken daha düşük fiyat verilebilir. Alırken ödeyeceğiniz tutarı karşılaştırmak için satış, bozdururken eline geçecek tutar için alış sütununa bakın.</p>
<h2>Param kaç çeyrek eder?</h2>
<p>Bütçenizi çeyreğin satış fiyatına bölerek kaç adet alabileceğinizi bulursunuz: <strong>adet = bütçe ÷ çeyrek satış fiyatı</strong> (aşağı yuvarlanır). Yukarıdaki hesaplayıcı bunu sizin için yapar ve artan tutarı da gösterir.</p>';
$ppRelated = [['/tl-kac-ceyrek.php', 'TL kaç çeyrek eder?'], ['/dugun-takisi-hesaplama.php', 'Düğün takısı hesaplama'], ['/gram-altin.php', 'Gram altın fiyatı'], ['/zekat-hesaplama.php', 'Altın zekâtı hesaplama']];
require __DIR__ . '/inc/price-page.php';
