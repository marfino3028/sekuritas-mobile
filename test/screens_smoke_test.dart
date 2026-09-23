import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sekuritas_demo/features/auth/presentation/screens/login_screen.dart';
import 'package:sekuritas_demo/features/profile/presentation/screens/profile_screen.dart';
import 'package:sekuritas_demo/features/explore/presentation/screens/explore_screen.dart';
import 'package:sekuritas_demo/features/home/presentation/screens/home_screen.dart';
import 'package:sekuritas_demo/features/info/presentation/screens/about_screen.dart';
import 'package:sekuritas_demo/features/info/presentation/screens/contact_screen.dart';
import 'package:sekuritas_demo/features/info/presentation/screens/event_detail_screen.dart';
import 'package:sekuritas_demo/features/portfolio/presentation/screens/portfolio_screen.dart';
import 'package:sekuritas_demo/features/products/data/product_api.dart';
import 'package:sekuritas_demo/features/products/data/product_models.dart';
import 'package:sekuritas_demo/features/products/presentation/screens/product_detail_screen.dart';
import 'package:sekuritas_demo/features/products/presentation/screens/subscribe_screen.dart';
import 'package:sekuritas_demo/features/transaction/presentation/screens/transaction_screen.dart';

// Smoke test layar LiF dengan data contoh berbentuk respons API asli:
// memastikan tidak ada exception/overflow saat render di ukuran ponsel.

Fund _fund(int id, String code, String name, String type, String label, double nav, double chg) =>
    Fund.fromJson({
      'id': id,
      'fund_code': code,
      'name': name,
      'fund_type': type,
      'fund_type_label': label,
      'risk_label': 'Menengah',
      'nav_per_unit': nav,
      'nav_date': '2026-09-22T00:00:00.000000Z',
      'nav_change_pct': chg,
      'min_subscription': 100000,
      'subscription_fee': 2.5,
      'redemption_fee': 1,
      'management_fee': 1.25,
      'total_aum': 11629138393.78,
      'performance_1yr': 2.36,
      'performance_ytd': 0.02,
      'custodian_bank': 'PT Bank Mandiri (Persero) Tbk',
      'description': 'LiF Bond Plus bertujuan memberikan tingkat pengembalian investasi yang menarik.',
    });

final _funds = [
  _fund(1, 'LBP', 'LiF Bond Plus', 'fixed_income', 'Pendapatan Tetap', 2210.7235, -0.2),
  _fund(2, 'LTFI', 'LiF Theologia Fixed Income', 'fixed_income', 'Pendapatan Tetap', 1715.1946, -0.04),
  _fund(3, 'LMM', 'LiF Money Market', 'money_market', 'Pasar Uang', 1108.0258, 0.01),
  _fund(4, 'LBO', 'LiF Balanced Optima', 'balanced', 'Campuran', 1117.5116, -1.09),
];

final _event = LifEvent.fromJson({
  'id': 1,
  'code': 'LIF-EXTRA-THR',
  'name': 'Promo Extra THR Reksa Dana LiF',
  'description': 'Investasikan THR Anda di Reksa Dana LiF.',
  'location': 'Online — Aplikasi & Website LiF',
  'event_type_label': 'Lainnya',
  'reward_slots_remaining': 95,
  'is_ongoing': true,
  'start_at': '22 Sep 2026 16:03',
  'end_at': '23 Oct 2026 16:03',
});

final _portfolio = PortfolioSummary([
  Holding.fromJson({
    'fund_id': 1,
    'fund_code': 'LBP',
    'fund_name': 'LiF Bond Plus',
    'fund_type': 'Pendapatan Tetap',
    'units': 452.1234,
    'nav': 2210.7235,
    'invested': 950000,
  }),
  Holding.fromJson({
    'fund_id': 3,
    'fund_code': 'LMM',
    'fund_name': 'LiF Money Market',
    'units': 902.5,
    'nav': 1108.0258,
    'invested': 1000000,
  }),
]);

final _txs = [
  LifTransaction.fromJson({
    'id': 1,
    'fund_name': 'LiF Bond Plus',
    'type': 'subscription',
    'status': 'pending',
    'amount': 1000000,
    'order_code': 'TRX202609230001',
    'created_at': '2026-09-23T10:00:00Z',
  }),
  LifTransaction.fromJson({
    'id': 2,
    'fund_name': 'LiF Money Market',
    'type': 'redemption',
    'status': 'settled',
    'amount': 500000,
    'units': 451.2,
    'created_at': '2026-09-20T10:00:00Z',
  }),
];

final _history = NavHistory(points: [
  for (var i = 0; i < 30; i++) NavPoint(DateTime(2026, 8, 1).add(Duration(days: i)), 2150 + i * 2.0),
], performancePct: 2.54);

List<Override> get _overrides => [
      productsProvider.overrideWith((ref) async => _funds),
      productProvider.overrideWith((ref, id) async => _funds.firstWhere((f) => f.id == id)),
      navHistoryProvider.overrideWith((ref, id) async => _history),
      articlesProvider.overrideWith((ref) async => <Article>[
            Article.fromJson({
              'id': 7,
              'title': 'Promo THR LiF 2026',
              'slug': 'promo-thr-lif-2026',
              'category': 'Event & Promo',
              'published_at': '2026-03-09T13:06:00Z',
            }),
          ]),
      eventsProvider.overrideWith((ref) async => [_event]),
      eventProvider.overrideWith((ref, code) async => _event),
      portfolioProvider.overrideWith((ref) async => _portfolio),
      transactionsProvider.overrideWith((ref) async => _txs),
      meProvider.overrideWith((ref) async => {'kyc_status': 'approved', 'role': 'user'}),
    ];

Future<void> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: _overrides,
    child: MaterialApp(
      theme: ThemeData(fontFamily: 'Jost', useMaterial3: true),
      home: screen,
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  // Font asli (bukan font kotak bawaan test) agar deteksi overflow realistis.
  setUpAll(() async {
    final loader = FontLoader('Jost');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      final bytes = File('assets/fonts/Jost-$w.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'access_token': 'x',
      'kyc_completed': true,
      'email_verified': true,
      'user_name': 'Member Demo LiF',
      'lif_fraud_ack': true,
    });
  });

  testWidgets('Home', (tester) async {
    await _pump(tester, const HomeScreen());
    expect(find.text('LiF Bond Plus'), findsWidgets);
    expect(find.textContaining('As of 22/09/2026'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2500));
    await tester.pump();
  });

  testWidgets('Explore', (tester) async {
    await _pump(tester, const ExploreScreen());
    expect(find.text('LiF Balanced Optima'), findsOneWidget);
  });

  testWidgets('Detail produk', (tester) async {
    await _pump(tester, const ProductDetailScreen(fundId: 1));
    expect(find.text('LIF BOND PLUS'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pump();
  });

  testWidgets('Beli', (tester) async {
    await _pump(tester, const SubscribeScreen(fundId: 1));
    await tester.tap(find.text('Rp1.000.000'));
    await tester.pump();
    expect(find.textContaining('Estimasi Unit'), findsOneWidget);
  });

  testWidgets('Portofolio', (tester) async {
    await _pump(tester, const PortfolioScreen());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Daftar Portofolio'), findsOneWidget);
  });

  testWidgets('Transaksi', (tester) async {
    await _pump(tester, const TransactionScreen());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Menunggu Pembayaran'), findsOneWidget);
  });

  testWidgets('Tentang, Hubungi, Event', (tester) async {
    await _pump(tester, const AboutScreen());
    expect(find.text('Sejarah Singkat'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pump();
    await _pump(tester, const ContactScreen());
    expect(find.text('(021) 2253 5128'), findsOneWidget);
    await _pump(tester, const EventDetailScreen(code: 'LIF-EXTRA-THR'));
    expect(find.text('Promo Extra THR Reksa Dana LiF'), findsOneWidget);
  });

  testWidgets('Profil & Login', (tester) async {
    await _pump(tester, const ProfileScreen());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tentang Kami'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pump();
    await _pump(tester, const LoginScreen());
    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('Dialog waspada penipuan tampil sekali', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _pump(tester, const LoginScreen());
    await tester.pumpAndSettle();
    expect(find.text('🚨 PERHATIAN'), findsOneWidget);
    await tester.ensureVisible(find.text('Saya Mengerti'));
    await tester.tap(find.text('Saya Mengerti'));
    await tester.pumpAndSettle();
    expect(find.text('🚨 PERHATIAN'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('lif_fraud_ack'), isTrue);
  });
}
