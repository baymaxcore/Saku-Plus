# 💰 Saku+ — Aplikasi Manajemen Keuangan Mahasiswa

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-07405E?style=for-the-badge&logo=sqlite&logoColor=white)

---

## 👥 Informasi Pembuat

| NPM | Nama |
|---|---|
| 24082010089 | Hizkia Triputra Gultom |
| 24082010076 | Andrey Parinding |
| 24082010075 | Habibi Irfan Bayu |


---

## 📱 Deskripsi Aplikasi

**Saku+** adalah aplikasi manajemen keuangan berbasis mobile yang dirancang 
khusus untuk membantu mahasiswa Indonesia dalam mengelola keuangan pribadi 
secara lebih terstruktur dan efisien. Aplikasi ini memungkinkan pengguna untuk 
mencatat pemasukan dan pengeluaran, menetapkan anggaran bulanan, memantau 
target tabungan, serta meningkatkan literasi keuangan melalui konten edukasi 
yang terintegrasi.

Aplikasi ini dikembangkan sebagai bentuk dukungan terhadap pencapaian 
*Sustainable Development Goals* (SDGs), khususnya **Poin 4** tentang 
Pendidikan Berkualitas dan **Poin 8** tentang Pekerjaan Layak dan 
Pertumbuhan Ekonomi.

---

## ✨ Daftar Fitur

### 🔐 Autentikasi
- Registrasi akun baru dengan nama, email, dan password
- Login dengan email dan password
- Session management menggunakan SharedPreferences
- Onboarding screen untuk pengguna baru

### 🏠 Dashboard
- Ringkasan total saldo dari seluruh dompet
- Rekap pemasukan dan pengeluaran bulan ini
- Indikator progress target budget dan tabungan
- Transaksi terakhir (5 transaksi terbaru)

### 💳 Manajemen Dompet
- Tambah dompet (Bank, E-Wallet, Uang Tunai)
- Edit dan hapus dompet
- Detail dompet beserta riwayat transaksi per dompet
- Total saldo gabungan semua dompet

### 💸 Transaksi
- Tambah transaksi pemasukan dan pengeluaran
- Kategori kontekstual mahasiswa (Makanan, Transportasi, 
  Kost, Kuliah, Internet, Hiburan, dll.)
- Pilih dompet sumber transaksi
- Filter riwayat berdasarkan tanggal dan jenis transaksi
- Edit dan hapus transaksi

### 📊 Laporan Keuangan
- Ringkasan pemasukan vs pengeluaran bulanan
- Grafik pie pengeluaran per kategori
- Grafik bar perbandingan pengeluaran antar kategori

### 🎯 Budget & Tabungan (di halaman Profil)
- Atur anggaran bulanan per kategori
- Indikator progress penggunaan budget
- Target tabungan dengan progress tracking
- Tambah, edit, dan hapus budget serta target tabungan

### 📚 Edukasi Keuangan
- Artikel literasi keuangan (Budgeting, Investasi, 
  Peringatan, Tabungan)
- Konten: Metode 50/30/20, Investasi Pemula, 
  Bahaya Pinjol, Dana Darurat

### 👤 Profil
- Edit nama pengguna
- Pengaturan notifikasi
- Pengaturan aplikasi
- Logout

---

## 🛠️ Tech Stack

| Komponen | Teknologi |
|---|---|
| **Framework** | Flutter (Dart) |
| **Arsitektur** | MVVM (Model-View-ViewModel) |
| **Database Lokal** | SQLite via `sqflite` |
| **State Management** | Provider |
| **Session Management** | SharedPreferences |
| **Grafik & Chart** | fl_chart |
| **Font** | Google Fonts (Poppins) |
| **Internasionalisasi** | intl (Bahasa Indonesia) |
| **Platform Target** | Android |
| **Metodologi** | Prototype Model |

---

## 📁 Struktur Proyek

```text
lib/
├── helpers/
│   └── database_helper.dart          # Konfigurasi dan operasi database SQLite
│
├── models/                           # Model data aplikasi
│   ├── user_model.dart
│   ├── wallet_model.dart
│   ├── transaction_model.dart
│   ├── budget_model.dart
│   └── savings_model.dart
│
├── repositories/                     # Penghubung ViewModel dengan sumber data
│   ├── auth_repository.dart
│   ├── wallet_repository.dart
│   ├── transaction_repository.dart
│   ├── budget_repository.dart
│   └── savings_repository.dart
│
├── viewmodels/                       # Business logic (MVVM)
│   ├── auth_viewmodel.dart
│   ├── home_viewmodel.dart
│   ├── transaction_viewmodel.dart
│   ├── report_viewmodel.dart
│   ├── education_viewmodel.dart
│   └── profile_viewmodel.dart
│
├── views/                            # User Interface (UI)
│   ├── splash_screen.dart
│   ├── onboarding_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   │
│   ├── home/
│   │   └── home_screen.dart
│   │
│   ├── transaction/
│   │   ├── add_transaction_screen.dart
│   │   ├── transaction_list_screen.dart
│   │   └── transaction_detail_screen.dart
│   │
│   ├── report/
│   │   └── report_screen.dart
│   │
│   ├── education/
│   │   └── education_screen.dart
│   │
│   └── profile/
│       └── profile_screen.dart
│
└── main.dart                         # Entry point aplikasi
```

### Implementasi MVVM

* **Model** → Folder `models/`
* **View** → Folder `views/`
* **ViewModel** → Folder `viewmodels/`
* **Repository** → Folder `repositories/`
* **Database Layer** → Folder `helpers/`

Arsitektur MVVM digunakan untuk memisahkan tampilan (UI), logika bisnis, dan akses data sehingga kode lebih terstruktur, mudah dipelihara, dan mudah dikembangkan.

---

## 🚀 Cara Menjalankan Aplikasi

1. Clone repository ini
```bash
   git clone https://github.com/USERNAME/NAMA-REPO.git
```

2. Masuk ke direktori project
```bash
   cd NAMA-REPO
```

3. Install dependencies
```bash
   flutter pub get
```

4. Jalankan aplikasi
```bash
   flutter run
```

---

## 🔗 Relevansi SDGs

| SDGs | Relevansi |
|---|---|
| **Poin 4** — Pendidikan Berkualitas | Modul edukasi literasi keuangan terintegrasi dalam aplikasi |
| **Poin 8** — Pekerjaan Layak & Pertumbuhan Ekonomi | Meningkatkan kemandirian finansial mahasiswa sejak dini |
