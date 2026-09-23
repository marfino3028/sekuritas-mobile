/// Konstanta brand PT LiF Manajemen Investasi — teks disamakan dengan web demo
/// (https://demo.hamztech.my.id). Satu sumber untuk copy yang dipakai lintas layar.
class LifBrand {
  LifBrand._();

  static const appName = 'LiF Investasi';
  static const legalName = 'PT LiF Manajemen Investasi';
  static const tagline = 'Invest for Your Future LiFe';
  static const website = 'https://lif-investasi.co.id';

  static const address =
      'Menara Batavia Lantai 6 Unit 3A Jl. K.H. Mas Mansyur No. 126 Jakarta Pusat, 10220';
  static const phone = '(021) 2253 5128';
  static const phoneTel = 'tel:+622122535128';
  static const email = 'info@lif-investasi.co.id';
  static const emailMarketing = 'marketing@lif-investasi.co.id';
  static const hours = '08:30 - 17:00 (Senin - Jum\'at)';

  static const instagram = 'https://www.instagram.com/lif.investasi/';
  static const linkedin = 'https://www.linkedin.com/in/pt-lif-manajemen-investasi-b161b4347/';
  static const youtube = 'https://www.youtube.com/@LiFManajemenInvestasi';

  static const ojkStatement =
      'PT LiF Manajemen Investasi berizin dan diawasi oleh Otoritas Jasa Keuangan (OJK).';
  static const riskDisclaimer =
      'Investasi melalui reksa dana mengandung risiko. Calon investor wajib membaca dan '
      'memahami prospektus sebelum memutuskan untuk berinvestasi. Kinerja masa lalu tidak '
      'mencerminkan kinerja di masa mendatang.';

  static const cmsUrl = 'https://cms.hamztech.my.id';
  static const staffRejected = 'Akun staf hanya bisa masuk lewat CMS: $cmsUrl';

  static const intro =
      'Manajer Investasi pengelola reksa dana yang berkomitmen membangun masa depan '
      'finansial yang optimal sesuai dengan tujuan dan kebutuhan Anda.';

  /// Foto produk per fund_code (aset dibundel).
  static const productPhotos = {
    'LBP': 'assets/images/produk/lif-bp.jpg',
    'LTFI': 'assets/images/produk/lif-tfi.jpg',
    'LMM': 'assets/images/produk/lif-mm.jpg',
    'LBO': 'assets/images/produk/lif-bo.jpg',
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
      'Kami berkomitmen pada kejujuran, keandalan, dan etika, dengan integritas tinggi untuk '
          'menjaga kepercayaan, memastikan transparansi, dan melindungi kepentingan Anda.',
    ),
    LifValue(
      'Profesional',
      'assets/images/ikon/profesional.png',
      'Solusi investasi kami mengedepankan keahlian, profesionalisme, dan layanan unggul yang '
          'disesuaikan dengan kebutuhan Anda, dengan komitmen menjaga kepercayaan dan kenyamanan.',
    ),
    LifValue(
      'Keamanan & Kenyamanan',
      'assets/images/ikon/keamanan.png',
      'Kami melindungi portofolio Anda dengan keamanan maksimal, serta menghadirkan layanan '
          'fleksibel, mudah, dan ramah untuk memastikan pengalaman investasi yang lancar dan nyaman.',
    ),
  ];

  // ── Tentang Kami ──────────────────────────────────────────
  static const historyIntro =
      'PT LiF Manajemen Investasi didirikan oleh lembaga keuangan dan tokoh masyarakat, serta '
      'mendapatkan izin dari Otoritas Jasa Keuangan (OJK) sebagai Manajer Investasi untuk '
      'pengelolaan produk investasi di pasar modal.';
  static const history = [
    LifMilestone(
      '1994',
      'Pendirian',
      'PT Biji Sesawi Finansial dan Sekuritas disingkat dengan nama PT Jisawi Finas yang '
          'didirikan pada tahun 1994. Pendirian perusahaan ini dipelopori oleh beberapa dana '
          'pensiun dan tokoh-tokoh Kristiani.',
    ),
    LifMilestone(
      '1995',
      'Izin Manajer Investasi',
      'Mendapatkan izin usaha sebagai Manajer Investasi berdasarkan Surat Keputusan Ketua '
          'BAPEPAM No. 02/PM-MI/1995 tanggal 12 April 1995.',
    ),
    LifMilestone(
      '2016',
      'Perubahan Pemegang Saham',
      'Pada tahun 2016, masuk pemegang saham pengendali baru, yaitu PT Corpus Prima Mandiri, '
          'sehingga perusahaan berganti nama menjadi PT Corpus Kapital Manajemen.',
    ),
    LifMilestone(
      '2023',
      'Perubahan Pemegang Saham',
      'Pada tahun 2023, Bapak Oki Widjaja mengambil alih saham PT Corpus Prima Mandiri '
          'sehingga menjadi Pemegang Saham Pengendali. Pada tahun 2024, nama perusahaan '
          'berubah menjadi PT LiF Manajemen Investasi.',
    ),
  ];
  static const vision =
      'Menjadikan PT LiF Manajemen Investasi Pengelola Dana yang terpercaya dan profesional.';
  static const missions = [
    'Menjalankan fungsi Manajer Investasi secara jujur dan terhormat.',
    'Memberikan layanan jasa terbaik dan adil bagi semua nasabah.',
    'Menciptakan hubungan kerja yang harmonis dan profesional di dalam dan di luar Perusahaan.',
    'Secara proaktif memberikan pembelajaran mengenai cara berinvestasi yang benar kepada '
        'masyarakat umumnya dan nasabah khususnya.',
  ];
  static const managementIntro =
      'PT LiF Manajemen Investasi, sekarang dikelola oleh tim yang terdiri dari '
      'individu-individu berpengalaman dan berkomitmen, dengan struktur manajemen yang jelas.';
  static const management = [
    LifPerson(
      'Oki Widjaja',
      'Komisaris Utama',
      'Beliau adalah Sarjana BSc (Hons) in Computer Science of Flinders University, Adelaide, '
          'South Australia. Pengalaman kerja di beberapa perusahaan sebagai Direktur di PT Toa '
          'Electronics Pt. Ltd., di Singapura & PT Kharisma Prima Karya di Jakarta, sebagai '
          'Komisaris di PT Pembina Galindra Electric Co., PT Toa Galva Prima Karya di Jakarta, '
          'serta Komisaris Utama di PT Galindra Electric Co., di Jakarta dan saat ini menjabat '
          'sebagai Direktur Utama di PT Galva di Jakarta.',
    ),
    LifPerson(
      'Joseph Puradi Wirakotan',
      'Komisaris Independen',
      'Beliau adalah sarjana Matematika dan Ilmu Komputer dari Swinburne University of '
          'Technology, Melbourne, Australia. Pengalaman kerja beliau mencakup berbagai Bank, '
          'seperti PT QNB Indonesia, PT HSBC Indonesia, PT Bank Bumi Putera Indonesia, PT Bank '
          'Bani Internasional Indonesia, PT ABN AMRO Bank, PT Bank Papan Sejahtera, dan '
          'Citibank N.A. di Jakarta.',
    ),
    LifPerson(
      'Mala Komalasari',
      'Direktur Utama',
      'Beliau adalah Sarjana Hukum dari Program Hukum Bisnis Universitas Katolik Parahyangan '
          '(UNPAR), dan Magister Hukum Bisnis dari Universitas Esa Unggul, serta Doktor dari '
          'Institut Kristen Borneo. Saat ini menjabat sebagai Direktur Utama di PT LiF '
          'Manajemen Investasi. Sebelumnya, beliau menjabat sebagai Senior Vice President di '
          'PT Shinhan Asset Management, PT Mega Capital Indonesia, dan memiliki pengalaman '
          'selama 19 tahun di perusahaan perbankan di Indonesia.',
    ),
    LifPerson(
      'Rofinus Pardede',
      'Direktur',
      'Beliau meraih gelar Sarjana Akuntansi dari Universitas Advent Indonesia (UNAI) Bandung '
          'dan MBA dari Philippine Christian University (PCU) Manila. Saat ini menjabat sebagai '
          'Direktur PT LiF Manajemen Investasi, dan sebelumnya bekerja di PT Inter Pacific '
          'Securities, PT GK Goh Ometraco, PT Mutual International Finance Corporation (MIFC).',
    ),
  ];

  // ── Dialog waspada penipuan ───────────────────────────────
  static const fraudTitle =
      'WASPADA PENIPUAN INVESTASI YANG MENGATASNAMAKAN PT LIF MANAJEMEN INVESTASI';
  static const fraudPoints = [
    'Jangan berikan informasi identitas pribadi, keuangan, atau perbankan Anda kepada pihak '
        'yang tidak Anda kenal pasti.',
    'Jangan sembarang klik tautan, membuka lampiran, atau mengunduh file dari pengirim yang '
        'tidak Anda kenali.',
    'Terapkan prinsip kehati-hatian sebelum berinvestasi dan bertransaksi pada alternatif '
        'investasi apa pun.',
    'Agar terhindar dari modus penipuan yang mengatasnamakan PT LiF Manajemen Investasi, kami '
        'himbau untuk mengecek dan menghubungi kontak/akun resmi PT LiF Manajemen Investasi.',
    'Apabila menemukan akun/nomor kontak tidak resmi yang mengatasnamakan PT LiF Manajemen '
        'Investasi, harap lapor ke pihak berwenang SATGAS WASPADA INVESTASI OJK dan kepolisian.',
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
