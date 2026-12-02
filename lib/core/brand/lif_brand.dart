/// Konstanta merek demo HamzTech Reksa Dana (Manajer Investasi fiktif) — teks disamakan dengan
/// web demo https://midemo.hamztech.my.id. Nama kelas Lif* dipertahankan dari branch lif.
class LifBrand {
  LifBrand._();

  static const appName = 'HamzTech Reksa Dana';
  static const legalName = 'HamzTech Manajer Investasi (Demo)';
  static const tagline = 'Investasi reksa dana, semudah buka aplikasi';
  static const website = 'https://hamztech.my.id';

  static const address = 'Jakarta, Indonesia';
  static const phone = '(021) 0000 0000';
  static const phoneTel = 'tel:+622100000000';
  static const email = 'demo@hamztech.my.id';
  static const emailMarketing = 'hamztech.my.id';
  static const hours = '08:30 - 17:00 (Senin - Jum\'at)';

  static const instagram = 'https://hamztech.my.id';
  static const linkedin = 'https://hamztech.my.id';
  static const youtube = 'https://hamztech.my.id';

  static const ojkStatement =
      'HamzTech Reksa Dana adalah aplikasi demo buatan HamzTech: nama perusahaan, produk, dan '
      'angka di aplikasi ini fiktif dan bukan penawaran efek.';
  static const riskDisclaimer =
      'Pada produk nyata: investasi melalui reksa dana mengandung risiko, calon investor wajib '
      'membaca prospektus, dan kinerja masa lalu tidak mencerminkan kinerja di masa mendatang.';

  static const cmsUrl = 'https://micms.hamztech.my.id';
  static const staffRejected = 'Akun staf hanya bisa masuk lewat CMS: $cmsUrl';

  static const intro =
      'Kelola tujuan keuangan Anda bersama Manajer Investasi digital. Buka rekening dari ponsel '
      'dan mulai berinvestasi dari Rp100 ribu.';

  /// Gambar produk per fund_code (aset dibundel).
  static const productPhotos = {
    'HOP': 'assets/images/produk/hop.jpg',
    'HPT': 'assets/images/produk/hpt.jpg',
    'HPU': 'assets/images/produk/hpu.jpg',
    'HBO': 'assets/images/produk/hbo.jpg',
  };

  static String productPhoto(String? fundCode) =>
      productPhotos[fundCode] ?? 'assets/images/banner/calculator.jpg';

  // ── Why Choose Us ─────────────────────────────────────────
  static const whyEyebrow = 'Why Choose Us';
  static const whyTitle = 'Layanan Kami Yang Luar Biasa';
  static const values = [
    LifValue(
      'Integritas',
      'assets/images/ikon/integritas.png',
      'Setiap keputusan investasi diambil secara transparan dan dapat dipertanggungjawabkan, '
          'dengan kepentingan investor sebagai prioritas.',
    ),
    LifValue(
      'Profesional',
      'assets/images/ikon/profesional.png',
      'Portofolio dikelola dengan riset, disiplin, dan pemantauan harian agar sejalan dengan '
          'tujuan dan profil risiko Anda.',
    ),
    LifValue(
      'Aman & Praktis',
      'assets/images/ikon/keamanan.png',
      'Buka rekening, bertransaksi, dan pantau portofolio dari ponsel, dengan verifikasi '
          'identitas dan data yang terlindungi.',
    ),
  ];

  // ── Tentang Kami ──────────────────────────────────────────
  static const historyIntro =
      'HamzTech Reksa Dana adalah contoh platform reksa dana online untuk Manajer Investasi, '
      'dibangun oleh HamzTech. Nama perusahaan, produk, dan angka di aplikasi ini fiktif.';
  static const history = [
    LifMilestone('Langkah 1', 'Daftar & eKYC',
        'Investor daftar dengan email, foto e-KTP terbaca otomatis, dan wajah diverifikasi AI.'),
    LifMilestone('Langkah 2', 'Profil Risiko',
        'Kuesioner profil risiko menentukan produk yang sesuai untuk investor.'),
    LifMilestone('Langkah 3', 'Transaksi',
        'Beli, jual, dan pantau portofolio reksa dana dari aplikasi maupun web.'),
    LifMilestone('Langkah 4', 'Operasional',
        'Tim Ops & Finance memverifikasi KYC, transaksi, dan mengirim ke S-INVEST dari CMS.'),
  ];
  static const vision =
      'Membuat investasi reksa dana mudah dijangkau siapa saja, dengan layanan digital yang aman '
      'dan transparan.';
  static const missions = [
    'Pembukaan rekening sepenuhnya online, tanpa tatap muka.',
    'Informasi produk dan NAB yang jelas dan selalu terbaru.',
    'Proses operasional yang tercatat dan mudah diaudit.',
    'Keamanan data investor sebagai prioritas.',
  ];
  static const managementIntro =
      'Satu paket untuk investor dan tim internal Manajer Investasi: web investor, CMS '
      'operasional, dan aplikasi mobile. Semua bisa disesuaikan dengan merek Anda.';
  static const management = [
    LifPerson('Web Investor', 'Investor',
        'Registrasi, eKYC dengan OCR e-KTP dan face match, profil risiko, beli/jual reksa dana, '
            'portofolio, dan riwayat transaksi.'),
    LifPerson('CMS Operasional', 'Manajer Investasi',
        'Verifikasi KYC, persetujuan transaksi, produk dan NAB harian, promo, artikel, serta '
            'peran Admin, Ops, dan Finance.'),
    LifPerson('S-INVEST Pembayaran', 'Integrasi',
        'Pengiriman transaksi ke S-INVEST dan pembayaran online, dengan notifikasi email di '
            'setiap langkah.'),
    LifPerson('Aplikasi Mobile', 'Android & iOS',
        'Aplikasi Flutter dengan fitur yang sama dengan web investor.'),
  ];

  // ── Dialog penanda demo (dulu "waspada penipuan") ─────────
  static const fraudTitle = 'APLIKASI DEMO HAMZTECH';
  static const fraudPoints = [
    'HamzTech Reksa Dana adalah aplikasi contoh untuk presentasi kepada Manajer Investasi.',
    'Nama perusahaan, produk reksa dana, NAB, dan angka kinerja di aplikasi ini fiktif.',
    'Transaksi dan pembayaran memakai mode simulasi; tidak ada dana sungguhan yang diproses.',
    'Gunakan akun demo yang diberikan. Jangan memasukkan data pribadi asli selain untuk mencoba eKYC.',
    'Platform ini dapat disesuaikan dengan merek dan produk Anda. Info: hamztech.my.id.',
  ];
}

class LifValue {
  final String title;
  final String icon;
  final String text;
  const LifValue(this.title, this.icon, this.text);
}

class LifMilestone {
  final String year;
  final String title;
  final String text;
  const LifMilestone(this.year, this.title, this.text);
}

class LifPerson {
  final String name;
  final String position;
  final String bio;
  const LifPerson(this.name, this.position, this.bio);
}
