import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_mark.dart';
import '../controllers/business_providers.dart';
import '../models/business_profile.dart';

/// Abre un enlace externo (WhatsApp, redes, teléfono, correo). Sustituible en
/// pruebas.
final linkOpenerProvider = Provider<Future<void> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Logotipo configurado dentro de una pastilla blanca (legible sobre azul), o
/// el logotipo tipográfico fijo de La Granja Azul si aún no hay uno.
class BusinessLogo extends ConsumerWidget {
  const BusinessLogo({super.key, this.height = 56, this.fallbackSize = 20});
  final double height;
  final double fallbackSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Uint8List? logo = ref.watch(businessLogoProvider).value;
    if (logo == null) return BrandWordmark(size: fallbackSize);
    return Semantics(
      label: 'La Granja Azul',
      image: true,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Image.memory(
          logo,
          key: const ValueKey('public-logo'),
          height: height,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => SizedBox(height: height),
        ),
      ),
    );
  }
}

/// Pie de página público. Todo sale de la información comercial configurada:
/// lo que el dueño no completó no se muestra (ni títulos vacíos ni textos de
/// relleno).
class PublicFooter extends ConsumerWidget {
  const PublicFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile =
        ref.watch(businessProfileProvider).value ?? BusinessProfile.empty;
    final open = ref.watch(linkOpenerProvider);
    final l = context.l10n;
    final muted = Colors.white.withValues(alpha: .78);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.accentYellow,
          fontWeight: FontWeight.w800,
          letterSpacing: .4,
        ),
      ),
    );
    Widget line(IconData icon, String text, {Uri? link, Key? key}) {
      final content = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.accentYellow),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: muted, height: 1.35)),
          ),
        ],
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: link == null
            ? content
            : InkWell(key: key, onTap: () => open(link), child: content),
      );
    }

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BusinessLogo(),
        if (profile.description.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            profile.description,
            style: TextStyle(color: muted, height: 1.45),
          ),
        ],
        if (profile.legalName.isNotEmpty || profile.ruc.isNotEmpty) ...[
          const SizedBox(height: 14),
          if (profile.legalName.isNotEmpty)
            Text(
              profile.legalName,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (profile.ruc.isNotEmpty)
            Text(l.publicRucLinea(profile.ruc), style: TextStyle(color: muted)),
        ],
      ],
    );

    final contact = <Widget>[
      if (profile.address.isNotEmpty)
        line(Icons.place_outlined, profile.address),
      if (profile.phone.isNotEmpty)
        line(
          Icons.phone_outlined,
          profile.phone,
          link: profile.phoneUri,
          key: const ValueKey('footer-phone'),
        ),
      if (profile.whatsapp.isNotEmpty)
        line(
          Icons.chat_outlined,
          l.publicEscribenosWhatsapp,
          link: profile.whatsappUri,
          key: const ValueKey('footer-whatsapp'),
        ),
      if (profile.email.isNotEmpty)
        line(
          Icons.mail_outline,
          profile.email,
          link: profile.emailUri,
          key: const ValueKey('footer-email'),
        ),
    ];
    final hours = profile.hours.isEmpty
        ? null
        : line(Icons.schedule, profile.hours);
    final social = profile.social.entries
        .where((e) => e.value.isNotEmpty)
        .toList();

    final contactColumn = contact.isEmpty && hours == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (contact.isNotEmpty) ...[
                heading(l.publicContacto),
                ...contact,
              ],
              if (hours != null) ...[
                if (contact.isNotEmpty) const SizedBox(height: 8),
                heading(l.publicHorarios),
                hours,
              ],
            ],
          );

    final linksColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading(l.publicExplora),
        for (final (key, label, route) in [
          (
            const ValueKey('footer-about'),
            l.publicQuienesSomos,
            AppRoute.about,
          ),
          (
            const ValueKey('footer-menu'),
            l.publicCartaDigital,
            AppRoute.publicMenu,
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              key: key,
              onTap: () => context.go(route.path),
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.white,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.accentYellow,
                ),
              ),
            ),
          ),
        if (social.isNotEmpty) ...[
          const SizedBox(height: 8),
          heading(l.publicSiguenos),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in social)
                ActionChip(
                  key: ValueKey('footer-social-${e.key.field}'),
                  label: Text(e.key.label),
                  onPressed: () => open(Uri.parse(e.value)),
                ),
            ],
          ),
        ],
      ],
    );

    return Container(
      width: double.infinity,
      color: AppColors.navy,
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: LayoutBuilder(
                builder: (context, c) {
                  final columns = [brand, ?contactColumn, linksColumn];
                  if (c.maxWidth >= 840) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, w) in columns.indexed) ...[
                          if (i > 0) const SizedBox(width: 32),
                          Expanded(flex: i == 0 ? 4 : 3, child: w),
                        ],
                      ],
                    );
                  }
                  if (c.maxWidth >= 560) {
                    return Wrap(
                      spacing: 32,
                      runSpacing: 24,
                      children: [
                        for (final w in columns)
                          SizedBox(width: (c.maxWidth - 32) / 2, child: w),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, w) in columns.indexed) ...[
                        if (i > 0) const SizedBox(height: 24),
                        w,
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
