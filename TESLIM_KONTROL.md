# KentRadar Flutter — Teslim Kontrol Listesi

## Kimlik doğrulama
- [x] **Giriş yap** — `lib/views/auth/login_view.dart`
- [x] **Kayıt ol** — `lib/views/auth/register_view.dart`
- [x] **Şifremi unuttum** — `lib/views/auth/forgot_password_view.dart`
- [x] Form doğrulama — `lib/core/validators.dart`

## Backend entegrasyonu
- [x] Harici Django REST API (`Django_projeleri/kentradar`)
- [x] Web projesi ile aynı SQLite veritabanı
- [x] Token tabanlı kimlik doğrulama

## CRUD (API)
- [x] **Create** — şikayet oluşturma (konum + fotoğraf)
- [x] **Read** — şikayet listesi, rapor, panel
- [x] **Update** — durum güncelleme (staff)
- [x] **Delete** — şikayet silme (staff), kullanıcı silme (staff)

## Yönetim paneli (staff)
- [x] Sadece `is_staff` kullanıcılar erişir
- [x] Metrik kartları, kategori grafiği, son şikayetler — `admin_view.dart`
- [x] Kullanıcı yönetimi — `users_admin_view.dart` + `/api/mobile/users/`

## Raporlama
- [x] Kategori, durum, **tarih aralığı** filtreleri — `report_view.dart`

## MVC mimarisi
```
lib/
├── models/       Veri modelleri
├── views/        Ekranlar (UI)
├── controllers/  AppController (iş mantığı / state)
├── services/     API, depolama, konum, bildirim, izinler
├── core/         Tema, doğrulama, yapılandırma
└── widgets/      Yeniden kullanılabilir bileşenler
```

## Donanım ve izinler
- [x] **GPS (Konum)** — `geolocator`, şikayet oluştururken
- [x] **Kamera** — `image_picker`, fotoğraf eki
- [x] Android/iOS izinleri — `AndroidManifest.xml`, `Info.plist`
- [x] Runtime izinler — `permission_handler`

## Bildirim
- [x] Açık şikayet ≥ 5 → yerel bildirim (`notification_service.dart`)

## UX
- [x] Material 3 tema, SafeArea, kaydırılabilir formlar
- [x] Taşma önleme (ellipsis, SingleChildScrollView, ConstrainedBox)

## Git / APK
- [x] `.gitignore` mevcut
- [ ] GitHub'a push (aşağıdaki komutlar)
- [x] Release APK: `flutter build apk --release`

### GitHub yükleme
```bash
cd kentradar
git init
git add .
git commit -m "KentRadar Flutter mobil uygulama"
git remote add origin https://github.com/KULLANICI/kentradar.git
git push -u origin main
```

### APK oluşturma
```bash
flutter build apk --release
```
Çıktı: `build/app/outputs/flutter-apk/app-release.apk`

### Sunum (canlı sunucu)
1. Django canlıda: `https://mehmetakifberk.com.tr/`
2. APK'yı telefona kur: `build/app/outputs/flutter-apk/app-release.apk`
3. Uygulama otomatik olarak canlı API'ye bağlanır
4. Web sitesindeki hesapla giriş yap veya kayıt ol
