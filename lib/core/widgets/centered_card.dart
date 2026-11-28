import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'brand_mark.dart';
import 'motion.dart';

/// Marco de las pantallas de acceso (inicio de sesión, recuperación…).
///
/// - **Ancho (≥ 900 dp):** composición dividida. A la izquierda, el panel de
///   marca en azul marino con el logotipo, el mensaje y el plato como
///   protagonista; a la derecha, el formulario sobre una superficie clara.
/// - **Estrecho:** encabezado azul marino con el logotipo y el plato, y la
///   tarjeta del formulario solapándolo, con desplazamiento vertical.
class CenteredCard extends StatelessWidget {
  const CenteredCard({super.key, required this.child, this.maxWidth = 420});

  final Widget child;
  final double maxWidth;

  static const double splitBreakpoint = 900;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) =>
        c.maxWidth >= splitBreakpoint ? _split(c) : _stacked(),
  );

  Widget _split(BoxConstraints c) => Row(
    children: [
      const Expanded(flex: 11, child: _HeroPanel()),
      Expanded(
        flex: 9,
        child: ColoredBox(
          color: AppColors.blueMist,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth + 40),
                    child: Reveal(child: _FormCard(child: child)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _stacked() => Stack(
    children: [
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.navyDeep, AppColors.navy],
            ),
          ),
        ),
      ),
      const Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: BrandBackdrop(
          height: 290,
          child: Padding(
            padding: EdgeInsets.fromLTRB(28, 32, 28, 0),
            child: Align(
              alignment: Alignment.topLeft,
              child: BrandWordmark(size: 30),
            ),
          ),
        ),
      ),
      Positioned.fill(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 190, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth + 40),
              child: Reveal(child: _FormCard(child: child)),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Tarjeta blanca del formulario: radio amplio y sombra suave azulada.
class _FormCard extends StatelessWidget {
  const _FormCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width < 400 ? 22 : 34,
      vertical: 34,
    ),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: AppColors.line),
      boxShadow: [
        BoxShadow(
          color: AppColors.navy.withValues(alpha: .14),
          blurRadius: 40,
          offset: const Offset(0, 18),
        ),
      ],
    ),
    child: child,
  );
}

/// Panel de marca de la pantalla ancha.
class _HeroPanel extends StatelessWidget {
  const _HeroPanel();

  static const _chips = [
    ('Mesas', Icons.table_restaurant_outlined),
    ('Pedidos', Icons.receipt_long_outlined),
    ('Cocina', Icons.soup_kitchen_outlined),
    ('Caja', Icons.point_of_sale),
    ('Inventario', Icons.inventory_2_outlined),
  ];

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.navyDeep, AppColors.navy, AppColors.blueDark],
      ),
    ),
    child: LayoutBuilder(
      builder: (context, c) {
        final plate = (c.maxWidth * 1.02).clamp(0.0, c.maxHeight * 1.25);
        return ClipRect(
          child: Stack(
            children: [
              // Anillos decorativos.
              Positioned(
                right: -c.maxWidth * .28,
                top: -c.maxWidth * .22,
                child: _Ring(size: c.maxWidth * .9, alpha: .07),
              ),
              Positioned(
                left: -c.maxWidth * .2,
                bottom: -c.maxWidth * .3,
                child: _Ring(size: c.maxWidth * .8, alpha: .05),
              ),
              // Resplandor azul detrás del plato.
              Positioned(
                left: c.maxWidth * .02,
                bottom: -plate * .18,
                width: plate * 1.05,
                height: plate * 1.05,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0xCC2F78F0), Color(0x002F78F0)],
                    ),
                  ),
                ),
              ),
              // El plato, protagonista, asomando desde abajo.
              Positioned(
                left: c.maxWidth * .04,
                bottom: -plate * .06,
                width: plate,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 1000),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, child) => Opacity(
                    opacity: v,
                    child: Transform.translate(
                      offset: Offset(0, 60 * (1 - v)),
                      child: child,
                    ),
                  ),
                  child: Image.asset(
                    'assets/images/plato.png',
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              // Degradado inferior para asentar el plato.
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00061B45), Color(0x66061B45)],
                      stops: [.7, 1],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  c.maxWidth * .08,
                  c.maxHeight < 720 ? 32 : 52,
                  c.maxWidth * .08,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandWordmark(size: 34),
                    SizedBox(height: c.maxHeight < 720 ? 22 : 40),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Text(
                        'Todo el restaurante,\nen un solo lugar.',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Mesas, pedidos, cocina, caja e inventario con '
                      'el equipo de La Granja Azul.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.white.withValues(alpha: .78),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (label, icon) in _chips)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: .1),
                              border: Border.all(
                                color: AppColors.white.withValues(alpha: .18),
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(icon, size: 15, color: AppColors.white),
                                const SizedBox(width: 6),
                                Text(
                                  label,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.alpha});
  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: AppColors.white.withValues(alpha: alpha),
        width: size * .09,
      ),
    ),
  );
}
