<div align="center">
  <img src="brand/pigmara-mark.png" alt="Logo Pigmara" width="120" />
  <h1>Pigmara: Puzzle Sortir Benang 3D</h1>
  <p><b>Urai patung wol 3D yang penuh warna dengan memilah benang ke kolom yang cocok,<br/>
  lengkap dengan booster, hadiah harian dan ratusan level yang santai.</b></p>

  <a href="https://github.com/nekonaru/pigmara/releases"><img src="https://img.shields.io/github/v/release/nekonaru/pigmara?style=flat-square&color=blue" alt="Rilis" /></a>
  <a href="https://github.com/nekonaru/pigmara/actions/workflows/build-apk.yml"><img src="https://github.com/nekonaru/pigmara/actions/workflows/build-apk.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Platform" />
  <img src="https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square" alt="Status" />
</div>

<br />

[English](README.md) | **Bahasa Indonesia**

> [!NOTE]
> Pigmara sepenuhnya offline. Progres disimpan di perangkatmu, tanpa akun dan tanpa pelacakan.

---

## Daftar Isi

- [Tentang](#tentang)
- [Fitur](#fitur)
- [Kebutuhan](#kebutuhan)
- [Instalasi](#instalasi)
- [Cara Pakai](#cara-pakai)
- [Struktur Proyek](#struktur-proyek)
- [Pengembangan](#pengembangan)
- [Pengujian](#pengujian)
- [Integrasi Berkelanjutan](#integrasi-berkelanjutan)
- [FAQ](#faq)
- [Penulis](#penulis)
- [Lisensi](#lisensi)

---

## Tentang

**Pigmara** adalah puzzle sortir 3D yang santai untuk mobile. Setiap level adalah patung wol rajutan yang tersusun dari ratusan potongan segitiga lembut, dan setiap potongan menyimpan benang berwarna. Ketuk potongan untuk menarik satu helai benang, lalu benang itu jatuh ke kolom stockroom yang warnanya cocok. Tiga helai dengan warna sama akan meletuskan kolom dan memberi ruang untuk warna berikutnya. Patungnya terurai potongan demi potongan sampai wolnya habis. Kalau stockroom penuh, level berakhir, jadi urutan mengurai sangat penting.

> _"Pilah benangnya, bebaskan wolnya."_

---

## Fitur

### Inti permainan

| Fitur | Deskripsi |
|-------|-----------|
| **Patung wol 3D** | Delapan belas keluarga patung (kue, kucing, hati, bintang, jamur, donat, awan, bunga, es krim, kelinci, beruang, bebek, stroberi, katak, bulan, planet, hantu, matahari) yang dibuat sebagai bentuk rajutan lembut |
| **Kolom stockroom** | Setiap helai yang dikumpulkan masuk ke kolom sesuai warnanya, tiga yang sama akan meletus |
| **Ketuk atau seret** | Ketuk potongan untuk mengarahkan benang otomatis, atau seret ke kolom tertentu |
| **Geser untuk memutar** | Seret di mana saja pada patung untuk memutarnya dan menjangkau sisi yang tersembunyi |
| **Tahan untuk mengintip** | Tekan dan tahan potongan untuk melihat menembusnya dan membaca warna di baliknya |
| **Fokus warna** | Ketuk chip benang untuk menyorot satu warna di patung |
| **Target tugas** | Tiga kartu order 2D mengisi tiga lubang warnanya untuk koin bonus |
| **Pinch dan zoom** | Cubit patung atau pakai slider di samping pada level yang padat |
| **Wol berlapis** | Sebagian potongan menyembunyikan warna kedua yang baru terbuka setelah lapisan luar hilang |
| **340 level** | Kurva kesulitan panjang dengan lebih banyak warna, potongan, dan lapisan |
| **Level Easy, Hard, dan Crazy** | Setiap level kelima dan kesepuluh menaikkan tekanan dan mengunci kolom stockroom |
| **Benang sumbatan** | Level Crazy dimulai dengan dua kolom yang sudah tersumbat |
| **Coin Rush** | Setiap level kesepuluh ditutup babak bonus 15 detik menangkap koin |
| **Tutorial bertahap** | Mengajarkan ketuk, mencocokkan, memutar, dan booster di tiga level pertama |
| **Lanjutkan** | Menutup aplikasi di tengah level tidak menghapus posisimu |

### Booster dan keadilan

| Fitur | Deskripsi |
|-------|-----------|
| **Add Column** | Membuka kolom stockroom tambahan saat antrean terasa sesak |
| **Clear Column** | Mengosongkan semua kolom dan membuang benangnya |
| **Scissors** | Mencari warna dengan sisa wol terbanyak lalu mengumpulkan tiga helainya |
| **Hint gratis** | Menyorot potongan yang aman ditarik saat itu |
| **Undo** | Mengembalikan satu helai yang terakhir diambil, gratis |
| **Tanpa soft lock** | Stockroom yang macet terdeteksi dan menawarkan retry atau revive |
| **Slider zoom** | Mendekatkan patung di level yang padat |

### Progres dan hadiah

| Fitur | Deskripsi |
|-------|-----------|
| **Hati** | Lima nyawa, satu pulih setiap 20 menit |
| **Koin** | Didapat dari kemenangan, dipakai untuk booster dan pak kartu |
| **Hadiah harian** | Siklus tujuh hari berisi koin, booster, dan token kartu |
| **Quest harian** | Tiga quest per hari dari kumpulan: selesaikan level, kumpulkan benang, letuskan kolom, pakai booster, dan dapatkan bintang |
| **Ocean Race** | Balapan poin tiga hari melawan tujuh pelaut komputer dengan leaderboard langsung dan hadiah peringkat |
| **Super Mode** | Setiap lima kemenangan beruntun mengisi level bonus dengan kolom ekstra dan koin ganda |
| **Penawaran bergilir** | Starter Pack sekali saja plus penawaran terbatas yang berganti setiap tiga hari |
| **Pilih penawaranmu** | Setiap sepuluh level selesai kamu memilih satu dari tiga hadiah gratis |
| **Profil pemain** | Nama dan salah satu dari sepuluh avatar wol, tampil di leaderboard |
| **Kartu** | Empat set kartu wol koleksi, pak standar dan premium, kartu duplikat menjadi bintang, set lengkap membuka tema panggung |
| **Album perjalanan** | Delapan halaman kota yang dibangun bagian demi bagian menjadi scene bergambar |
| **Battle pass** | Jalur gratis dan premium dengan musim 30 hari, tier dari XP level |
| **Mini Pass** | Jalur event lima tier dengan hadiahnya sendiri di dalam battle pass |
| **Mode Zen** | Latihan level mana pun tanpa hati dan tanpa hadiah |
| **Daily puzzle** | Level berdasarkan tanggal yang memberi bonus sekali sehari |
| **Galeri** | Patung yang selesai bisa dilihat dan diputar dalam 3D |
| **Pencapaian** | Tujuh tonggak lokal yang tampil di Settings |
| **Toko dan celengan** | Pak koin, hati, booster, dan koin yang tersimpan dari kemenangan |
| **Winning streak** | Mencatat rangkaian kemenangan terbaikmu |
| **Halaman statistik** | Level menang, bintang, kartu, kartu pos, dan rekor streak di Pengaturan |
| **Koin gratis harian** | 100 koin gratis di toko setiap hari |

### Tampilan

| Fitur | Deskripsi |
|-------|-----------|
| **Renderer 3D orisinal** | Wol low poly dengan flat shading dan pencahayaan studio lembut, outline hangat dan palet harmonis, digambar lewat kanvas Flutter |
| **Suara yang hangat** | Efek suara sintesis dan melodi music box yang berulang |
| **Haptik** | Getaran ringan saat memilih, lebih kuat saat kolom meletus |
| **Ikon adaptif** | Ikon peluncur bermerek dan layar pembuka warna krem |

---

## Kebutuhan

| Dependensi | Versi Minimum | Catatan |
|------------|---------------|---------|
| **Flutter** | 3.47 | Channel stable, hanya perlu untuk build dari sumber |
| **Dart** | 3.13 | Sudah termasuk di Flutter |
| **JDK** | 17 | Hanya perlu untuk build dari sumber |
| **Android SDK** | API 34+ | Hanya perlu untuk build dari sumber |
| **Perangkat atau emulator Android** | Android 7.0 (API 24) | Diperlukan untuk menjalankan aplikasi |
| **Xcode** | 15+ | Hanya untuk build aplikasi iOS, di macOS |

> [!TIP]
> Kalau hanya ingin bermain, kamu tidak perlu Flutter, JDK, atau Android SDK. Unduh APK dari halaman [Releases](https://github.com/nekonaru/pigmara/releases).

### Baru pertama kali pakai terminal? Mulai di sini

<details>
<summary><b>Cara membuka terminal di Windows</b></summary>

1. Tekan tombol **Windows**, ketik `PowerShell`, lalu tekan **Enter**
2. Jendela biru akan terbuka. Di situlah kamu mengetik perintah
3. Setiap perintah `flutter ...` atau `git ...` di panduan ini diketik di jendela itu, lalu tekan **Enter**

</details>

---

## Instalasi

### Opsi A: Unduh APK (paling mudah)

1. Buka halaman [Releases](https://github.com/nekonaru/pigmara/releases)
2. Unduh `app-release.apk` dari rilis terbaru
3. Buka di ponsel dan izinkan pemasangan dari sumber tidak dikenal jika diminta

> [!IMPORTANT]
> Pigmara tidak butuh izin apa pun selain penyimpanan untuk file save-nya sendiri. Kalau perangkat meminta hal lain, kamu bisa menolaknya dengan aman.

### Opsi B: Build dari sumber (untuk pengembangan / membaca atau mengubah kode)

#### 1. Ambil kode proyek

<details>
<summary><b>Saya sudah punya Git</b></summary>

```bash
git clone https://github.com/nekonaru/pigmara.git
cd pigmara
```

</details>

<details>
<summary><b>Saya belum punya Git</b></summary>

1. Buka halaman repositori di GitHub
2. Klik tombol hijau **`Code`**, pilih **`Download ZIP`**
3. Ekstrak ZIP ke folder pilihanmu
4. Di terminal, masuk ke folder hasil ekstrak, misalnya:

```bash
cd Downloads/pigmara-main
```

</details>

#### 2. Pasang dependensi dan verifikasi

```bash
flutter pub get
flutter analyze
```

> [!IMPORTANT]
> `flutter analyze` harus melaporkan **No issues found**.

#### 3. Build APK

```bash
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

---

## Cara Pakai

### Pertama kali dibuka

1. Game terbuka di layar utama dengan levelmu saat ini di tombol play besar
2. Ketuk **PLAY** untuk mulai level
3. Ketuk potongan wol untuk mengumpulkan benang, geser untuk memutar, tahan untuk mengintip
4. Isi satu kolom dengan tiga helai warna sama untuk meletuskannya

> [!NOTE]
> Hati adalah satu-satunya batas: level yang gagal menghabiskan satu hati, dan satu hati pulih setiap 20 menit.

### Pemakaian sehari-hari

- **PLAY** melanjutkan dari level saat ini
- **Zen** memainkan level tanpa hati dan tanpa hadiah
- **Puzzle** membuka daily puzzle
- **Levels** membuka daftar level untuk semua level yang sudah terbuka
- **Daily** mengambil hadiah harian
- **Shop** membeli koin, hati, booster, dan pak
- **Cards** membuka pak kartu dan mengisi koleksi
- **Travel** menampilkan kartu pos yang sudah didapat
- **Galeri** menampilkan patung yang sudah selesai
- **Battle Pass** memantau hadiah tier dari XP level
- **Settings** mengatur suara, musik, getaran, dan reset progres

### Bahasa Tampilan

1. Buka **Settings** dari layar utama.
2. Ketuk **Language**.
3. Pilih **English** atau **Bahasa Indonesia**. Pilihan tersimpan bersama progresmu.

---

## Struktur Proyek

```
pigmara/
├── lib/
│   ├── main.dart                 # titik masuk
│   ├── app.dart                  # shell MaterialApp dan AppScope
│   ├── core/                     # matematika, primitif SDF, mesher surface nets
│   ├── game/                     # model level, generator, bentuk, kontroler
│   ├── render/                   # proyeksi 3D, painter, picking raycast
│   ├── data/                     # save game, state aplikasi, kartu, live ops, jembatan native
│   └── ui/
│       ├── home_screen.dart      # layar utama
│       ├── game/                 # layar in-game, stockroom, animasi, popup
│       ├── meta/                 # toko, kartu, travel, quest, ocean race, profil, pengaturan
│       └── widgets/              # tombol chunky, pill, maskot, avatar
├── brand/                        # SVG logo, render ikon aplikasi
├── tool/                         # generator ikon, efek suara, musik
├── test/                         # unit test dan widget test
├── integration_test/             # end to end test di perangkat
├── android/                      # runner Android dan jembatan native
├── ios/                          # runner iOS
├── pubspec.yaml
├── README.md                     # dokumentasi utama (English)
└── README.id.md                  # dokumentasi (Bahasa Indonesia)
```

---

## Pengembangan

### Menambah keluarga patung baru

1. Tulis builder di `lib/game/shape_families.dart` yang mengembalikan `ShapeFamily` beserta bagian SDF dan region-nya
2. Daftarkan di `shapeFamilyBuilders` dan `shapeFamilyIds`
3. Tambahkan nama tampilannya di `level_generator.dart`
4. Jalankan `flutter test` untuk memastikan semua level tetap ter-generate

### Menyetel kurva kesulitan

1. Buka `lib/game/level_generator.dart`
2. Sesuaikan `specForLevel`: jumlah warna, target potongan, tipe level, dan kolom terkunci
3. Uji main di sekitar level 1, 50, dan 340 lewat daftar level

> [!WARNING]
> `brand/app-icon-1024.png`, mipmap, dan set ikon iOS adalah hasil generate. Ubah SVG master di `brand/` lalu jalankan `python tool/generate_icons.py`, jangan mengedit PNG-nya langsung.

---

## Pengujian

Verifikasi sebelum setiap push, keduanya harus bersih:

```bash
flutter analyze
flutter test
```

| Pemeriksaan | Syarat |
|-------------|--------|
| `flutter analyze` | Harus melaporkan **No issues found** (nol error, nol warning) |
| `flutter test` | Seluruh suite harus lulus |
| `flutter test integration_test -d <device>` | Opsional, end to end di perangkat atau emulator |

Lint dijalankan lewat `analysis_options.yaml` (flutter_lints).

---

## Integrasi Berkelanjutan

| Workflow | Tujuan |
|----------|--------|
| `build-apk.yml` | Analyze, test, dan build APK rilis pada setiap push ke main |

APK diunggah sebagai artifact workflow bernama `pigmara-apk`.

---

## FAQ

<details>
<summary><b>Apakah Pigmara butuh internet?</b></summary>

Tidak. Game sepenuhnya offline, termasuk save, suara, dan demo toko.

</details>

<details>
<summary><b>Di mana progres saya disimpan?</b></summary>

Di file JSON kecil dalam penyimpanan privat aplikasi di perangkatmu. Formatnya JSON biasa karena game sepenuhnya offline. Menghapus instalasi aplikasi akan menghapusnya juga.

</details>

<details>
<summary><b>Bagaimana cara mendapat hati lagi?</b></summary>

Satu hati pulih setiap 20 menit, maksimal lima. Kamu juga bisa mengisi ulang di Shop dengan koin.

</details>

<details>
<summary><b>Stockroom penuh dan tidak ada yang cocok. Sekarang bagaimana?</b></summary>

Level itu macet. Pakai **Add Column** atau **Clear Column** dari baris booster, atau ketuk **REVIVE** di popup gagal untuk mengosongkan kolom dan melanjutkan.

</details>

<details>
<summary><b>Apakah pembelian di toko nyata?</b></summary>

Tidak. Pigmara tidak memuat SDK billing: pak koin, battle pass, dan remove ads ditandai jelas sebagai demo dan tidak pernah menarik uang.

</details>

<details>
<summary><b>Kenapa tidak ada suara di iOS?</b></summary>

Efek suara dan musik dibundel untuk Android di build ini. Runner iOS berfungsi tetapi masih tanpa suara.

</details>

---

## Penulis

<div align="center">

| [![Nicolas Dwi Dharma](https://github.com/nekonaru.png?size=100)](https://github.com/nekonaru) |
|:---:|
| **Nicolas Dwi Dharma** |
| [github.com/nekonaru](https://github.com/nekonaru) |

</div>

---

## Lisensi

Didistribusikan di bawah **MIT License**. Lihat [`LICENSE`](LICENSE) untuk informasi lebih lanjut.
