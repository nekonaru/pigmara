## v1.24.0

Kolom stockroom yang mudah dibaca.

## Peningkatan

- **Titik kapasitas.** Setiap kolom menampilkan tiga titik sehingga kamu bisa melihat seberapa penuh kolomnya.

## v1.23.0

Satu bahasa motion untuk seluruh aplikasi.

## Peningkatan

- **Navigasi fade-through.** Setiap layar yang dibuka kini memudar dan mengendap dengan token motion bersama, bukan slide bawaan.

## v1.22.0

Popup kemenangan yang datang bertahap.

## Peningkatan

- **Popup menang bertahap.** Maskot, judul, bintang, koin, dan tombol muncul memudar dan bergeser satu per satu, bukan sekaligus.

## v1.21.0

Tata letak yang tetap rapi saat teks diperbesar.

## Peningkatan

- **Dukungan text scale.** Setiap layar kini diuji pada ukuran teks 1,5x dan 2x, dan layar yang overflow (kartu home, header travel) sudah diperbaiki.

## v1.20.0

Warna yang ramah buta warna dan satu sumber angka keseimbangan.

## Fitur baru

- **Huruf untuk buta warna.** Setelan opsional memberi setiap benang satu huruf unik, di stockroom dan chip warna, sehingga warna tidak hanya bergantung pada hue.

## Peningkatan

- **Satu file keseimbangan.** Jumlah kolom, hadiah, harga booster, dan nilai Coin Rush berada di `balance_config.dart`, tidak lagi diulang di banyak layar.

## v1.19.0

Save lebih tahan banting dan picking lebih tajam.

## Peningkatan

- **Save toleran.** Satu field rusak kembali ke default, bukan membuang seluruh save, dan nilainya dibatasi rentang wajar.
- **Simpan saat pergi.** Progres ditulis saat app ke background dan hati disegarkan saat kembali.
- **Picking tanpa alokasi.** Pemilihan wol tidak lagi membuat objek per segitiga.
- **Siap iPad.** Aplikasi iOS menyatakan mode full screen sehingga portrait-only valid di iPad.

## v1.18.0

Gelombang audit kedua: jaminan keseimbangan dan render loop yang lebih tenang.

## Peningkatan

- **Setiap warna kelipatan tiga.** Level hasil generate menambah potongan tiap warna sehingga kolomnya selalu bisa meletus.
- **Cache level lebih sedikit.** Cache menyimpan enam level, bukan enam belas, menghemat memori di HP.
- **Repaint saat diam berhenti.** Scene 3D hanya menggambar ulang saat ada yang bisa berubah, dan berhenti total saat dialog terbuka.
- **Kemenangan disimpan lebih dulu.** Hadiah level tersimpan sebelum babak bonus Coin Rush.
- **Rival segar.** Lawan Ocean Race tidak lagi mengulang kekuatan yang sama tiap lima event.
- **Tanpa hadiah rating.** Prompt rating tidak lagi memberi koin, sesuai kebijakan toko.
- **CI dipin.** Workflow memakai Flutter 3.47.0, bukan channel stable yang bergerak.

## v1.17.0

Pass audit untuk hati, booster, input, dan stabilitas.

## Peningkatan

- **Hati yang jujur.** Level gagal kini menghabiskan satu hati dan mereset win streak, sekali saja, tidak ditagih lagi saat retry.
- **Booster tidak terbuang.** Booster hanya dikonsumsi saat benar-benar berefek.
- **Scissors mengikuti aturan.** Hanya memotong wol yang terlihat dan lewat jalur pengumpulan normal untuk target, stockroom, dan quest.
- **Putaran tidak tergantung FPS.** Inersia diukur dalam radian per detik, jadi perangkat 60 dan 120 Hz terasa sama.
- **Dialog menahan Back.** Tombol back Android tidak lagi meninggalkan papan mati di belakang popup menang.
- **Super charge aman.** Restart level tidak lagi membuang bonus Super.
- **State lebih aman.** Save berantre, pencarian quest tidak bisa melempar, nama dipotong per grafik karakter, dan ada tombol coba lagi bila level gagal dimuat.
- **Haptik bonus.** Coin Rush menghormati setelan getaran.

## v1.16.0

Menghormati pengaturan motion sistem.

## Peningkatan

- **Reduce motion.** Saat sistem meminta gerakan dikurangi, putaran patung dan siklus warna maskot berhenti.

## v1.15.0

Fondasi motion dan tata letak.

## Fitur baru

- **Angka beranimasi.** Angka koin dan hati bergulir halus saat berubah.
- **Inersia putaran.** Menggeser patung membuatnya terus berputar lalu melambat pelan.

## Peningkatan

- **Token desain bersama.** Jarak, radius, kurva, dan durasi kini berasal dari satu tempat.
- **Header fleksibel.** Judul setiap layar menyusut dengan elipsis, tidak overflow di ponsel kecil.
- **Penjaga tata letak.** Test baru menampilkan setiap layar di tiga ukuran dengan font Roboto asli dan gagal jika ada overflow.

## v1.14.0

Event Mini Pass.

## Fitur baru

- **Mini Pass.** Jalur event lima tier di dalam battle pass, dengan hadiahnya sendiri dari level yang diselesaikan.

## v1.13.0

Detail kecil yang setia ke game aslinya.

## Fitur baru

- **Koin gratis harian.** Toko memberi 100 koin sekali sehari.
- **Prompt rating.** Setelah beberapa kemenangan Pigmara meminta penilaian, dan empat bintang ke atas memberi 100 koin.
- **Pengaturan auto rotate.** Kamu bisa menghentikan putaran otomatis patung di Pengaturan.
- **Konfirmasi keluar.** Keluar dari level sekarang ditanyakan dulu.

## v1.12.0

Jaring pengaman lebih luas untuk aturan permainan.

## Peningkatan

- **Pemeriksaan otomatis lebih banyak.** Hati, hadiah harian, kartu, battle pass, booster, penawaran, dan revive level kini punya test sendiri.
- **Bintang kartu bisa didapat.** Kartu duplikat akhirnya menjadi bintang setelah koleksi lengkap, dan pak premium beralih ke kartu yang belum dimiliki saat tidak ada kartu langka tersisa.

## v1.11.0

Tiga patung baru dan render loop yang lebih ringan.

## Fitur baru

- **Planet, Ghost, dan Sun.** Tiga keluarga patung baru masuk ke rotasi.

## Peningkatan

- **Sampah memori per frame berkurang.** Renderer 3D memakai ulang buffer vertex-nya, bukan mengalokasikan setengah megabita setiap frame.
- **Pemeriksaan konten penuh.** Test kini membuat seluruh 340 level untuk membuktikan tidak ada yang rusak.

## v1.10.0

Layar akhir dan penjaga keseimbangan otomatis.

## Fitur baru

- **Layar akhir.** Setelah level 340, tombol play merayakan perjalananmu dan mengarahkan ke daftar level untuk main ulang.

## Peningkatan

- **Simulasi keseimbangan.** Test autoplay kini memainkan sampel level di seluruh rentang untuk menangkap level yang mustahil.

## v1.9.0

Intro level dan halaman statistik.

## Fitur baru

- **Intro level.** Setiap level dibuka dengan nomor dan nama patungnya yang muncul lalu memudar di atas panggung.
- **Statistik.** Pengaturan menampilkan level menang, bintang, kartu, kartu pos, dan rekor win streak.
- **Penjaga konten.** Test baru mengambil sampel level di seluruh rentang 340 untuk menangkap data patung yang rusak.

## v1.8.0

Panggung yang lebih berpijak dan layar kemenangan yang lebih meriah.

## Peningkatan

- **Patung berpijak.** Karpet lembut dan bayangan kontak yang lebih rapat berada di bawah setiap model.
- **Vignette panggung.** Area bermain mendapat tepi gelap halus yang menjaga fokus pada wol.
- **Perayaan.** Popup kemenangan kini menampilkan maskot bunglon dan bintang yang muncul memantul.

## v1.7.0

Target tugas 2D dan retry yang benar-benar mulai dari awal.

## Fitur baru

- **Target tugas.** Tiga kartu order 2D berada di atas stockroom; masing-masing mengisi tiga lubang warnanya dan memberi koin bonus saat penuh.

## Perbaikan bug

- **Retry bersih.** Mengulang level kini selalu mulai dari wol yang utuh, bukan model yang sudah setengah selesai.

## v1.6.0

Teks dialog lebih bersih dan wol yang terlihat menyerap warna dari bawah.

## Fitur baru

- **Fokus warna.** Baris chip benang 2D menampilkan semua warna yang tersisa; ketuk satu untuk menyorot potongannya di patung.

## Peningkatan

- **Serapan dari bawah.** Saat benang ditarik, warna yang tersisa terkuras potongan demi potongan dari bawah, dengan tepi yang menyala.
- **Teks dialog bersih.** Dialog kini berada di dalam Material transparan, jadi tidak ada garis bawah nyasar di bawah teksnya.

## v1.5.0

Patung dengan outline tegas dan palet yang lebih tenang dan tertata.

## Peningkatan

- **Outline lembut.** Setiap patung digambar dengan pinggiran gelap hangat yang membuat bentuknya jelas terbaca di atas latar.
- **Tanpa sambungan.** Segitiga wol yang bersebelahan saling menutup sepersekian piksel, jadi celah rambut antar potongan hilang.
- **Warna harmonis.** Setiap level memilih keluarga warna analog plus satu aksen kontras, dan dekorasi kecil selalu memakai aksen.

## v1.4.0

Babak bonus menangkap koin dan level Crazy yang lebih menantang.

## Fitur baru

- **Coin Rush.** Setiap level kesepuluh ditutup babak bonus 15 detik: tangkap koin, hindari bom, dan bawa pulang hasilnya.
- **Bahaya benang sumbatan.** Level Crazy dimulai dengan benang yang sudah menyumbat dua kolom.

## Peningkatan

- **Koin bonus.** Koin dari Coin Rush ditambahkan ke hadiah level.

## v1.3.0

Loading level lebih cepat, pembukaan pertama lebih hangat, dan save lebih aman.

## Fitur baru

- **Layar selamat datang.** Pembukaan pertama meminta nama dan salah satu dari sepuluh avatar wol.
- **Lima belas keluarga patung.** Stroberi, katak, dan bulan bergabung.
- **Quest bergilir.** Tiga quest harian diambil dari kumpulan lima.

## Peningkatan

- **Masuk level mulus.** Level dibuat di luar main thread di balik layar loading singkat, dan level berikutnya disiapkan saat kamu merayakan kemenangan.
- **Save aman dari crash.** Penulisan bersifat atomik dan save sebelumnya disimpan sebagai cadangan.
- **Kunci portrait.** Game tetap tegak di ponsel.
- **Musik sopan.** Musik berhenti saat aplikasi ditinggalkan.

## v1.2.0

Wol yang terlihat rajutan, dengan umpan balik lebih hidup.

## Fitur baru

- **Tekstur rajutan.** Setiap patung kini menampilkan pola jahitan mulus yang mengikuti permukaannya.
- **Letusan kolom.** Kolom yang meletus memancarkan cincin percikan sesuai warna benangnya.

## Peningkatan

- **Patung berpijak.** Bayangan kontak lembut ada di bawah setiap model.
- **Label lebih jelas.** Tombol build travel menampilkan harganya dan pak toko menjelaskan isinya.

## v1.1.0

Patung wol yang lebih halus dan sentuhan yang lebih ramah.

## Peningkatan

- **Shading wol halus.** Pencahayaan kini dihitung per vertex dengan key light, fill light, rim lembut, dan highlight.
- **Patung lebih padat.** Mesh dibuat pada resolusi lebih tinggi, sehingga siluetnya lebih bulat.
- **Warna mosaik.** Potongan bergilir memakai palet level seperti benang campuran sungguhan.
- **Tap lebih pemaaf.** Meleset sedikit di sekitar potongan kecil tetap terpilih.

## v1.0.0

Pigmara resmi rilis: puzzle sortir benang 3D yang santai dengan 340 level.

## Fitur baru

- **Patung wol 3D.** Dua belas keluarga patung dibuat sebagai bentuk rajutan lembut yang kamu urai potongan demi potongan.
- **Sortir stockroom.** Benang yang dikumpulkan jatuh ke kolom yang cocok, dan tiga helai satu warna meletuskan kolom.
- **Kontrol sentuh.** Geser untuk memutar patung, tahan untuk mengintip potongan, dan pakai slider zoom di level padat.
- **340 level.** Level Easy, Hard, dan Crazy menambah warna, potongan, kolom terkunci, dan lapisan wol dalam.
- **Booster.** Add Column, Clear Column, Scissors, dan hint gratis.
- **Progresi.** Hati, koin, hadiah harian, kartu koleksi, album perjalanan, battle pass, toko, dan celengan.
- **Quest harian.** Tiga quest per hari untuk menyelesaikan level, mengumpulkan benang, dan meletuskan kolom.
- **Ocean Race.** Balapan poin tiga hari melawan tujuh pelaut komputer dengan leaderboard langsung dan hadiah peringkat.
- **Super Mode.** Lima kemenangan beruntun mengisi level bonus dengan kolom ekstra dan koin ganda.
- **Penawaran bergilir.** Starter Pack sekali saja, penawaran terbatas tiap tiga hari, dan pilihan gratis tiap sepuluh level.
- **Profil pemain.** Nama dan sepuluh avatar wol, tampil di leaderboard.
- **Koleksi lebih dalam.** Bintang kartu dari duplikat, pak premium, dan scene travel yang bisa dibangun.
- **Tampilan orisinal.** Renderer 3D buatan sendiri, efek suara sintesis, musik, dan haptik.
- **Save offline.** Progres tersimpan di file lokal tanpa akun dan tanpa pelacakan.
