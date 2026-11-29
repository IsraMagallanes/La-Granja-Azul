import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/money.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import 'public_footer.dart';

/// Estructura común de la web pública (`/carta` y `/quienes-somos`):
/// encabezado, contenido y pie de página, uno debajo del otro.
///
/// - El conjunto mide como mínimo la altura de la ventana: con poco contenido el
///   pie queda al fondo de la pantalla; con mucho, aparece después del contenido
///   con el desplazamiento normal. No hay `fixed` ni superposición.
/// - Muestra los precios SIEMPRE en soles: dentro de la web pública se ignora
///   la moneda de visualización elegida en Configuración (no se convierte nada
///   ni se toca lo guardado).
class PublicPageShell extends StatelessWidget {
  const PublicPageShell({
    super.key,
    required this.child,
    required this.current,
  });

  /// Contenido principal (`main`).
  final Widget child;

  /// Ruta mostrada, para marcarla en la navegación.
  final AppRoute current;

  @override
  Widget build(BuildContext context) {
    final localeTag = MoneyScope.of(context).localeTag;
    return MoneyScope(
      formatter: MoneyFormatter(localeTag: localeTag),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PublicHeader(current: current),
                      child,
                    ],
                  ),
                  const PublicFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Encabezado de ancho completo: logotipo y navegación.
class PublicHeader extends StatelessWidget {
  const PublicHeader({super.key, required this.current});
  final AppRoute current;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget link(Key key, String label, AppRoute route) {
      final active = route == current;
      return TextButton(
        key: key,
        onPressed: active ? null : () => context.go(route.path),
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          disabledForegroundColor: AppColors.accentYellow,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      );
    }

    return Material(
      color: AppColors.navy,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 4,
                children: [
                  InkWell(
                    key: const ValueKey('header-home'),
                    onTap: () => context.go(AppRoute.publicMenu.path),
                    child: const BusinessLogo(height: 40, fallbackSize: 20),
                  ),
                  Wrap(
                    children: [
                      link(
                        const ValueKey('header-menu'),
                        l.publicCartaDigital,
                        AppRoute.publicMenu,
                      ),
                      link(
                        const ValueKey('header-about'),
                        l.publicQuienesSomos,
                        AppRoute.about,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
