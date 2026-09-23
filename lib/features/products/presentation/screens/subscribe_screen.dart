import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/brand/lif_brand.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/product_api.dart';
import '../../data/product_models.dart';
import '../widgets/fund_widgets.dart';

/// Pembelian reksa dana — POST /transactions/subscribe {fund_id, amount, payment_method}.
/// Metode bayar & nominal cepat disamakan dengan web demo.
class SubscribeScreen extends ConsumerStatefulWidget {
  final int fundId;
  const SubscribeScreen({super.key, required this.fundId});

  @override
  ConsumerState<SubscribeScreen> createState() => _SubscribeScreenState();
}

class _PayMethod {
  final String value;
  final String label;
  final String desc;
  const _PayMethod(this.value, this.label, this.desc);
}

const _methods = [
  _PayMethod('va_bca', 'Virtual Account BCA', 'Transfer via VA BCA'),
  _PayMethod('va_bni', 'Virtual Account BNI', 'Transfer via VA BNI'),
  _PayMethod('va_bri', 'Virtual Account BRI', 'Transfer via VA BRI'),
  _PayMethod('va_mandiri', 'Virtual Account Mandiri', 'Transfer via VA Mandiri'),
  _PayMethod('qris', 'QRIS', 'Scan QR Code via aplikasi dompet digital'),
];

const _quickAmounts = [100000, 500000, 1000000, 5000000];

class _SubscribeScreenState extends ConsumerState<SubscribeScreen> {
  final _amountCtrl = TextEditingController();
  double _amount = 0;
  String _method = 'va_bca';
  bool _agree = false;
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _setAmount(num v) {
    _amount = v.toDouble();
    final text = v > 0 ? Fmt.rupiah(v).replaceAll('Rp', '').trim() : '';
    _amountCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _error = null);
  }

  Future<void> _submit(Fund fund) async {
    if (_amount < fund.minSubscription) {
      setState(() => _error = 'Minimum pembelian adalah ${Fmt.rupiah(fund.minSubscription)}');
      return;
    }
    if (!_agree) {
      setState(() => _error = 'Centang persetujuan prospektus terlebih dahulu.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ref.read(productApiProvider).subscribe(
            fundId: fund.id,
            amount: _amount,
            paymentMethod: _method,
          );
      ref.invalidate(transactionsProvider);
      ref.invalidate(portfolioProvider);
      setState(() => _result = res);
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
    final fundAsync = ref.watch(productProvider(widget.fundId));
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: Text(_result == null ? 'Beli Reksa Dana' : 'Pembelian Dibuat')),
      body: fundAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: LoadError(
            message: errorText(e),
            onRetry: () => ref.invalidate(productProvider(widget.fundId)),
          ),
        ),
        data: (fund) => _result != null ? _success(fund) : _form(fund),
      ),
    );
  }

  Widget _form(Fund fund) {
    final feePct = fund.subscriptionFee ?? 0;
    final fee = _amount * feePct / 100;
    final estUnits = fund.nav > 0 ? _amount / fund.nav : 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        FundListTile(fund: fund),
        const SizedBox(height: 20),
        const Text('Nominal Pembelian', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: _amountCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            prefixText: 'Rp ',
            hintText: '0',
            helperText: 'Minimum ${Fmt.rupiah(fund.minSubscription)}',
          ),
          onChanged: (v) => _setAmount(int.tryParse(v.replaceAll('.', '')) ?? 0),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final q in _quickAmounts)
              ChoiceChip(
                label: Text(Fmt.rupiah(q)),
                selected: _amount == q,
                onSelected: (_) => _setAmount(q),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.simulation,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              _SumRow('NAB/unit (${Fmt.ddmmyyyy(fund.navDate)})', Fmt.nav(fund.nav)),
              _SumRow('Estimasi Unit', '${Fmt.units(estUnits)} unit'),
              _SumRow('Biaya Pembelian (${feePct.toString().replaceAll('.', ',')}%)', Fmt.rupiah(fee)),
              const Divider(height: 16),
              _SumRow('Total Bayar', Fmt.rupiah(_amount + fee), bold: true),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Metode Pembayaran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: _method,
          onChanged: (v) => setState(() => _method = v ?? _method),
          child: Column(
            children: [
              for (final m in _methods)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: _method == m.value ? AppColors.simulation : Colors.white,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: _method == m.value ? AppColors.primary : AppColors.divider,
                      ),
                    ),
                    child: RadioListTile<String>(
                      value: m.value,
                      title: Text(m.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: Text(m.desc, style: const TextStyle(fontSize: 12)),
                      dense: true,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _agree,
          onChanged: (v) => setState(() => _agree = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Saya telah membaca dan memahami prospektus serta risiko investasi reksa dana.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 4),
          Text(_error!, style: const TextStyle(fontSize: 13, color: AppColors.error)),
        ],
        const SizedBox(height: 16),
        PrimaryButton(
          text: 'Beli Sekarang',
          isLoading: _loading,
          onPressed: _amount > 0 ? () => _submit(fund) : null,
        ),
        const SizedBox(height: 16),
        const Text(
          LifBrand.riskDisclaimer,
          style: TextStyle(fontSize: 11, height: 1.5, color: AppColors.textHint),
        ),
      ],
    );
  }

  Widget _success(Fund fund) {
    final r = _result ?? const {};
    final method = _methods.firstWhere((m) => m.value == _method, orElse: () => _methods.first);
    final code = r['order_code'] ?? r['transaction_code'] ?? r['code'];
    final va = r['va_number'] ?? r['payment_code'] ?? r['virtual_account'];
    final deadline = r['expired_at'] ?? r['payment_deadline'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: AppColors.badgeSuccess, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, size: 40, color: AppColors.success),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Order Pembelian Berhasil Dibuat',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        const Text(
          'Selesaikan pembayaran agar unit reksa dana dapat diproses.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: [
              _SumRow('Produk', fund.name),
              if (code != null) _SumRow('Kode Order', '$code'),
              _SumRow('Nominal', Fmt.rupiah(_amount)),
              _SumRow('Metode', method.label),
              if (va != null) _SumRow('Nomor Pembayaran', '$va', bold: true),
              if (deadline != null) _SumRow('Bayar Sebelum', Fmt.anyDate('$deadline')),
            ],
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          text: 'Lihat Transaksi',
          onPressed: () => context.go(AppRoutes.transaction),
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          text: 'Kembali ke Beranda',
          isOutlined: true,
          backgroundColor: AppColors.primary,
          onPressed: () => context.go(AppRoutes.home),
        ),
      ],
    );
  }
}

class _SumRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _SumRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
              style: TextStyle(
                fontSize: bold ? 15 : 13,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: bold ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
