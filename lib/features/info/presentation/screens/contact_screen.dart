import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/brand/lif_brand.dart';
import '../../../../core/constants/app_colors.dart';

/// Hubungi Kami — alamat, telepon & email (tap → url_launcher), jam kerja, sosial.
class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  static Future<void> open(BuildContext context, String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat membuka $url'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 180,
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            title: const Text('Hubungi Kami'),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/banner/contact-us.jpg', fit: BoxFit.cover),
                  Container(color: Colors.black.withValues(alpha: 0.5)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            sliver: SliverList.list(
              children: [
                const Text(
                  LifBrand.legalName,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
                const SizedBox(height: 12),
                _Tile(
                  icon: Icons.location_on_outlined,
                  title: 'Alamat',
                  value: LifBrand.address,
                  onTap: () => open(
                    context,
                    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(LifBrand.address)}',
                  ),
                ),
                _Tile(
                  icon: Icons.phone_outlined,
                  title: 'Telepon',
                  value: LifBrand.phone,
                  onTap: () => open(context, LifBrand.phoneTel),
                ),
                _Tile(
                  icon: Icons.mail_outline,
                  title: 'Email',
                  value: LifBrand.email,
                  onTap: () => open(context, 'mailto:${LifBrand.email}'),
                ),
                _Tile(
                  icon: Icons.campaign_outlined,
                  title: 'Email Marketing',
                  value: LifBrand.emailMarketing,
                  onTap: () => open(context, 'mailto:${LifBrand.emailMarketing}'),
                ),
                const _Tile(
                  icon: Icons.schedule_outlined,
                  title: 'Jam Kerja',
                  value: LifBrand.hours,
                ),
                const SizedBox(height: 16),
                const Text('Media Sosial',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _Social('Instagram', Icons.camera_alt_outlined,
                        () => open(context, LifBrand.instagram)),
                    const SizedBox(width: 8),
                    _Social('LinkedIn', Icons.work_outline, () => open(context, LifBrand.linkedin)),
                    const SizedBox(width: 8),
                    _Social('YouTube', Icons.play_circle_outline,
                        () => open(context, LifBrand.youtube)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  LifBrand.ojkStatement,
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;
  const _Tile({required this.icon, required this.title, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.divider),
        ),
        child: ListTile(
          onTap: onTap,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          title: Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          subtitle: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: onTap != null ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
          trailing: onTap != null
              ? const Icon(Icons.open_in_new, size: 16, color: AppColors.textHint)
              : null,
        ),
      ),
    );
  }
}

class _Social extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _Social(this.label, this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
    );
  }
}
