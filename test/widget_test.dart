import 'package:flutter_test/flutter_test.dart';
import 'package:sekuritas_demo/core/brand/lif_brand.dart';
import 'package:sekuritas_demo/core/utils/formatters.dart';
import 'package:sekuritas_demo/features/auth/presentation/providers/auth_provider.dart';
import 'package:sekuritas_demo/features/products/data/product_models.dart';

void main() {
  group('Fund.fromJson (GET /products)', () {
    final fund = Fund.fromJson({
      'id': 1,
      'fund_code': 'LBP',
      'name': 'LiF Bond Plus',
      'fund_type': 'fixed_income',
      'fund_type_label': 'Pendapatan Tetap',
      'nav_per_unit': 2210.7235,
      'nav_date': '2026-09-22T00:00:00.000000Z',
      'nav_change_pct': -0.2,
      'min_subscription': 100000,
      'subscription_fee': 2.5,
    });

    test('parse field utama & nav_change_pct', () {
      expect(fund.code, 'LBP');
      expect(fund.nav, 2210.7235);
      expect(fund.navChangePct, -0.2);
      expect(fund.categoryLabel, 'Reksa Dana Pendapatan Tetap');
    });

    test('foto produk per fund_code', () {
      expect(LifBrand.productPhoto('LBP'), 'assets/images/produk/lif-bp.jpg');
      expect(LifBrand.productPhoto('LTFI'), 'assets/images/produk/lif-tfi.jpg');
    });
  });

  test('NavHistory menerima angka string & mengurutkan tanggal', () {
    final h = NavHistory.fromJson({
      'performance_pct': 2.54,
      'histories': [
        {'nav_date': '2025-09-24T00:00:00Z', 'nav_per_unit': '2158.5817'},
        {'nav_date': '2025-09-23T00:00:00Z', 'nav_per_unit': '2155.8876'},
      ],
    });
    expect(h.points.length, 2);
    expect(h.points.first.nav, 2155.8876);
  });

  test('Holding menghitung return bila API tidak mengirimnya', () {
    final hold = Holding.fromJson({
      'fund_id': 3,
      'fund_name': 'LiF Money Market',
      'units': 100,
      'nav': 1100,
      'invested': 100000,
    });
    expect(hold.currentValue, 110000);
    expect(hold.returnAmount, 10000);
    expect(hold.returnPercent, closeTo(10, 0.001));
  });

  test('Formatter NAB & persen gaya Indonesia', () {
    expect(Fmt.nav(2210.7235), '2.210,7235');
    expect(Fmt.pct(-1.09), '-1,09%');
    expect(Fmt.pct(0.01), '+0,01%');
    expect(Fmt.ddmmyyyy(DateTime(2026, 9, 22)), '22/09/2026');
  });

  test('Hanya role "user" yang boleh masuk aplikasi mobile', () {
    expect(isMemberRole('user'), isTrue);
    for (final staff in ['super_admin', 'admin', 'admin_ops', 'finance']) {
      expect(isMemberRole(staff), isFalse);
    }
  });
}
