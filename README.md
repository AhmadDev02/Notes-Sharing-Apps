# Paper Notes (`noteapps_ahmaddev02`)

Aplikasi pencatatan Flutter bertema **Modern Digital Paper Notebook** dengan animasi lipatan kertas realistis (`FoldedPaperCard`), sinkronisasi real-time **Firebase Cloud Firestore**, serta dukungan penuh **Light Mode, Dark Mode, dan System Default**.

---

## Fitur Utama

- **Realistic Paper Folding**: Kartu catatan berbentuk lembaran kertas dengan sudut kanan bawah terlipat dinamis yang dapat ditekan atau ditarik (*drag*).
- **CRUD Cloud Firestore**: Buat, baca, ubah, tandai favorit (`Star`), sematkan (`Pin`), kategorikan (`Personal`, `Work`, `Ideas`, `Study`, `Journal`), dan hapus catatan secara real-time.
- **Editor Nyaman**: Mendukung *autosave* (dapat diatur di Settings), garis buku tulis opsional (*ruled lines*), pilihan warna kertas, tombol cepat heading/bullet/checklist, serta proteksi perubahan yang belum tersimpan.
- **Pencarian & Filter**: Cari berdasarkan judul, isi, atau kategori; filter cepat `All`, `Favorites`, `Pinned`, dan `Recent`; serta riwayat pencarian terakhir.
- **Navigasi Geser & Glass Bottom Bar**: Pindah antar halaman `Home`, `Favorites`, dan `Settings` dengan menggeser layar (*swipe*) atau menggeser kapsul *frosted glass* di bagian bawah.
- **Tema & Preferensi Tersimpan**: Pilihan `Light Mode`, `Dark Mode`, `System Default`, urutan catatan, dan tampilan `Grid` / `List` disimpan lokal menggunakan `SharedPreferences`.

---

## Prasyarat Sistem

Pastikan perangkat baru sudah memasang:

- **Flutter SDK**: `3.50.1` atau lebih baru (Dart SDK `^3.14.0`)
- **Android** (opsional untuk build Android): Android Studio, Android SDK (minSdk `24`), dan **JDK 17**
- **iOS / macOS** (opsional, khusus macOS): Xcode (menggunakan **Swift Package Manager**, tidak lagi memakai CocoaPods)
- **Proyek Firebase**: Aktifkan **Cloud Firestore** (koleksi `Notes`) di [Firebase Console](https://console.firebase.google.com/)

Cek kesiapan environment dengan:

```bash
flutter doctor
```

---

## Cara Pemasangan di Device Baru

### 1. Clone Repository & Install Dependensi

```bash
git clone <url-repository-anda>
cd Notes-Sharing-Apps
flutter pub get
```

### 2. Siapkan File `.env` (Wajib)

Semua kunci dan konfigurasi Firebase dimuat dari file `.env` (menggunakan `flutter_dotenv`) dan **tidak disimpan di repository publik**.

Salin template `.env.example` menjadi `.env`:

```bash
cp .env.example .env
```

Buka file `.env` dan isi dengan nilai dari proyek Firebase Anda:

```env
# Firebase Shared Config
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_MESSAGING_SENDER_ID=your-messaging-sender-id
FIREBASE_STORAGE_BUCKET=your-firebase-project-id.appspot.com

# Firebase Web
FIREBASE_WEB_API_KEY=your-web-api-key
FIREBASE_WEB_APP_ID=1:your-sender-id:web:your-web-app-id
FIREBASE_WEB_AUTH_DOMAIN=your-firebase-project-id.firebaseapp.com

# Firebase Android
FIREBASE_ANDROID_API_KEY=your-android-api-key
FIREBASE_ANDROID_APP_ID=1:your-sender-id:android:your-android-app-id

# Firebase iOS
FIREBASE_IOS_API_KEY=your-ios-api-key
FIREBASE_IOS_APP_ID=1:your-sender-id:ios:your-ios-app-id
FIREBASE_IOS_BUNDLE_ID=com.example.noteappsAhmaddev02

# Firebase macOS
FIREBASE_MACOS_API_KEY=your-macos-api-key
FIREBASE_MACOS_APP_ID=1:your-sender-id:ios:your-macos-app-id
FIREBASE_MACOS_BUNDLE_ID=com.example.noteappsAhmaddev02.RunnerTests
```

> **Catatan Konfigurasi Native (Opsional):**  
> Jika Anda menggunakan FlutterFire CLI (`flutterfire configure`), file seperti `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, dan `macos/Runner/GoogleService-Info.plist` juga sudah dimasukkan ke `.gitignore` agar tidak ikut ter-publish ke Git. Aplikasi saat ini menginisialisasi Firebase langsung melalui `DefaultFirebaseOptions.currentPlatform` yang membaca `.env`.

### 3. Pastikan Database Cloud Firestore Siap

Di Firebase Console proyek Anda:
1. Buka **Firestore Database** dan buat database jika belum ada.
2. Aplikasi membaca dan menulis ke koleksi bernama **`Notes`** dengan field:
   - `note_title` (`String`)
   - `note_content` (`String`)
   - `creation_date` (`String`, format `yyyy-MM-dd HH:mm:ss`)
   - `updated_date` (`String`, format `yyyy-MM-dd HH:mm:ss`)
   - `color_id` (`int`, `0..5`)
   - `category` (`String`, contoh: `Personal`, `Work`, `Ideas`, `Study`, `Journal`)
   - `is_favorite` (`bool`)
   - `is_pinned` (`bool`)
3. Atur **Firestore Security Rules** sesuai kebutuhan akses proyek Anda.

### 4. Jalankan Aplikasi

```bash
# Jalankan pada device/emulator/simulator yang aktif
flutter run

# Atau pilih target spesifik
flutter run -d chrome
```

### 5. Pengujian & Build

```bash
# Analisis kode statis
flutter analyze

# Jalankan unit & widget test (menggunakan in-memory service, tanpa koneksi Firebase)
flutter test

# Build APK debug Android
flutter build apk --debug

# Build iOS Simulator (macOS)
flutter build ios --simulator --debug
```

---

## Panduan Penggunaan Aplikasi

### Halaman Home (`My Notes`)
- **Cari Cepat**: Ketik di kolom `Search notes...` atau ketuk ikon filter di kanan search bar untuk membuka halaman **Search** lengkap beserta riwayat pencarian dan filter kategori.
- **Filter Tab**: Gunakan chip `All`, `Favorites`, `Pinned`, dan `Recent` untuk menyaring catatan.
- **Ringkasan & Tata Letak**: Banner ringkasan menampilkan jumlah `Total Notes` dan `Pinned`, serta tombol untuk beralih antara tampilan **Grid** dan **List**.
- **Aksi Kartu Catatan**:
  - **Tap kartu**: Membuka detail catatan.
  - **Tarik / Tap sudut kanan bawah**: Mengangkat lipatan kertas secara interaktif.
  - **Tekan lama (*long press*) kartu**: Membuka menu cepat untuk **Pin**, **Favorite**, **Edit**, atau **Delete**.
- **Buat Catatan Baru**: Ketuk kartu **Create New Note** atau tombol bulat **`+`** di kanan bawah.

### Halaman Editor & Detail
- **Editor**: Pilih kategori, tulis judul dan isi catatan, aktifkan atau matikan garis kertas (*Ruled paper lines*) dari menu titik tiga, beri tanda bintang (*Favorite*) atau sematkan (*Pin*), ubah warna kertas dari toolbar bawah, lalu tekan **Save** (atau biarkan *Autosave* menyimpan otomatis).
- **Detail**: Membaca isi catatan secara penuh dengan dukungan salin teks, tombol cepat Favorite/Pin/Delete, dan tombol **Edit Note**.

### Halaman Favorites & Settings
- **Favorites**: Menampilkan seluruh catatan berbintang dengan kartu kertas terlipat.
- **Settings**: Mengatur tema (**Light Mode**, **Dark Mode**, **System Default**), urutan default catatan, tampilan default (`Grid` / `List`), **Autosave Notes**, dan **Ruled Paper Lines**.

---

## Keamanan & Privasi Repository

- File `.env`, `.env.*` (kecuali `.env.example`), `google-services.json`, `GoogleService-Info.plist`, dan `firebase_app_id_file.json` sudah terdaftar di `.gitignore`.
- **Jangan pernah** menghapus `.env` dari `.gitignore` atau meng-commit kunci API asli ke repository publik.
- Jika proyek ini pernah di-push ke repository publik sebelum `.env` diterapkan, disarankan untuk segera merotasi atau membatasi (*API restrictions*) kunci Firebase Anda melalui Firebase / Google Cloud Console.
