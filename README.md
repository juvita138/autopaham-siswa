# AUTO PAHAM - Aplikasi Siswa (Flutter)

Aplikasi Android untuk siswa SMA Dirgantara (AUTO PAHAM): login dengan NIS, melihat tugas, nilai, absensi, jadwal, dan menerima notifikasi dari guru.

## Kebutuhan

- Flutter SDK (Dart `^3.13.5`, Flutter 3.50+)
- Android Studio / Android SDK
- Backend Laravel AUTO PAHAM berjalan di port 8000 (lihat repo `autopaham-backend`)

## Cara menjalankan

1. Ambil kode lalu install dependensi:

   ```bash
   flutter pub get
   ```

2. Minta file `google-services.json` (Firebase project AUTO PAHAM) ke pemilik proyek, lalu letakkan di:

   ```
   android/app/google-services.json
   ```

   File ini sengaja tidak disertakan di repo publik karena berisi konfigurasi Firebase.

3. Nyalakan backend Laravel di `http://<ip-laptop>:8000`, lalu sesuaikan daftar alamat API di `lib/services/api_service_siswa.dart` bila perlu:

   - `http://10.0.2.2:8000/api` -> emulator Android
   - `http://192.168.100.10:8000/api` -> HP fisik di Wi-Fi yang sama
   - `http://127.0.0.1:8000/api` -> HP fisik via USB dengan `adb reverse tcp:8000 tcp:8000`

4. Jalankan aplikasi:

   ```bash
   flutter run
   ```

   Atau build APK:

   ```bash
   flutter build apk --release
   ```

## Catatan

- Login memakai NIS dan password. Backend dan database MySQL `autopaham` harus menyala; akun Firebase dibuat otomatis saat login pertama kali.
- Untuk mencoba dengan data contoh, jalankan `php artisan db:seed --force` di repo backend lalu login dengan NIS `240799` dan password bebas minimal 6 karakter.
- Notifikasi tugas dan nilai memakai Firebase Cloud Messaging (topik `role_siswa`).
- Folder `build/` dan `.dart_tool/` tidak disertakan di repo; keduanya dibuat otomatis oleh Flutter.
