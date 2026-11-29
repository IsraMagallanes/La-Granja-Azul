import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_mark.dart';
import '../controllers/business_providers.dart';
import '../models/business_profile.dart';
import '../widgets/public_page_shell.dart';

/// «Quiénes somos»: página pública con la información comercial configurada.
/// No contiene textos propios sobre el negocio: si el dueño no completó la
/// descripción, historia, misión o visión, esos bloques simplemente no se
/// muestran.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(businessProfileProvider);
    final profile = async.value ?? BusinessProfile.empty;
    final l = context.l10n;
    return PublicPageShell(
      current: AppRoute.about,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandBackdrop(
            showPlate: false,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.publicQuienesSomos,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        key: const ValueKey('about-menu'),
                        icon: const Icon(Icons.menu_book),
                        onPressed: () => context.go(AppRoute.publicMenu.path),
                        label: Text(l.publicCartaDigital),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _content(context, profile, loading: async.isLoading),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(
    BuildContext context,
    BusinessProfile p, {
    required bool loading,
  }) {
    final l = context.l10n;
    final blocks = <(String, String)>[
      if (p.description.isNotEmpty) (l.publicSobreNosotros, p.description),
      if (p.story.isNotEmpty) (l.publicHistoria, p.story),
      if (p.mission.isNotEmpty) (l.publicMision, p.mission),
      if (p.vision.isNotEmpty) (l.publicVision, p.vision),
    ];
    final data = <(IconData, String, String)>[
      if (p.legalName.isNotEmpty)
        (Icons.business, l.receiptRazonSocial, p.legalName),
      if (p.ruc.isNotEmpty) (Icons.badge_outlined, l.receiptRuc, p.ruc),
      if (p.address.isNotEmpty)
        (Icons.place_outlined, l.businessDireccion, p.address),
      if (p.hours.isNotEmpty) (Icons.schedule, l.publicHorarios, p.hours),
    ];
    if (blocks.isEmpty && data.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          loading ? '' : l.publicSinInformacion,
          key: const ValueKey('about-empty'),
          style: TextStyle(color: AppColors.inkMuted),
        ),
      );
    }
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (title, body) in blocks) ...[
          Text(
            title,
            style: text.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.heading,
            ),
          ),
          const SizedBox(height: 8),
          Text(body, style: text.bodyLarge?.copyWith(height: 1.55)),
          const SizedBox(height: 28),
        ],
        if (data.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (icon, label, value) in data)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(icon, color: AppColors.blue, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: AppColors.inkMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                                Text(
                                  value,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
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
