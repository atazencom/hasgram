# Fiyat API’si

## Kurulum

`api/fiyat.php` içindeki `EVDS_ENV_PATH` sabiti EVDS anahtar dosyasının mutlak yoludur. cPanel’de bu sabiti, tercihen `public_html` dışında duran dosyaya göre değiştirin. Dosyada tek satır bulunur:

```text
EVDS_API_KEY=anahtarınız
```

Anahtar hiçbir yanıta eklenmez. `site/data/` PHP tarafından yazılabilir olmalıdır. Apache için bu klasörün web erişimi `.htaccess` ile kapalıdır.

## `GET /api/fiyat.php`

Başarılı yanıt (`200`):

```json
{
  "updated_at": "2026-11-21T12:34:56+03:00",
  "as_of": "21.11.2026",
  "source": "tcmb",
  "stale": false,
  "gram_has": 5756.42,
  "ons_try": 179046.63,
  "usd_try": 44.1234,
  "eur_try": 51.2345,
  "gbp_try": 58.3456,
  "change": {"open":5701.12,"daily":55.30,"dailyPercent":0.97,"high":5780.10,"low":5688.40,"change_source":"btcturk"},
  "types": [{"key":"ceyrek","name":"Çeyrek Altın","gram":1.75,"milyem":0.916,"has_gram":1.603,"has_value":9227.74,"change_pct":0.97,"prev_value":9139.01}]
}
```

`source`, EVDS başarılıysa `tcmb`; EVDS yok/başarısız olup PAXG_TRY ve USDT_TRY kullanıldıysa `btcturk` olur. `change`, BtcTurk `PAXG_TRY` 24 saatlik `open`, `daily`, `dailyPercent`, `high` ve `low` değerlerinin gram karşılığını taşır. Ana fiyat TCMB olsa da BtcTurk erişilebildiğinde bu blok gelir ve `change_source: "btcturk"` olur. Her türdeki `prev_value` açılış fiyatından, `change_pct` ise aynı gerçek 24 saatlik hareketten hesaplanır. `stale: true`, dış kaynaklar alınamadığı için son başarılı önbelleğin döndüğünü belirtir. `types` tam olarak `gram`, `ceyrek`, `yarim`, `tam`, `cumhuriyet`, `resat`, `gremse`, `bilezik22`, `ayar18`, `ayar14` kayıtlarını içerir. Sayılar JSON number türündedir.

Hiç güncel veya eski veri yoksa `503`: `{"error":"Fiyat verisine şu anda ulaşılamıyor.","stale":true}`.

## `GET /api/fiyat.php?gecmis=1`

`200`: `{"updated_at":"…","count":1,"history":[{"date":"2026-11-21","gram_has":5756.42,"source":"tcmb"}]}`. Geçmiş yalnız gerçek başarılı yanıtlarla oluşur; en fazla 730 günlük kayıt tutulur.

Tüm yanıtlarda `Access-Control-Allow-Origin: *` bulunur. Ana fiyat yanıtında 20 saniyelik dosya önbelleği kullanılır.
- `rates_source`: `tcmb` (kurlar TCMB today.xml) ya da `btcturk` (TCMB'ye ulaşılamazsa USDT).

## `GET /api/fiyat.php?gun=1`

Son 24 saatteki gerçek taze fiyat çekimlerinden oluşan gün içi seriyi döndürür:

```json
{"updated_at":"2026-11-21T12:34:56+03:00","count":2,"points":[{"time":"2026-11-21T12:33:30+03:00","gram_has":5754.10},{"time":"2026-11-21T12:34:56+03:00","gram_has":5756.42}]}
```

Noktalar uydurulmaz; `data/gun.json` içinde son 24 saat tutulur ve en fazla 60 saniyede bir nokta eklenir. Ana fiyat yanıtının dosya önbelleği 20 saniyedir; eski başarılı yanıt kaynak kesintisinde kullanılmaya devam eder.

## `GET /api/fiyat.php?seri=1g|1h|1a|3a|1y`

Grafik serileri, BtcTurk PAXG/TRY mumlarından (gerçek veri) gram has TL olarak: `1g` 24 saat/15 dk, `1h` 7 gün/1 saat, `1a` 31 gün/4 saat, `3a` 92 gün/günlük, `1y` 366 gün/günlük. Yanıt: `{"updated_at":"…","seri":"1h","count":163,"points":[{"time":"2026-11-14T13:00:00+03:00","gram_has":6267.11}]}`. Önbellek 2 dk–1 saat.

`?gun=1` artık `seri=1g` ile aynı veriyi, `?gecmis=1` ise `1y` günlük kapanışlarını (`date`, `gram_has`) döndürür; mum verisi alınamazsa eski yerel dosyalara düşer.

## Piyasa alış/satış (`piyasa`)

Ana yanıtta `piyasa: [{key,name,unit,alis,satis}]` ve `piyasa_time` bulunur (has, gram, çeyrek, yarım, tam, ata, reşat, hamit, gremse, ata5, bilezik22, hurda22, ayar18, ayar14, ayar8, gumus, ons_usd, usd, eur, gbp, chf, sar). Varsa `gram_has` has alış/satış ortalamasıdır (`source: "piyasa"`), `gumus_gram` gümüş ortalamasıdır. Grafik serileri `chart_ratio` ile piyasa seviyesine ölçeklenir (BtcTurk PAXG seyri × güncel piyasa/PAXG oranı). Piyasa listesi alınamazsa alanlar `null` olur ve has fiyat PAXG'den hesaplanır.
