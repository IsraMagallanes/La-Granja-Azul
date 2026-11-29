import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/lima_time.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../staff/controllers/staff_providers.dart';
import '../../staff/models/staff_member.dart';
import '../../users/models/app_user.dart';
import '../controllers/attendance_providers.dart';
import '../models/attendance_models.dart';
import '../models/location_models.dart';
import '../services/map_points.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/current_l10n.dart';

/// User-Agent propio exigido por la política de uso de tiles de OpenStreetMap.
const mapUserAgentPackage = 'pe.rgkingenieros.granja_azul';

/// Plantilla oficial de OpenStreetMap (https; uso interactivo, sin descargas
/// masivas ni sin conexión; la atribución se muestra en el mapa).
const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Proveedor de tiles; `null` usa la red (OpenStreetMap). Las pruebas lo
/// sustituyen para no depender de internet.
final mapTileProviderProvider = Provider<TileProvider?>((ref) => null);

Color statusColor(LocationStatus s) => switch (s) {
  LocationStatus.dentro => const Color(0xFF1E9E5A),
  LocationStatus.fuera => const Color(0xFFD93A3A),
  LocationStatus.precision => AppColors.accentYellow,
};

StatusTone statusTone(LocationStatus s) => switch (s) {
  LocationStatus.dentro => StatusTone.success,
  LocationStatus.fuera => StatusTone.danger,
  LocationStatus.precision => StatusTone.warning,
};

/// Mapa de asistencia (Superadmin y Admin): solo muestra ubicaciones
/// registradas al marcar entrada o salida; no hay seguimiento en tiempo real.
class AttendanceMapScreen extends ConsumerStatefulWidget {
  const AttendanceMapScreen({super.key});

  @override
  ConsumerState<AttendanceMapScreen> createState() => _State();
}

class _State extends ConsumerState<AttendanceMapScreen> {
  final _map = MapController();
  MapPoint? _selected;
  MapFilter _filter = const MapFilter();
  late final DateTime _to = LimaTime.startOfDay(DateTime.now())
      .add(const Duration(days: 1));
  late final DateRange _range = DateRange(
    _to.subtract(const Duration(days: 30)),
    _to,
  );

  void _select(MapPoint p, {bool center = true}) {
    setState(() => _selected = p);
    if (center) {
      try {
        _map.move(LatLng(p.location.lat, p.location.lon), 18);
      } catch (_) {
        // El controlador aún no está enlazado a un mapa (p. ej. en pruebas).
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    if (session is! Authenticated) return const SizedBox.shrink();
    final config = ref.watch(locationConfigProvider);
    final staff = {
      for (final m
          in ref.watch(staffListProvider).value ?? const <StaffMember>[])
        m.uid: m,
    };
    final active = MapPoints.active(
      ref.watch(openLocationsProvider).value ?? const [],
    );
    final history = MapPoints.history(
      ref.watch(recordsProvider(_range)).value ?? const [],
      _filter,
    );
    final cfg = config.value;

    final map = _MapView(
      tileProvider: ref.watch(mapTileProviderProvider),
      controller: _map,
      config: cfg,
      points: [
        for (final p in active)
          if (_filterTab == 0) p,
        if (_filterTab == 1) ...history,
      ],
      selected: _selected,
      staff: staff,
      onSelect: (p) => _select(p, center: false),
      onClose: () => setState(() => _selected = null),
    );
    final panel = _SidePanel(
      actor: session.user,
      config: cfg,
      configLoading: config.isLoading,
      active: active,
      history: history,
      staff: staff,
      filter: _filter,
      selected: _selected,
      onFilter: (f) => setState(() => _filter = f),
      onSelect: _select,
      onTab: (i) => setState(() {
        _filterTab = i;
        _selected = null;
      }),
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 900) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(child: map),
                const SizedBox(width: 16),
                SizedBox(width: 400, child: panel),
              ],
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(height: 340, child: map),
            const SizedBox(height: 16),
            SizedBox(height: 640, child: panel),
          ],
        );
      },
    );
  }

  // 0 = activos, 1 = historial, 2 = configuración (no cambia lo que se pinta).
  int _filterTab = 0;
}

class _MapView extends StatelessWidget {
  const _MapView({
    required this.tileProvider,
    required this.controller,
    required this.config,
    required this.points,
    required this.selected,
    required this.staff,
    required this.onSelect,
    required this.onClose,
  });

  final TileProvider? tileProvider;
  final MapController controller;
  final AttendanceLocationConfig? config;
  final List<MapPoint> points;
  final MapPoint? selected;
  final Map<String, StaffMember> staff;
  final ValueChanged<MapPoint> onSelect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final center = config == null
        ? const LatLng(-12.0464, -77.0428)
        : LatLng(config!.latitud, config!.longitud);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          FlutterMap(
            mapController: controller,
            options: MapOptions(
              initialCenter: center,
              initialZoom: config == null ? 5 : 17,
              minZoom: 3,
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate: osmTileUrl,
                userAgentPackageName: mapUserAgentPackage,
                maxNativeZoom: 19,
                tileProvider: tileProvider,
              ),
              if (config != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: center,
                      radius: config!.radioM.toDouble(),
                      useRadiusInMeter: true,
                      color: AppColors.blue.withValues(alpha: .12),
                      borderColor: AppColors.blue,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (config != null)
                    Marker(
                      point: center,
                      width: 44,
                      height: 44,
                      child: Tooltip(
                        message: context.l10n.attendanceRestaurante,
                        child: Icon(
                          Icons.storefront,
                          size: 34,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  for (final p in points)
                    Marker(
                      point: LatLng(p.location.lat, p.location.lon),
                      width: 40,
                      height: 40,
                      child: Semantics(
                        button: true,
                        selected: p == selected,
                        label:
                            '${p.type.label}: ${LimaTime.formatDateTime(p.at)}',
                        excludeSemantics: true,
                        onTap: () => onSelect(p),
                        child: GestureDetector(
                          key: ValueKey('pin-${p.key}'),
                          onTap: () => onSelect(p),
                          child: Icon(
                            p.type == PunchType.entrada
                                ? Icons.location_on
                                : Icons.logout,
                            size: p == selected ? 42 : 34,
                            color: statusColor(p.location.estado),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(context.l10n.attendanceOpenstreetmap),
                ],
              ),
            ],
          ),
          Positioned(
            left: 12,
            top: 12,
            right: 12,
            child: Align(
              alignment: Alignment.topLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: .95),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  context.l10n.attendanceUltimaUbicacionRegistradaNo,
                  style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
                ),
              ),
            ),
          ),
          if (config == null)
            Positioned.fill(
              child: Center(
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.l10n.attendanceConfiguraLaUbicacionDel,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          if (selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _PointCard(
                point: selected!,
                member: staff[selected!.uid],
                onClose: onClose,
              ),
            ),
        ],
      ),
    );
  }
}

String _name(Map<String, StaffMember> staff, String uid) =>
    staff[uid]?.nombreCompleto ?? currentL10n.attendanceTrabajador;

class _PointCard extends StatelessWidget {
  const _PointCard({
    required this.point,
    required this.member,
    required this.onClose,
  });

  final MapPoint point;
  final StaffMember? member;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = point.location;
    final name = member?.nombreCompleto ?? currentL10n.attendanceTrabajador;
    return Material(
      key: const ValueKey('point-card'),
      elevation: 4,
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: AppColors.blueSoft,
              child: Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: TextStyle(color: AppColors.blueDark),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${point.type.label}: ${LimaTime.formatDateTime(point.at)}',
                  ),
                  Text(
                    context.l10n.attendanceDistanciaAlRestauranteM(
                      l.distanciaM.round(),
                    ),
                  ),
                  Text(
                    context.l10n.attendancePrecisionDelGpsM(
                      l.precisionM.round(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  StatusPill(l.estado.label, tone: statusTone(l.estado)),
                ],
              ),
            ),
            IconButton(
              tooltip: context.l10n.attendanceCerrar,
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidePanel extends ConsumerWidget {
  const _SidePanel({
    required this.actor,
    required this.config,
    required this.configLoading,
    required this.active,
    required this.history,
    required this.staff,
    required this.filter,
    required this.selected,
    required this.onFilter,
    required this.onSelect,
    required this.onTab,
  });

  final AppUser actor;
  final AttendanceLocationConfig? config;
  final bool configLoading;
  final List<MapPoint> active;
  final List<MapPoint> history;
  final Map<String, StaffMember> staff;
  final MapFilter filter;
  final MapPoint? selected;
  final ValueChanged<MapFilter> onFilter;
  final ValueChanged<MapPoint> onSelect;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              TabBar(
                onTap: onTab,
                tabs: [
                  Tab(text: context.l10n.attendanceActivos(active.length)),
                  Tab(text: context.l10n.attendanceHistorial),
                  Tab(text: context.l10n.attendanceUbicacion),
                ],
              ),
              Expanded(
                child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _PointList(
                      points: active,
                      staff: staff,
                      selected: selected,
                      onSelect: onSelect,
                      empty: 'Nadie con jornada activa y ubicación registrada.',
                    ),
                    Column(
                      children: [
                        _Filters(
                          staff: staff,
                          filter: filter,
                          onChange: onFilter,
                        ),
                        Expanded(
                          child: _PointList(
                            points: history,
                            staff: staff,
                            selected: selected,
                            onSelect: onSelect,
                            empty: 'Sin ubicaciones para estos filtros.',
                          ),
                        ),
                      ],
                    ),
                    _ConfigPanel(actor: actor, config: config),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PointList extends StatelessWidget {
  const _PointList({
    required this.points,
    required this.staff,
    required this.selected,
    required this.onSelect,
    required this.empty,
  });

  final List<MapPoint> points;
  final Map<String, StaffMember> staff;
  final MapPoint? selected;
  final ValueChanged<MapPoint> onSelect;
  final String empty;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(empty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.builder(
      itemCount: points.length,
      itemBuilder: (context, i) {
        final p = points[i];
        return ListTile(
          key: ValueKey('row-${p.key}'),
          selected: p == selected,
          leading: Icon(
            p.type == PunchType.entrada ? Icons.location_on : Icons.logout,
            color: statusColor(p.location.estado),
          ),
          title: Text(_name(staff, p.uid)),
          subtitle: Text(
            context.l10n.attendanceM(
              p.type.label,
              LimaTime.formatDateTime(p.at),
              p.location.distanciaM.round(),
            ),
          ),
          trailing: StatusPill(
            p.location.estado.label,
            tone: statusTone(p.location.estado),
          ),
          onTap: () => onSelect(p),
        );
      },
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.staff,
    required this.filter,
    required this.onChange,
  });

  final Map<String, StaffMember> staff;
  final MapFilter filter;
  final ValueChanged<MapFilter> onChange;

  MapFilter _with({
    DateTime? Function()? from,
    DateTime? Function()? to,
    String? Function()? uid,
    PunchType? Function()? type,
    LocationStatus? Function()? status,
  }) => MapFilter(
    from: from != null ? from() : filter.from,
    to: to != null ? to() : filter.to,
    uid: uid != null ? uid() : filter.uid,
    type: type != null ? type() : filter.type,
    status: status != null ? status() : filter.status,
  );

  @override
  Widget build(BuildContext context) {
    final members = staff.values.toList()
      ..sort((a, b) => a.apellidos.compareTo(b.apellidos));
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          SizedBox(
            width: 180,
            child: DropdownButtonFormField<String?>(
              key: const ValueKey('filter-worker'),
              isExpanded: true,
              initialValue: filter.uid,
              decoration: InputDecoration(
                labelText: context.l10n.attendanceTrabajador,
                isDense: true,
              ),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(context.l10n.attendanceTodos),
                ),
                for (final m in members)
                  DropdownMenuItem(
                    value: m.uid,
                    child: Text(
                      m.nombreCompleto,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => onChange(_with(uid: () => v)),
            ),
          ),
          SizedBox(
            width: 150,
            child: DropdownButtonFormField<PunchType?>(
              key: const ValueKey('filter-type'),
              isExpanded: true,
              initialValue: filter.type,
              decoration: InputDecoration(
                labelText: context.l10n.attendanceMarcacion,
                isDense: true,
              ),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(context.l10n.attendanceTodas),
                ),
                DropdownMenuItem(
                  value: PunchType.entrada,
                  child: Text(context.l10n.attendanceEntrada),
                ),
                DropdownMenuItem(
                  value: PunchType.salida,
                  child: Text(context.l10n.attendanceSalida),
                ),
              ],
              onChanged: (v) => onChange(_with(type: () => v)),
            ),
          ),
          SizedBox(
            width: 180,
            child: DropdownButtonFormField<LocationStatus?>(
              key: const ValueKey('filter-status'),
              isExpanded: true,
              initialValue: filter.status,
              decoration: InputDecoration(
                labelText: context.l10n.adminEstado,
                isDense: true,
              ),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(context.l10n.attendanceTodos),
                ),
                for (final s in LocationStatus.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (v) => onChange(_with(status: () => v)),
            ),
          ),
          OutlinedButton.icon(
            key: const ValueKey('filter-date'),
            icon: const Icon(Icons.calendar_today, size: 16),
            label: Text(
              filter.from == null
                  ? context.l10n.attendanceFecha
                  : LimaTime.dateKey(filter.from!),
            ),
            onPressed: () async {
              final today = LimaTime.wall(DateTime.now());
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime(today.year, today.month, today.day),
                firstDate: DateTime(today.year - 1),
                lastDate: DateTime(today.year, today.month, today.day),
              );
              if (picked == null) return;
              final start = LimaTime.instant(
                picked.year,
                picked.month,
                picked.day,
              );
              onChange(
                _with(
                  from: () => start,
                  to: () => start.add(const Duration(days: 1)),
                ),
              );
            },
          ),
          if (filter.from != null)
            TextButton(
              onPressed: () =>
                  onChange(_with(from: () => null, to: () => null)),
              child: Text(context.l10n.attendanceTodasLasFechas),
            ),
        ],
      ),
    );
  }
}

/// Latitud, longitud y radio oficiales, y depuración por antigüedad.
class _ConfigPanel extends ConsumerStatefulWidget {
  const _ConfigPanel({required this.actor, required this.config});

  final AppUser actor;
  final AttendanceLocationConfig? config;

  @override
  ConsumerState<_ConfigPanel> createState() => _ConfigPanelState();
}

class _ConfigPanelState extends ConsumerState<_ConfigPanel> {
  late final _lat = TextEditingController(
    text: widget.config?.latitud.toString() ?? '',
  );
  late final _lon = TextEditingController(
    text: widget.config?.longitud.toString() ?? '',
  );
  late final _radio = TextEditingController(
    text: (widget.config?.radioM ?? AttendanceLocationConfig.defaultRadioM)
        .toString(),
  );
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _lat.dispose();
    _lon.dispose();
    _radio.dispose();
    super.dispose();
  }

  double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    final lat = _parse(_lat.text);
    final lon = _parse(_lon.text);
    final radio = int.tryParse(_radio.text.trim());
    final error = AttendanceLocationConfig.validate(
      latitud: lat,
      longitud: lon,
      radioM: radio,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await ref
          .read(attendanceAdminRepositoryProvider)
          .saveLocationConfig(
            widget.actor,
            AttendanceLocationConfig(
              latitud: lat!,
              longitud: lon!,
              radioM: radio!,
            ),
          );
      if (!mounted) return;
      _toast(context.l10n.attendanceUbicacionGuardada);
    } catch (e) {
      _toast(ErrorMapper.map(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _purge() async {
    final cutoff = DateTime.now().subtract(
      const Duration(days: LocationRetention.days),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.attendanceDepurarUbicaciones),
        content: Text(
          context.l10n.attendanceSeBorraranLasCoordenadas(
            LocationRetention.days,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.attendanceDepurar),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      final n = await ref
          .read(attendanceAdminRepositoryProvider)
          .purgeLocationsBefore(cutoff);
      if (!mounted) return;
      _toast(context.l10n.attendanceSeDepuraronRegistros(n));
    } catch (e) {
      _toast(ErrorMapper.map(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.attendanceUbicacionOficialDelRestaurante,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.attendanceCopiaLasCoordenadasDesde,
          style: TextStyle(color: AppColors.inkMuted, fontSize: 13),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('cfg-lat'),
          controller: _lat,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: InputDecoration(
            labelText: context.l10n.attendanceLatitud,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('cfg-lon'),
          controller: _lon,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: InputDecoration(
            labelText: context.l10n.attendanceLongitud,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('cfg-radio'),
          controller: _radio,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: context.l10n.attendanceRadioMetros,
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: AppColors.dangerFg)),
        ],
        const SizedBox(height: 14),
        FilledButton(
          key: const ValueKey('cfg-save'),
          onPressed: _busy ? null : _save,
          child: Text(context.l10n.attendanceGuardarUbicacion),
        ),
        const Divider(height: 36),
        Text(
          context.l10n.attendancePrivacidad,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.attendanceLaUbicacionSeToma(LocationRetention.days),
          style: TextStyle(color: AppColors.inkMuted, fontSize: 13),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          key: const ValueKey('cfg-purge'),
          onPressed: _busy ? null : _purge,
          child: Text(context.l10n.attendanceDepurarUbicacionesAntiguas),
        ),
      ],
    ),
  );
}
