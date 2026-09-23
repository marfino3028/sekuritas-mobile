import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../products/data/product_api.dart';
import '../../../products/presentation/widgets/fund_widgets.dart';

/// Detail artikel — GET /articles/{slug}. Konten HTML ditampilkan sebagai teks.
class ArticleDetailScreen extends ConsumerWidget {
  final String slug;
  const ArticleDetailScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = ref.watch(articleProvider(slug));
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Artikel')),
      body: article.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: LoadError(message: errorText(e), onRetry: () => ref.invalidate(articleProvider(slug))),
        ),
        data: (a) => ListView(
          children: [
            if (a.imageUrl != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: a.imageUrl!,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(color: AppColors.primarySoft),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (a.category ?? 'Artikel').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    a.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      letterSpacing: AppTheme.tracking(22),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    [if (a.author != null) a.author!, Fmt.longDate(a.publishedAt)].join(' · '),
                    style: const TextStyle(fontSize: 12, color: AppColors.textHint),
                  ),
                  const Divider(height: 28),
                  Text(
                    Fmt.stripHtml(a.content ?? a.excerpt),
                    style: const TextStyle(fontSize: 14.5, height: 1.65, color: AppColors.textNav),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
