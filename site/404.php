<?php http_response_code(404); require __DIR__ . '/inc/layout.php'; headerPage('Sayfa bulunamadı', '', '404.php'); ?>
<div class="container text-page">
  <header class="page-head"><span class="eyebrow">Hata 404</span><h1>Sayfa bulunamadı</h1>
    <p>Aradığınız sayfa taşınmış ya da hiç var olmamış olabilir. Aşağıdaki bağlantılardan devam edebilirsiniz.</p></header>
  <ul class="pp-links">
    <li><a href="/">Canlı altın fiyatları</a></li>
    <li><a href="/gram-altin.php">Gram altın kaç TL?</a></li>
    <li><a href="/ceyrek-altin-fiyati.php">Çeyrek altın fiyatı</a></li>
    <li><a href="/hesaplama.php">Altın hesaplama</a></li>
    <li><a href="/tl-kac-ceyrek.php">TL kaç çeyrek eder?</a></li>
    <li><a href="/dugun-takisi-hesaplama.php">Düğün takısı hesaplama</a></li>
    <li><a href="/zekat-hesaplama.php">Altın zekâtı hesaplama</a></li>
  </ul>
</div>
<?php footerPage();
