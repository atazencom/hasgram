# Hasgram

Türkiye için açık kaynak **altın fiyatı takip ve hesaplama** uygulaması ve web sitesi.

*Open-source gold price tracker and calculator for Turkey: Flutter app (iOS + Android) and a plain-PHP website/API.*

## İçerik

| Klasör | Açıklama |
|---|---|
| `app/` | Flutter uygulaması: anlık fiyatlar, grafik, portföy, fiyat alarmı, bütçe, PIN kilidi, hesaplayıcılar |
| `site/` | Saf PHP web sitesi ve fiyat API'si (`/api/fiyat.php`), SEO sayfaları, hesaplayıcılar |

## Fiyat yöntemi

Altın ve gümüş fiyatları uluslararası ons fiyatı (USD) ile TCMB dolar kuru çarpılarak hesaplanır; çeyrek, yarım, tam, 22 ayar gibi kalemler gram ve milyem oranlarıyla türetilir. Yurt içi piyasa primi eklenmez, bu nedenle kuyumcu fiyatlarından farklı olabilir.

## Hesaplayıcılar

Gram altın, çeyrek kaç gram, TL kaç çeyrek, düğün takısı, zekât hesaplama.

## Kurulum

**Site / API**

```bash
cp .env.example .env        # isteğe bağlı: TCMB EVDS anahtarı
php -S 0.0.0.0:6868 -t site
```

**Uygulama**

```bash
cd app && flutter pub get && flutter run
```

## Lisans

[MIT](LICENSE)
