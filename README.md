# Country Search App

Flutter mobile application for searching countries using the [REST Countries API](https://restcountries.com) with beautiful UI, robust caching, and state management.

---

## Fitur Utama

- **Debounce Search (300ms)**: Menghindari pemanggilan API berlebihan saat mengetik.
- **Client-Side Filtering & Sorting**: Hasil pencarian disaring dan diurutkan berdasarkan relevansi (negara yang berawalan dengan query diletakkan paling atas, diikuti oleh urutan alfabetis).
- **In-Memory Caching**: Cache di layer repository menghemat penggunaan kuota internet dan mempercepat loading pencarian yang berulang.
- **Skeleton Loader**: Animasi skeleton yang halus menggunakan opacity bawaan Flutter saat memuat data.
- **Pull-To-Refresh**: Membersihkan cache lokal dan memuat ulang hasil pencarian secara real-time.
- **Dynamic Country Map Outline**: Menampilkan gambar siluet peta negara secara dinamis menggunakan API MapsIcon berdasarkan kode `cca2`.
- **Interactive Insight Bottom Sheet**:
  - Tapping pada Calling Code atau Currency memunculkan Bottom Sheet berisi negara-negara lain dengan kesamaan data.
  - Tampilan Bottom Sheet menggunakan layout `Wrap` dengan chip capsule berdesain minimalis.
  - Membatasi tampilan maksimal 6 negara. Jika lebih, tombol `...and X more` berwarna indigo/blue akan muncul.
  - **Tombol Ekspansif**: Mengetuk tombol `...and X more` akan langsung memperluas daftar untuk menampilkan seluruh negara yang cocok dengan area scrollable (`SingleChildScrollView`).

---

## Arsitektur Project

Project ini menggunakan **Clean Architecture** sederhana untuk memastikan kode tetap bersih, modular, dan mudah ditest:

```
lib/
├── core/
│   ├── constants/       # Konstanta global (URL, timeout, debounce duration)
│   ├── network/         # DioClient (interceptor logging & error handler)
│   └── utils/           # ViewState enum (initial, loading, success, empty, error)
│
├── data/
│   ├── models/          # CountryModel (parsing JSON REST Countries v3.1 & v2)
│   ├── services/        # CountryService (raw GET requests)
│   └── repositories/    # CountryRepository (in-memory caching & logic abstraction)
│
├── modules/
│   ├── home/            # Modul Pencarian
│   │   ├── bindings/    # Dependency injection untuk HomeController
│   │   ├── controllers/ # Controller untuk logic pencarian, debounce, & refresh
│   │   └── views/       # HomeView beserta widgets (SearchField, CountryCard, dll)
│   │
│   └── result/          # Modul Detail Negara
│       ├── bindings/    # Dependency injection untuk ResultController
│       ├── controllers/ # Controller untuk mengambil relasi mata uang/kode panggilan
│       └── views/       # ResultView & Custom InsightBottomSheet
│
├── routes/              # Routing & Navigasi menggunakan GetX
└── main.dart            # Inisialisasi tema Material 3 dan routing
```

---

## Dependency Utama

| Package | Versi | Kegunaan |
|---------|-------|----------|
| `get` | ^4.6.6 | State Management, Reactive Programming (Rx), & Routing |
| `dio` | ^5.4.0 | HTTP Client dengan support Interceptors & custom timeouts |
| `intl` | ^0.19.0 | Formatting angka populasi (ribuan desimal) |

---

## Cara Menjalankan Project

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Jalankan Aplikasi (Device/Emulator)
```bash
flutter run
```

### 3. Jalankan Automated Tests
Menjalankan seluruh parser unit tests dan widget tests:
```bash
flutter test
```

### 4. Build APK Produksi
```bash
flutter build apk --release
```

---

## API & Endpoints yang Digunakan

| Endpoint | Versi | Kegunaan |
|---|---|---|
| `GET /v3.1/name/{name}` | v3.1 | Pencarian partial otomatis saat mengetik (debounce) |
| `GET /v3.1/name/{name}?fullText=true` | v3.1 | Pencarian persis (exact match) saat menekan Enter |
| `GET /v2/callingcode/{code}` | v2 | Insight: Mendapatkan negara dengan Calling Code yang sama |
| `GET /v2/currency/{code}` | v2 | Insight: Mendapatkan negara dengan mata uang yang sama |
| `GET /master/{cca2}/128.png` | GitHub | Menampilkan gambar siluet peta negara tujuan |
