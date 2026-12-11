# Product Requirements Document (PRD)
# Flutter Notes App

**Status:** Draft  
**Versi:** 1.0  
**Platform:** Android  
**Framework:** Flutter 3.50.1  
**Dart SDK:** 3.14.0  
**Database:** SQLite  
**Database Package:** sqflite

---

## 1. Product Overview

### 1.1 Deskripsi Produk

Flutter Notes App adalah aplikasi pencatatan sederhana yang memungkinkan pengguna membuat, menyimpan, melihat, mengedit, menghapus, dan mengelola catatan secara lokal menggunakan database SQLite.

Aplikasi dirancang dengan antarmuka yang sederhana, intuitif, dan mudah digunakan. Fokus utamanya adalah memberikan pengalaman mencatat yang cepat tanpa elemen UI yang berlebihan.

Seluruh catatan disimpan secara lokal di perangkat sehingga pengguna dapat mengakses catatan tanpa memerlukan koneksi internet.

### 1.2 Tujuan Produk

Tujuan pengembangan aplikasi ini adalah:

1. Mengimplementasikan operasi CRUD menggunakan SQLite.
2. Menyediakan pengelolaan catatan yang sederhana dan mudah dipahami.
3. Memungkinkan pengguna mengelompokkan catatan penting melalui fitur pin.
4. Mendukung operasi terhadap beberapa catatan sekaligus.
5. Menerapkan desain antarmuka yang konsisten, bersih, dan tidak membingungkan.

### 1.3 Target Pengguna

Pengguna umum yang membutuhkan aplikasi pencatatan sederhana untuk menyimpan informasi, ide, pengingat pribadi, maupun catatan sehari-hari.

---

## 2. Scope dan Batasan Produk

### 2.1 In Scope

Fitur yang wajib tersedia dalam aplikasi:

- Membuat catatan baru.
- Menampilkan daftar seluruh catatan.
- Melihat detail catatan.
- Mengedit catatan.
- Menghapus satu catatan.
- Menghapus beberapa catatan sekaligus.
- Pin satu catatan.
- Pin beberapa catatan sekaligus.
- Unpin satu catatan.
- Unpin beberapa catatan sekaligus.
- Menampilkan tanggal pembuatan dan perubahan catatan.
- Penyimpanan data menggunakan SQLite.
- Mempertahankan data setelah aplikasi ditutup dan dibuka kembali.

### 2.2 Out of Scope

Fitur berikut tidak termasuk dalam ruang lingkup versi pertama:

- Sinkronisasi cloud.
- Login dan registrasi pengguna.
- Kolaborasi atau berbagi catatan.
- Upload gambar dan lampiran.
- Rekaman suara.
- Reminder dan notifikasi.
- Kategori dan folder catatan.
- Rich text editor.
- Markdown editor.
- Sinkronisasi antarperangkat.

Fitur di luar scope dapat dipertimbangkan untuk pengembangan berikutnya.

---

## 3. Functional Requirements

### FR-01: Membuat Catatan

Pengguna dapat membuat catatan baru melalui tombol tambah pada halaman utama.

Setiap catatan memiliki informasi:

- Judul.
- Isi catatan.
- Tanggal pembuatan.

Ketentuan:
- Judul wajib diisi.
- Isi catatan wajib diisi.
- Input tidak boleh hanya berisi spasi.
- Tanggal pembuatan dibuat secara otomatis oleh sistem.
- Catatan disimpan ke database SQLite.
- Setelah berhasil disimpan, pengguna diarahkan kembali ke daftar catatan.

### FR-02: Melihat Daftar Catatan

Pengguna dapat melihat seluruh catatan yang tersimpan pada halaman utama.

Ketentuan:
- Catatan ditampilkan dalam bentuk daftar atau grid yang mudah dibaca.
- Setiap item menampilkan judul, cuplikan isi, dan tanggal.
- Catatan yang dipin ditampilkan pada bagian terpisah bernama Pinned.
- Catatan lainnya ditampilkan pada bagian Notes.
- Catatan terbaru ditampilkan terlebih dahulu berdasarkan waktu pembaruan.
- Apabila belum ada catatan, tampilkan empty state yang informatif dan tombol untuk membuat catatan pertama.

### FR-03: Melihat Detail Catatan

Pengguna dapat membuka catatan dari daftar untuk melihat informasi lengkap.

Informasi yang ditampilkan:
- Judul.
- Isi lengkap.
- Tanggal pembuatan.
- Tanggal terakhir diperbarui.

Ketentuan:
- Isi catatan ditampilkan secara utuh.
- Pengguna dapat mengakses tindakan edit, pin/unpin, dan delete.
- Detail catatan tidak dapat diedit secara langsung tanpa masuk ke mode edit.

### FR-04: Mengedit Catatan

Pengguna dapat mengubah judul dan isi catatan yang sudah tersimpan.

Ketentuan:
- Form edit menggunakan data catatan sebelumnya sebagai nilai awal.
- Judul dan isi dapat diperbarui.
- Sistem memperbarui kolom `updated_at` secara otomatis.
- Kolom `created_at` tidak berubah.
- Perubahan disimpan ke SQLite.
- Pengguna dapat membatalkan proses edit tanpa menyimpan perubahan.

### FR-05: Menghapus Catatan Tunggal

Pengguna dapat menghapus satu catatan melalui halaman detail atau tindakan pada item catatan.

Ketentuan:
- Sistem menampilkan konfirmasi sebelum penghapusan.
- Setelah dikonfirmasi, catatan dihapus dari SQLite.
- Daftar catatan diperbarui secara otomatis.
- Penghapusan tidak dapat dibatalkan pada versi pertama.

### FR-06: Menghapus Banyak Catatan

Pengguna dapat memilih beberapa catatan untuk dihapus sekaligus.

Ketentuan:
- Pengguna dapat memasuki selection mode.
- Setiap catatan memiliki indikator pemilihan.
- Pengguna dapat memilih dan membatalkan pemilihan beberapa catatan.
- Jumlah catatan yang dipilih ditampilkan.
- Tersedia tindakan Delete Selected.
- Sistem meminta konfirmasi sebelum menghapus.
- Penghapusan dilakukan menggunakan operasi batch atau transaction.
- Daftar diperbarui setelah operasi berhasil.
- Selection mode berakhir setelah penghapusan selesai.

### FR-07: Pin dan Unpin Catatan Tunggal

Pengguna dapat menandai catatan penting menggunakan fitur pin.

Ketentuan:
- Setiap catatan memiliki status pin.
- Catatan yang dipin ditampilkan pada bagian Pinned.
- Catatan yang tidak dipin ditampilkan pada bagian Notes.
- Pengguna dapat melakukan pin dan unpin dari halaman detail maupun daftar catatan.
- Perubahan status disimpan secara permanen di SQLite.

### FR-08: Pin dan Unpin Banyak Catatan

Pengguna dapat memilih beberapa catatan untuk melakukan pin atau unpin sekaligus.

Ketentuan:
- Operasi menggunakan selection mode.
- Pengguna dapat memilih beberapa catatan.
- Sistem menyediakan tindakan Pin Selected dan Unpin Selected sesuai status catatan yang dipilih.
- Catatan yang sudah dipin tidak perlu diproses ulang saat melakukan pin.
- Catatan yang belum dipin tidak perlu diproses ulang saat melakukan unpin.
- Perubahan disimpan ke SQLite.
- Daftar catatan diperbarui setelah operasi selesai.

---

## 4. User Interface Requirements

### 4.1 Design Principles

Antarmuka harus memenuhi prinsip berikut:

1. **Simplicity:** Menghindari elemen visual yang tidak memiliki fungsi jelas.
2. **Consistency:** Menggunakan warna, typography, spacing, dan komponen yang konsisten.
3. **Clarity:** Setiap tombol dan tindakan harus mudah dipahami.
4. **Efficiency:** Pengguna dapat melakukan operasi utama dengan langkah seminimal mungkin.
5. **Readability:** Judul dan isi catatan harus mudah dibaca.

Hindari penggunaan dekorasi berlebihan, gradient yang tidak diperlukan, terlalu banyak warna aksen, serta komponen UI yang hanya mempercantik tanpa memberikan manfaat.

### 4.2 Halaman Utama (Notes List)

Komponen:
- App bar dengan nama aplikasi.
- Judul halaman.
- Bagian Pinned.
- Bagian Notes.
- Tombol tambah catatan.
- Empty state apabila belum ada catatan.

### 4.3 Halaman Tambah Catatan

Komponen:
- Input judul.
- Input isi catatan.
- Tombol simpan.
- Tombol kembali.

### 4.4 Halaman Detail Catatan

Komponen:
- Judul catatan.
- Isi lengkap catatan.
- Tanggal dibuat.
- Tanggal diperbarui.
- Tombol edit.
- Tombol pin/unpin.
- Tombol hapus.

### 4.5 Halaman Edit Catatan

Komponen:
- Input judul dengan data sebelumnya.
- Input isi dengan data sebelumnya.
- Tombol simpan perubahan.
- Tombol batal.

### 4.6 Selection Mode

Ketika pengguna memilih beberapa catatan:

- App bar berubah menjadi mode seleksi.
- Menampilkan jumlah catatan yang dipilih.
- Setiap item menampilkan indikator seleksi.
- Tersedia tindakan pin, unpin, dan delete sesuai kondisi pilihan.
- Tersedia tombol untuk membatalkan seleksi.

---

## 5. Database Requirements

### 5.1 Database Information

Nama database:

`notes.db`

Nama tabel:

`notes`

Database menggunakan SQLite dan dikelola melalui package `sqflite`.

### 5.2 Database Schema

| Column | Type | Constraint | Description |
|---|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Identitas catatan |
| title | TEXT | NOT NULL | Judul catatan |
| content | TEXT | NOT NULL | Isi catatan |
| created_at | INTEGER | NOT NULL | Waktu pembuatan |
| updated_at | INTEGER | NOT NULL | Waktu terakhir diperbarui |
| is_pinned | INTEGER | NOT NULL DEFAULT 0 | Status pin |

### 5.3 Data Rules

1. ID dibuat otomatis oleh SQLite.
2. `created_at` diisi ketika catatan pertama kali dibuat.
3. `updated_at` diisi ketika catatan dibuat dan diperbarui.
4. `created_at` tidak berubah ketika catatan diedit.
5. `is_pinned` hanya menggunakan nilai 0 atau 1.
6. Seluruh operasi CRUD harus dilakukan melalui database SQLite.
7. Data harus tetap tersedia setelah aplikasi ditutup atau perangkat melakukan restart.

### 5.4 Sorting Rules

Daftar catatan menggunakan ketentuan:

1. Catatan pinned berada di bagian atas.
2. Catatan dalam masing-masing bagian diurutkan berdasarkan `updated_at` secara descending.
3. Perubahan catatan akan memperbarui urutan tampilannya.

---

## 6. Technical Requirements

### 6.1 Development Environment

| Component | Version |
|---|---|
| Flutter | 3.50.1 |
| Dart | 3.14.0 |
| Flutter Channel | Stable |
| Database | SQLite |

### 6.2 Dependencies

Dependensi utama:

| Package | Version | Purpose |
|---|---|---|
| sqflite | ^2.4.6 | SQLite database |
| path | ^1.9.1 | Database file path |
| intl | ^0.20.3 | Date formatting |

Tidak diperlukan state management package tambahan pada versi pertama. Pengelolaan state dapat menggunakan mekanisme bawaan Flutter seperti `setState`.

### 6.3 Architecture

Aplikasi menggunakan pemisahan tanggung jawab agar kode mudah dipelihara dan dikembangkan.

Komponen utama:

- **Models:** Representasi data catatan.
- **Database:** Inisialisasi SQLite dan pengelolaan database.
- **Repositories:** Menangani operasi data antara aplikasi dan database.
- **Screens:** Halaman aplikasi.
- **Widgets:** Komponen UI yang dapat digunakan kembali.

UI tidak boleh menjalankan query SQLite secara langsung. Seluruh operasi database harus melalui lapisan repository.

### 6.4 Data Persistence

- Menggunakan penyimpanan lokal.
- Tidak membutuhkan internet.
- Tidak membutuhkan backend.
- Tidak membutuhkan autentikasi.
- Database harus dibuat secara otomatis ketika pertama kali digunakan.

---

## 7. User Flow

### 7.1 Create Note

1. Pengguna membuka halaman utama.
2. Pengguna menekan tombol tambah.
3. Aplikasi membuka halaman tambah catatan.
4. Pengguna mengisi judul dan isi.
5. Pengguna menekan tombol simpan.
6. Sistem memvalidasi input.
7. Sistem menyimpan catatan ke SQLite.
8. Pengguna kembali ke halaman utama.
9. Catatan baru muncul dalam daftar.

### 7.2 Read Note

1. Pengguna membuka halaman utama.
2. Pengguna memilih catatan.
3. Aplikasi membuka halaman detail.
4. Aplikasi menampilkan informasi lengkap catatan.

### 7.3 Update Note

1. Pengguna membuka detail catatan.
2. Pengguna menekan tombol edit.
3. Aplikasi membuka halaman edit.
4. Pengguna mengubah informasi.
5. Pengguna menyimpan perubahan.
6. Sistem memperbarui data SQLite.
7. Aplikasi menampilkan data terbaru.

### 7.4 Delete Multiple Notes

1. Pengguna masuk ke selection mode.
2. Pengguna memilih beberapa catatan.
3. Pengguna menekan tombol delete.
4. Sistem menampilkan konfirmasi.
5. Pengguna mengonfirmasi penghapusan.
6. Sistem menghapus seluruh catatan yang dipilih.
7. Daftar diperbarui.

### 7.5 Pin Multiple Notes

1. Pengguna masuk ke selection mode.
2. Pengguna memilih beberapa catatan.
3. Pengguna memilih tindakan Pin Selected.
4. Sistem memperbarui status pin.
5. Daftar catatan diperbarui dan catatan berpindah ke bagian Pinned.

---

## 8. Non-Functional Requirements

### NFR-01: Performance

- Daftar catatan harus dapat dimuat dengan lancar.
- Operasi CRUD tidak boleh membuat UI mengalami freeze yang mengganggu.
- Operasi multiple delete dan multiple pin harus efisien.

### NFR-02: Reliability

- Data tidak boleh hilang ketika aplikasi ditutup.
- Operasi database harus menangani error dengan baik.
- Aplikasi tidak boleh crash ketika daftar catatan kosong.

### NFR-03: Usability

- Navigasi mudah dipahami.
- Tindakan penting mudah ditemukan.
- Form input memiliki validasi.
- Penghapusan menggunakan konfirmasi.
- Empty state dan feedback operasi harus jelas.

### NFR-04: Maintainability

- Kode memiliki pemisahan tanggung jawab.
- Penamaan class, method, dan variabel konsisten.
- Tidak menggabungkan seluruh logika aplikasi dalam satu file.
- Database dan UI tidak saling bergantung secara langsung.

### NFR-05: Offline Support

Seluruh fungsi utama harus dapat berjalan tanpa koneksi internet.

---

## 9. Acceptance Criteria

Aplikasi dinyatakan memenuhi kebutuhan apabila seluruh kriteria berikut berhasil diuji.

| ID | Test Scenario | Expected Result |
|---|---|---|
| AC-01 | Membuat catatan valid | Catatan tersimpan di SQLite |
| AC-02 | Membuat catatan tanpa judul | Sistem menolak input |
| AC-03 | Membuat catatan tanpa isi | Sistem menolak input |
| AC-04 | Melihat daftar catatan | Seluruh catatan ditampilkan |
| AC-05 | Membuka detail catatan | Informasi lengkap ditampilkan |
| AC-06 | Mengedit catatan | Data berhasil diperbarui |
| AC-07 | Menghapus satu catatan | Catatan terhapus |
| AC-08 | Menghapus beberapa catatan | Seluruh catatan terpilih terhapus |
| AC-09 | Membatalkan penghapusan | Data tetap tersedia |
| AC-10 | Pin satu catatan | Catatan masuk bagian Pinned |
| AC-11 | Pin beberapa catatan | Semua catatan terpilih dipin |
| AC-12 | Unpin catatan | Catatan kembali ke bagian Notes |
| AC-13 | Unpin beberapa catatan | Semua catatan terpilih di-unpin |
| AC-14 | Menutup dan membuka aplikasi | Data tetap tersedia |
| AC-15 | Membuka aplikasi tanpa catatan | Empty state ditampilkan |
| AC-16 | Mengedit catatan | `created_at` tetap dan `updated_at` berubah |

---

## 10. Development Milestones

Pengembangan dilakukan secara bertahap untuk memudahkan implementasi dan pengujian.

### Phase 1: Project Setup
- Membuat project Flutter.
- Menambahkan dependensi.
- Menentukan struktur folder.
- Menyiapkan database SQLite.

### Phase 2: Database Implementation
- Membuat model Note.
- Membuat database helper.
- Membuat repository.
- Mengimplementasikan operasi CRUD.
- Mengimplementasikan operasi batch.

### Phase 3: Core UI
- Membuat halaman utama.
- Membuat halaman tambah catatan.
- Membuat halaman detail.
- Membuat halaman edit.
- Menghubungkan UI dengan repository.

### Phase 4: Pin & Multiple Selection
- Mengimplementasikan pin/unpin.
- Mengimplementasikan selection mode.
- Mengimplementasikan multiple pin/unpin.
- Mengimplementasikan multiple delete.

### Phase 5: UI Polish & Testing
- Menyempurnakan tampilan.
- Menambahkan empty state.
- Menambahkan validasi dan feedback.
- Menguji seluruh acceptance criteria.
- Memastikan persistensi SQLite.

---

## 11. Definition of Done

Pengembangan aplikasi dianggap selesai apabila:

- [ ] Seluruh fitur wajib sudah diimplementasikan.
- [ ] Database SQLite berfungsi dengan baik.
- [ ] Operasi CRUD berhasil.
- [ ] Multiple delete berfungsi.
- [ ] Multiple pin dan unpin berfungsi.
- [ ] Data tetap tersimpan setelah aplikasi ditutup.
- [ ] Tanggal dibuat dan diperbarui dengan benar.
- [ ] Tidak ada error kritis saat aplikasi digunakan.
- [ ] UI konsisten dan mudah digunakan.
- [ ] Seluruh acceptance criteria berhasil diuji.

---

## 12. Final Product Scope

Versi pertama aplikasi harus berfokus pada satu hal: menjadi aplikasi notes lokal yang sederhana, stabil, dan nyaman digunakan.

Prioritas pengembangan:

1. Fungsionalitas CRUD.
2. Integrasi SQLite dan persistensi data.
3. Pin dan pengelolaan banyak catatan.
4. Kualitas UI/UX.
5. Stabilitas dan pengujian.

Fitur tambahan di luar kebutuhan utama tidak boleh menghambat penyelesaian fitur wajib.

**End of Document**