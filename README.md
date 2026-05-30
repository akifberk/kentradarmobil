# KentRadar (Flutter Mobil)

Kent/belediye şikayet bildirimi ve yönetim uygulaması. Django web projesi ile **aynı veritabanını** kullanır.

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

## Kurulum

```bash
flutter pub get
flutter run
```

Backend (ayrı klasör):

```bash
cd ../Django_projeleri/kentradar
py manage.py runserver 0.0.0.0:8000
```

### API adresi

| Ortam | Varsayılan |
|--------|------------|
| Gerçek telefon | `http://192.168.1.101:8000/` (`lib/core/api_config.dart` → `pcLanHost`) |
| Emülatör | `http://10.0.2.2:8000/` |
| Windows | `http://127.0.0.1:8000/` |

## Release APK

```bash
flutter build apk --release
```

Dosya: `build/app/outputs/flutter-apk/app-release.apk`

## Test

```bash
flutter analyze
flutter test
```

## Teslim listesi

Detaylı kontrol listesi: [TESLIM_KONTROL.md](TESLIM_KONTROL.md)

## GitHub

```bash
git init
git add .
git commit -m "KentRadar Flutter mobil uygulama"
git remote add origin https://github.com/KULLANICI/kentradar.git
git push -u origin main
```
