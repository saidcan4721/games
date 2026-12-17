# Metropol — Android uygulaması

Bu klasör, `../ehir_kurma_oyunu_city_builder.html` oyununu tam ekran bir Android uygulaması olarak paketler.
Oyun dosyası her derlemede otomatik olarak `assets/index.html` olarak kopyalanır; yani oyunda yaptığın her değişiklik
bir sonraki derlemede uygulamaya da girer. Ayrı bir kopya tutmana gerek yok.

## Uygulamanın yaptıkları
- Tam ekran (durum ve gezinme çubukları gizli, kenardan kaydırınca görünür), ekran açık kalır, çentikli ekranları destekler.
- Hem yatay hem dikey çalışır; döndürünce oyun yeniden başlamaz.
- Kayıtlar telefonda kalıcıdır; uygulama arka plana alınınca otomatik kaydeder.
- **Geri tuşu** önce açık pencereyi, bina bilgisini ya da taşıma işlemini kapatır; oyun ekranındayken uygulamayı arka plana alır.
- İnşaat, yıkım ve hata durumlarında titreşim (Ayarlar → Titreşim ile kapatılabilir).
- **Ayarlar → Kayıt → Dışa aktar** kaydı `İndirilenler/Metropol/` klasörüne yazar; **İçe aktar** telefonun dosya seçicisini açar.
- İnternet izni yoktur; oyun tamamen çevrimdışı çalışır. Hedef: Android 16 (API 36), en düşük: Android 8 (API 26).

---

## Google Play'de yayınlama — adım adım

### 1. Yükleme anahtarını oluştur (bir kez)
PowerShell'de bu klasörde:
```powershell
.\anahtar-olustur.ps1
```
Şifreyi sen belirlersin. Betik `metropol-upload.jks` ve `keystore.properties` dosyalarını oluşturur.
**Bu iki dosyayı ve şifreyi güvenli bir yere yedekle** (USB bellek + şifre yöneticisi). İkisi de git'e girmez.
Kaybedersen Play Console'dan yükleme anahtarı sıfırlama talebi açman gerekir.

### 2. Yayın dosyasını (AAB) derle
```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
.\gradlew.bat bundleRelease
```
Çıktı: `app\build\outputs\bundle\release\app-release.aab`

### 3. Gizlilik politikasını yayınla
`store/gizlilik-politikasi.html` dosyasındaki `[E-POSTA ADRESİN]` yerine oyun için kullanacağın e-postayı yaz,
sonra dosyayı herkese açık bir adreste yayınla (ör. GitHub Pages veya Google Sites). Play bu adresi ister.

### 4. Play Console'da uygulamayı oluştur
1. play.google.com/console → **Uygulama oluştur** → ad: *Metropol: Şehir Kurma*, varsayılan dil: Türkçe, **Oyun**, **Ücretsiz**.
2. **Mağaza girişi:** `store/magaza-metinleri.md` dosyasındaki metinleri ve `store/` içindeki görselleri yükle.
3. **Uygulama içeriği:** gizlilik politikası adresi, veri güvenliği, içerik derecelendirmesi, hedef kitle, reklamlar —
   cevaplar `store/magaza-metinleri.md` dosyasında hazır.
4. **Test → Dahili test** ile önce kendi telefonunda dene (AAB'yi yükle, kendini test kullanıcısı olarak ekle).
5. Sorun yoksa **Üretim → Yeni sürüm oluştur** → aynı AAB → **İncelemeye gönder**.
   İlk inceleme birkaç gün sürebilir.

> **Play Uygulama İmzalama:** İlk yüklemede Google, uygulamayı kendi anahtarıyla imzalamayı önerir; kabul et.
> Senin `metropol-upload.jks` anahtarın yalnızca "yükleme anahtarı" olarak kalır.

### Güncelleme yayınlarken
`app/build.gradle.kts` içinde `versionCode` değerini 1 artır (ör. 2) ve `versionName` değerini güncelle (ör. "1.1"),
sonra 2. adımdaki komutla yeniden derleyip yeni sürüm olarak yükle.

---

## Geliştirme sırasında test

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
.\gradlew.bat assembleDebug
```
Test APK'sı: `app\build\outputs\apk\debug\app-debug.apk` (kopyası: `Metropol.apk`).

- **USB ile:** telefonda Geliştirici seçenekleri → USB hata ayıklama açık olmalı, sonra
  `adb install -r Metropol.apk`
- **Dosya ile:** APK'yı telefona kopyala, dosyaya dokun, "Bilinmeyen kaynaklardan yükleme" iznini ver.
- Debug sürümünde Chrome'da `chrome://inspect` ile oyunun içini (konsol, hata ayıklama) görebilirsin.
