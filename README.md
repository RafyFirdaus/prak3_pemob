# Praktikum 3 - Daftar Tugas Firestore

Salinan terpisah dari Praktikum 2. Aplikasi memakai Firebase Authentication dan Firestore; data SQLite lama tidak otomatis dipindahkan.

## Konfigurasi
1. Install Firebase CLI dan FlutterFire CLI, lalu jalankan `firebase login`.
2. Buat proyek Firebase dan Firestore Database, kemudian aktifkan Authentication > Sign-in method > Email/Password.
3. Jalankan `flutterfire configure` di direktori ini dan pilih proyek serta platform Android. Perintah ini mengganti `lib/firebase_options.dart` placeholder.
4. Salin isi `firestore.rules` ke tab Firestore Database > Rules dan publikasikan.
5. Jalankan `flutter pub get` dan `flutter run`.

Uji dengan dua akun: tambah, centang, edit, dan hapus tugas; pastikan setiap akun hanya melihat tugasnya sendiri. Ubah data di Firebase Console untuk menguji pembaruan langsung. Jangan simpan kata sandi akun di repository.
