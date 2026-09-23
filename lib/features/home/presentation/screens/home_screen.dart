import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/brand/lif_brand.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../products/data/product_api.dart';
import '../../../products/data/product_models.dart';
import '../../../products/presentation/widgets/fund_widgets.dart';

/// Beranda LiF — mengikuti web demo: NAB "As of", Why Choose Us, kartu foto
/// produk, banner Buka Rekening Online, event & promo, artikel terbaru.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    // Sinkron status KYC dari server (mis. setelah eKYC disetujui admin).
    ref.listen<AsyncValue<Map<String, dynamic>>>(meProvider, (_, next) {
      final user = next.valueOrNull;
      if (user == null || user.isEmpty) return;
      ref.read(authProvider.notifier).syncKyc(user['kyc_status'] == 'approved');
    });

    Future<void> refresh() async {
      ref.invalidate(productsProvider);
      ref.invalidate(portfolioProvider);
      ref.invalidate(articlesProvider);
      ref.invalidate(eventsProvider);
      ref.invalidate(meProvider);
      await ref.read(productsProvider.future).catchError((_) => <Fund>[]);
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: refresh,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _HomeHeader(auth: auth)),
            if (!auth.kycCompleted)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: _CompletionBanner(
                    emailVerified: auth.emailVerified,
                    kycCompleted: auth.kycCompleted,
                    onCompleteData: () => context.push(AppRoutes.riskProfile),
                  ),
                ),
              ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _NavBoard(),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 28, 16, 0),
                child: _WhyChooseUs(),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 28, 16, 0),
                child: _OurProducts(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                child: _OpenAccountBanner(kycCompleted: auth.kycCompleted),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 28),
                child: _EventStrip(),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 28, 16, 32),
                child: _LatestArticles(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Header navy: logo, sapaan, ringkasan portofolio
// ─────────────────────────────────────────────────────────────
class _HomeHeader extends ConsumerWidget {
  final AuthState auth;
  const _HomeHeader({required this.auth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolio = auth.kycCompleted ? ref.watch(portfolioProvider).valueOrNull : null;
    final name = (auth.name?.trim().isNotEmpty ?? false)
        ? auth.name!.trim().split(' ').first
        : 'Investor';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gradientStart, AppColors.gradientMid, AppColors.gradientEnd],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset('assets/images/logo_white.png', height: 40),
                  const Spacer(),
                  _GlassIconButton(
                    icon: Icons.notifications_none_rounded,
                    onTap: () => context.push(AppRoutes.notifications),
                    dot: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Hi, $name',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: AppTheme.tracking(24),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                LifBrand.tagline,
                style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.75)),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => context.go(AppRoutes.portfolio),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.glassWhite,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Portofolio',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Fmt.rupiah(portfolio?.totalValue ?? 0),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: AppTheme.tracking(22),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${portfolio?.holdings.length ?? 0} produk reksa dana',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: NavChange(pct: portfolio?.returnPercent ?? 0, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool dot;
  const _GlassIconButton({required this.icon, required this.onTap, this.dot = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColors.glassWhite,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ),
        ),
        if (dot)
          Positioned(
            top: 8,
            right: 9,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            ),
          ),
      ],
    );
  }
}

class _CompletionBanner extends StatelessWidget {
  final bool emailVerified;
  final bool kycCompleted;
  final VoidCallback onCompleteData;
  const _CompletionBanner({
    required this.emailVerified,
    required this.kycCompleted,
    required this.onCompleteData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selesaikan untuk mulai berinvestasi!',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const _StepItem(label: 'Daftar Akun', done: true),
              _StepConnector(done: emailVerified),
              _StepItem(label: 'Verifikasi Email', done: emailVerified),
              _StepConnector(done: kycCompleted),
              _StepItem(label: 'Buka Rekening (eKYC)', done: kycCompleted),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: onCompleteData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                minimumSize: const Size(double.infinity, 44),
              ),
              child: const Text('Buka Rekening', style: TextStyle(fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String label;
  final bool done;
  const _StepItem({required this.label, required this.done});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: done ? AppColors.primary : AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(
              done ? Icons.check_rounded : Icons.circle_outlined,
              color: done ? Colors.white : AppColors.textHint,
              size: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontSize: 10,
              fontWeight: done ? FontWeight.w600 : FontWeight.w400,
              color: done ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepConnector extends StatelessWidget {
  final bool done;
  const _StepConnector({required this.done});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 2,
      color: done ? AppColors.primary : AppColors.divider,
      margin: const EdgeInsets.only(bottom: 22),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Papan NAB "As of dd/mm/yyyy"
// ─────────────────────────────────────────────────────────────
class _NavBoard extends ConsumerWidget {
  const _NavBoard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);

    return Container(
      decoration: _cardDecoration,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: products.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
        ),
        error: (e, _) => LoadError(
          message: errorText(e),
          onRetry: () => ref.invalidate(productsProvider),
        ),
        data: (funds) {
          final asOf = funds.map((f) => f.navDate).whereType<DateTime>().fold<DateTime?>(
                null,
                (a, b) => a == null || b.isAfter(a) ? b : a,
              );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'NAB Reksa Dana',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    'As of ${Fmt.ddmmyyyy(asOf)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < funds.length; i++) ...[
                if (i > 0) const Divider(),
                InkWell(
                  onTap: () => context.push(AppRoutes.product(funds[i].id)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                funds[i].name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textNav,
                                ),
                              ),
                              Text(
                                funds[i].typeLabel,
                                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Fmt.nav(funds[i].nav),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            NavChange(pct: funds[i].navChangePct, fontSize: 11),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Why Choose Us
// ─────────────────────────────────────────────────────────────
class _WhyChooseUs extends StatelessWidget {
  const _WhyChooseUs();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(eyebrow: LifBrand.whyEyebrow, title: LifBrand.whyTitle),
        const SizedBox(height: 12),
        for (final v in LifBrand.values)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: _cardDecoration,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(v.icon, width: 48, height: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        v.text,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Our Products — kartu foto
// ─────────────────────────────────────────────────────────────
class _OurProducts extends ConsumerWidget {
  const _OurProducts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final funds = ref.watch(productsProvider).valueOrNull ?? const <Fund>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          eyebrow: 'Our Products',
          title: 'Produk Unggulan Kami',
          trailing: TextButton(
            onPressed: () => context.go(AppRoutes.explore),
            child: const Text('Lihat Semua'),
          ),
        ),
        const SizedBox(height: 12),
        for (final f in funds) ...[
          ProductPhotoCard(fund: f, onTap: () => context.push(AppRoutes.product(f.id))),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Banner Buka Rekening Online
// ─────────────────────────────────────────────────────────────
class _OpenAccountBanner extends StatelessWidget {
  final bool kycCompleted;
  const _OpenAccountBanner({required this.kycCompleted});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/banner/calculator.jpg', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: AppColors.navy.withValues(alpha: 0.82)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PEMBUKAAN REKENING ONLINE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Buka Rekening Online\nCukup 10 Menit, Tanpa Tatap Muka',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.3,
                    letterSpacing: AppTheme.tracking(18),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Data e-KTP terbaca otomatis, wajah Anda dicocokkan dengan foto KTP, dan '
                  'dokumen ditandatangani secara digital.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: kycCompleted
                        ? () => context.go(AppRoutes.explore)
                        : () => context.push(AppRoutes.riskProfile),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: Text(
                      kycCompleted ? 'Mulai Investasi' : 'Buka Rekening',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Event & Promo
// ─────────────────────────────────────────────────────────────
class _EventStrip extends ConsumerWidget {
  const _EventStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider).valueOrNull ?? const <LifEvent>[];
    if (events.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SectionTitle(eyebrow: 'Event & Promo', title: 'Promo & Kegiatan LiF'),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final e = events[i];
              return GestureDetector(
                onTap: () => context.push(AppRoutes.event(e.code)),
                child: Container(
                  width: 250,
                  padding: const EdgeInsets.all(14),
                  decoration: _cardDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: e.isOngoing ? AppColors.badgeSuccess : AppColors.badgeInfo,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              e.isOngoing ? 'Berlangsung' : (e.typeLabel ?? 'Event'),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: e.isOngoing
                                    ? AppColors.badgeSuccessText
                                    : AppColors.badgeInfoText,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            e.code,
                            style: const TextStyle(fontSize: 10, color: AppColors.textHint),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        e.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.event_outlined, size: 14, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              e.startAt ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.place_outlined, size: 14, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              e.location ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Artikel terbaru
// ─────────────────────────────────────────────────────────────
class _LatestArticles extends ConsumerWidget {
  const _LatestArticles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(articlesProvider).valueOrNull ?? const <Article>[];
    if (articles.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(eyebrow: 'Blog', title: 'Artikel Investasi'),
        const SizedBox(height: 12),
        for (final a in articles.take(5))
          GestureDetector(
            onTap: () => context.push(AppRoutes.article(a.slug)),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: _cardDecoration,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 88,
                      height: 72,
                      child: a.imageUrl == null
                          ? Container(color: AppColors.primarySoft)
                          : CachedNetworkImage(
                              imageUrl: a.imageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(color: AppColors.surfaceVariant),
                              errorWidget: (_, __, ___) =>
                                  Container(color: AppColors.primarySoft),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (a.category ?? 'Artikel').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          a.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Fmt.longDate(a.publishedAt),
                          style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

final _cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(8),
  border: Border.all(color: AppColors.divider),
  boxShadow: const [
    BoxShadow(color: AppColors.cardShadow, blurRadius: 10, offset: Offset(0, 3)),
  ],
);
