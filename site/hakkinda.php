<?php require __DIR__ . '/inc/layout.php'; headerPage('Hakkında ve Yöntem', '', 'hakkinda.php'); ?>
<div class="container text-page">
  <header class="page-head"><span class="eyebrow">Hasgram hakkında</span><h1>Hakkında ve yöntem</h1>
    <p>Hasgram, Türkiye'de altın fiyatlarını ve altın hesaplamalarını ücretsiz gösteren bir web sitesi ve mobil uygulamadır. Kayıt gerekmez, reklam yoktur.</p></header>

  <h2>Ne yapıyoruz?</h2>
  <p>Gram, çeyrek, yarım, tam, ata altını, 22, 18 ve 14 ayar, gümüş ve döviz için güncel alış ve satış değerlerini gösteriyoruz. Bunun yanında "param kaç çeyrek eder", "altınım kaç TL", düğün takısı, kâr / zarar ve zekât gibi günlük hesapları tek yerde yapmanızı sağlıyoruz.</p>

  <h2>Fiyatlar nasıl oluşuyor?</h2>
  <p>Altın ve gümüşün uluslararası ons fiyatı (1 ons = 31,1035 gram) dolar kuruyla Türk lirasına çevrilir; böylece <strong>has altının gram fiyatı</strong> bulunur. Alış ve satış değerleri, dolar kurunun alış ve satış değerleriyle ayrı ayrı hesaplanır. Bu yüzden ekrandaki makas kuyumcu makası değil, kur farkıdır.</p>
  <p>Fiyatlar sayfa açıkken düzenli aralıklarla kendiliğinden yenilenir. Sitenin üst kısmındaki "Canlı" göstergesi son güncellemeden bu yana geçen süreyi gösterir; bağlantı kurulamazsa son bilinen değer gösterilir ve bu durum belirtilir.</p>

  <h2>Ürün değerleri nasıl hesaplanır?</h2>
  <p>Her altın türünün değeri içindeki has altın miktarından hesaplanır: <strong>değer = has altın gram fiyatı × ağırlık × milyem</strong>. Kullandığımız ağırlık ve saflık değerleri:</p>
  <div class="table-wrap"><table class="gold-table"><thead><tr><th>Tür</th><th>Ağırlık</th><th>Milyem</th><th>Has altın</th></tr></thead><tbody>
    <tr><td>Gram altın (24 ayar)</td><td>1,00 g</td><td>0,995</td><td>0,995 g</td></tr>
    <tr><td>Çeyrek altın</td><td>1,75 g</td><td>0,916</td><td>1,603 g</td></tr>
    <tr><td>Yarım altın</td><td>3,50 g</td><td>0,916</td><td>3,206 g</td></tr>
    <tr><td>Tam altın</td><td>7,00 g</td><td>0,916</td><td>6,412 g</td></tr>
    <tr><td>Ata / Cumhuriyet, Reşat</td><td>7,216 g</td><td>0,916</td><td>6,610 g</td></tr>
    <tr><td>Gremse (2,5'lik)</td><td>18,04 g</td><td>0,916</td><td>16,525 g</td></tr>
    <tr><td>22 ayar</td><td>1 g</td><td>0,916</td><td>0,916 g</td></tr>
    <tr><td>18 ayar</td><td>1 g</td><td>0,750</td><td>0,750 g</td></tr>
    <tr><td>14 ayar</td><td>1 g</td><td>0,585</td><td>0,585 g</td></tr>
  </tbody></table></div>

  <h2>Neler dahil değil?</h2>
  <p>İşçilik, kuyumcunun alış-satış makası, darp farkı ve ürünün durumu (eskimiş çeyrek, hurda bilezik gibi) hesaplara dahil değildir. Bu nedenle kuyumcunun teklif ettiği fiyat burada gördüğünüzden farklı olabilir. Gösterilen değerler yaklaşıktır.</p>

  <h2>Yatırım tavsiyesi vermiyoruz</h2>
  <p>Hasgram yalnızca fiyat ve hesaplama bilgisi sunar; alım, satım veya bekleme önerisinde bulunmaz. Zekât gibi dini konularda hesap aracı sunarız, hüküm için Diyanet İşleri Başkanlığı'nın açıklamalarına başvurmanızı öneririz.</p>

  <h2>Gizlilik</h2>
  <p>Hesap açtırmıyoruz. Uygulamada kaydettiğiniz altınlar, bütçe ve alarmlar yalnızca telefonunuzda tutulur. Ayrıntılar <a href="/gizlilik.php">gizlilik politikasında</a>.</p>

  <h2>Hata mı gördünüz?</h2>
  <p>Bir fiyat ya da hesap yanlış görünüyorsa <a href="/iletisim.php">iletişim sayfasından</a> bize bildirin; kontrol edip düzeltiriz.</p>
</div>
<?php footerPage();
