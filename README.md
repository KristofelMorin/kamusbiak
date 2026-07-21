# Kamus Bahasa Biak

Proyek Pengembangan Aplikasi Kamus Bahasa Biak - Indonesia (Papua). Aplikasi ini bertujuan untuk melestarikan dan memudahkan pencarian kosakata bahasa Biak dengan dukungan berbagai dialek.

## Fitur Utama

*   **Pencarian Dua Arah Otomatis**: Mencari kata dari Bahasa Biak ke Indonesia atau sebaliknya secara langsung.
*   **Filter Dialek**: Mendukung filter berdasarkan dialek utama (N., Mwr., Smb., Spn.) sesuai dengan analisis kamus Soeparno.
*   **Identifikasi Homonim**: Menampilkan penanda homonim untuk kata-kata dengan ejaan yang sama namun memiliki arti berbeda.
*   **Antarmuka Responsif**: Desain minimalis dengan aksen warna budaya khas Biak/Papua (Merah-Kuning).

## Struktur Data (`WordModel`)

Aplikasi menggunakan model data terstruktur untuk setiap entri kata:

*   **Kata Dasar**: Kata inti dalam bahasa Biak.
*   **Homonim**: Penanda urutan jika terdapat kata yang sama.
*   **Dialek**: Daftar dialek di mana kata tersebut digunakan.
*   **Arti**: Definisi kata dalam bahasa Indonesia.

## Persiapan Database

Aplikasi ini menggunakan **Isar Database** untuk penyimpanan luring. Karena Isar menggunakan *code generation*, Anda perlu menjalankan perintah berikut setelah melakukan perubahan pada model:

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## Struktur Proyek

*   `lib/models/word_entry.dart`: Definisi skema Isar dan pemetaan JSON.
*   `lib/services/database_service.dart`: Logika inisialisasi database dan impor otomatis dari `data-kamus.json`.
*   `lib/main.dart`: Antarmuka pengguna dan integrasi layanan database.
*   `data-kamus.json`: Sumber data awal kamus.

## Teknologi

*   [Flutter](https://flutter.dev/) - Framework UI.
*   Isar Database (Direncanakan) - Untuk pencarian luring (offline) yang cepat.

---

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
