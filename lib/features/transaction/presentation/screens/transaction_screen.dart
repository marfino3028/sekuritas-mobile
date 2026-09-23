import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../products/data/product_api.dart';
import '../../../products/data/product_models.dart';
import '../../../products/presentation/widgets/fund_widgets.dart';

/// Transaksi member — GET /transactions. Tab Order (berjalan) & Riwayat (selesai/gagal).
class TransactionScreen extends ConsumerStatefulWidget {
  const TransactionScreen({super.key});

  @override
  ConsumerState<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends ConsumerState<TransactionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedFilter = 0;

  static const _filters = ['Semua', 'Beli', 'Jual', 'Switching'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _matchFilter(LifTransaction t) => switch (_selectedFilter) {
        1 => !t.isRedeem && t.type != 'switching',
        2 => t.isRedeem,
        3 => t.type == 'switching',
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final kyc = ref.watch(authProvider).kycCompleted;
    final txs = kyc ? ref.watch(transactionsProvider) : const AsyncValue<List<LifTransaction>>.data([]);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            backgroundColor: AppColors.navy,
            automaticallyImplyLeading: false,
            pinned: true,
            title: const Text(
              'Transaksi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [Tab(text: 'Order'), Tab(text: 'Riwayat')],
              indicatorColor: AppColors.accent,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
            ),
          ),
        ],
        body: txs.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: LoadError(message: errorText(e), onRetry: () => ref.invalidate(transactionsProvider)),
          ),
          data: (all) {
            final list = all.where(_matchFilter).toList();
            return TabBarView(
              controller: _tabController,
              children: [
                _list(list.where((t) => !t.isFinished).toList()),
                _list(list.where((t) => t.isFinished).toList()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(List<LifTransaction> items) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(transactionsProvider);
        await ref.read(transactionsProvider.future).catchError((_) => <LifTransaction>[]);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final selected = i == _selectedFilter;
                return ChoiceChip(
                  label: Text(_filters[i]),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textNav,
                  ),
                  onSelected: (_) => setState(() => _selectedFilter = i),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Column(
                children: [
                  Icon(Icons.receipt_long_outlined, size: 56, color: AppColors.textHint),
                  SizedBox(height: 12),
                  Text('Tidak Ada Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  SizedBox(height: 6),
                  Text(
                    'Transaksi Anda akan muncul di sini\nsetelah melakukan pembelian',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
          else
            for (final t in items) _TxCard(t: t),
        ],
      ),
    );
  }
}

class _TxCard extends StatelessWidget {
  final LifTransaction t;
  const _TxCard({required this.t});

  (Color, Color) get _statusColors => switch (t.status) {
        'settled' || 'completed' => (AppColors.badgeSuccess, AppColors.badgeSuccessText),
        'failed' || 'cancelled' || 'rejected' => (AppColors.badgeError, AppColors.badgeErrorText),
        'pending' || 'waiting_payment' => (AppColors.badgeWarning, AppColors.badgeWarningText),
        _ => (AppColors.badgeInfo, AppColors.badgeInfoText),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _statusColors;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                t.typeLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: t.isRedeem ? AppColors.error : AppColors.primary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
                child: Text(t.statusLabel,
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: fg)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(t.fundName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  Fmt.rupiah(t.amount),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ),
              if (t.units != null)
                Text('${Fmt.units(t.units)} unit',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [if (t.orderCode != null) t.orderCode!, Fmt.anyDate(t.date)].join(' · '),
            style: const TextStyle(fontSize: 11, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}
