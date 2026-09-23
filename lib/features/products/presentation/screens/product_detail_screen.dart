import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/brand/lif_brand.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/product_api.dart';
import '../../data/product_models.dart';
import '../widgets/fund_widgets.dart';

/// Detail reksa dana: header foto produk + overlay gelap, NAB & perubahan
/// harian, grafik NAB 1 tahun, info produk, tombol Beli.
class ProductDetailScreen extends ConsumerWidget {
  final int fundId;
  const ProductDetailScreen({super.key, required this.fundId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fundAsync = ref.watch(productProvider(fundId));

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: fundAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                ),
              ),
              const Spacer(),
              LoadError(
                message: errorText(e),
                onRetry: () => ref.invalidate(productProvider(fundId)),
              ),
              const Spacer(),
            ],
          ),
        ),
        data: (fund) => _Body(fund: fund),
      ),
      bottomNavigationBar: fundAsync.valueOrNull == null
          ? null
          : _BuyBar(fund: fundAsync.valueOrNull!),
    );
  }
}

class _Body extends ConsumerWidget {
  final Fund fund;
  const _Body({required this.fund});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 250,
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          title: Text(fund.code, style: const TextStyle(color: Colors.white)),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(LifBrand.productPhoto(fund.code), fit: BoxFit.cover),
                Container(color: Colors.black.withValues(alpha: 0.45)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fund.categoryLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fund.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: AppTheme.tracking(22),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            Fmt.nav(fund.nav),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              'NAB/unit · ${Fmt.ddmmyyyy(fund.navDate)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: NavChange(pct: fund.navChangePct),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Card(
                  child: Row(
                    children: [
                      _Perf(label: 'YTD', value: fund.performanceYtd),
                      _Perf(label: '1 Tahun', value: fund.performance1y),
                      _Perf(label: '3 Tahun', value: fund.performance3y),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _NavChart(fundId: fund.id),
                const SizedBox(height: 12),
                _Card(
                  child: Column(
                    children: [
                      _InfoRow('Kode Produk', fund.code),
                      _InfoRow('Jenis', fund.typeLabel),
                      _InfoRow('Tingkat Risiko', fund.riskLabel ?? '-'),
                      _InfoRow('Total Dana Kelolaan', Fmt.compactRupiah(fund.totalAum)),
                      _InfoRow('Minimum Pembelian', Fmt.rupiah(fund.minSubscription)),
                      _InfoRow('Biaya Pembelian', '${_n(fund.subscriptionFee)}%'),
                      _InfoRow('Biaya Penjualan', '${_n(fund.redemptionFee)}%'),
                      _InfoRow('Biaya Manajemen', '${_n(fund.managementFee)}% / tahun'),
                      _InfoRow('Manajer Investasi', fund.investmentManager ?? LifBrand.legalName),
                      _InfoRow('Bank Kustodian', fund.custodianBank ?? '-', last: true),
                    ],
                  ),
                ),
                if ((fund.description ?? '').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tujuan Investasi',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          fund.description!,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  '${LifBrand.ojkStatement} ${LifBrand.riskDisclaimer}',
                  style: TextStyle(fontSize: 11, height: 1.5, color: AppColors.textHint),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _n(double? v) =>
      v == null ? '0' : (v == v.roundToDouble() ? v.toInt().toString() : v.toString().replaceAll('.', ','));
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: child,
    );
  }
}

class _Perf extends StatelessWidget {
  final String label;
  final double? value;
  const _Perf({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final v = value;
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            v == null ? '-' : Fmt.pct(v),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: v == null
                  ? AppColors.textHint
                  : v >= 0
                      ? AppColors.navUp
                      : AppColors.navDown,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool last;
  const _InfoRow(this.label, this.value, {this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavChart extends ConsumerWidget {
  final int fundId;
  const _NavChart({required this.fundId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(navHistoryProvider(fundId));
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Grafik NAB 1 Tahun',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const Spacer(),
              if (history.valueOrNull?.performancePct != null)
                NavChange(pct: history.valueOrNull!.performancePct),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 180,
            child: history.when(
              loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
              error: (e, _) => LoadError(
                message: errorText(e),
                onRetry: () => ref.invalidate(navHistoryProvider(fundId)),
              ),
              data: (h) {
                if (h.points.length < 2) {
                  return const Center(
                    child: Text('Belum ada riwayat NAB',
                        style: TextStyle(color: AppColors.textSecondary)),
                  );
                }
                final spots = [
                  for (var i = 0; i < h.points.length; i++) FlSpot(i.toDouble(), h.points[i].nav),
                ];
                final ys = h.points.map((p) => p.nav);
                final minY = ys.reduce((a, b) => a < b ? a : b);
                final maxY = ys.reduce((a, b) => a > b ? a : b);
                final pad = (maxY - minY) * 0.1 + 0.0001;
                return LineChart(
                  LineChartData(
                    minY: minY - pad,
                    maxY: maxY + pad,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => AppColors.navy,
                        getTooltipItems: (items) => items.map((s) {
                          final p = h.points[s.x.toInt()];
                          return LineTooltipItem(
                            '${Fmt.longDate(p.date)}\n${Fmt.nav(p.nav)}',
                            const TextStyle(color: Colors.white, fontSize: 11),
                          );
                        }).toList(),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        curveSmoothness: 0.15,
                        color: AppColors.primary,
                        barWidth: 2,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.primary.withValues(alpha: 0.25),
                              AppColors.primary.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyBar extends ConsumerWidget {
  final Fund fund;
  const _BuyBar({required this.fund});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: ElevatedButton(
          onPressed: () => openBuy(context, ref, fund.id),
          child: const Text('Beli'),
        ),
      ),
    );
  }
}

/// Buka layar beli; member yang belum KYC diarahkan ke pembukaan rekening.
void openBuy(BuildContext context, WidgetRef ref, int fundId) {
  if (!ref.read(authProvider).kycCompleted) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Buka Rekening Dulu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text(
                'Untuk membeli reksa dana, selesaikan pembukaan rekening online (eKYC): '
                'profil risiko, foto e-KTP, verifikasi wajah, dan tanda tangan digital.',
                style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                onPressed: () {
                  Navigator.pop(ctx);
                  context.push(AppRoutes.riskProfile);
                },
                child: const Text('Buka Rekening'),
              ),
            ],
          ),
        ),
      ),
    );
    return;
  }
  context.push(AppRoutes.buy(fundId));
}
