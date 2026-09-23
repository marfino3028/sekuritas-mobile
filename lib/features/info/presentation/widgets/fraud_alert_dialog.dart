import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/brand/lif_brand.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Dialog "🚨 PERHATIAN — WASPADA PENIPUAN ..." — tampil sekali setelah install
/// sampai "Saya Mengerti" ditekan (flag [fraudAckKey] di shared_preferences).
/// [force] = tampilkan lagi walau sudah pernah di-ack (dari menu Profil).
Future<void> showFraudAlertOnce(BuildContext context, {bool force = false}) async {
  final prefs = await SharedPreferences.getInstance();
  if (!force && (prefs.getBool(fraudAckKey) ?? false)) return;
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🚨 PERHATIAN',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.error),
                ),
                const SizedBox(height: 6),
                const Text(
                  LifBrand.fraudTitle,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.35),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < LifBrand.fraudPoints.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 20,
                          child: Text('${i + 1}.',
                              style: const TextStyle(fontSize: 13, color: AppColors.textNav)),
                        ),
                        Expanded(
                          child: Text(
                            LifBrand.fraudPoints[i],
                            style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textNav),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Kontak Resmi ${LifBrand.legalName}:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  '${LifBrand.phone} · ${LifBrand.email} · ${LifBrand.emailMarketing}',
                  style: TextStyle(fontSize: 13, color: AppColors.textNav),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    await prefs.setBool(fraudAckKey, true);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Saya Mengerti'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
