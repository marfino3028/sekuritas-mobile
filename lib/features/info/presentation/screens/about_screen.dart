import 'package:flutter/material.dart';
import '../../../../core/brand/lif_brand.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Tentang Kami — teks disamakan dengan https://demo.hamztech.my.id/tentang-kami.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            title: const Text('Tentang Kami'),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/banner/about-us.jpg', fit: BoxFit.cover),
                  Container(color: Colors.black.withValues(alpha: 0.5)),
                  const Align(
                    alignment: Alignment(0, 0.6),
                    child: Text(
                      'HAMZTECH REKSA DANA',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            sliver: SliverList.list(
              children: [
                const _Heading('Cara Kerja Platform'),
                const _Body(LifBrand.historyIntro),
                const SizedBox(height: 14),
                for (final m in LifBrand.history) _Milestone(m),
                const SizedBox(height: 20),
                const _Heading('Visi Kami'),
                const _Body(LifBrand.vision),
                const SizedBox(height: 20),
                const _Heading('Misi Kami'),
                for (final m in LifBrand.missions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.check_circle_outline, size: 18, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: _Body(m)),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                const _Heading('Yang Ada di Platform Ini'),
                const _Body(LifBrand.managementIntro),
                const SizedBox(height: 12),
                for (final p in LifBrand.management) _PersonCard(p),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          letterSpacing: AppTheme.tracking(20),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final String text;
  const _Body(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 13.5, height: 1.55, color: AppColors.textSecondary));
  }
}

class _Milestone extends StatelessWidget {
  final LifMilestone m;
  const _Milestone(this.m);

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
              ),
              Expanded(child: Container(width: 2, color: AppColors.primarySoft)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.year,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  Text(m.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  _Body(m.text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final LifPerson p;
  const _PersonCard(this.p);

  @override
  Widget build(BuildContext context) {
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
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primarySoft,
                child: Text(
                  p.name.split(' ').take(2).map((w) => w[0]).join(),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(p.position,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accent)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Body(p.bio),
        ],
      ),
    );
  }
}
