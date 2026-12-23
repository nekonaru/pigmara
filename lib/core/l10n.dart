import 'package:flutter/widgets.dart';

/// Current UI language, either 'en' or 'id'. Kept in sync with the save.
String _language = 'en';

/// Fires whenever the language changes, so every [LText] rebuilds even when
/// its parent widget is const.
final ValueNotifier<String> uiLanguage = ValueNotifier<String>('en');

String get uiLanguageCode => _language;

void setUiLanguage(String value) {
  final next = value == 'id' ? 'id' : 'en';
  _language = next;
  uiLanguage.value = next;
}

/// Makes the current language available to the widget tree.
class LanguageScope extends InheritedNotifier<ValueNotifier<String>> {
  const LanguageScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static String of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LanguageScope>()
          ?.notifier
          ?.value ??
      _language;
}

/// Translates an English source string. Anything without a translation stays
/// in English, so the UI never shows a blank label.
String tr(String en) => translate(_language, en);

String translate(String language, String en) {
  if (language != 'id') return en;
  final direct = indonesianStrings[en];
  if (direct != null) return direct;
  for (final rule in _rules) {
    final match = rule.pattern.firstMatch(en);
    if (match != null) return rule.replace(match);
  }
  return en;
}

class _TranslationRule {
  const _TranslationRule(this.pattern, this.replace);

  final RegExp pattern;
  final String Function(Match match) replace;
}

/// Patterns for labels that mix fixed words with counts or timers.
final List<_TranslationRule> _rules = [
  _TranslationRule(RegExp(r'^Ends in (.+)$'), (m) => 'Berakhir dalam ${m[1]}'),
  _TranslationRule(RegExp(r'^(\d+) sailors$'), (m) => '${m[1]} pelaut'),
  _TranslationRule(RegExp(r'^(\d+) pts$'), (m) => '${m[1]} poin'),
  _TranslationRule(RegExp(r'^([\d ]+) coins$'), (m) => '${m[1]} koin'),
  _TranslationRule(RegExp(r'^(\d+) hearts$'), (m) => '${m[1]} hati'),
  _TranslationRule(
    RegExp(r'^(\d+) postcards collected$'),
    (m) => '${m[1]} kartu pos terkumpul',
  ),
  _TranslationRule(
    RegExp(r'^Win (\d+) levels to unlock (.+)$'),
    (m) => 'Menangkan ${m[1]} level untuk membuka ${m[2]}',
  ),
  _TranslationRule(RegExp(r'^Owned: (\d+)$'), (m) => 'Dimiliki: ${m[1]}'),
  _TranslationRule(
    RegExp(r'^(\d+) - (\d+) of (\d+)$'),
    (m) => '${m[1]} - ${m[2]} dari ${m[3]}',
  ),
  _TranslationRule(
    RegExp(r'^Tier (\d+)  ·  (\d+)/(\d+) XP$'),
    (m) => 'Tier ${m[1]}  ·  ${m[2]}/${m[3]} XP',
  ),
  _TranslationRule(
    RegExp(r'^(Add Column|Clear Column|Scissors) x(\d+)$'),
    (m) => '${indonesianStrings[m[1]] ?? m[1]} x${m[2]}',
  ),
  _TranslationRule(
    RegExp(r'^Next heart in (.+)$'),
    (m) => 'Hati berikutnya dalam ${m[1]}',
  ),
  _TranslationRule(
    RegExp(r'^(.+) unlocked$'),
    (m) => '${indonesianStrings[m[1]] ?? m[1]} terbuka',
  ),
  _TranslationRule(
    RegExp(r'^You earned (\d+) coins\.$'),
    (m) => 'Kamu mendapat ${m[1]} koin.',
  ),
];

const Map<String, String> indonesianStrings = {
  // Shared labels.
  'About': 'Tentang',
  'Back': 'Kembali',
  'Back to home': 'Kembali ke beranda',
  'Cancel': 'Batal',
  'Close': 'Tutup',
  'Home': 'Beranda',
  'Keep playing': 'Lanjut main',
  'Later': 'Nanti',
  'Maybe later': 'Mungkin nanti',
  'Levels': 'Level',
  'Level': 'Level',
  'NEXT': 'LANJUT',
  'PREV': 'SEBELUMNYA',
  'EASY': 'MUDAH',
  'HARD': 'SULIT',
  'CRAZY': 'GILA',
  'POINTS': 'POIN',
  'PRIZE': 'HADIAH',
  'YOUR RANK': 'PERINGKATMU',
  'Player (you)': 'Pemain (kamu)',
  'Locked page': 'Halaman terkunci',
  'UNLOCK PREMIUM': 'BUKA PREMIUM',
  'BUY 200': 'BELI 200',
  'OPEN PACK': 'BUKA PAK',
  'Profile': 'Profil',
  'Play': 'Main',
  'PLAY': 'MAIN',
  'RESUME': 'LANJUT',
  'RESTART': 'ULANG',
  'QUIT': 'KELUAR',
  'REVIVE': 'HIDUPKAN LAGI',
  'RETRY': 'COBA LAGI',
  'TRY AGAIN': 'COBA LAGI',
  'AGAIN': 'LAGI',
  'COLLECT': 'AMBIL',
  'GOT IT': 'MENGERTI',
  'CONFIRM': 'KONFIRMASI',
  'CLAIM': 'AMBIL',
  'CLAIMED TODAY': 'SUDAH DIAMBIL HARI INI',
  'CHOOSE YOUR OFFER': 'PILIH PENAWARANMU',
  'BROWSE LEVELS': 'LIHAT LEVEL',
  'LEVELS': 'LEVEL',
  'RESET': 'RESET',
  'SAVE': 'SIMPAN',
  'SEND': 'KIRIM',
  'START': 'MULAI',

  'SUPER x2': 'SUPER x2',
  'Settings': 'Pengaturan',
  'Travel Album': 'Album Perjalanan',
  '...': '...',
  'This name shows on leaderboards.': 'Nama ini tampil di papan peringkat.',
  'Demo build: purchases are free and do not charge money.':
      'Versi demo: pembelian gratis dan tidak menarik uang.',

  // Home and shell.
  'Pigmara': 'Pigmara',
  'Sort the yarn, free the wool': 'Susun benang, bebaskan wol',
  'Sort the yarn, free the wool. Pick a name and an avatar.':
      'Susun benang, bebaskan wol. Pilih nama dan avatar.',
  'Welcome to Pigmara!': 'Selamat datang di Pigmara!',
  'Win levels to earn more': 'Menangkan level untuk mendapat lebih banyak',
  'Daily': 'Harian',
  'Daily Reward': 'Hadiah Harian',
  'Come back every day for more': 'Kembali setiap hari untuk hadiah lain',
  'Quests': 'Misi',
  'Shop': 'Toko',
  'Cards': 'Kartu',
  'Travel': 'Perjalanan',
  'Race': 'Balapan',
  'Zen': 'Zen',
  'Puzzle': 'Puzzle',
  'Gallery': 'Galeri',
  'SUPER MODE READY': 'SUPER MODE SIAP',
  'Super Mode: your next level gets an extra column and double coins.':
      'Super Mode: level berikutnya dapat kolom ekstra dan koin ganda.',
  'Player': 'Pemain',
  'Your profile': 'Profilmu',
  'Your name': 'Namamu',
  'Preferences': 'Preferensi',
  'Sound effects': 'Efek suara',
  'Music': 'Musik',
  'Vibration': 'Getaran',
  'Auto rotate sculptures': 'Putar patung otomatis',
  'Colorblind letters': 'Huruf buta warna',
  'Language': 'Bahasa',
  'Stage theme': 'Tema panggung',
  'Auto': 'Otomatis',
  'Finish a card set to unlock its theme.':
      'Selesaikan satu set kartu untuk membuka temanya.',
  'Kitchen': 'Dapur',
  'Garden': 'Taman',
  'Beach': 'Pantai',
  'Night': 'Malam',
  'English': 'English',
  'Bahasa Indonesia': 'Bahasa Indonesia',
  'Version': 'Versi',
  'Privacy Policy': 'Kebijakan Privasi',
  'Terms of Service': 'Ketentuan Layanan',
  'Credits': 'Kredit',
  'Stats': 'Statistik',
  'Achievements': 'Pencapaian',
  'Danger zone': 'Zona bahaya',
  'Reset progress?': 'Reset progres?',
  'Every level, coin and card will be lost.':
      'Semua level, koin, dan kartu akan hilang.',
  'Keep my progress': 'Pertahankan progresku',
  'Progress cannot be saved on this device right now.':
      'Progres tidak bisa disimpan di perangkat ini saat ini.',
  'Levels won': 'Level dimenangkan',

  // Gameplay.
  'Paused': 'Jeda',
  'Quit level': 'Keluar level',
  'No hearts left': 'Hati habis',
  'Hearts are full': 'Hati penuh',
  'The wool got tangled.': 'Wolnya kusut.',
  'Wool collected!': 'Wol terkumpul!',
  'Stockroom jammed!': 'Stockroom penuh!',
  'No column can take that yarn.':
      'Tidak ada kolom yang bisa menampung benang itu.',
  'Look for a glowing patch': 'Cari potongan yang menyala',
  'Tap a wool piece to collect it.': 'Ketuk potongan wol untuk mengambilnya.',
  'Swipe to rotate the sculpture. Hold to peek inside.':
      'Geser untuk memutar patung. Tahan untuk mengintip isinya.',
  'Three yarns of one color fill a column and pop!':
      'Tiga benang satu warna memenuhi kolom dan meletus!',
  'Plan ahead: a full stockroom ends the level.':
      'Rencanakan dulu: stockroom penuh mengakhiri level.',
  'Short on space? Add Column opens another column.':
      'Kurang ruang? Add Column membuka kolom lain.',
  'Add Column': 'Tambah Kolom',
  'Clear Column': 'Kosongkan Kolom',
  'Scissors': 'Gunting',
  'Coin Rush!': 'Coin Rush!',
  'Tap the coins, avoid the bombs!': 'Ketuk koinnya, hindari bomnya!',
  'Zen cleared': 'Zen selesai',
  'Daily puzzle cleared': 'Daily puzzle selesai',
  'Drag to spin': 'Geser untuk memutar',

  // Race.
  'Ocean Race': 'Ocean Race',
  'Sailing Race': 'Balapan Laut',
  'Leaderboard': 'Papan peringkat',
  'Last race reward': 'Hadiah balapan terakhir',
  'Every level you clear earns race points. Beat the other sailors before the tide turns.': 'Setiap level yang selesai memberi poin balapan. Kalahkan pelaut lain sebelum pasang berubah.',
  'Ranking is computed from points earned during the running event. Rivals are computer sailors, so the race works fully offline.': 'Peringkat dihitung dari poin selama event berjalan. Lawannya pelaut komputer, jadi balapan tetap offline.',

  // Daily, cards and shop.
  'Daily free coins': 'Koin gratis harian',
  'Card packs': 'Pak kartu',
  'New card!': 'Kartu baru!',
  'Premium card!': 'Kartu premium!',
  'Card star!': 'Bintang kartu!',
  'Duplicate card': 'Kartu duplikat',
  'Card token': 'Token kartu',
  'Piggy Bank': 'Celengan',
  'Battle Pass': 'Battle Pass',
  'Mini Pass': 'Mini Pass',
  'Earn 12 XP for every level you clear.':
      'Dapat 12 XP untuk setiap level yang selesai.',
  'Ten levels cleared. Pick one reward.':
      'Sepuluh level selesai. Pilih satu hadiah.',
  'Wool Bundle': 'Paket Wol',
  'Travel Memories': 'Kenangan Perjalanan',
  'Coins, hearts and a booster of each kind':
      'Koin, hati, dan satu booster setiap jenis',
  'Coin packs': 'Pak koin',
  'Boosters': 'Booster',
  'Hearts': 'Hati',
  'Heart pack': 'Pak hati',
  '5 hearts': '5 hati',
  '500 coins': '500 koin',
  '1 500 coins': '1 500 koin',
  '5 000 coins': '5 000 koin',
  '300 coins': '300 koin',
  'LIMITED': 'TERBATAS',
  'ONE TIME': 'SEKALI SAJA',
  'One time only: coins, hearts, boosters and card tokens':
      'Hanya sekali: koin, hati, booster, dan token kartu',
  'Tap to claim 100 coins': 'Ketuk untuk ambil 100 koin',
  'Starter Pack': 'Starter Pack',
  'Demo ad placeholder': 'Placeholder iklan demo',
  'Pigmara ships without ad SDKs. This stand-in keeps the reward flow.':
      'Pigmara tanpa SDK iklan. Pengganti ini menjaga alur hadiah.',
  'This is a demo purchase. No real money is charged.':
      'Ini pembelian demo. Tidak ada uang sungguhan yang ditarik.',

  // Quests.
  'Clear 3 levels': 'Selesaikan 3 level',
  'Collect 40 yarn strands': 'Kumpulkan 40 helai benang',
  'Pop 8 columns': 'Letuskan 8 kolom',
  'Use 2 boosters': 'Pakai 2 booster',
  'Earn 6 stars': 'Dapatkan 6 bintang',
  'Three fresh quests every day. Finish them for coins.':
      'Tiga misi baru setiap hari. Selesaikan untuk koin.',
  'Quests reset at midnight, local time.':
      'Misi diperbarui tengah malam, waktu lokal.',

  // Achievements.
  'First win': 'Kemenangan pertama',
  'Clear your first level': 'Selesaikan level pertamamu',
  'Getting cozy': 'Mulai nyaman',
  'Clear ten levels': 'Selesaikan sepuluh level',
  'Wool master': 'Master wol',
  'Clear one hundred levels': 'Selesaikan seratus level',
  'On a roll': 'Sedang panas',
  'Win five levels in a row': 'Menangkan lima level berturut-turut',
  'Card collector': 'Kolektor kartu',
  'Own ten cards': 'Miliki sepuluh kartu',
  'Traveler': 'Pelancong',
  'Earn five postcards': 'Dapatkan lima kartu pos',
  'Star master': 'Master bintang',
  'Collect one hundred stars': 'Kumpulkan seratus bintang',

  // Win, fail and reward popups.
  'All 340 levels cleared!': 'Semua 340 level selesai!',
  'Coin bonus': 'Bonus koin',
  'Thanks for the feedback!': 'Terima kasih atas masukannya!',
  'Glad you like it!': 'Senang kamu suka!',
  'Enjoying Pigmara?': 'Menikmati Pigmara?',
  'Tap the stars to tell us how it feels.':
      'Ketuk bintang untuk memberi tahu perasaanmu.',
  'Page complete!': 'Halaman selesai!',
  'You finished the album. Replay any level to chase three stars.': 'Albummu selesai. Mainkan ulang level mana pun untuk mengejar tiga bintang.',

  // Travel pages.
  'Golden dunes and tall towers.': 'Bukit pasir keemasan dan menara tinggi.',
  'Green towers by the bay.': 'Menara hijau di tepi teluk.',
  'Lanterns, petals and paper cranes.': 'Lampion, kelopak, dan burung kertas.',
  'Neon nights and yellow cabs.': 'Malam neon dan taksi kuning.',
  'Rainy streets and warm tea.': 'Jalan basah dan teh hangat.',
  'Riverside gardens at dusk.': 'Taman tepi sungai saat senja.',
  'Soft light over the river.': 'Cahaya lembut di atas sungai.',
  'Waves under the harbour.': 'Ombak di bawah pelabuhan.',
  'No sculptures yet': 'Belum ada patung',
  'Clear a level to unlock it here.':
      'Selesaikan satu level untuk membukanya di sini.',
};
