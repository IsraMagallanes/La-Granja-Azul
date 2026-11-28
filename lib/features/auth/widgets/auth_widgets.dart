import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/motion.dart';
import '../controllers/auth_controller.dart';

/// Etiqueta de un campo de acceso, separada del campo por un espacio fijo.
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      label,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: AppColors.heading, fontWeight: FontWeight.w700),
    ),
  );
}

/// Muestra el error actual del [AuthController], si existe.
class AuthErrorText extends ConsumerWidget {
  const AuthErrorText({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authControllerProvider);
    if (!state.hasError) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InfoBanner(
        state.error.toString(),
        icon: Icons.error_outline,
        danger: true,
      ),
    );
  }
}

/// Botón principal de formularios de autenticación con estado de carga.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Interactive(
      hoverScale: 1.02,
      glow: true,
      child: FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}
