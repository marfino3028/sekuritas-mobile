import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../products/data/product_api.dart';
import '../../../products/presentation/widgets/fund_widgets.dart';

/// Detail event/promo — GET /events/{code} (mis. HTM-NASABAH-BARU).
class EventDetailScreen extends ConsumerWidget {
  final String code;
  const EventDetailScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventProvider(code));
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Event & Promo')),
      body: event.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: LoadError(message: errorText(e), onRetry: () => ref.invalidate(eventProvider(code))),
        ),
        data: (e) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.gradientStart, AppColors.gradientEnd],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.code,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    e.name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.3,
                      letterSpacing: AppTheme.tracking(20),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      e.isOngoing ? 'Sedang Berlangsung' : (e.typeLabel ?? 'Event'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Box(children: [
              _Line(Icons.event_outlined, 'Mulai', e.startAt ?? '-'),
              _Line(Icons.event_available_outlined, 'Selesai', e.endAt ?? '-'),
              _Line(Icons.place_outlined, 'Lokasi', e.location ?? '-'),
              if (e.rewardSlotsRemaining != null)
                _Line(Icons.card_giftcard_outlined, 'Sisa kuota hadiah', '${e.rewardSlotsRemaining}'),
            ]),
            if ((e.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              _Box(children: [
                const Text('Deskripsi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(e.description!,
                    style: const TextStyle(fontSize: 13.5, height: 1.55, color: AppColors.textNav)),
              ]),
            ],
            if ((e.rewardDescription ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              _Box(children: [
                const Text('Ketentuan Hadiah', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(e.rewardDescription!,
                    style: const TextStyle(fontSize: 13.5, height: 1.55, color: AppColors.textNav)),
              ]),
            ],
            const SizedBox(height: 16),
            const Text(
              'Sebutkan kode event di atas saat melakukan pembelian atau menghubungi tim kami.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final List<Widget> children;
  const _Box({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Line(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
