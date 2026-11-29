import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../controllers/menu_providers.dart';
import '../models/menu_cache_status.dart';
import '../../../core/l10n/l10n.dart';

class MenuAsyncView extends ConsumerWidget {
  const MenuAsyncView({super.key, required this.builder, this.expand = true});
  final Widget Function(MenuCatalog) builder;

  /// false: dentro de una página que se desplaza (altura no acotada); el aviso
  /// de caché y el contenido se apilan sin `Expanded`.
  final bool expand;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status =
        ref.watch(menuCacheStatusProvider).value ?? MenuCacheStatus.unknown;
    return ref
        .watch(menuCatalogProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(ErrorMapper.map(error).message),
                TextButton(
                  onPressed: () => ref.invalidate(menuCatalogProvider),
                  child: Text(context.l10n.commonRetry),
                ),
              ],
            ),
          ),
          data: (catalog) => status.showingCache
              ? Column(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  children: [
                    _CacheBanner(status),
                    if (expand)
                      Expanded(child: builder(catalog))
                    else
                      builder(catalog),
                  ],
                )
              : builder(catalog),
        );
  }
}

/// Aviso de que se muestra la última carta guardada en el dispositivo.
class _CacheBanner extends StatelessWidget {
  const _CacheBanner(this.status);
  final MenuCacheStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = status.syncedAt;
    final date = at == null ? null : LimaTime.formatDateTime(at);
    final text = status.stale
        ? (date == null ? l10n.menuCacheStale : l10n.menuCacheStaleAt(date))
        : (date == null
              ? l10n.menuCacheShowing
              : l10n.menuCacheShowingAt(date));
    return Container(
      width: double.infinity,
      color: status.stale ? AppColors.warnBg : AppColors.blueMist,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: status.stale ? AppColors.warnFg : AppColors.ink,
        ),
      ),
    );
  }
}
