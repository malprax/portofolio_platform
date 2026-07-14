# Portfolio Platform Architecture

Version 1.0

---

# Philosophy

Portfolio Platform dibangun menggunakan filosofi arsitektur Malprax:

> Simple.
> Modular.
> Scalable.
> Backend Agnostic.

Kami lebih memilih arsitektur yang mudah dipahami developer baru dibanding arsitektur yang terlalu kompleks.

Setiap module harus dapat berdiri sendiri, mudah diuji, dan mudah dipindahkan ke project lain.

---

# High Level Architecture

```
                   Presentation Layer
                           │
                 View (Flutter Widgets)
                           │
                           ▼
                  GetX Controller Layer
                           │
                           ▼
                  Repository Layer
                           │
             ┌─────────────┴─────────────┐
             ▼                           ▼
      Local Provider              Remote Provider
      (Hive / SQLite)      (REST / Supabase / PocketBase)
             │                           │
             └─────────────┬─────────────┘
                           ▼
                         Models
```

---

# Layer Responsibility

## View

Bertanggung jawab hanya untuk:

- UI
- Layout
- User Interaction

View tidak boleh:

- request API
- query database
- business logic

---

## Controller

Controller bertanggung jawab untuk:

- state management
- validation
- navigation
- memanggil repository

Controller tidak boleh:

- parsing JSON
- akses langsung database

---

## Repository

Repository adalah pintu utama seluruh data.

Semua Controller wajib mengambil data melalui Repository.

Repository bertugas:

- menentukan sumber data
- cache
- mapping model

---

## Provider

Provider bertugas berkomunikasi dengan:

- REST API
- Supabase
- PocketBase
- Firebase
- Hive
- SQLite

Provider tidak memiliki business logic.

---

## Model

Model hanya menyimpan struktur data.

Contoh:

- User
- Project
- Experience
- Article

---

# Dependency Direction

View

↓

Controller

↓

Repository

↓

Provider

↓

Data Source

Tidak boleh terjadi arah sebaliknya.

---

# Module Independence

Setiap module harus independen.

Contoh:

modules/

```
home/
projects/
about/
contact/
```

Home tidak boleh bergantung pada Project.

Project tidak boleh bergantung pada Contact.

Jika ada kode bersama, pindahkan ke:

core/

---

# Shared Components

Komponen reusable disimpan di:

```
core/widgets/
```

Misalnya:

PrimaryButton

SectionTitle

LoadingWidget

EmptyState

ErrorState

ProjectCard

---

# Routing

Semua route berada di:

routes/

```
app_routes.dart
app_pages.dart
```

View tidak boleh membuat route sendiri.

---

# Theme

Semua warna berasal dari:

theme/

```
app_theme.dart
```

Tidak boleh ada hardcoded color.

SALAH

```dart
Colors.blue
```

BENAR

```dart
AppTheme.primary
```

---

# Constants

Semua constant berada di:

core/constants/

Misalnya:

```
app_strings.dart
app_assets.dart
app_spacing.dart
app_sizes.dart
```

---

# Responsive Design

Portfolio Platform menggunakan:

Desktop First

Breakpoint:

Mobile

Tablet

Desktop

Wide Desktop

Tidak menggunakan ukuran tetap.

---

# Error Handling

Setiap Repository mengembalikan:

Success

Loading

Error

Empty

Controller menerjemahkan state tersebut ke UI.

---

# Logging

Semua log menggunakan Logger.

Tidak menggunakan print().

SALAH

```dart
print(user);
```

BENAR

```dart
logger.i(user);
```

---

# Testing Strategy

Unit Test

Repository

Controller

Widget Test

Reusable Widget

Integration Test

Critical Flow

---

# Future Ready

Arsitektur ini dirancang agar mudah dikembangkan menjadi:

REST API

GraphQL

Supabase

PocketBase

Firebase

Offline First

Microservice

Tanpa mengubah Presentation Layer.

---

# Architecture Principles

1.
Satu file memiliki satu tanggung jawab.

2.
Business Logic tidak berada di UI.

3.
Repository menjadi satu-satunya pintu data.

4.
Widget kecil lebih baik daripada Widget besar.

5.
Module tidak saling bergantung.

6.
Semua reusable component berada di Core.

7.
Semua project Malprax mengikuti arsitektur yang sama.