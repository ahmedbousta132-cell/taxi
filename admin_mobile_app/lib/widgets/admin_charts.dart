import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/admin_theme.dart';
import '../core/analytics_engine.dart';

class DonutSlice {
  const DonutSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;
}

class TrendBarChart extends StatelessWidget {
  const TrendBarChart({
    super.key,
    required this.palette,
    required this.points,
    required this.showRevenue,
  });

  final AdminPalette palette;
  final List<TimeSeriesPoint> points;
  final bool showRevenue;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: 170,
        child: Center(
          child: Text('—', style: TextStyle(color: palette.textMuted)),
        ),
      );
    }

    final values = points
        .map((pt) => showRevenue ? pt.revenueChf : pt.count.toDouble())
        .toList();
    final maxVal = values.fold<double>(0, math.max);
    final safeMax = maxVal <= 0 ? 1.0 : maxVal;

    // Show clean x-axis labels without crowding
    final step = points.length <= 7
        ? 1
        : points.length <= 12
            ? 2
            : (points.length / 6).ceil();

    return SizedBox(
      height: 196,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(points.length, (i) {
                    final v = values[i];
                    final ratio = (v / safeMax).clamp(0.0, 1.0);
                    final isPeak = v > 0 && v == maxVal;
                    final barHeight =
                        math.max(v > 0 ? 8.0 : 3.0, ratio * (constraints.maxHeight - 24));
                    final labelTop = v <= 0
                        ? ''
                        : showRevenue
                            ? (v >= 1000
                                ? '${(v / 1000).toStringAsFixed(1)}k'
                                : v.round().toString())
                            : v.round().toString();

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: points.length > 15 ? 1.2 : 3.0,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (points.length <= 12 && labelTop.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text(
                                  labelTop,
                                  maxLines: 1,
                                  overflow: TextOverflow.visible,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: isPeak
                                        ? palette.primaryStrong
                                        : palette.textMuted,
                                  ),
                                ),
                              ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              height: barHeight,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(5),
                                ),
                                color: v <= 0
                                    ? palette.border.withValues(alpha: 0.45)
                                    : isPeak
                                        ? palette.primaryStrong
                                        : (showRevenue
                                            ? const Color(0xFF16A34A)
                                            : palette.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(points.length, (i) {
              final show = i % step == 0 || i == points.length - 1;
              return Expanded(
                child: Text(
                  show ? points[i].label : '',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  style: TextStyle(
                    fontSize: 9.2,
                    fontWeight: FontWeight.w600,
                    color: palette.textMuted,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class DonutChartWidget extends StatelessWidget {
  const DonutChartWidget({
    super.key,
    required this.palette,
    required this.slices,
    required this.centerLabel,
    required this.centerValue,
  });

  final AdminPalette palette;
  final List<DonutSlice> slices;
  final String centerLabel;
  final String centerValue;

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<int>(0, (acc, s) => acc + s.value);

    return Row(
      children: [
        SizedBox(
          width: 132,
          height: 132,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(132, 132),
                painter: _DonutPainter(
                  slices: slices,
                  emptyColor: palette.border,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerValue,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: palette.textPrimary,
                    ),
                  ),
                  Text(
                    centerLabel,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: palette.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: slices.map((s) {
              final pct = total == 0 ? 0.0 : (s.value / total) * 100;
              return Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.label,
                        style: TextStyle(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${s.value} (${pct.toStringAsFixed(0)}%)',
                      style: TextStyle(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w800,
                        color: palette.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.slices, required this.emptyColor});

  final List<DonutSlice> slices;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 10;
    const stroke = 17.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final total = slices.fold<int>(0, (acc, s) => acc + s.value);
    if (total <= 0) {
      final paint = Paint()
        ..color = emptyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      canvas.drawCircle(center, radius, paint);
      return;
    }

    double startAngle = -math.pi / 2;
    for (final s in slices) {
      if (s.value <= 0) continue;
      final sweep = (s.value / total) * 2 * math.pi;
      final paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep - 0.03, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}

class HorizontalShareBar extends StatelessWidget {
  const HorizontalShareBar({
    super.key,
    required this.palette,
    required this.label,
    required this.trailing,
    required this.fraction,
    required this.color,
    this.subtitle,
  });

  final AdminPalette palette;
  final String label;
  final String trailing;
  final double fraction;
  final Color color;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.8,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              Text(
                trailing,
                style: TextStyle(
                  fontSize: 12.2,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TextStyle(fontSize: 11, color: palette.textMuted),
            ),
          ],
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: palette.surfaceSub,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
