# Country Search App

Flutter mobile application for searching countries using the [REST Countries API](https://restcountries.com).

---

## Cara Run App

```bash
# 1. Install dependencies
flutter pub get

# 2. Jalankan di device / emulator
flutter run

# 3. Build APK
flutter build apk
```

---

## Dependency Utama

| Package | Versi | Kegunaan |
|---------|-------|----------|
| `get` | ^4.6.6 | State management & navigasi |
| `dio` | ^5.4.0 | HTTP client |
| `intl` | ^0.19.0 | Format angka (populasi) |

---

## Arsitektur

Project menggunakan **Clean Architecture** sederhana dengan pemisahan layer yang jelas:

```
lib/
├── core/
│   ├── constants/       # Konstanta app (URL, timeout, debounce)
│   ├── network/         # DioClient, AppException
│   └── utils/           # ViewState enum
│
├── data/
│   ├── models/          # CountryModel (parsing JSON v3.1)
│   ├── services/        # CountryService — raw API call
│   └── repositories/    # CountryRepository — caching + sumber data controller
│
├── modules/
│   ├── home/            # Halaman pencarian
│   │   ├── bindings/
│   │   ├── controllers/ # HomeController — debounce, filter, refresh
│   │   └── views/       # HomeView + widgets (SearchField, SkeletonList, dll)
│   │
│   └── result/          # Halaman detail negara
│       ├── bindings/
│       ├── controllers/ # ResultController — insight calling code & currency
│       └── views/       # ResultView + InsightBottomSheet
│
├── routes/              # Routes & AppPages
└── main.dart
```

### Penjelasan Singkat

- **GetX** digunakan untuk state management dengan `Rx` observable dan `Obx` widget.
- **ViewState** enum (`initial / loading / success / empty / error`) mengontrol semua tampilan — app tidak akan crash dari state yang tidak ditangani.
- **Debounce 300ms** mencegah API call berlebihan saat user mengetik.
- **Client-side filter** diterapkan setelah hasil API masuk agar hanya negara yang nama Inggrisnya sesuai yang ditampilkan.
- **In-memory caching** di repository — query yang sama tidak hit API dua kali.
- **Skeleton loading** menggunakan animasi opacity (tanpa package tambahan).
- **Pull-to-refresh** membersihkan cache dan fetch ulang query terakhir.
- **Bottom sheet insight** — tap/long-press Calling Code atau Currency menampilkan negara lain dengan kode/mata uang yang sama.
- **Back → Initial State** — saat kembali dari Result page, Home page direset ke kondisi awal.

### API yang Digunakan

| Endpoint | Kegunaan |
|---|---|
| `GET /v3.1/name/{name}` | Pencarian partial (debounce) |
| `GET /v3.1/name/{name}?fullText=true` | Pencarian exact (tekan Enter) |
| `GET /v2/callingcode/{code}` | Insight: negara dengan calling code sama |
| `GET /v2/currency/{code}` | Insight: negara dengan mata uang sama |

---
