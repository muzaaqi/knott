# Knott

<p align="center">
  <a href="https://flutter.dev"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/Flutter-3.50.1.svg?logo=flutter&variant=secondary&size=sm&mode=dark" /><img src="https://shieldcn.dev/badge/Flutter-3.50.1.svg?logo=flutter&variant=secondary&size=sm&mode=light" alt="Flutter" /></picture></a>
  <a href="https://dart.dev"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/Dart-3.14.0.svg?logo=dart&variant=secondary&size=sm&mode=dark" /><img src="https://shieldcn.dev/badge/Dart-3.14.0.svg?logo=dart&variant=secondary&size=sm&mode=light" alt="Dart" /></picture></a>
  <a href="https://sqlite.org"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/DB-SQLite.svg?logo=sqlite&variant=secondary&size=sm&mode=dark" /><img src="https://shieldcn.dev/badge/DB-SQLite.svg?logo=sqlite&variant=secondary&size=sm&mode=light" alt="SQLite" /></picture></a>
  <a href="https://m3.material.io"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/UI-Material%203.svg?variant=secondary&size=sm&mode=dark" /><img src="https://shieldcn.dev/badge/UI-Material%203.svg?variant=secondary&size=sm&mode=light" alt="Material 3" /></picture></a>
</p>

Aplikasi pencatatan sederhana berbasis Flutter dengan SQLite sebagai penyimpanan lokal. Dirancang untuk membantu pengguna membuat, mengelola, dan mengorganisasi catatan sehari-hari melalui antarmuka yang bersih dan mudah digunakan.

## Daftar Isi

- [Screenshots](#screenshots)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Requirements](#requirements)
- [Getting Started](#getting-started)
- [Konfigurasi Environment](#konfigurasi-environment)
- [Project Structure](#project-structure)
- [Architecture](#architecture)
- [Database](#database)
- [Development Commands](#development-commands)
- [Testing](#testing)
- [Kontribusi](#kontribusi)
- [License](#license)

## Screenshots

<table>
  <tr>
    <td align="center"><img src=".github/assets/empty-state.jpg" alt="Tampilan saat belum ada catatan" width="180"><br><sub>Belum ada catatan</sub></td>
    <td align="center"><img src=".github/assets/notes-list.jpg" alt="Daftar catatan" width="180"><br><sub>Daftar catatan</sub></td>
    <td align="center"><img src=".github/assets/note-detail.jpg" alt="Detail catatan" width="180"><br><sub>Detail catatan</sub></td>
  </tr>
  <tr>
    <td align="center"><img src=".github/assets/edit-note.jpg" alt="Form edit catatan" width="180"><br><sub>Edit catatan</sub></td>
    <td align="center"><img src=".github/assets/pinned-note.jpg" alt="Catatan yang disematkan" width="180"><br><sub>Catatan disematkan</sub></td>
    <td align="center"><img src=".github/assets/regular-notes.jpg" alt="Daftar catatan lainnya" width="180"><br><sub>Catatan lainnya</sub></td>
  </tr>
  <tr>
    <td align="center"><img src=".github/assets/delete-confirmation.jpg" alt="Konfirmasi penghapusan catatan" width="180"><br><sub>Konfirmasi hapus</sub></td>
  </tr>
</table>

## Features

- **Create Notes** — Membuat catatan baru dengan judul dan isi.
- **View Notes** — Melihat daftar seluruh catatan yang tersimpan.
- **Note Details** — Melihat isi lengkap dan informasi tanggal catatan.
- **Edit Notes** — Memperbarui judul dan isi catatan.
- **Delete Notes** — Menghapus satu catatan atau beberapa catatan sekaligus.
- **Pin Notes** — Menandai catatan penting agar mudah ditemukan.
- **Bulk Pin & Unpin** — Melakukan pin dan unpin terhadap beberapa catatan sekaligus.
- **Local Storage** — Menyimpan data secara lokal menggunakan SQLite.
- **Offline Support** — Seluruh fitur utama dapat digunakan tanpa koneksi internet.

## Tech Stack

| Technology | Description |
|---|---|
| Flutter 3.50.1 | Cross-platform UI framework |
| Dart 3.14.0 | Programming language |
| SQLite | Local relational database |
| sqflite | SQLite integration for Flutter |
| path | Database path management |
| intl | Date and time formatting |
| Material 3 | UI design system |

### Dependencies

Dependensi utama proyek:

```yaml
dependencies:
  flutter:
    sdk: flutter

  sqflite: ^2.4.6
  path: ^1.9.1
  intl: ^0.20.3
```

State management menggunakan mekanisme bawaan Flutter (`StatefulWidget` dan `setState`) tanpa package tambahan.

## Requirements

Sebelum menjalankan proyek, pastikan lingkungan pengembangan sudah memenuhi persyaratan berikut:

- Flutter SDK 3.50.1.
- Dart SDK 3.14.0.
- Android Studio atau Android SDK.
- Android Emulator atau perangkat Android fisik.
- Flutter dan Dart extension (direkomendasikan untuk Visual Studio Code).

Periksa instalasi Flutter:

```bash
flutter doctor
```

Periksa versi Flutter dan Dart:

```bash
flutter --version
dart --version
```

## Getting Started

### 1. Clone Repository

Clone repository proyek:

```bash
git clone https://github.com/muzaaqi/knott.git
cd knott
```

### 2. Install Dependencies

Jalankan perintah berikut untuk mengunduh seluruh dependensi:

```bash
flutter pub get
```

### 3. Check Connected Devices

Pastikan emulator atau perangkat Android sudah terhubung:

```bash
flutter devices
```

### 4. Run Application

Jalankan aplikasi menggunakan:

```bash
flutter run
```

Untuk menjalankan pada perangkat tertentu:

```bash
flutter run -d <device-id>
```

## Konfigurasi Environment

Tidak diperlukan berkas `.env` atau API key eksternal. Seluruh data catatan disimpan secara lokal di perangkat menggunakan SQLite (`notes.db`).

## Project Structure

Proyek menggunakan **Feature-Based Architecture** dengan pemisahan direktori `app`, `core`, dan `features`.

```text
knott/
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

### Directory Responsibilities

| Directory | Description |
|---|---|
| `app/` | Application configuration and navigation. |
| `core/database/` | SQLite initialization and database management. |
| `core/theme/` | Centralized colors, typography, and application theme. |
| `core/widgets/` | Reusable UI components shared across features. |
| `features/notes/models/` | Note data model and serialization. |
| `features/notes/repositories/` | Note data access and CRUD operations. |
| `features/notes/screens/` | Notes list, detail, and form screens. |
| `features/notes/widgets/` | UI components specific to notes. |
| `test/` | Unit, database, repository, and widget tests. |

## Architecture

The application uses Repository Pattern to separate presentation logic from database operations.

```text
Screens & Widgets
        |
        v
  NoteRepository
        |
        v
  DatabaseHelper
        |
        v
    SQLite
```

### Architecture Principles

1. Screens and widgets are responsible for presentation and user interactions.
2. `NoteRepository` handles note-related data operations.
3. `DatabaseHelper` manages SQLite initialization and connections.
4. `Note` represents the application's note data model.
5. Shared components belong in `core/`, while note-specific components belong in `features/notes/`.

Database queries must not be written directly inside screens or widgets.

## Database

The application uses SQLite for local data persistence.

**Database Name:** `notes.db`

**Table Name:** `notes`

### Database Schema

| Column | Type | Description |
|---|---|---|
| `id` | INTEGER | Primary key with auto increment. |
| `title` | TEXT | Note title. |
| `content` | TEXT | Note content. |
| `created_at` | INTEGER | Note creation timestamp in milliseconds. |
| `updated_at` | INTEGER | Last update timestamp in milliseconds. |
| `is_pinned` | INTEGER | Pin status (`0` or `1`). |

### Data Management

- Notes are stored locally on the device.
- No external database server is required.
- Data remains available after the application is closed.
- Pinned notes are displayed separately from regular notes.
- Notes are sorted by their last update time within each section.

## Development Commands

### Get Dependencies

```bash
flutter pub get
```

### Run Application

```bash
flutter run
```

### Format Code

```bash
dart format .
```

### Static Analysis

```bash
flutter analyze
```

### Run Tests

```bash
flutter test
```

### Build APK

```bash
flutter build apk --release
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Testing

The project uses Flutter's built-in testing framework.

Testing should cover the following areas:

| Test Area | Scope |
|---|---|
| Model Tests | Note object creation and serialization. |
| Database Tests | SQLite initialization and CRUD operations. |
| Repository Tests | Note management and bulk operations. |
| Widget Tests | UI components and user interactions. |
| Integration Tests | End-to-end application workflows. |

Run all tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

## Project Documentation

The project includes the following development documents:

| Document | Description |
|---|---|
| [PRD.md](PRD.md) | Product requirements, functional specifications, and acceptance criteria. |
| [AGENTS.md](AGENTS.md) | Development guidelines, architecture rules, coding conventions, and instructions for AI coding agents. |
| [README.md](README.md) | Project overview, setup instructions, and technical documentation. |

Developers and AI coding agents should read `PRD.md` and `AGENTS.md` before implementing new features or modifying the application architecture.

## Scope

The initial release focuses on core note management functionality.

Features such as cloud synchronization, authentication, note sharing, attachments, reminders, categories, and rich text editing are outside the current project scope.

Additional features should only be introduced when they provide clear value and do not compromise the simplicity of the application.

## Kontribusi

1. Fork repositori ini.
2. Buat branch fitur (`git checkout -b feat/nama-fitur`).
3. Commit perubahan lalu buka Pull Request.

## License

This project is developed for educational purposes.

Unless otherwise specified, no separate open-source license has been assigned.