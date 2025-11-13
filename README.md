# Check Linearity App

Aplikasi Flutter untuk mengecek apakah suatu transformasi vektor bersifat linear atau tidak berdasarkan input dari user.

## 📋 Deskripsi

Aplikasi ini memungkinkan pengguna untuk:
- Memasukkan transformasi vektor kustom dalam bentuk ekspresi matematika
- Menguji apakah transformasi tersebut memenuhi dua syarat transformasi linear:
  1. T(u + v) = T(u) + T(v)
  2. T(k · u) = k · T(u)
- Mendukung dimensi vektor 2D, 3D, dan 4D

## 🚀 Cara Menjalankan Aplikasi

### Prasyarat

Pastikan Anda telah menginstall:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versi 3.0 atau lebih baru)
- Dart SDK (sudah termasuk dalam Flutter)
- Android Studio / Xcode (untuk emulator) atau perangkat fisik

### Langkah-langkah

1. **Clone atau download project ini**
   ```bash
   git clone https://github.com/petelpop/check_linearity_app
   cd check_linearity_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi**
   
   Untuk menjalankan di emulator/perangkat yang sudah terhubung:
   ```bash
   flutter run
   ```
   
   Atau untuk platform spesifik:
   ```bash
   flutter run -d chrome          # Web
   flutter run -d windows         # Windows Desktop
   flutter run -d android         # Android
   flutter run -d ios             # iOS (hanya di macOS)
   ```

4. **Build aplikasi** (opsional)
   ```bash
   flutter build apk              # Android APK
   flutter build appbundle        # Android App Bundle
   flutter build web              # Web
   flutter build windows          # Windows Desktop
   ```

## 📖 Cara Menggunakan Aplikasi

### 1. Pilih Dimensi Vektor
- Pilih dimensi vektor yang diinginkan: 2D, 3D, atau 4D
- Dimensi menentukan jumlah komponen input dan output transformasi

### 2. Masukkan Ekspresi Transformasi
Untuk setiap komponen output, masukkan ekspresi matematika yang valid.

**Variabel yang dapat digunakan:**
- Dimensi 2D: `x`, `y`
- Dimensi 3D: `x`, `y`, `z`
- Dimensi 4D: `x`, `y`, `z`, `w`

**Operator yang didukung:**
- `+` : Penjumlahan
- `-` : Pengurangan
- `*` : Perkalian
- `/` : Pembagian
- `^` : Pangkat
- `()` : Tanda kurung untuk pengelompokan

**Contoh Ekspresi:**

*Untuk Dimensi 2D:*
- **Linear:** `[2*x + 3*y, x - y]`
- **Tidak Linear:** `[x*x, y]` (kuadrat tidak linear)
- **Tidak Linear:** `[x + 5, y]` (konstanta membuat tidak linear)

*Untuk Dimensi 3D:*
- **Linear:** `[x + y, 2*z, x - y + z]`
- **Tidak Linear:** `[x*y, z, x]` (perkalian antar variabel tidak linear)

*Untuk Dimensi 4D:*
- **Linear:** `[x, y + z, w, x + y + z + w]`
- **Tidak Linear:** `[x^2, y, z, w]` (pangkat tidak linear)

### 3. Tekan Tombol "Cek Linearitas"
- Aplikasi akan memvalidasi apakah semua field telah diisi
- Jika valid, aplikasi akan menguji kedua aksioma transformasi linear
- Hasil akan ditampilkan di bawah tombol

### 4. Interpretasi Hasil
- ✅ **"Transformasi adalah LINEAR"** - Transformasi memenuhi kedua aksioma
- ❌ **"Transformasi TIDAK linear"** - Transformasi melanggar setidaknya satu aksioma
- ⚠️ **Error message** - Ada kesalahan dalam input (field kosong atau ekspresi tidak valid)

### File Utama

#### `lib/main.dart`
Berisi:
- **MyApp**: Widget root aplikasi dengan konfigurasi tema
- **MyHomePage**: Widget halaman utama dengan state management
- **_MyHomePageState**: Logika aplikasi meliputi:
  - Parser ekspresi matematika (recursive descent parser)
  - Builder transformasi dari ekspresi user
  - Validasi input
  - UI builder untuk input field dan hasil

#### `lib/check_linearity.dart`
Berisi fungsi-fungsi core:
- `Vector`: Typedef untuk List<double>
- `Transformation`: Typedef untuk fungsi Vector → Vector
- `addVectors()`: Menjumlahkan dua vektor
- `scalarMult()`: Mengalikan vektor dengan skalar
- `vectorsAreEqual()`: Membandingkan dua vektor dengan toleransi
- `checkLinearity()`: Menguji apakah transformasi linear

## 🔬 Cara Kerja Pengecekan Linearitas

Aplikasi menguji transformasi T dengan dua Syarat:

### 1. Syarat 1
```
T(u + v) = T(u) + T(v)
```
Transformasi terhadap hasil penjumlahan vektor harus sama dengan penjumlahan hasil transformasi masing-masing vektor.

### 2. Syarat 2
```
T(k · u) = k · T(u)
```
Transformasi terhadap hasil perkalian skalar harus sama dengan perkalian skalar terhadap hasil transformasi.

### Vektor Uji
Aplikasi menggunakan vektor sampel:
- **2D**: u=[1,2], v=[3,4], k=2.5
- **3D**: u=[1,2,3], v=[4,5,6], k=2.5
- **4D**: u=[1,2,3,4], v=[5,6,7,8], k=2.5

### Toleransi Floating-Point
Perbandingan menggunakan toleransi `1e-9` untuk menangani ketidakakuratan floating-point arithmetic.

## 🧪 Contoh Test Case

### Linear Transformation
```
Dimensi: 2D
T₁(x,y) = 2*x + y
T₂(x,y) = x - 3*y
Hasil: ✅ LINEAR
```

### Non-Linear Transformation (Kuadrat)
```
Dimensi: 2D
T₁(x,y) = x*x
T₂(x,y) = y
Hasil: ❌ TIDAK LINEAR
Alasan: x² tidak memenuhi homogenitas
```

### Non-Linear Transformation (Konstanta)
```
Dimensi: 2D
T₁(x,y) = x + 5
T₂(x,y) = y
Hasil: ❌ TIDAK LINEAR
Alasan: Konstanta melanggar aksioma aditivitas
```

### Non-Linear Transformation (Perkalian Variabel)
```
Dimensi: 3D
T₁(x,y,z) = x*y
T₂(x,y,z) = z
T₃(x,y,z) = x
Hasil: ❌ TIDAK LINEAR
Alasan: x·y tidak linear
```

## 🛠️ Teknologi yang Digunakan

- **Flutter**: Framework UI cross-platform
- **Dart**: Bahasa pemrograman
- **dart:math**: Library matematika untuk operasi pangkat

## 📝 Catatan Pengembangan

### Toleransi Numerik
Aplikasi menggunakan toleransi `1e-9` karena operasi floating-point dapat menghasilkan error presisi kecil. Contoh:
```dart
0.1 + 0.2 == 0.3  // false dalam floating-point
// Solusi: gunakan toleransi
```

### Batasan
- Tidak mendukung fungsi trigonometri (sin, cos, tan)
- Tidak mendukung fungsi logaritma atau eksponensial
- Tidak mendukung konstanta matematika (π, e)
- Hanya menguji dengan satu set vektor sampel

---
*Proyek Ini Dibuat Untuk Memenuhi Tugas Mata Kuliah Aljabar Linear*

**- M. Naufal Syuja Kurniawan ( 24060125140233 )**
**- Keysha Amanda Maharani ( 24060125140076 )**
**- Bintang Krisna Yudha ( 24060125120014 )**