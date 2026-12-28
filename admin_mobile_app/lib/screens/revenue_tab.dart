import 'package:material_ui/material_ui.dart';

import '../core/admin_theme.dart';
import '../core/analytics_engine.dart';
import '../models/submission.dart';
import '../state/admin_controller.dart';
import '../widgets/admin_charts.dart';

class RevenueTab extends StatefulWidget {
  const RevenueTab({
    super.key,
    required this.controller,
    required this.onEditFare,
  });

  final AdminController controller;
  final Future<void> Function(AdminSubmission sub) onEditFare;

  @override
  State<RevenueTab> createState() => _RevenueTabState();
}

class _RevenueTabState extends State<RevenueTab> {
  TaxiSourceBrand? _brandFilter;
  String _period = 'all'; // today, week, month, year, all
  String _bucketFilter = 'completed'; // completed, upcoming, pending

  static int _isoWeek(DateTime d) {
    final utc = DateTime.utc(d.year, d.month, d.day);
    final thursday = utc.add(Duration(days: 4 - utc.weekday));
    final start = DateTime.utc(thursday.year, 1, 1);
    return ((thursday.difference(start).inDays + 1) / 7).ceil();
  }

  List<AdminSubmission> _filterByScopeAndPeriod() {
    final now = DateTime.now();
    final curWeek = _isoWeek(now);

    return widget.controller.submissions.where((item) {
      if (_brandFilter != null && item.brand != _brandFilter) return false;
      if (_period == 'all') return true;
      final d = item.scheduledRideDateTime ?? item.parsedDate;
      if (d == null) return false;
      switch (_period) {
        case 'today':
          return d.year == now.year && d.month == now.month && d.day == now.day;
        case 'week':
          return d.year == now.year && _isoWeek(d) == curWeek;
        case 'month':
          return d.year == now.year && d.month == now.month;
        case 'year':
          return d.year == now.year;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;
    final overrides = widget.controller.fareOverrides;
    final now = DateTime.now();

    final scoped = _filterByScopeAndPeriod();

    final completed = <AdminSubmission>[];
    final upcoming = <AdminSubmission>[];
    final pending = <AdminSubmission>[];

    double earnedChf = 0;
    double upcomingChf = 0;
    double pendingChf = 0;

    for (final item in scoped) {
      if (item.status == 'Annulé' || item.isContact) continue;
      final est = FareEstimator.estimate(item, manualOverrides: overrides);
      if (item.isCompletedRide(now)) {
        completed.add(item);
        earnedChf += est.amountChf;
      } else if (item.isUpcomingConfirmed(now)) {
        upcoming.add(item);
        upcomingChf += est.amountChf;
      } else {
        pending.add(item);
        pendingChf += est.amountChf;
      }
    }

    // Monthly earned trend (completed rides only!)
    final monthlyEarnedSeries = AnalyticsEngine.buildTimeSeries(
      completed,
      rangeKey: '6m',
      manualOverrides: overrides,
    );

    final activeList = _bucketFilter == 'completed'
        ? completed
        : _bucketFilter == 'upcoming'
            ? upcoming
            : pending;

    // Separate site earnings
    final cityMetrics = AnalyticsEngine.computeSiteMetrics(
      scoped,
      TaxiSourceBrand.cityTaxis,
      manualOverrides: overrides,
      now: now,
    );
    final driveMetrics = AnalyticsEngine.computeSiteMetrics(
      scoped,
      TaxiSourceBrand.taxiDrive,
      manualOverrides: overrides,
      now: now,
    );

    return RefreshIndicator(
      color: p.primaryStrong,
      onRefresh: () => widget.controller.refreshSubmissions(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 40),
        children: [
          // Brand filter
          Row(
            children: [
              _MiniTabPill(
                palette: p,
                label: s.all,
                selected: _brandFilter == null,
                onTap: () => setState(() => _brandFilter = null),
              ),
              const SizedBox(width: 6),
              _MiniTabPill(
                palette: p,
                label: 'City Taxis',
                selected: _brandFilter == TaxiSourceBrand.cityTaxis,
                onTap: () =>
                    setState(() => _brandFilter = TaxiSourceBrand.cityTaxis),
              ),
              const SizedBox(width: 6),
              _MiniTabPill(
                palette: p,
                label: 'Taxi Drive',
                selected: _brandFilter == TaxiSourceBrand.taxiDrive,
                onTap: () =>
                    setState(() => _brandFilter = TaxiSourceBrand.taxiDrive),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Period filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ('all', s.all),
                ('today', s.today),
                ('week', s.week),
                ('month', s.month),
                ('year', s.year),
              ].map((pair) {
                final sel = _period == pair.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    selected: sel,
                    onSelected: (_) => setState(() => _period = pair.$1),
                    selectedColor: p.primary,
                    label: Text(
                      pair.$2,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: sel ? p.onPrimary : p.textMuted,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Hero Earned Money Card (Completed rides)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: p.isDark
                    ? const [Color(0xFF141B29), Color(0xFF0E141E)]
                    : const [Color(0xFF123047), Color(0xFF1C4563)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.primary.withValues(alpha: 0.65)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0x3322C55E),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.payments_rounded,
                        color: Color(0xFF4ADE80),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.earnedMoneyTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${earnedChf.round()} CHF',
                  style: TextStyle(
                    color: p.primary,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${completed.length} ${s.t('courses réalisées', 'completed rides')} · ${s.earnedMoneySub}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _SubMoneyBox(
                        label: s.upcomingConfirmedTitle,
                        amount: '${upcomingChf.round()} CHF',
                        count: '${upcoming.length}',
                        color: const Color(0xFF38BDF8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SubMoneyBox(
                        label: s.pipelineTitle,
                        amount: '${pendingChf.round()} CHF',
                        count: '${pending.length}',
                        color: const Color(0xFFFACC15),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Earnings Split by Site (City Taxis vs Taxi Drive)
          if (_brandFilter == null) ...[
            Row(
              children: [
                Expanded(
                  child: _SiteMoneyCard(
                    palette: p,
                    badge: 'CT',
                    name: 'City Taxis',
                    earned: '${cityMetrics.earnedChf.round()} CHF',
                    sub:
                        '${cityMetrics.completedRides} ${s.t('réalisées', 'done')} · ${cityMetrics.pipelineChf.round()} CHF ${s.t('en attente', 'pending')}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SiteMoneyCard(
                    palette: p,
                    badge: 'TD',
                    name: 'Taxi Drive',
                    earned: '${driveMetrics.earnedChf.round()} CHF',
                    sub:
                        '${driveMetrics.completedRides} ${s.t('réalisées', 'done')} · ${driveMetrics.pipelineChf.round()} CHF ${s.t('en attente', 'pending')}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Monthly Earned Revenue Chart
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
                  s.t('Revenus gagnés par mois (6 mois)',
                      'Earned Revenue per Month (6 months)'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                TrendBarChart(
                  palette: p,
                  points: monthlyEarnedSeries,
                  showRevenue: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Bucket Selector (Completed / Upcoming / Pending)
          Row(
            children: [
              _MiniTabPill(
                palette: p,
                label: '${s.completedRideTag} (${completed.length})',
                selected: _bucketFilter == 'completed',
                onTap: () => setState(() => _bucketFilter = 'completed'),
              ),
              const SizedBox(width: 6),
              _MiniTabPill(
                palette: p,
                label: '${s.upcomingRideTag} (${upcoming.length})',
                selected: _bucketFilter == 'upcoming',
                onTap: () => setState(() => _bucketFilter = 'upcoming'),
              ),
              const SizedBox(width: 6),
              _MiniTabPill(
                palette: p,
                label: '${s.t('En attente', 'Pending')} (${pending.length})',
                selected: _bucketFilter == 'pending',
                onTap: () => setState(() => _bucketFilter = 'pending'),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            s.t(
              'Astuce : touchez un montant CHF pour saisir le prix réel encaissé.',
              'Tip: tap any CHF amount to enter the exact real fare collected.',
            ),
            style: TextStyle(fontSize: 11.2, color: p.textMuted),
          ),
          const SizedBox(height: 8),

          if (activeList.isEmpty)
            Container(
              padding: const EdgeInsets.all(26),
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
            ...activeList.map((sub) {
              final est =
                  FareEstimator.estimate(sub, manualOverrides: overrides);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.primary,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        sub.brand.shortBadge,
                        style: TextStyle(
                          color: p.onPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sub.clientName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${sub.pickupCity.isNotEmpty ? sub.pickupCity : FareEstimator.detectPrimaryTown(sub)} → ${sub.destination.isNotEmpty ? sub.destination : '—'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.8,
                              color: p.textMuted,
                            ),
                          ),
                          Text(
                            '${sub.rideDate.isNotEmpty ? '${sub.rideDate} ${sub.rideTime}' : sub.timestamp} · ${est.reason}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: p.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => widget.onEditFare(sub),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: est.isManualOverride
                              ? const Color(0x2622C55E)
                              : p.accentSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: est.isManualOverride
                                ? const Color(0xFF22C55E)
                                : p.primary.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${est.amountChf.round()} CHF',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: est.isManualOverride
                                    ? const Color(0xFF16A34A)
                                    : (p.isDark ? p.primary : p.secondary),
                              ),
                            ),
                            Text(
                              est.isManualOverride
                                  ? s.realPriceTag
                                  : s.estimatedTag,
                              style: TextStyle(
                                fontSize: 9.2,
                                fontWeight: FontWeight.w700,
                                color: p.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _MiniTabPill extends StatelessWidget {
  const _MiniTabPill({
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
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _SubMoneyBox extends StatelessWidget {
  const _SubMoneyBox({
    required this.label,
    required this.amount,
    required this.count,
    required this.color,
  });

  final String label;
  final String amount;
  final String count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            '$count courses',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _SiteMoneyCard extends StatelessWidget {
  const _SiteMoneyCard({
    required this.palette,
    required this.badge,
    required this.name,
    required this.earned,
    required this.sub,
  });

  final AdminPalette palette;
  final String badge;
  final String name;
  final String earned;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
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
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: palette.onPrimary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                name,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            earned,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: palette.isDark ? palette.primary : palette.secondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(fontSize: 10.5, color: palette.textMuted),
          ),
        ],
      ),
    );
  }
}
