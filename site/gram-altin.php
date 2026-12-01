<?php
$ppCanonical = 'gram-altin.php';
$ppHeading = 'Gram altın kaç TL?';
$ppEyebrow = 'Canlı gram altın fiyatı';
$ppIntro = 'Gram altının bugünkü alış ve satış fiyatı, 1 gramdan 100 grama yaklaşık değerler ve gram altın hesaplama.';
$ppKey = 'gram'; $ppUnit = 'gram'; $ppActive = 'value';
$ppQty = [1, 5, 10, 20, 50, 100];
$ppBody = '<h2>Gram altın nedir?</h2>
<p>Gram altın, 24 ayar saflıkta basılan 1 gramlık külçe altındır. Hasgram hesaplarında gram altının saflığı <strong>0,995 milyem</strong> kabul edilir; yani 1 gram altının içinde yaklaşık 0,995 gram has (saf) altın bulunur. Bazı darphane ve rafineri ürünleri 0,9999 (999,9) saflıktadır; bu ürünlerin fiyatı has altına daha yakındır.</p>
<h2>Gram altın fiyatı nasıl hesaplanır?</h2>
<p>Gram altın fiyatı, has altının gram fiyatının saflık oranıyla çarpılmasıyla bulunur: <strong>gram altın = has altın gram fiyatı × 0,995</strong>. Has altının gram fiyatı ise uluslararası ons fiyatının (1 ons = 31,1035 gram) dolar kuruyla Türk lirasına çevrilmesinden gelir.</p>
<h2>Alış ve satış fiyatı neden farklı?</h2>
<p>Altın alırken satış fiyatını öder, bozdururken alış fiyatını alırsınız. Hasgram\'da bu iki değer arasındaki fark döviz kurunun alış-satış farkından gelir. Kuyumcularda bu farka kuyumcunun makası ve külçe için işçilik ya da sertifika ücreti eklenebilir; bu yüzden tabeladaki fiyat burada gördüğünüzden biraz farklı olabilir.</p>
<h2>Gram altın mı, çeyrek altın mı?</h2>
<p>Çeyrek altın 22 ayar olduğu için gramı başına daha az has altın içerir ve işçiliği vardır; gram altın ise saflığı yüksek, işçiliği düşük bir üründür. Birikim için hangisinin daha uygun olduğu kişisel bir karardır; Hasgram yatırım tavsiyesi vermez. İki ürünün has karşılığını <a href="/ceyrek-altin-kac-gram.php">çeyrek altın kaç gram</a> sayfasında karşılaştırabilirsiniz.</p>';
$ppRelated = [['/ceyrek-altin-fiyati.php', 'Çeyrek altın fiyatı'], ['/22-ayar-bilezik-gram-fiyati.php', '22 ayar bilezik gram fiyatı'], ['/tl-kac-ceyrek.php', 'Param kaç altın eder?'], ['/hesaplama.php', 'Tüm altın hesaplama araçları']];
require __DIR__ . '/inc/price-page.php';
