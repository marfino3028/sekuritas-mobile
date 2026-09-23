# LiF Investasi (branch `lif`)

Aplikasi mobile reksa dana demo untuk **PT LiF Manajemen Investasi**, mengikuti web demo
https://demo.hamztech.my.id. Flutter + Riverpod + go_router + dio.

- Branch `main` = Victoria, `danapathi` = Danapathi, `lif` = LiF.
- Application ID / bundle id: `com.hamztech.lif` (bisa terpasang berdampingan dengan app demo lain).
- Referensi desain: `sekuritas-infra/DESIGN_LIF.md`. Warna di `lib/core/constants/app_colors.dart`,
  tema + font Jost di `lib/core/theme/app_theme.dart`, copy brand di `lib/core/brand/lif_brand.dart`.

## Menjalankan

```bash
flutter pub get
flutter run --dart-define=API_BASE=https://api.hamztech.my.id/api
flutter build apk --release --dart-define=API_BASE=https://api.hamztech.my.id/api
```

APK: `build/app/outputs/flutter-apk/app-release.apk`.

## Login member

Login utama: email + password (`POST /auth/login-email`). Aplikasi khusus member; akun staf
(role selain `user`) ditolak dan diarahkan ke CMS https://cms.hamztech.my.id.

| Akun | Kondisi |
|---|---|
| member@lif-demo.id | member aktif (KYC & SID selesai, punya portofolio) |
| member.baru@lif-demo.id | belum KYC, diarahkan ke pembukaan rekening (eKYC AI) |

Password = `DEMO_MEMBER_PASSWORD` di server.

## Ikon & splash

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Gunakan `dart` bawaan Flutter (`$(dirname $(realpath $(which flutter)))/cache/dart-sdk/bin/dart`)
bila `dart` dari Homebrew lebih tua dan gagal dengan error `objective_c` native assets.
