import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: CircularProgressIndicator(
        semanticsLabel: context.l10n.a11yLoading,
      ),
    ),
  );
}
