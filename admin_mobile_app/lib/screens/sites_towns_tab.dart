import 'package:material_ui/material_ui.dart';

import '../core/admin_theme.dart';
import '../core/analytics_engine.dart';
import '../state/admin_controller.dart';
import '../widgets/admin_charts.dart';

class SitesTownsTab extends StatefulWidget {
  const SitesTownsTab({super.key, required this.controller});

  final AdminController controller;

  @override
  State<SitesTownsTab> createState() => _SitesTownsTabState();
}

class _SitesTownsTabState extends State<SitesTownsTab> {
  // Default to City Taxis for the multi-town breakdown (since City Taxis has 48+ towns)
  TaxiSourceBrand? _townBrandFilter = TaxiSourceBrand.cityTaxis;
  final _townSearchCtrl = TextEditingController();

  @override
  void dispose() {
    _townSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;
    final all = widget.controller.submissions;
    final overrides = widget.controller.fareOverrides;

    final city = AnalyticsEngine.computeSiteMetrics(
      all,
      TaxiSourceBrand.cityTaxis,
      manualOverrides: overrides,
    );
    final drive = AnalyticsEngine.computeSiteMetrics(
      all,
      TaxiSourceBrand.taxiDrive,
      manualOverrides: overrides,
    );

    final allTownStats = AnalyticsEngine.buildTownStats(
      all,
      brandFilter: _townBrandFilter,
      manualOverrides: overrides,
    );

    final q = _townSearchCtrl.text.trim().toLowerCase();
    final filteredTowns = q.isEmpty
        ? allTownStats
        : allTownStats
            .where((t) => t.town.toLowerCase().contains(q))
            .toList();

    final maxTownCount = filteredTowns.isEmpty ? 1 : filteredTowns.first.count;
    final grandTotal = all.isEmpty ? 1 : all.length;

    return RefreshIndicator(
      color: p.primaryStrong,
      onRefresh: () => widget.controller.refreshSubmissions(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 40),
        children: [
          // 1. Separated Site-by-Site Comparison
          Text(
            s.sitesComparisonTitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _SiteDetailCard(
                  palette: p,
                  metrics: city,
                  domain: 'taxiscity.ch',
                  accent: const Color(0xFFE8C88A),
                  s: s,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SiteDetailCard(
                  palette: p,
                  metrics: drive,
                  domain: 'taxidrive.ch',
                  accent: const Color(0xFF38BDF8),
                  s: s,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 2. Contact & Lead Origin (Separated by Site, Website, Mobile App, Contact Page)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.contactOriginTitle,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                HorizontalShareBar(
                  palette: p,
                  label: '🌐 Site Web City Taxis (taxiscity.ch)',
                  subtitle:
                      '${city.reservations} ${s.bookings} · ${city.quotes} ${s.quotes} · ${city.contacts} ${s.contacts}',
                  trailing: '${city.fromWeb}',
                  fraction: city.fromWeb / grandTotal,
                  color: const Color(0xFFE8C88A),
                ),
                HorizontalShareBar(
                  palette: p,
                  label: '🌐 Site Web Taxi Drive (taxidrive.ch)',
                  subtitle:
                      '${drive.reservations} ${s.bookings} · ${drive.quotes} ${s.quotes} · ${drive.contacts} ${s.contacts}',
                  trailing: '${drive.fromWeb}',
                  fraction: drive.fromWeb / grandTotal,
                  color: const Color(0xFF38BDF8),
                ),
                HorizontalShareBar(
                  palette: p,
                  label: '📱 ${s.mobileChannel} (City Taxis App)',
                  subtitle: s.t(
                    'Réservations, Devis & Page Contact depuis l’app mobile',
                    'Bookings, Quotes & Contact Page from Mobile App',
                  ),
                  trailing: '${city.fromMobile + drive.fromMobile}',
                  fraction: (city.fromMobile + drive.fromMobile) / grandTotal,
                  color: const Color(0xFF22C55E),
                ),
                HorizontalShareBar(
                  palette: p,
                  label: '✉️ ${s.t('Page Contact (tous canaux)', 'Contact Page (all channels)')}',
                  subtitle:
                      'City Taxis: ${city.contacts} · Taxi Drive: ${drive.contacts}',
                  trailing: '${city.contacts + drive.contacts}',
                  fraction: (city.contacts + drive.contacts) / grandTotal,
                  color: const Color(0xFFEC4899),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Multi-Town Breakdown (City Taxis 48+ towns!)
          Text(
            s.multiTownTitle,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            s.tapToFilter,
            style: TextStyle(fontSize: 11.5, color: p.textMuted),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              _TownScopePill(
                palette: p,
                label: 'City Taxis',
                selected: _townBrandFilter == TaxiSourceBrand.cityTaxis,
                onTap: () => setState(
                  () => _townBrandFilter = TaxiSourceBrand.cityTaxis,
                ),
              ),
              const SizedBox(width: 6),
              _TownScopePill(
                palette: p,
                label: 'Taxi Drive',
                selected: _townBrandFilter == TaxiSourceBrand.taxiDrive,
                onTap: () => setState(
                  () => _townBrandFilter = TaxiSourceBrand.taxiDrive,
                ),
              ),
              const SizedBox(width: 6),
              _TownScopePill(
                palette: p,
                label: s.all,
                selected: _townBrandFilter == null,
                onTap: () => setState(() => _townBrandFilter = null),
              ),
            ],
          ),
          const SizedBox(height: 10),

          TextField(
            controller: _townSearchCtrl,
            onChanged: (_) => setState(() {}),
            style: TextStyle(color: p.textPrimary, fontSize: 13.5),
            decoration: InputDecoration(
              filled: true,
              fillColor: p.surface,
              hintText: s.searchTownHint,
              hintStyle: TextStyle(color: p.textMuted, fontSize: 13),
              prefixIcon:
                  Icon(Icons.location_city_rounded, color: p.primaryStrong),
              isDense: true,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: p.primary),
              ),
            ),
          ),
          const SizedBox(height: 10),

          if (filteredTowns.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border),
              ),
              child: Text(
                s.noResults,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted),
              ),
            )
          else
            ...filteredTowns.map((town) {
              return InkWell(
                onTap: () {
                  widget.controller.jumpToBookingsSearch(
                    town.town == 'Autre / Non précisé' ? '' : town.town,
                    brand: _townBrandFilter,
                  );
                },
                borderRadius: BorderRadius.circular(13),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            town.town.contains('Aéroport')
                                ? Icons.flight_takeoff_rounded
                                : Icons.location_on_rounded,
                            size: 16,
                            color: p.primaryStrong,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              town.town,
                              style: TextStyle(
                                fontSize: 13.8,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${town.count} ${s.t('dem.', 'req.')}',
                            style: TextStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w900,
                              color: p.isDark ? p.primary : p.secondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.chevron_right_rounded,
                              size: 17, color: p.textMuted),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: (town.count / maxTownCount).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: p.surfaceSub,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(p.primaryStrong),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '${s.t('Gagné', 'Earned')}: ${town.earnedChf.round()} CHF (${town.completedCount})',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${s.t('Volume est.', 'Est. total')}: ${town.totalEstimatedChf.round()} CHF',
                            style: TextStyle(
                              fontSize: 11,
                              color: p.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _SiteDetailCard extends StatelessWidget {
  const _SiteDetailCard({
    required this.palette,
    required this.metrics,
    required this.domain,
    required this.accent,
    required this.s,
  });

  final AdminPalette palette;
  final SiteMetrics metrics;
  final String domain;
  final Color accent;
  final dynamic s;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  metrics.brand.shortBadge,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  metrics.brand.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          Text(
            domain,
            style: TextStyle(fontSize: 10.5, color: palette.textMuted),
          ),
          const SizedBox(height: 10),
          Text(
            '${metrics.total}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: palette.isDark ? palette.primary : palette.secondary,
            ),
          ),
          Text(
            '${s.t('Gagné', 'Earned')}: ${metrics.earnedChf.round()} CHF',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF16A34A),
            ),
          ),
          const Divider(height: 16),
          _StatRow(
            palette: palette,
            label: s.bookings,
            val: '${metrics.reservations}',
          ),
          _StatRow(
            palette: palette,
            label: s.quotes,
            val: '${metrics.quotes}',
          ),
          _StatRow(
            palette: palette,
            label: s.contacts,
            val: '${metrics.contacts}',
          ),
          _StatRow(
            palette: palette,
            label: '🌐 Web / 📱 App',
            val: '${metrics.fromWeb} / ${metrics.fromMobile}',
          ),
          _StatRow(
            palette: palette,
            label: s.conversionRate,
            val: '${metrics.conversionRate.toStringAsFixed(0)}%',
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.palette,
    required this.label,
    required this.val,
  });

  final AdminPalette palette;
  final String label;
  final String val;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: palette.textMuted),
            ),
          ),
          Text(
            val,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TownScopePill extends StatelessWidget {
  const _TownScopePill({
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
          padding: const EdgeInsets.symmetric(vertical: 8),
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
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: selected ? palette.onPrimary : palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
