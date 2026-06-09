# KentRadar (Flutter Mobil)

Kent/belediye şikayet bildirimi ve yönetim uygulaması. Canlı Django web projesi ile **aynı veritabanını** kullanır.

**Canlı API:** `https://mehmetakifberk.com.tr/`

## Özellikler

| Özellik | Açıklama |
|---------|----------|
| Auth | Giriş, kayıt, şifre sıfırlama (ayrı ekranlar) |
| CRUD | Şikayet oluştur / listele / güncelle / sil |
| Panel | Staff metrikler, kategori grafiği, kullanıcı yönetimi |
| Rapor | Kategori, durum, tarih filtreleri |
| Donanım | GPS konum + kamera fotoğrafı |
| Bildirim | Açık şikayet ≥ 5 kritik eşik uyarısı |

## MVC yapısı

```
lib/
├── models/       Model
├── views/        View
├── controllers/  Controller
├── services/     Service (API, konum, bildirim, izin)
├── core/         Tema, doğrulama, API config
└── widgets/      Ortak bileşenler
```

## Kurulum ve çalıştırma

```bash
flutter pub get
flutter run
```

Uygulama varsayılan olarak canlı sunucuya bağlanır. Giriş ekranındaki **Canlı sunucu** kartında adresi görebilirsiniz.

### API adresi

| Ortam | Adres |
|--------|--------|
| Gerçek telefon (APK) | `https://mehmetakifberk.com.tr/` (varsayılan) |
| Özel sunucu | Giriş ekranı → **Ayarla** |

Derleme sırasında farklı adres için:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://mehmetakifberk.com.tr/
```

## Release APK (telefona yükleme)

```bash
flutter build apk --release
```

Çıktı: `build/app/outputs/flutter-apk/app-release.apk`

### Telefona kurulum

1. APK dosyasını telefona aktarın (USB, e-posta, Drive vb.)
2. **Bilinmeyen kaynaklardan yükleme** iznini açın
3. APK'ya dokunup kurun
4. Uygulamayı açın — **Konum** ve **Kamera** izinlerini verin
5. Web sitesindeki hesabınızla giriş yapın veya yeni kayıt oluşturun

**Xiaomi / Redmi:** Geliştirici seçeneklerinde **USB üzerinden yükleme** açık olmalıdır.

## Test

```bash
flutter analyze
flutter test
```

## Teslim listesi

Detaylı kontrol listesi: [TESLIM_KONTROL.md](TESLIM_KONTROL.md)
