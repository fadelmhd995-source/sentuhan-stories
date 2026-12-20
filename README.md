# SENTUHAN.STORIES

Aplikasi mobile berbasis Flutter untuk layanan wedding content creator dan dokumentasi berbagai acara dari SENTUHAN.STORIES.

**Tagline:** Capture Moment  
**Slogan:** Sentuhan rasa melalui stories

## Tentang Aplikasi

SENTUHAN.STORIES merupakan aplikasi yang dirancang untuk memudahkan pelanggan mengenal layanan, melihat katalog, melakukan pemesanan, serta memantau status booking secara digital.

## Layanan

- Wedding
- Birthday
- Graduation
- All Event

## Fitur Aplikasi

- Login dan autentikasi pengguna menggunakan Firebase Authentication.
- Katalog layanan.
- Keranjang pemesanan.
- Checkout pemesanan.
- Riwayat transaksi.
- Pemantauan status booking.
- Halaman admin untuk mengelola pesanan.
- Penyimpanan data menggunakan Cloud Firestore.
- Kontak dan pemesanan melalui WhatsApp.

## Teknologi yang Digunakan

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Provider

## Struktur Project

```text
lib/
├── models/
├── providers/
├── screens/
├── services/
├── firebase_options.dart
└── main.dart

assets/
└── images/
```

## Informasi Kontak

**SENTUHAN.STORIES**

- Instagram: [@sentuhan.stories](https://www.instagram.com/sentuhan.stories/)
- WhatsApp: [Hubungi Admin](https://wa.me/6281539910540)
- Lokasi: Jambi, Indonesia

## Menjalankan Project

1. Pastikan Flutter dan Dart sudah terpasang.
2. Clone repository.
3. Masuk ke folder project.
4. Jalankan perintah berikut:

```bash
flutter pub get
flutter run
```

## Developer

Project ini dikembangkan sebagai aplikasi mobile SENTUHAN.STORIES menggunakan Flutter dan Firebase.

## Alur Penggunaan Aplikasi

1. Pengguna membuka aplikasi SENTUHAN.STORIES.
2. Pengguna melakukan login ke akun.
3. Pengguna melihat katalog layanan yang tersedia.
4. Pengguna memilih layanan dan memasukkannya ke keranjang.
5. Pengguna melanjutkan ke halaman checkout.
6. Pengguna mengirimkan pesanan.
7. Data pemesanan disimpan ke Cloud Firestore.
8. Pengguna dapat melihat riwayat dan status pemesanan.
9. Admin dapat melihat serta memperbarui status pemesanan.

## Status Pemesanan

Status pemesanan yang digunakan dalam aplikasi:

- Menunggu Konfirmasi
- Diproses
- Disetujui
- Ditolak