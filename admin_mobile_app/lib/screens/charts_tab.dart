import 'package:material_ui/material_ui.dart';

import '../core/admin_theme.dart';
import '../core/analytics_engine.dart';
import '../models/submission.dart';
import '../state/admin_controller.dart';
import '../widgets/admin_charts.dart';

class ChartsTab extends StatefulWidget {
  const ChartsTab({super.key, required this.controller});

  final AdminController controller;

  @override
  State<ChartsTab> createState() => _ChartsTabState();
}

class _ChartsTabState extends State<ChartsTab> {
  TaxiSourceBrand? _brandFilter;
  String _range = '30d'; // 7d, 30d, 6m, year, all
  bool _showRevenue = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;

    final scoped = _brandFilter == null
        ? widget.controller.submissions
        : widget.controller.submissions
            .where((x) => x.brand == _brandFilter)
            .toList();

    final series = AnalyticsEngine.buildTimeSeries(
      scoped,
      rangeKey: _range,
      manualOverrides: widget.controller.fareOverrides,
    );

    final statusCounts = <String, int>{
      for (final st in AdminSubmission.allStatuses) st: 0,
    };
    int webCity = 0;
    int webDrive = 0;
    int mobileApp = 0;
    int totalRes = 0;
    int totalQuotes = 0;
    int totalContacts = 0;

    for (final item in scoped) {
      statusCounts[item.status] = (statusCounts[item.status] ?? 0) + 1;
      switch (item.originChannel) {
        case RequestOriginChannel.webCityTaxis:
          webCity++;
        case RequestOriginChannel.webTaxiDrive:
          webDrive++;
        case RequestOriginChannel.mobileApp:
          mobileApp++;
      }
      if (item.isContact) {
        totalContacts++;
      } else if (item.isQuote) {
        totalQuotes++;
      } else {
        totalRes++;
      }
    }

    final total = scoped.length;
    final totalPeriodRev =
        series.fold<double>(0, (acc, pt) => acc + pt.revenueChf);
    final totalPeriodCount = series.fold<int>(0, (acc, pt) => acc + pt.count);

    return RefreshIndicator(
      color: p.primaryStrong,
      onRefresh: () => widget.controller.refreshSubmissions(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 40),
        children: [
          // Site Scope Selector
          Row(
            children: [
              _SiteChip(
                palette: p,
                label: '${s.all} (${widget.controller.submissions.length})',
                selected: _brandFilter == null,
                onTap: () => setState(() => _brandFilter = null),
              ),
              const SizedBox(width: 6),
              _SiteChip(
                palette: p,
                label: 'City Taxis',
                selected: _brandFilter == TaxiSourceBrand.cityTaxis,
                onTap: () =>
                    setState(() => _brandFilter = TaxiSourceBrand.cityTaxis),
              ),
              const SizedBox(width: 6),
              _SiteChip(
                palette: p,
                label: 'Taxi Drive',
                selected: _brandFilter == TaxiSourceBrand.taxiDrive,
                onTap: () =>
                    setState(() => _brandFilter = TaxiSourceBrand.taxiDrive),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Card 1: Evolution Trend Bar Chart (Requests vs CHF)
          _ChartCard(
            palette: p,
            title: s.evolutionTitle,
            subtitle: _showRevenue
                ? '${totalPeriodRev.round()} CHF'
                : '$totalPeriodCount ${s.t('demandes sur la période', 'requests in period')}',
            trailing: SegmentedButton<bool>(
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(s.t('Vol.', 'Vol.'),
                      style: const TextStyle(fontSize: 11)),
                ),
                const ButtonSegment(
                  value: true,
                  label: Text('CHF', style: TextStyle(fontSize: 11)),
                ),
              ],
              selected: {_showRevenue},
              onSelectionChanged: (set) =>
                  setState(() => _showRevenue = set.first),
            ),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ('7d', s.t('7 jours', '7 days')),
                      ('30d', s.t('30 jours', '30 days')),
                      ('6m', s.t('6 mois', '6 months')),
                      ('year', s.t('12 mois', '12 months')),
                      ('all', s.all),
                    ].map((pair) {
                      final sel = _range == pair.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          selected: sel,
                          onSelected: (_) => setState(() => _range = pair.$1),
                          selectedColor: p.primary,
                          label: Text(
                            pair.$2,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: sel ? p.onPrimary : p.textMuted,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                TrendBarChart(
                  palette: p,
                  points: series,
                  showRevenue: _showRevenue,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Card 2: Status Donut Chart
          _ChartCard(
            palette: p,
            title: s.statusBreakdownTitle,
            child: DonutChartWidget(
              palette: p,
              centerValue: '$total',
              centerLabel: s.total.toUpperCase(),
              slices: [
                DonutSlice(
                  label: 'Nouveau',
                  value: statusCounts['Nouveau'] ?? 0,
                  color: const Color(0xFFEAB308),
                ),
                DonutSlice(
                  label: 'Contacté',
                  value: statusCounts['Contacté'] ?? 0,
                  color: const Color(0xFF3B82F6),
                ),
                DonutSlice(
                  label: 'Confirmé',
                  value: statusCounts['Confirmé'] ?? 0,
                  color: const Color(0xFF22C55E),
                ),
                DonutSlice(
                  label: 'Terminé',
                  value: statusCounts['Terminé'] ?? 0,
                  color: const Color(0xFF94A3B8),
                ),
                DonutSlice(
                  label: 'Annulé',
                  value: statusCounts['Annulé'] ?? 0,
                  color: const Color(0xFFEF4444),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Card 3: Channels Breakdown (Web City Taxis / Web Taxi Drive / App Mobile)
          _ChartCard(
            palette: p,
            title: s.channelBreakdownTitle,
            child: Column(
              children: [
                HorizontalShareBar(
                  palette: p,
                  label: '🌐 ${s.webChannel} — City Taxis (taxiscity.ch)',
                  trailing:
                      '$webCity (${total == 0 ? 0 : (webCity * 100 / total).round()}%)',
                  fraction: total == 0 ? 0 : webCity / total,
                  color: const Color(0xFFE8C88A),
                ),
                HorizontalShareBar(
                  palette: p,
                  label: '🌐 ${s.webChannel} — Taxi Drive (taxidrive.ch)',
                  trailing:
                      '$webDrive (${total == 0 ? 0 : (webDrive * 100 / total).round()}%)',
                  fraction: total == 0 ? 0 : webDrive / total,
                  color: const Color(0xFF38BDF8),
                ),
                HorizontalShareBar(
                  palette: p,
                  label: '📱 ${s.mobileChannel} — City Taxis App',
                  trailing:
                      '$mobileApp (${total == 0 ? 0 : (mobileApp * 100 / total).round()}%)',
                  fraction: total == 0 ? 0 : mobileApp / total,
                  color: const Color(0xFF22C55E),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Card 4: Types Breakdown (Bookings / Quotes / Contacts)
          _ChartCard(
            palette: p,
            title: s.typeBreakdownTitle,
            child: Column(
              children: [
                HorizontalShareBar(
                  palette: p,
                  label: '🚕 ${s.bookings}',
                  trailing:
                      '$totalRes (${total == 0 ? 0 : (totalRes * 100 / total).round()}%)',
                  fraction: total == 0 ? 0 : totalRes / total,
                  color: p.primaryStrong,
                ),
                HorizontalShareBar(
                  palette: p,
                  label: '📋 ${s.quotes}',
                  trailing:
                      '$totalQuotes (${total == 0 ? 0 : (totalQuotes * 100 / total).round()}%)',
                  fraction: total == 0 ? 0 : totalQuotes / total,
                  color: const Color(0xFF8B5CF6),
                ),
                HorizontalShareBar(
                  palette: p,
                  label: '✉️ ${s.contacts}',
                  trailing:
                      '$totalContacts (${total == 0 ? 0 : (totalContacts * 100 / total).round()}%)',
                  fraction: total == 0 ? 0 : totalContacts / total,
                  color: const Color(0xFFEC4899),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SiteChip extends StatelessWidget {
  const _SiteChip({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AdminPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? palette.primary : palette.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? palette.primary : palette.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? palette.onPrimary : palette.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.palette,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  final AdminPalette palette;
  final String title;
  final Widget child;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: palette.primaryStrong,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
