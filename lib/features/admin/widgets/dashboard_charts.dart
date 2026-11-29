import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/format/money.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../orders/models/restaurant_order.dart';
import '../models/dashboard_data.dart';

/// Alto del área de dibujo de cada gráfico.
const _chartHeight = 240.0;

/// Estado de carga de un gráfico.
enum ChartLoad { loading, error, ready }

/// Tarjeta de un gráfico con sus tres estados: cargando, error y vacío.
class ChartPanel extends StatelessWidget {
  const ChartPanel({
    super.key,
    required this.title,
    required this.load,
    required this.isEmpty,
    required this.emptyMessage,
    required this.builder,
    this.footnote,
    this.height = _chartHeight,
  });

  final String title;
  final ChartLoad load;
  final bool isEmpty;
  final String emptyMessage;
  final WidgetBuilder builder;
  final String? footnote;
  final double height;

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (load == ChartLoad.loading) {
      body = const Center(
        key: ValueKey('chart-loading'),
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      );
    } else if (load == ChartLoad.error) {
      body = _Message(
        key: const ValueKey('chart-error'),
        icon: Icons.error_outline,
        text: context.l10n.dashErrorCarga,
      );
    } else if (isEmpty) {
      body = _Message(
        key: const ValueKey('chart-empty'),
        icon: Icons.insights_outlined,
        text: emptyMessage,
      );
    } else {
      body = builder(context);
    }
    return PanelCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: height, child: body),
          if (footnote != null && load == ChartLoad.ready && !isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              footnote!,
              style: TextStyle(color: AppColors.inkMuted, fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 34, color: AppColors.inkMuted),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.inkMuted),
          ),
        ],
      ),
    ),
  );
}

TextStyle _axisStyle() => TextStyle(color: AppColors.inkMuted, fontSize: 11);

/// «S/ 12.50» para ejes (siempre soles, con dos decimales).
String _axisMoney(BuildContext context, num cents) =>
    'S/ ${MoneyScope.of(context).number(cents / 100)}';

/// «08:00».
String hourLabel(int hour) => '${hour.toString().padLeft(2, '0')}:00';

/// «29/11» desde una clave `yyyy-MM-dd`.
String dayLabel(String dateKey) {
  final p = dateKey.split('-');
  return p.length == 3 ? '${p[2]}/${p[1]}' : dateKey;
}

FlTitlesData _titles({
  required Widget Function(double, TitleMeta) bottom,
  Widget Function(double, TitleMeta)? left,
  double leftSize = 0,
  double bottomInterval = 1,
}) => FlTitlesData(
  topTitles: const AxisTitles(),
  rightTitles: const AxisTitles(),
  leftTitles: AxisTitles(
    sideTitles: SideTitles(
      showTitles: left != null,
      reservedSize: leftSize,
      getTitlesWidget: left ?? (_, _) => const SizedBox.shrink(),
    ),
  ),
  bottomTitles: AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: 28,
      interval: bottomInterval,
      getTitlesWidget: bottom,
    ),
  ),
);

FlGridData _grid() => FlGridData(
  drawVerticalLine: false,
  getDrawingHorizontalLine: (_) =>
      FlLine(color: AppColors.line, strokeWidth: 1),
);

TextStyle _tipStyle() => const TextStyle(
  color: Colors.white,
  fontWeight: FontWeight.w700,
  fontSize: 12.5,
);

/// Ventas de los últimos 7 días (área con línea).
class SalesLineChart extends StatelessWidget {
  const SalesLineChart({super.key, required this.sales});
  final SalesSnapshot sales;

  @override
  Widget build(BuildContext context) {
    final days = sales.days;
    final maxY = days.fold<int>(0, (a, d) => d.total > a ? d.total : a);
    final top = (maxY <= 0 ? 100 : maxY * 1.2).toDouble();
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (days.length - 1).toDouble(),
        minY: 0,
        maxY: top,
        gridData: _grid(),
        borderData: FlBorderData(show: false),
        titlesData: _titles(
          leftSize: 76,
          left: (v, meta) => v == meta.max || v == meta.min && v != 0
              ? const SizedBox.shrink()
              : Text(_axisMoney(context, v), style: _axisStyle()),
          bottom: (v, meta) {
            final i = v.round();
            if (v != i || i < 0 || i >= days.length) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(dayLabel(days[i].dateKey), style: _axisStyle()),
            );
          },
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.navy,
            tooltipBorderRadius: BorderRadius.circular(10),
            getTooltipItems: (spots) => [
              for (final s in spots)
                LineTooltipItem(
                  '${dayLabel(days[s.x.round()].dateKey)}\n'
                  '${context.money(days[s.x.round()].total)}',
                  _tipStyle(),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < days.length; i++)
                FlSpot(i.toDouble(), days[i].total.toDouble()),
            ],
            isCurved: true,
            curveSmoothness: .25,
            preventCurveOverShooting: true,
            barWidth: 3,
            color: AppColors.blue,
            dotData: FlDotData(
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 4,
                color: AppColors.surface,
                strokeWidth: 3,
                strokeColor: AppColors.blue,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.blue.withValues(alpha: .28),
                  AppColors.blue.withValues(alpha: .02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pedidos de hoy por hora (barras verticales).
class HourlyBarChart extends StatelessWidget {
  const HourlyBarChart({super.key, required this.stats});
  final OrderStats stats;

  @override
  Widget build(BuildContext context) {
    final counts = stats.byHour;
    var first = counts.indexWhere((c) => c > 0);
    var last = counts.lastIndexWhere((c) => c > 0);
    // Jornada habitual como mínimo (08:00–22:00); más si hubo pedidos fuera.
    first = first < 0 ? 8 : first.clamp(0, 8);
    last = last < 0 ? 22 : last.clamp(22, 23);
    final maxY = counts.fold<int>(0, (a, c) => c > a ? c : a);
    final top = (maxY < 4 ? 4 : maxY + 1).toDouble();
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: top,
        alignment: BarChartAlignment.spaceAround,
        gridData: _grid(),
        borderData: FlBorderData(show: false),
        titlesData: _titles(
          leftSize: 32,
          left: (v, meta) => v != v.roundToDouble() || v == meta.max
              ? const SizedBox.shrink()
              : Text('${v.toInt()}', style: _axisStyle()),
          bottom: (v, meta) {
            final h = v.round();
            if (h < first || h > last || (h - first) % 2 != 0) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(hourLabel(h), style: _axisStyle()),
            );
          },
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.navy,
            tooltipBorderRadius: BorderRadius.circular(10),
            getTooltipItem: (group, _, rod, _) => BarTooltipItem(
              '${hourLabel(group.x)}\n'
              '${context.l10n.dashPedidosN(rod.toY.toInt())}',
              _tipStyle(),
            ),
          ),
        ),
        barGroups: [
          for (var h = first; h <= last; h++)
            BarChartGroupData(
              x: h,
              barRods: [
                BarChartRodData(
                  toY: counts[h].toDouble(),
                  width: 12,
                  color: counts[h] == maxY && maxY > 0
                      ? AppColors.accentYellow
                      : AppColors.blue,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Pedidos por estado (dona con leyenda y total al centro).
class StatusDonut extends StatefulWidget {
  const StatusDonut({super.key, required this.stats, required this.colorOf});
  final OrderStats stats;
  final Color Function(OrderStatus) colorOf;

  @override
  State<StatusDonut> createState() => _StatusDonutState();
}

class _StatusDonutState extends State<StatusDonut> {
  int? _touched;

  @override
  Widget build(BuildContext context) {
    final entries = [
      for (final s in OrderStatus.values)
        if ((widget.stats.byStatus[s] ?? 0) > 0) (s, widget.stats.byStatus[s]!),
    ];
    final total = entries.fold<int>(0, (a, e) => a + e.$2);
    final shown = _touched == null || _touched! >= entries.length
        ? null
        : entries[_touched!];
    final chart = Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            centerSpaceRadius: 54,
            sectionsSpace: 3,
            startDegreeOffset: -90,
            pieTouchData: PieTouchData(
              touchCallback: (event, response) {
                final i = event.isInterestedForInteractions
                    ? response?.touchedSection?.touchedSectionIndex
                    : null;
                final next = (i == null || i < 0) ? null : i;
                if (next != _touched) setState(() => _touched = next);
              },
            ),
            sections: [
              for (final (i, e) in entries.indexed)
                PieChartSectionData(
                  value: e.$2.toDouble(),
                  color: widget.colorOf(e.$1),
                  radius: _touched == i ? 40 : 34,
                  showTitle: false,
                ),
            ],
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${shown?.$2 ?? total}',
              key: const ValueKey('donut-center'),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.heading,
              ),
            ),
            Text(
              shown?.$1.label ?? context.l10n.dashTotalPedidos,
              style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
            ),
          ],
        ),
      ],
    );
    final legend = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: widget.colorOf(e.$1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${e.$1.label} · ${e.$2}',
                    key: ValueKey('legend-${e.$1.name}'),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 360
          ? Row(
              children: [
                Expanded(child: chart),
                const SizedBox(width: 16),
                Expanded(child: legend),
              ],
            )
          : Column(
              children: [
                Expanded(child: chart),
                const SizedBox(height: 8),
                legend,
              ],
            ),
    );
  }
}

/// Top de productos de la semana (barras horizontales, una por producto).
class TopProductsChart extends StatelessWidget {
  const TopProductsChart({super.key, required this.sales});
  final SalesSnapshot sales;

  @override
  Widget build(BuildContext context) {
    final top = sales.top;
    final maxQty = top.fold<int>(0, (a, p) => p.quantity > a ? p.quantity : a);
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 420;
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final (i, p) in top.indexed)
              Row(
                key: ValueKey('top-$i'),
                children: [
                  SizedBox(
                    width: wide ? 150 : 96,
                    child: Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      height: 26,
                      child: BarChart(
                        BarChartData(
                          rotationQuarterTurns: 1,
                          minY: 0,
                          maxY: maxQty.toDouble(),
                          alignment: BarChartAlignment.start,
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          titlesData: const FlTitlesData(show: false),
                          barTouchData: BarTouchData(
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipColor: (_) => AppColors.navy,
                              tooltipBorderRadius: BorderRadius.circular(10),
                              getTooltipItem: (_, _, rod, _) => BarTooltipItem(
                                '${p.name}\n'
                                '${context.l10n.dashUnidades(p.quantity)}',
                                _tipStyle(),
                              ),
                            ),
                          ),
                          barGroups: [
                            BarChartGroupData(
                              x: 0,
                              barRods: [
                                BarChartRodData(
                                  toY: p.quantity.toDouble(),
                                  width: 16,
                                  color: i == 0
                                      ? AppColors.accentYellow
                                      : AppColors.blue,
                                  borderRadius: BorderRadius.circular(6),
                                  backDrawRodData: BackgroundBarChartRodData(
                                    show: true,
                                    toY: maxQty.toDouble(),
                                    color: AppColors.blueSoft,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: Text(
                      context.l10n.dashUnidades(p.quantity),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: AppColors.inkMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
