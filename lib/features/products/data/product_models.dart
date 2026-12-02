// Model data API sekuritas (versi merek). Parser sengaja toleran: angka dari API
// kadang string ("2155.8876"), dan beberapa field punya alias antar endpoint.

double? _num(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

int _int(dynamic v) => _num(v)?.toInt() ?? 0;

DateTime? _date(dynamic v) {
  if (v == null) return null;
  return DateTime.tryParse(v.toString())?.toLocal();
}

String? _str(dynamic v) => v?.toString();

class Fund {
  final int id;
  final String code;
  final String name;
  final String fundType;
  final String typeLabel;
  final String? riskLabel;
  final int? riskLevel;
  final String? custodianBank;
  final String? investmentManager;
  final double nav;
  final DateTime? navDate;
  final double? navChangePct;
  final double minSubscription;
  final double? managementFee;
  final double? subscriptionFee;
  final double? redemptionFee;
  final double? totalAum;
  final double? performance1y;
  final double? performance3y;
  final double? performanceYtd;
  final bool isSyariah;
  final String? description;

  const Fund({
    required this.id,
    required this.code,
    required this.name,
    required this.fundType,
    required this.typeLabel,
    required this.nav,
    this.riskLabel,
    this.riskLevel,
    this.custodianBank,
    this.investmentManager,
    this.navDate,
    this.navChangePct,
    this.minSubscription = 100000,
    this.managementFee,
    this.subscriptionFee,
    this.redemptionFee,
    this.totalAum,
    this.performance1y,
    this.performance3y,
    this.performanceYtd,
    this.isSyariah = false,
    this.description,
  });

  factory Fund.fromJson(Map<String, dynamic> j) => Fund(
        id: _int(j['id']),
        code: _str(j['fund_code'] ?? j['code']) ?? '',
        name: _str(j['name'] ?? j['fund_name']) ?? '-',
        fundType: _str(j['fund_type']) ?? '',
        typeLabel: _str(j['fund_type_label'] ?? j['type']) ?? '',
        riskLabel: _str(j['risk_label']),
        riskLevel: _num(j['risk_level'])?.toInt(),
        custodianBank: _str(j['custodian_bank']),
        investmentManager: _str(j['investment_manager']),
        nav: _num(j['nav_per_unit'] ?? j['nav']) ?? 0,
        navDate: _date(j['nav_date']),
        navChangePct: _num(j['nav_change_pct']),
        minSubscription: _num(j['min_subscription']) ?? 100000,
        managementFee: _num(j['management_fee']),
        subscriptionFee: _num(j['subscription_fee']),
        redemptionFee: _num(j['redemption_fee']),
        totalAum: _num(j['total_aum']),
        performance1y: _num(j['performance_1yr']),
        performance3y: _num(j['performance_3yr']),
        performanceYtd: _num(j['performance_ytd']),
        isSyariah: j['is_syariah'] == true,
        description: _str(j['description']),
      );

  /// Label kategori ala web ("Reksa Dana Pendapatan Tetap").
  String get categoryLabel => typeLabel.isEmpty ? 'Reksa Dana' : 'Reksa Dana $typeLabel';
}

class NavPoint {
  final DateTime date;
  final double nav;
  const NavPoint(this.date, this.nav);
}

class NavHistory {
  final double? performancePct;
  final List<NavPoint> points;
  const NavHistory({this.performancePct, this.points = const []});

  factory NavHistory.fromJson(Map<String, dynamic> j) {
    final list = (j['histories'] as List?) ?? const [];
    final points = <NavPoint>[];
    for (final e in list) {
      if (e is! Map) continue;
      final d = _date(e['nav_date']);
      final v = _num(e['nav_per_unit']);
      if (d != null && v != null) points.add(NavPoint(d, v));
    }
    points.sort((a, b) => a.date.compareTo(b.date));
    return NavHistory(performancePct: _num(j['performance_pct']), points: points);
  }
}

class Article {
  final int id;
  final String title;
  final String slug;
  final String? category;
  final String? excerpt;
  final String? content;
  final String? imageUrl;
  final String? author;
  final DateTime? publishedAt;

  const Article({
    required this.id,
    required this.title,
    required this.slug,
    this.category,
    this.excerpt,
    this.content,
    this.imageUrl,
    this.author,
    this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> j) => Article(
        id: _int(j['id']),
        title: _str(j['title']) ?? '-',
        slug: _str(j['slug']) ?? '',
        category: _str(j['category']),
        excerpt: _str(j['excerpt']),
        content: _str(j['content']),
        imageUrl: _str(j['image_url']),
        author: _str(j['author']),
        publishedAt: _date(j['published_at']),
      );
}

class LifEvent {
  final int id;
  final String code;
  final String name;
  final String? description;
  final String? location;
  final String? typeLabel;
  final String? rewardDescription;
  final int? rewardSlotsRemaining;
  final bool isOngoing;
  final bool isFull;
  final String? startAt;
  final String? endAt;
  final String? bannerUrl;

  const LifEvent({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.location,
    this.typeLabel,
    this.rewardDescription,
    this.rewardSlotsRemaining,
    this.isOngoing = false,
    this.isFull = false,
    this.startAt,
    this.endAt,
    this.bannerUrl,
  });

  factory LifEvent.fromJson(Map<String, dynamic> j) => LifEvent(
        id: _int(j['id']),
        code: _str(j['code']) ?? '',
        name: _str(j['name']) ?? '-',
        description: _str(j['description']),
        location: _str(j['location']),
        typeLabel: _str(j['event_type_label']),
        rewardDescription: _str(j['reward_description']),
        rewardSlotsRemaining: _num(j['reward_slots_remaining'])?.toInt(),
        isOngoing: j['is_ongoing'] == true,
        isFull: j['is_full'] == true,
        startAt: _str(j['start_at']),
        endAt: _str(j['end_at']),
        bannerUrl: _str(j['banner_url']),
      );
}

class Holding {
  final int fundId;
  final String fundCode;
  final String fundName;
  final String? fundType;
  final double units;
  final double nav;
  final double currentValue;
  final double invested;
  final double returnAmount;
  final double returnPercent;

  const Holding({
    required this.fundId,
    required this.fundCode,
    required this.fundName,
    this.fundType,
    this.units = 0,
    this.nav = 0,
    this.currentValue = 0,
    this.invested = 0,
    this.returnAmount = 0,
    this.returnPercent = 0,
  });

  factory Holding.fromJson(Map<String, dynamic> j) {
    final fund = (j['fund'] is Map) ? (j['fund'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    final units = _num(j['units'] ?? j['total_units']) ?? 0;
    final nav = _num(j['nav'] ?? j['nav_per_unit'] ?? fund['nav_per_unit']) ?? 0;
    final current = _num(j['current_value'] ?? j['market_value']) ?? units * nav;
    final invested = _num(j['invested'] ?? j['invested_amount'] ?? j['total_invested'] ?? j['cost']) ?? 0;
    final ret = _num(j['return_amount'] ?? j['unrealized_gain']) ?? (current - invested);
    final retPct = _num(j['return_percent'] ?? j['return_pct']) ??
        (invested > 0 ? ret / invested * 100 : 0);
    return Holding(
      fundId: _int(j['fund_id'] ?? fund['id']),
      fundCode: _str(j['fund_code'] ?? fund['fund_code']) ?? '',
      fundName: _str(j['fund_name'] ?? fund['name']) ?? '-',
      fundType: _str(j['fund_type_label'] ?? j['fund_type'] ?? fund['fund_type_label']),
      units: units,
      nav: nav,
      currentValue: current,
      invested: invested,
      returnAmount: ret,
      returnPercent: retPct,
    );
  }
}

class PortfolioSummary {
  final List<Holding> holdings;
  const PortfolioSummary(this.holdings);

  double get totalValue => holdings.fold(0, (a, h) => a + h.currentValue);
  double get totalInvested => holdings.fold(0, (a, h) => a + h.invested);
  double get totalReturn => totalValue - totalInvested;
  double get returnPercent => totalInvested > 0 ? totalReturn / totalInvested * 100 : 0;
}

class LifTransaction {
  final int id;
  final String? orderCode;
  final String fundName;
  final String type;
  final String status;
  final double amount;
  final double? units;
  final String? date;
  final String? paymentMethod;

  const LifTransaction({
    required this.id,
    required this.fundName,
    required this.type,
    required this.status,
    this.orderCode,
    this.amount = 0,
    this.units,
    this.date,
    this.paymentMethod,
  });

  factory LifTransaction.fromJson(Map<String, dynamic> j) {
    final fund = (j['fund'] is Map) ? (j['fund'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    return LifTransaction(
      id: _int(j['id']),
      orderCode: _str(j['order_code'] ?? j['transaction_code'] ?? j['code']),
      fundName: _str(j['fund_name'] ?? fund['name']) ?? '-',
      type: _str(j['type'] ?? j['transaction_type']) ?? 'subscription',
      status: _str(j['status']) ?? 'pending',
      amount: _num(j['amount'] ?? j['total_amount']) ?? 0,
      units: _num(j['units']),
      date: _str(j['date'] ?? j['transaction_date'] ?? j['created_at']),
      paymentMethod: _str(j['payment_method']),
    );
  }

  bool get isRedeem => type.startsWith('redem') || type == 'redeem';
  bool get isFinished => const ['settled', 'completed', 'failed', 'cancelled', 'rejected'].contains(status);

  String get typeLabel => switch (type) {
        'subscription' || 'subscribe' => 'Pembelian',
        'redemption' || 'redeem' => 'Penjualan',
        'switching' => 'Pengalihan',
        _ => type,
      };

  String get statusLabel => switch (status) {
        'pending' || 'waiting_payment' => 'Menunggu Pembayaran',
        'paid' || 'waiting_confirm' => 'Pembayaran Diterima',
        'processing' => 'Sedang Diproses',
        'settled' || 'completed' => 'Selesai',
        'failed' => 'Gagal',
        'cancelled' => 'Dibatalkan',
        'rejected' => 'Ditolak',
        _ => status,
      };
}
