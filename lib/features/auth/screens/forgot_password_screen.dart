import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/centered_card.dart';
import '../../../core/widgets/form_kit.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(_email.text);
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;
    return Scaffold(
      body: CenteredCard(
        child: _sent
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AuthHeading(
                    context.l10n.forgotSentTitle,
                    context.l10n.forgotSentSubtitle,
                  ),
                  const SizedBox(height: 22),
                  InfoBanner(
                    context.l10n.forgotSentBody,
                    icon: Icons.mark_email_read_outlined,
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: () => context.go(AppRoute.login.path),
                    child: Text(context.l10n.backToLogin),
                  ),
                ],
              )
            : Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AuthHeading(
                      context.l10n.forgotTitle,
                      context.l10n.forgotSubtitle,
                    ),
                    const SizedBox(height: 26),
                    AuthFieldLabel(context.l10n.emailLabel),
                    TextFormField(
                      controller: _email,
                      enabled: !loading,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: context.l10n.emailHint,
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                      validator: Validators.email,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 22),
                    const AuthErrorText(),
                    AuthSubmitButton(
                      label: context.l10n.sendLink,
                      loading: loading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => context.go(AppRoute.login.path),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: Text(context.l10n.commonBack),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Título y subtítulo de las pantallas de acceso.
class _AuthHeading extends StatelessWidget {
  const _AuthHeading(this.title, this.subtitle);
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.heading,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}
