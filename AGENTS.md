# AGENTS.md

# Knott - Development Guidelines

Dokumen ini berisi pedoman pengembangan aplikasi Notes App menggunakan Flutter dan SQLite.

Seluruh AI coding agent maupun developer yang berkontribusi pada proyek ini WAJIB mengikuti aturan dan konvensi yang dijelaskan dalam dokumen ini.

Sebelum melakukan perubahan kode, baca terlebih dahulu:
- `AGENTS.md` sebagai pedoman teknis pengembangan.
- `PRD.md` sebagai spesifikasi kebutuhan dan ruang lingkup produk.

---

## 1. Project Overview

Notes App adalah aplikasi pencatatan sederhana berbasis Flutter dengan SQLite sebagai penyimpanan lokal.

Aplikasi memungkinkan pengguna untuk:
- Membuat catatan.
- Melihat daftar catatan.
- Melihat detail catatan.
- Mengedit catatan.
- Menghapus satu atau beberapa catatan sekaligus.
- Pin dan unpin satu atau beberapa catatan sekaligus.

### 1.1 Technology Stack

| Technology | Version / Implementation |
|---|---|
| Flutter | 3.50.1 |
| Dart | 3.14.0 |
| Platform | Android |
| Database | SQLite |
| Database Package | sqflite |
| Path Management | path |
| Date Formatting | intl |
| State Management | Flutter StatefulWidget / setState |
| Navigation | Flutter Navigator |

Gunakan versi Flutter dan Dart yang sudah ditentukan. Jangan mengubah versi framework atau SDK tanpa alasan teknis yang jelas.

### 1.2 Dependencies

Dependensi utama yang digunakan:

| Package | Version | Purpose |
|---|---|---|
| sqflite | ^2.4.6 | SQLite database operations |
| path | ^1.9.1 | Database file path management |
| intl | ^0.20.3 | Date formatting |

Aturan dependensi:
- Jangan menambahkan package tanpa kebutuhan yang jelas.
- Prioritaskan fitur bawaan Flutter dan Dart.
- Jangan memasang state management tambahan seperti Provider, Riverpod, Bloc, atau GetX.
- Jangan memasang package UI tambahan jika komponen bawaan Flutter sudah mencukupi.
- Apabila membutuhkan dependensi baru, jelaskan alasan dan manfaatnya sebelum menambahkannya.

---

## 2. Architecture

Proyek menggunakan **Feature-Based Architecture** dengan pemisahan tiga direktori utama:

- `app/`
- `core/`
- `features/`

Arsitektur mengikuti pola organisasi proyek PoDo, tetapi disederhanakan sesuai kebutuhan Notes App.

### 2.1 Architecture Principles

1. Organisasikan kode berdasarkan fitur dan tanggung jawab.
2. Pisahkan UI dari operasi database.
3. Gunakan Repository Pattern untuk mengakses data.
4. Letakkan komponen yang digunakan lintas fitur di `core/`.
5. Letakkan komponen khusus notes di dalam `features/notes/`.
6. Hindari duplikasi implementasi.
7. Jangan membuat abstraksi atau lapisan tambahan yang tidak memiliki manfaat nyata.

### 2.2 Application Flow

Alur komunikasi aplikasi:

```text
Presentation (Screens & Widgets)
              |
              v
       Note Repository
              |
              v
       Database Helper
              |
              v
         SQLite
```

Model `Note` digunakan untuk merepresentasikan data yang dipertukarkan antara repository dan lapisan aplikasi.

**Important:**
- Screen tidak boleh menjalankan query SQL secara langsung.
- Widget tidak boleh mengakses database secara langsung.
- Seluruh operasi data harus melalui `NoteRepository`.
- `DatabaseHelper` bertanggung jawab atas koneksi dan inisialisasi database, bukan business logic fitur notes.

---

## 3. Project Structure

Gunakan struktur folder berikut sebagai acuan utama.

```text
notes_app/
├── android/
│
├── assets/
│   └── images/
│
├── docs/
│
├── lib/
│   ├── app/
│   │   ├── app.dart
│   │   └── routes.dart
│   │
│   ├── core/
│   │   ├── database/
│   │   │   └── database_helper.dart
│   │   │
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   ├── app_colors.dart
│   │   │   └── app_typography.dart
│   │   │
│   │   └── widgets/
│   │       ├── app_button.dart
│   │       └── confirm_dialog.dart
│   │
│   ├── features/
│   │   └── notes/
│   │       ├── models/
│   │       │   └── note.dart
│   │       │
│   │       ├── repositories/
│   │       │   └── note_repository.dart
│   │       │
│   │       ├── screens/
│   │       │   ├── notes_screen.dart
│   │       │   ├── note_detail_screen.dart
│   │       │   └── note_form_screen.dart
│   │       │
│   │       └── widgets/
│   │           ├── note_card.dart
│   │           ├── note_empty_state.dart
│   │           ├── note_editor.dart
│   │           └── note_selection_toolbar.dart
│   │
│   └── main.dart
│
├── test/
│   ├── core/
│   │   └── database/
│   │
│   └── features/
│       └── notes/
│
├── AGENTS.md
├── PRD.md
├── README.md
├── analysis_options.yaml
├── pubspec.yaml
└── pubspec.lock
```

### 3.1 Folder Responsibilities

#### `lib/app/`

Mengatur konfigurasi utama aplikasi.

**app.dart**
- Menyediakan root widget aplikasi.
- Mengatur konfigurasi MaterialApp.
- Menghubungkan tema aplikasi.
- Menghubungkan konfigurasi navigasi.

**routes.dart**
- Mendefinisikan navigasi antarhalaman.
- Mengelola route aplikasi.
- Menentukan cara mengirim parameter antarhalaman.

Jangan meletakkan implementasi UI halaman atau query database di direktori ini.

#### `lib/core/`

Berisi komponen dan infrastruktur yang digunakan lintas fitur.

**`core/database/`**

Berisi:
- Inisialisasi SQLite.
- Konfigurasi database.
- Pembuatan tabel.
- Pengelolaan versi database.
- Database connection management.

`database_helper.dart` menjadi satu pintu untuk memperoleh instance database.

**`core/theme/`**

Berisi konfigurasi desain aplikasi.

| File | Responsibility |
|---|---|
| app_theme.dart | Konfigurasi ThemeData dan Material 3 |
| app_colors.dart | Centralized color palette |
| app_typography.dart | Typography dan text styles |

Hindari penggunaan warna dan styling yang tidak konsisten antarhalaman.

**`core/widgets/`**

Berisi widget umum yang dapat digunakan kembali di berbagai fitur.

Contoh:
- App button.
- Confirmation dialog.
- Komponen UI generik lainnya.

Jangan memasukkan widget khusus notes seperti `note_card.dart` ke direktori ini.

#### `lib/features/notes/`

Seluruh implementasi fitur pencatatan berada di sini.

**`models/`**

Berisi representasi data catatan.

`note.dart` bertanggung jawab atas:
- Definisi class Note.
- Representasi properti catatan.
- Konversi Map SQLite menjadi objek Note.
- Konversi objek Note menjadi Map untuk operasi database.

**`repositories/`**

Berisi pengelolaan akses data.

`note_repository.dart` menangani:
- Mengambil seluruh catatan.
- Mengambil catatan berdasarkan ID.
- Menambahkan catatan.
- Memperbarui catatan.
- Menghapus satu catatan.
- Menghapus banyak catatan.
- Memperbarui status pin.
- Melakukan pin dan unpin banyak catatan.

Repository bertanggung jawab sebagai perantara antara aplikasi dan database.

**`screens/`**

Berisi halaman utama fitur notes.

| File | Responsibility |
|---|---|
| notes_screen.dart | Daftar catatan dan selection mode |
| note_detail_screen.dart | Detail lengkap catatan |
| note_form_screen.dart | Form tambah dan edit catatan |

Gunakan satu form untuk operasi tambah dan edit agar tidak terjadi duplikasi kode.

**`widgets/`**

Berisi komponen UI khusus fitur notes.

| File | Responsibility |
|---|---|
| note_card.dart | Menampilkan ringkasan catatan |
| note_empty_state.dart | Empty state daftar catatan |
| note_editor.dart | Input judul dan isi catatan |
| note_selection_toolbar.dart | Toolbar ketika beberapa catatan dipilih |

Widget harus dibuat reusable apabila memang digunakan lebih dari satu tempat atau memiliki tanggung jawab UI yang jelas.

#### `test/`

Berisi seluruh pengujian aplikasi.

Struktur test mengikuti pengelompokan direktori dalam `lib/`.

- `test/core/`: Pengujian infrastruktur dan database.
- `test/features/notes/`: Pengujian model dan repository notes.

---

## 4. Database Guidelines

Database menggunakan SQLite melalui package `sqflite`.

### 4.1 Database Configuration

| Property | Value |
|---|---|
| Database Name | notes.db |
| Table Name | notes |
| Database Version | 1 |
| Primary Key | id |

Database harus dibuat secara otomatis saat pertama kali aplikasi dijalankan dan diakses.

### 4.2 Database Schema

Tabel `notes` menggunakan struktur berikut:

| Column | Type | Constraint |
|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| title | TEXT | NOT NULL |
| content | TEXT | NOT NULL |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |
| is_pinned | INTEGER | NOT NULL DEFAULT 0 |

### 4.3 Database Rules

1. Gunakan `INTEGER PRIMARY KEY AUTOINCREMENT` untuk ID.
2. Simpan tanggal sebagai Unix timestamp dalam milidetik.
3. Simpan status pin menggunakan integer `0` atau `1`.
4. `created_at` dibuat ketika catatan pertama kali disimpan.
5. `updated_at` diperbarui setiap kali catatan mengalami perubahan.
6. Jangan mengubah `created_at` ketika mengedit catatan.
7. Database harus mempertahankan data setelah aplikasi ditutup.
8. Gunakan parameterized queries untuk menghindari penyusunan query SQL yang tidak aman.
9. Gunakan transaction atau batch untuk operasi multiple.
10. Jangan menghapus atau membuat ulang database secara sembarangan ketika melakukan perubahan schema.

### 4.4 Repository Rules

Seluruh operasi database harus diimplementasikan melalui `NoteRepository`.

Minimal operasi yang disediakan:

| Method | Purpose |
|---|---|
| getAllNotes() | Mengambil seluruh catatan |
| getNoteById() | Mengambil catatan berdasarkan ID |
| insertNote() | Menambahkan catatan |
| updateNote() | Memperbarui catatan |
| deleteNote() | Menghapus satu catatan |
| deleteNotes() | Menghapus beberapa catatan |
| updatePinStatus() | Mengubah status pin satu catatan |
| updatePinStatusBulk() | Mengubah status pin beberapa catatan |

Nama dan signature method boleh disesuaikan dengan implementasi, selama tanggung jawabnya tetap jelas.

Operasi multiple harus menggunakan satu transaction atau batch yang sesuai agar perubahan data berjalan secara konsisten.

---

## 5. Feature Implementation Rules

### 5.1 Create Note

- Judul wajib diisi.
- Isi catatan wajib diisi.
- Validasi menggunakan nilai yang sudah di-trim untuk memastikan input bukan hanya whitespace.
- Tanggal dibuat secara otomatis.
- Status awal `is_pinned` adalah `false`.
- Setelah berhasil disimpan, daftar catatan harus diperbarui.
- Berikan feedback kepada pengguna ketika operasi berhasil atau gagal.

### 5.2 Read Notes

Daftar catatan harus dibagi menjadi dua bagian:

1. **Pinned:** Catatan yang memiliki `is_pinned = 1`.
2. **Notes:** Catatan yang memiliki `is_pinned = 0`.

Aturan pengurutan:
- Pinned ditampilkan terlebih dahulu.
- Setiap bagian diurutkan berdasarkan `updated_at DESC`.
- Jangan mengubah data database hanya untuk kebutuhan pengurutan.

Setiap item minimal menampilkan:
- Judul.
- Cuplikan isi.
- Tanggal yang relevan.
- Indikator pin jika catatan dipin.

### 5.3 Note Detail

Halaman detail menampilkan:
- Judul lengkap.
- Isi lengkap.
- Tanggal pembuatan.
- Tanggal terakhir diperbarui.
- Tindakan edit.
- Tindakan pin/unpin.
- Tindakan delete.

### 5.4 Update Note

- Form harus menampilkan data sebelumnya.
- Judul dan isi dapat diubah.
- `updated_at` diperbarui otomatis.
- `created_at` tidak berubah.
- Perubahan harus disimpan ke SQLite.
- Sediakan cara membatalkan perubahan.

### 5.5 Delete Note

- Penghapusan satu catatan harus meminta konfirmasi.
- Setelah dikonfirmasi, data dihapus dari database.
- Perbarui tampilan setelah penghapusan berhasil.
- Jangan menghapus catatan tanpa tindakan eksplisit dari pengguna.

### 5.6 Multiple Selection

Selection mode harus dikelola pada `notes_screen.dart`.

Ketentuan:
- Pengguna dapat memilih beberapa catatan.
- Jumlah item yang dipilih harus terlihat.
- Item terpilih memiliki indikator visual yang jelas.
- Pengguna dapat membatalkan pilihan.
- Sediakan tindakan untuk keluar dari selection mode.

Ketika selection mode aktif, toolbar menyediakan:
- Pin.
- Unpin.
- Delete.

Tindakan bulk pin dan unpin harus menerapkan status yang ditentukan kepada seluruh catatan terpilih. Operasi harus idempotent, sehingga memperbarui catatan yang sudah berada pada status tersebut tidak menyebabkan masalah.

Tindakan delete harus menampilkan konfirmasi sebelum melakukan penghapusan.

Setelah operasi selesai, perbarui daftar dan kosongkan selection state.

### 5.7 State Management

Gunakan mekanisme bawaan Flutter.

Ketentuan:
- Gunakan `StatefulWidget` ketika halaman membutuhkan state lokal.
- Gunakan `setState` untuk memperbarui UI.
- Gunakan asynchronous method (`async`/`await`) untuk operasi database.
- Tangani loading state dan error state.
- Hindari query database berulang yang tidak diperlukan.
- Pastikan widget tidak melakukan `setState` setelah sudah di-dispose.

Jangan menambahkan state management package tanpa kebutuhan yang benar-benar terbukti.

---

## 6. UI/UX Guidelines

Desain aplikasi harus sederhana, modern, konsisten, dan mudah dipahami.

### 6.1 Design Principles

**Simplicity**
- Hindari elemen dekoratif yang tidak diperlukan.
- Prioritaskan fungsi utama.
- Jangan membuat interface terlalu ramai.

**Consistency**
- Gunakan warna dan typography terpusat.
- Gunakan spacing yang konsisten.
- Gunakan komponen UI yang reusable.

**Clarity**
- Setiap tombol harus memiliki fungsi yang jelas.
- Gunakan ikon yang familiar.
- Berikan feedback setelah tindakan pengguna.

**Readability**
- Judul harus mudah dibedakan dari isi.
- Gunakan kontras warna yang memadai.
- Hindari ukuran teks yang terlalu kecil.

### 6.2 UI Implementation Rules

- Gunakan Material 3.
- Gunakan Material Icons atau ikon bawaan Flutter.
- Prioritaskan layout yang responsif.
- Gunakan `SafeArea` jika diperlukan.
- Pastikan area interaksi cukup nyaman disentuh.
- Hindari hardcoded warna berulang.
- Hindari penggunaan gradient dan shadow berlebihan.
- Jangan menggunakan emoji sebagai pengganti ikon fungsional.
- Jangan menambahkan elemen UI hanya untuk membuat aplikasi terlihat lebih kompleks.

### 6.3 Empty State

Apabila belum ada catatan:
- Tampilkan pesan bahwa belum ada catatan.
- Berikan penjelasan singkat.
- Sediakan tombol untuk membuat catatan pertama.

### 6.4 Feedback

Berikan feedback yang sesuai untuk:
- Catatan berhasil disimpan.
- Catatan berhasil diperbarui.
- Catatan berhasil dihapus.
- Catatan berhasil dipin atau di-unpin.
- Operasi gagal.
- Input tidak valid.

Gunakan komponen bawaan Flutter seperti `SnackBar`, `AlertDialog`, dan form validation.

---

## 7. Navigation Guidelines

Navigasi aplikasi dikelola melalui `app/routes.dart`.

Halaman utama:

| Route | Screen | Purpose |
|---|---|---|
| `/` | NotesScreen | Daftar catatan |
| `/note/detail` | NoteDetailScreen | Detail catatan |
| `/note/form` | NoteFormScreen | Tambah atau edit catatan |

Ketentuan:
- Gunakan named route atau mekanisme navigasi Flutter yang terpusat.
- Kirim ID catatan ketika membuka detail.
- Kirim data catatan ketika membuka form edit sesuai kebutuhan.
- Form tambah dan edit harus menggunakan screen yang sama.
- Pastikan halaman sebelumnya mendapatkan informasi bahwa data berubah sehingga dapat memuat ulang daftar.
- Jangan membuat sistem navigasi tambahan yang tidak diperlukan.

---

## 8. Date & Time Formatting

Gunakan package `intl` untuk formatting tanggal.

Ketentuan:
- Simpan tanggal menggunakan timestamp milidetik.
- Format tampilan tanggal menggunakan bahasa Indonesia.
- Tanggal pembuatan dan pembaruan harus dibedakan.
- Jangan menyimpan tanggal dalam format presentasi seperti `11 Desember 2026` ke database.
- Lakukan formatting hanya ketika menampilkan data.

Contoh format:
- `11 Desember 2026`
- `11 Des 2026`

Pastikan locale Indonesia sudah diinisialisasi sebelum menggunakan format tanggal lokal.

---

## 9. Error Handling

Seluruh operasi asynchronous harus memiliki penanganan error yang sesuai.

Ketentuan:
- Jangan membiarkan exception database menyebabkan aplikasi crash tanpa penanganan.
- Tampilkan pesan error yang dapat dipahami pengguna.
- Jangan menampilkan stack trace kepada pengguna.
- Gunakan `try-catch` pada batas operasi yang membutuhkan penanganan.
- Jangan menyembunyikan error dengan catch kosong.
- Pastikan loading state dihentikan ketika operasi gagal.

Untuk operasi multiple, pastikan kegagalan tidak meninggalkan perubahan data yang sebagian berhasil apabila operasi tersebut seharusnya bersifat atomik.

---

## 10. Code Quality & Conventions

### 10.1 Naming Convention

Gunakan konvensi Dart:

| Element | Convention | Example |
|---|---|---|
| Class | PascalCase | NoteRepository |
| Variable | camelCase | noteTitle |
| Method | camelCase | getAllNotes |
| Constant | lowerCamelCase | defaultPadding |
| File | snake_case | note_repository.dart |
| Directory | snake_case | features/notes |

### 10.2 Coding Rules

- Ikuti Dart style guide.
- Gunakan null safety.
- Pilih nama class, method, dan variabel yang deskriptif.
- Hindari fungsi yang terlalu panjang.
- Hindari duplikasi kode.
- Pisahkan UI, data access, dan model.
- Gunakan `const` pada widget yang memungkinkan.
- Hindari penggunaan `dynamic` tanpa alasan kuat.
- Hindari hardcoded values yang seharusnya menjadi konstanta.
- Tambahkan komentar hanya ketika diperlukan untuk menjelaskan logika yang tidak jelas.
- Jangan membuat abstraksi berlebihan.

### 10.3 File Organization

- Satu class utama sebaiknya memiliki satu file sendiri.
- Jangan menggabungkan seluruh aplikasi dalam `main.dart`.
- Jangan membuat file baru jika fungsi tersebut masih masuk akal berada dalam file yang sudah tersedia.
- Jangan memindahkan file antarfolder tanpa memperhatikan tanggung jawab arsitektur.
- Hindari circular dependencies.

### 10.4 Imports

- Gunakan package imports untuk kode dalam `lib/` jika sesuai dengan struktur proyek.
- Hindari relative imports yang terlalu panjang.
- Hapus import yang tidak digunakan.
- Jangan membuat import circular.

---

## 11. Testing Guidelines

Pengujian harus mencakup model, database, repository, dan fungsionalitas utama.

### 11.1 Model Testing

Uji:
- Pembuatan objek Note.
- Konversi Map menjadi Note.
- Konversi Note menjadi Map.
- Konversi status pin dari integer menjadi boolean dan sebaliknya.

### 11.2 Database Testing

Uji:
- Inisialisasi database.
- Pembuatan tabel.
- Insert data.
- Query data.
- Update data.
- Delete data.
- Persistensi data.

### 11.3 Repository Testing

Uji:
- Mengambil seluruh catatan.
- Mengambil catatan berdasarkan ID.
- Menambahkan catatan.
- Mengedit catatan.
- Menghapus satu catatan.
- Menghapus beberapa catatan.
- Pin satu catatan.
- Unpin satu catatan.
- Pin beberapa catatan.
- Unpin beberapa catatan.
- Operasi terhadap ID yang tidak ditemukan.
- Operasi multiple dengan daftar ID kosong.

### 11.4 UI Testing

Uji:
- Empty state.
- Menampilkan daftar catatan.
- Navigasi ke detail.
- Form tambah catatan.
- Form edit catatan.
- Validasi input.
- Selection mode.
- Multiple delete confirmation.
- Multiple pin dan unpin.

### 11.5 Testing Rules

- Gunakan Flutter test framework.
- Hindari pengujian yang bergantung pada database produksi atau data pribadi pengguna.
- Gunakan database sementara atau in-memory untuk pengujian bila didukung.
- Pastikan setiap pengujian terisolasi.
- Jangan mengandalkan urutan eksekusi test.

Apabila membutuhkan implementasi SQLite untuk pengujian desktop, `sqflite_common_ffi` dapat digunakan sebagai test dependency tanpa menjadikannya dependensi runtime aplikasi Android.

---

## 12. Development Workflow

Setiap implementasi fitur harus mengikuti alur berikut:

1. Baca `AGENTS.md` dan `PRD.md`.
2. Periksa struktur proyek yang sudah ada.
3. Identifikasi file yang perlu dibuat atau diubah.
4. Implementasikan perubahan sesuai arsitektur.
5. Jalankan formatter.
6. Jalankan static analysis.
7. Jalankan pengujian yang relevan.
8. Perbaiki seluruh error yang ditemukan.

### 12.1 Development Commands

Mengambil dependensi:

```bash
flutter pub get
```

Menjalankan aplikasi:

```bash
flutter run
```

Menjalankan formatter:

```bash
dart format .
```

Menjalankan static analysis:

```bash
flutter analyze
```

Menjalankan seluruh test:

```bash
flutter test
```

### 12.2 Before Finishing a Task

Sebelum menyelesaikan suatu pekerjaan:
- Pastikan tidak ada error compilation.
- Pastikan tidak ada error baru dari static analysis.
- Pastikan fitur yang diubah berjalan.
- Jalankan test yang relevan.
- Pastikan tidak ada perubahan yang tidak berkaitan.
- Perbarui dokumentasi jika memang diperlukan.

Jangan mengklaim suatu pengujian berhasil apabila pengujian tersebut belum dijalankan.

---

## 13. Scope Restrictions

Jangan mengimplementasikan fitur di luar ruang lingkup PRD tanpa persetujuan.

Fitur yang tidak termasuk versi pertama:

- Authentication dan user account.
- Cloud synchronization.
- Backend API.
- Sharing notes.
- Image attachments.
- Voice notes.
- Notifications dan reminders.
- Categories dan folders.
- Rich text editor.
- Markdown editor.
- Multi-device synchronization.

Jangan menambahkan fitur hanya karena package atau template tertentu menyediakannya.

Prioritaskan penyelesaian kebutuhan utama.

---

## 14. Important Instructions for AI Agents

Ketika mengerjakan proyek ini, AI coding agent harus mengikuti ketentuan berikut:

1. **Read Before Coding:** Selalu baca `PRD.md` dan `AGENTS.md` sebelum melakukan implementasi.
2. **Respect Existing Architecture:** Pertahankan struktur `app/`, `core/`, dan `features/`.
3. **No Unnecessary Dependencies:** Jangan memasang package tambahan tanpa alasan teknis.
4. **Database Integrity:** Jangan menghapus atau mereset database pengguna untuk memperbaiki masalah implementasi.
5. **No UI-Database Coupling:** Jangan menulis query SQLite langsung di dalam screen atau widget.
6. **No Overengineering:** Jangan menerapkan pola arsitektur kompleks yang tidak dibutuhkan.
7. **Consistent UI:** Ikuti pedoman desain dan gunakan theme terpusat.
8. **Preserve Existing Code:** Jangan mengubah bagian yang tidak berkaitan dengan tugas.
9. **Validate Changes:** Jalankan formatter, analyzer, dan pengujian yang relevan.
10. **Update Documentation:** Jika ada perubahan arsitektur, dependensi, schema, atau scope, perbarui dokumentasi terkait.

### 14.1 Handling Requirement Changes

Jika terdapat kebutuhan baru:
- Periksa apakah kebutuhan tersebut sesuai dengan tujuan aplikasi.
- Identifikasi dampaknya terhadap arsitektur dan database.
- Hindari perubahan yang merusak fitur sebelumnya.
- Perbarui `PRD.md` apabila perubahan mengubah kebutuhan produk.
- Perbarui dokumen ini apabila perubahan memengaruhi aturan teknis pengembangan.

### 14.2 Implementation Priority

Urutan prioritas pengembangan:

1. Project setup dan konfigurasi awal.
2. Database initialization.
3. Note model.
4. Note repository dan operasi CRUD.
5. Notes list screen.
6. Add dan edit note.
7. Note detail.
8. Single pin dan unpin.
9. Multiple selection.
10. Multiple delete dan multiple pin/unpin.
11. UI refinement.
12. Testing dan final verification.

Jangan melanjutkan ke fitur yang bergantung pada implementasi sebelumnya apabila fondasi tersebut belum bekerja dengan baik.

---

## 15. Definition of Done

Pekerjaan dinyatakan selesai apabila:
- Implementasi sesuai dengan PRD.
- Struktur folder mengikuti pedoman.
- Tidak ada duplikasi implementasi yang tidak diperlukan.
- Database bekerja dengan benar.
- UI dan repository memiliki pemisahan tanggung jawab.
- Tidak ada error kritis.
- Static analysis tidak menunjukkan error baru.
- Pengujian yang relevan berhasil.
- Dokumentasi diperbarui apabila diperlukan.

---

## Final Principle

**Build a simple, reliable, and maintainable notes application.**

Fokus utama proyek adalah implementasi CRUD SQLite yang benar, pengelolaan catatan yang mudah, dan antarmuka yang bersih.

Jangan mengorbankan kesederhanaan demi kompleksitas yang tidak dibutuhkan.

Setiap keputusan teknis harus memiliki alasan yang jelas dan mendukung kebutuhan produk.