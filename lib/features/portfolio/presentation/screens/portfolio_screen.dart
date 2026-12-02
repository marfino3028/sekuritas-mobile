import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../products/data/product_api.dart';
import '../../../products/data/product_models.dart';
import '../../../products/presentation/screens/product_detail_screen.dart';
import '../../../products/presentation/widgets/fund_widgets.dart';

/// Warna komposisi — sama dengan web demo merek.
const _palette = [
  Color(0xFF1D5191),
  Color(0xFFE8762E),
  Color(0xFF4A73A7),
  Color(0xFFEC9157),
  Color(0xFF7796BD),
  Color(0xFFFCCD69),
];

/// Portofolio member — GET /portfolio; jual via POST /transactions/redeem.
class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kyc = ref.watch(authProvider).kycCompleted;
    final portfolio = kyc ? ref.watch(portfolioProvider) : null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            backgroundColor: AppColors.navy,
            automaticallyImplyLeading: false,
            pinned: true,
            title: const Text(
              'Portofolio',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            actions: [
              IconButton(
                tooltip: 'Beli Reksa Dana',
                icon: const Icon(Icons.add_shopping_cart, color: Colors.white, size: 22),
                onPressed: () => context.go(AppRoutes.explore),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Portofolio'),
                Tab(text: 'Komposisi'),
                Tab(text: 'Kinerja'),
              ],
              indicatorColor: AppColors.accent,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
            ),
          ),
        ],
        body: !kyc
            ? const _NeedKyc()
            : portfolio!.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: LoadError(
                    message: errorText(e),
                    onRetry: () => ref.invalidate(portfolioProvider),
                  ),
                ),
                data: (p) => TabBarView(
                  controller: _tabController,
                  children: [
                    _PortfolioTab(summary: p),
                    _KomposisiTab(summary: p),
                    _KinerjaTab(summary: p),
                  ],
                ),
              ),
      ),
    );
  }
}

class _NeedKyc extends StatelessWidget {
  const _NeedKyc();

  @override
  Widget build(BuildContext context) {
    return _Empty(
      icon: Icons.verified_user_outlined,
      title: 'Rekening Belum Aktif',
      text: 'Selesaikan pembukaan rekening online (eKYC) untuk mulai berinvestasi di HamzTech Reksa Dana.',
      action: 'Buka Rekening',
      onAction: () => context.push(AppRoutes.riskProfile),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const _Empty({required this.icon, required this.title, required this.text, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: Icon(icon, size: 34, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
            if (action != null) ...[
              const SizedBox(height: 20),
              PrimaryButton(text: action!, width: 200, height: 46, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

class _PortfolioTab extends ConsumerWidget {
  final PortfolioSummary summary;
  const _PortfolioTab({required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(portfolioProvider);
        await ref.read(portfolioProvider.future).catchError((_) => const PortfolioSummary([]));
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.gradientStart, AppColors.gradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Nilai Portofolio', style: TextStyle(fontSize: 13, color: Colors.white70)),
                const SizedBox(height: 4),
                Text(
                  Fmt.rupiah(summary.totalValue),
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Stat('Modal', Fmt.rupiah(summary.totalInvested)),
                    _Stat('Untung/Rugi', Fmt.rupiah(summary.totalReturn)),
                    _Stat('Return', Fmt.pct(summary.returnPercent)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Daftar Portofolio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (summary.holdings.isEmpty)
            _Empty(
              icon: Icons.pie_chart_outline_rounded,
              title: 'Portofolio Kosong',
              text: 'Mulai berinvestasi sekarang untuk melihat portofolio Anda di sini.',
              action: 'Mulai Investasi',
              onAction: () => context.go(AppRoutes.explore),
            )
          else
            for (final h in summary.holdings) _HoldingCard(h: h),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.6))),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _HoldingCard extends ConsumerWidget {
  final Holding h;
  const _HoldingCard({required this.h});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final up = h.returnAmount >= 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (h.fundType != null)
                  Text(h.fundType!,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent)),
                Text(h.fundName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _Kv('Nilai Saat Ini', Fmt.rupiah(h.currentValue)),
                    _Kv('Unit', Fmt.units(h.units)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _Kv(
                      'Untung/Rugi',
                      '${Fmt.rupiah(h.returnAmount)} (${Fmt.pct(h.returnPercent)})',
                      color: up ? AppColors.navUp : AppColors.navDown,
                    ),
                    _Kv('NAB/unit', Fmt.nav(h.nav)),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          IntrinsicHeight(
            child: Row(
              children: [
                _Action('Detail', AppColors.textSecondary,
                    () => context.push(AppRoutes.product(h.fundId))),
                const VerticalDivider(width: 1),
                _Action('Jual', AppColors.error, () => _showRedeem(context, h)),
                const VerticalDivider(width: 1),
                _Action('Beli Lagi', AppColors.primary, () => openBuy(context, ref, h.fundId)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Kv extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _Kv(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
          Text(value,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color ?? AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Action(this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ),
      ),
    );
  }
}

void _showRedeem(BuildContext context, Holding h) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _RedeemSheet(h: h),
  );
}

class _RedeemSheet extends ConsumerStatefulWidget {
  final Holding h;
  const _RedeemSheet({required this.h});

  @override
  ConsumerState<_RedeemSheet> createState() => _RedeemSheetState();
}

class _RedeemSheetState extends ConsumerState<_RedeemSheet> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _error;

  double get _units => double.tryParse(_ctrl.text.replaceAll(',', '.')) ?? 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final h = widget.h;
    if (_units <= 0 || _units > h.units) {
      setState(() => _error = 'Jumlah unit harus antara 0 dan ${Fmt.units(h.units)}.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(productApiProvider).redeem(fundId: h.fundId, units: _units);
      ref.invalidate(portfolioProvider);
      ref.invalidate(transactionsProvider);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order penjualan berhasil dibuat. Pantau di menu Transaksi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Terjadi kesalahan. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.h;
    final est = _units * h.nav;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Jual Reksa Dana', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(h.fundName, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: 'Jumlah Unit',
              helperText: 'Unit dimiliki: ${Fmt.units(h.units)}',
              suffixIcon: TextButton(
                onPressed: () => setState(() => _ctrl.text = h.units.toStringAsFixed(4)),
                child: const Text('Semua'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Estimasi dana: ${Fmt.rupiah(est)} (NAB ${Fmt.nav(h.nav)})',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(fontSize: 13, color: AppColors.error)),
          ],
          const SizedBox(height: 20),
          PrimaryButton(text: 'Jual Sekarang', isLoading: _loading, onPressed: _submit),
        ],
      ),
    );
  }
}

class _KomposisiTab extends StatelessWidget {
  final PortfolioSummary summary;
  const _KomposisiTab({required this.summary});

  @override
  Widget build(BuildContext context) {
    if (summary.holdings.isEmpty || summary.totalValue <= 0) {
      return const _Empty(
        icon: Icons.donut_large_outlined,
        title: 'Belum ada data komposisi',
        text: 'Komposisi muncul setelah Anda memiliki produk reksa dana.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 14,
            child: Row(
              children: [
                for (var i = 0; i < summary.holdings.length; i++)
                  Expanded(
                    flex: (summary.holdings[i].currentValue / summary.totalValue * 1000).round().clamp(1, 1000),
                    child: Container(color: _palette[i % _palette.length]),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < summary.holdings.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _palette[i % _palette.length],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(summary.holdings[i].fundName, style: const TextStyle(fontSize: 13))),
                Text(
                  '${(summary.holdings[i].currentValue / summary.totalValue * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _KinerjaTab extends StatelessWidget {
  final PortfolioSummary summary;
  const _KinerjaTab({required this.summary});

  @override
  Widget build(BuildContext context) {
    if (summary.holdings.isEmpty) {
      return const _Empty(
        icon: Icons.insights_outlined,
        title: 'Belum ada data kinerja',
        text: 'Kinerja muncul setelah Anda memiliki produk reksa dana.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final h in summary.holdings)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.fundName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      Text('Modal ${Fmt.rupiah(h.invested)}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                NavChange(pct: h.returnPercent, fontSize: 14),
              ],
            ),
          ),
      ],
    );
  }
}
