<?php require_once __DIR__.'/layout.php'; require_once __DIR__.'/calculators.php';
$schema=json_encode(['@context'=>'https://schema.org','@type'=>'WebApplication','name'=>$seoTitle,'applicationCategory'=>'FinanceApplication','operatingSystem'=>'Web','description'=>$seoDescription],JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES);
headerPage($seoTitle,$seoDescription,$seoCanonical,$schema); ?>
<div class="container"><header class="page-head"><span class="eyebrow">Ücretsiz hesaplama aracı</span><h1><?=$seoHeading?></h1><p><?=$seoIntro?></p></header><div class="calc-layout"><div class="calc-card"><?php calculatorPanels($seoActive);?></div><?php calculatorResult();?></div><article class="seo-copy"><?=$seoCopy?></article></div><?php footerPage();
