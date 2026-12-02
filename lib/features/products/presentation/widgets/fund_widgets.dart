import 'package:flutter/material.dart';
import '../../../../core/brand/lif_brand.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/product_models.dart';

/// Perubahan NAB harian: ▲ hijau / ▼ merah.
class NavChange extends StatelessWidget {
  final double? pct;
  final double fontSize;
  final Color? neutralColor;
  const NavChange({super.key, required this.pct, this.fontSize = 12, this.neutralColor});

  @override
  Widget build(BuildContext context) {
    final v = pct ?? 0;
    final color = v > 0
        ? AppColors.navUp
        : v < 0
            ? AppColors.navDown
            : (neutralColor ?? AppColors.textSecondary);
    final arrow = v > 0 ? '▲' : v < 0 ? '▼' : '•';
    return Text(
      '$arrow ${Fmt.pct(v)}',
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: color),
    );
  }
}

/// Eyebrow oranye + judul seksi, gaya web merek ("Why Choose Us" / "Layanan ...").
class SectionTitle extends StatelessWidget {
  final String? eyebrow;
  final String title;
  final Widget? trailing;
  const SectionTitle({super.key, this.eyebrow, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: AppTheme.tracking(12) * 4,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: AppTheme.tracking(18),
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Kartu foto produk: foto + overlay hitam 30%, label kategori oranye,
/// nama UPPERCASE putih, NAB/unit.
class ProductPhotoCard extends StatelessWidget {
  final Fund fund;
  final VoidCallback? onTap;
  final double height;
  const ProductPhotoCard({super.key, required this.fund, this.onTap, this.height = 170});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(LifBrand.productPhoto(fund.code), fit: BoxFit.cover),
              Container(color: Colors.black.withValues(alpha: 0.30)),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x99000000)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      fund.categoryLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fund.name.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: AppTheme.tracking(16),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'NAB/unit ${Fmt.nav(fund.nav)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const Spacer(),
                        _ChangePill(pct: fund.navChangePct),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangePill extends StatelessWidget {
  final double? pct;
  const _ChangePill({required this.pct});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: NavChange(pct: pct, fontSize: 11),
    );
  }
}

/// Baris produk ringkas (dipakai di list Explore).
class FundListTile extends StatelessWidget {
  final Fund fund;
  final VoidCallback? onTap;
  final VoidCallback? onBuy;
  const FundListTile({super.key, required this.fund, this.onTap, this.onBuy});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.divider),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                LifBrand.productPhoto(fund.code),
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fund.categoryLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    fund.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        Fmt.nav(fund.nav),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      NavChange(pct: fund.navChangePct, fontSize: 11),
                    ],
                  ),
                  if (fund.performance1y != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '1 Tahun ${Fmt.pct(fund.performance1y)} · ${fund.riskLabel ?? '-'}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            if (onBuy != null) ...[
              const SizedBox(width: 8),
              SizedBox(
                height: 34,
                child: ElevatedButton(
                  onPressed: onBuy,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(64, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Beli'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// State error sederhana dengan tombol coba lagi.
class LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const LoadError({super.key, this.message = 'Gagal memuat data.', required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}

String errorText(Object e) {
  final s = e.toString();
  final m = RegExp(r'ApiException\(\d*\): (.*)').firstMatch(s);
  return m?.group(1) ?? 'Gagal memuat data. Periksa koneksi internet Anda.';
}
