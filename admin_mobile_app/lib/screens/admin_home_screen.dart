import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/admin_theme.dart';
import '../models/submission.dart';
import '../services/admin_api_service.dart';
import '../state/admin_controller.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key, required this.controller});

  final AdminController controller;

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _pwdCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  bool _obscurePwd = true;
  bool _rememberMe = true;

  TaxiSourceBrand? _brandFilter;
  String _period = 'all';
  DateTimeRange? _customRange;
  String _typeFilter = 'all';
  String _statusFilter = 'all';
  String _grouping = 'none';

  @override
  void dispose() {
    _pwdCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  static int _isoWeekNumber(DateTime date) {
    final utc = DateTime.utc(date.year, date.month, date.day);
    final thursday = utc.add(Duration(days: 4 - utc.weekday));
    final yearStart = DateTime.utc(thursday.year, 1, 1);
    return ((thursday.difference(yearStart).inDays + 1) / 7).ceil();
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<AdminSubmission> _filteredSubmissions() {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final currentWeek = _isoWeekNumber(now);
    final q = _searchCtrl.text.trim().toLowerCase();

    return widget.controller.submissions.where((item) {
      if (_brandFilter != null && item.brand != _brandFilter) return false;

      if (_typeFilter != 'all') {
        final t = item.requestType.toLowerCase();
        if (_typeFilter == 'devis' && !t.contains('devis')) return false;
        if (_typeFilter == 'contact' && !t.contains('contact')) return false;
        if (_typeFilter == 'reservation' &&
            (t.contains('devis') || t.contains('contact'))) {
          return false;
        }
      }

      if (_statusFilter != 'all' && item.status != _statusFilter) return false;

      final d = item.parsedDate;
      if (_period != 'all') {
        if (d == null) return false;
        if (_period == 'today' && !_isSameDay(d, now)) return false;
        if (_period == 'yesterday' && !_isSameDay(d, yesterday)) return false;
        if (_period == 'week' &&
            (d.year != now.year || _isoWeekNumber(d) != currentWeek)) {
          return false;
        }
        if (_period == 'month' &&
            (d.year != now.year || d.month != now.month)) {
          return false;
        }
        if (_period == 'year' && d.year != now.year) return false;
        if (_period == 'custom' && _customRange != null) {
          final start = DateTime(
            _customRange!.start.year,
            _customRange!.start.month,
            _customRange!.start.day,
          );
          final end = DateTime(
            _customRange!.end.year,
            _customRange!.end.month,
            _customRange!.end.day,
            23,
            59,
            59,
          );
          if (d.isBefore(start) || d.isAfter(end)) return false;
        }
      }

      if (q.isNotEmpty) {
        final hay =
            '${item.clientName} ${item.phone} ${item.email} ${item.pickupAddress} ${item.pickupCity} ${item.destination} ${item.notes} ${item.status} ${item.timestamp} ${item.requestType}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  String _groupKey(AdminSubmission item) {
    final d = item.parsedDate;
    final s = widget.controller.strings;
    if (d == null) return s.t('Date inconnue', 'Unknown date');

    final now = DateTime.now();
    switch (_grouping) {
      case 'day':
        if (_isSameDay(d, now)) {
          return '${s.today} (${DateFormat('dd/MM/yyyy').format(d)})';
        }
        if (_isSameDay(d, now.subtract(const Duration(days: 1)))) {
          return '${s.yesterday} (${DateFormat('dd/MM/yyyy').format(d)})';
        }
        return DateFormat('dd/MM/yyyy').format(d);
      case 'week':
        return '${s.t('Semaine', 'Week')} ${_isoWeekNumber(d)} (${d.year})';
      case 'month':
        return DateFormat('MM / yyyy').format(d);
      case 'year':
        return '${s.t('Année', 'Year')} ${d.year}';
      default:
        return s.all;
    }
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025, 1, 1),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _customRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 7)),
            end: now,
          ),
    );
    if (picked != null) {
      setState(() {
        _customRange = picked;
        _period = 'custom';
      });
    }
  }

  Future<void> _doLogin() async {
    final pwd = _pwdCtrl.text.trim();
    if (pwd.isEmpty) return;
    FocusScope.of(context).unfocus();
    await widget.controller.login(pwd, rememberMe: _rememberMe);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final p = widget.controller.palette;
        final s = widget.controller.strings;

        if (!widget.controller.authenticated) {
          return _buildLoginScaffold(p, s);
        }
        return _buildDashboardScaffold(p, s);
      },
    );
  }

  Widget _buildLoginScaffold(AdminPalette p, dynamic s) {
    return Scaffold(
      backgroundColor: p.scaffoldBg,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: p.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'PRO',
                style: TextStyle(
                  color: p.onPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              s.appTitle,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color: p.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('admin_theme_toggle'),
            tooltip: p.isDark ? 'Light' : 'Dark',
            icon: Icon(
              p.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: p.primaryStrong,
            ),
            onPressed: widget.controller.toggleThemeMode,
          ),
          TextButton(
            key: const Key('admin_lang_toggle'),
            onPressed: widget.controller.toggleLanguage,
            child: Text(
              widget.controller.lang.name.toUpperCase(),
              style: TextStyle(
                color: p.primaryStrong,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: p.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'CITY TAXIS & TAXI DRIVE • ADMIN',
                    style: TextStyle(
                      color: p.onPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.loginTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.loginSub,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 12.8,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                if (widget.controller.error != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: const Color(0x22EF4444),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEF4444)),
                    ),
                    child: Text(
                      widget.controller.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                TextField(
                  controller: _pwdCtrl,
                  obscureText: _obscurePwd,
                  onSubmitted: (_) => _doLogin(),
                  style: TextStyle(color: p.textPrimary),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: p.surfaceSub,
                    hintText: s.passwordHint,
                    hintStyle: TextStyle(color: p.textMuted),
                    prefixIcon:
                        Icon(Icons.lock_outline_rounded, color: p.primaryStrong),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePwd
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        color: p.textMuted,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePwd = !_obscurePwd),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: p.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: p.primary, width: 1.6),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => setState(() => _rememberMe = !_rememberMe),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: (v) =>
                              setState(() => _rememberMe = v ?? true),
                          activeColor: p.primaryStrong,
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: Text(
                            s.rememberSession,
                            style: TextStyle(fontSize: 12.5, color: p.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: p.primary,
                      foregroundColor: p.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: widget.controller.loading ? null : _doLogin,
                    child: widget.controller.loading
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: p.onPrimary,
                            ),
                          )
                        : Text(
                            s.signIn,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14.5,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardScaffold(AdminPalette p, dynamic s) {
    final allForKpi = _brandFilter == null
        ? widget.controller.submissions
        : widget.controller.submissions
            .where((x) => x.brand == _brandFilter)
            .toList();
    final filtered = _filteredSubmissions();
    final now = DateTime.now();
    final curWeek = _isoWeekNumber(now);
    final todayCount = allForKpi
        .where((x) => x.parsedDate != null && _isSameDay(x.parsedDate!, now))
        .length;
    final weekCount = allForKpi
        .where((x) =>
            x.parsedDate != null &&
            x.parsedDate!.year == now.year &&
            _isoWeekNumber(x.parsedDate!) == curWeek)
        .length;
    final monthCount = allForKpi
        .where((x) =>
            x.parsedDate != null &&
            x.parsedDate!.year == now.year &&
            x.parsedDate!.month == now.month)
        .length;
    final quoteCount = allForKpi.where((x) => x.isQuote).length;
    final bookCount = allForKpi.length - quoteCount;
    final newCount = widget.controller.newCount;

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: p.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'PRO',
                style: TextStyle(
                  color: p.onPrimary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        s.appTitle,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: p.textPrimary,
                        ),
                      ),
                      if (newCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAB308),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$newCount',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (widget.controller.lastSyncedAt != null)
                    Text(
                      'Sync ${DateFormat('HH:mm:ss').format(widget.controller.lastSyncedAt!)}',
                      style: TextStyle(fontSize: 10, color: p.textMuted),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: widget.controller.autoRefresh
                ? s.autoRefreshOn
                : s.autoRefreshOff,
            icon: Icon(
              widget.controller.autoRefresh
                  ? Icons.sync_rounded
                  : Icons.sync_disabled_rounded,
              color: widget.controller.autoRefresh
                  ? const Color(0xFF22C55E)
                  : p.textMuted,
              size: 20,
            ),
            onPressed: widget.controller.toggleAutoRefresh,
          ),
          IconButton(
            key: const Key('admin_theme_toggle'),
            tooltip: p.isDark ? 'Light' : 'Dark',
            icon: Icon(
              p.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: p.primaryStrong,
              size: 20,
            ),
            onPressed: widget.controller.toggleThemeMode,
          ),
          IconButton(
            tooltip: 'CSV',
            icon: Icon(Icons.download_rounded, color: p.primaryStrong, size: 20),
            onPressed: () {
              final csv = AdminSubmission.toCsv(filtered);
              Clipboard.setData(ClipboardData(text: csv));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.csvCopied)),
              );
            },
          ),
          IconButton(
            tooltip: widget.controller.lang.name.toUpperCase(),
            icon: Text(
              widget.controller.lang.name.toUpperCase(),
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            onPressed: widget.controller.toggleLanguage,
          ),
          IconButton(
            tooltip: s.logout,
            icon: const Icon(Icons.logout_rounded,
                color: Color(0xFFEF4444), size: 20),
            onPressed: widget.controller.logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: p.primaryStrong,
        onRefresh: () => widget.controller.refreshSubmissions(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 40),
          children: [
            // Brand Scope Selector (All / City Taxis / Taxi Drive)
            Row(
              children: [
                _ScopePill(
                  palette: p,
                  label: '${s.all} (${widget.controller.submissions.length})',
                  selected: _brandFilter == null,
                  onTap: () => setState(() => _brandFilter = null),
                ),
                const SizedBox(width: 6),
                _ScopePill(
                  palette: p,
                  label:
                      'City Taxis (${widget.controller.submissions.where((x) => x.brand == TaxiSourceBrand.cityTaxis).length})',
                  selected: _brandFilter == TaxiSourceBrand.cityTaxis,
                  onTap: () =>
                      setState(() => _brandFilter = TaxiSourceBrand.cityTaxis),
                ),
                const SizedBox(width: 6),
                _ScopePill(
                  palette: p,
                  label:
                      'Taxi Drive (${widget.controller.submissions.where((x) => x.brand == TaxiSourceBrand.taxiDrive).length})',
                  selected: _brandFilter == TaxiSourceBrand.taxiDrive,
                  onTap: () =>
                      setState(() => _brandFilter = TaxiSourceBrand.taxiDrive),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 6 KPI Cards
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.55,
              children: [
                _KpiBox(palette: p, value: '${allForKpi.length}', label: s.total),
                _KpiBox(palette: p, value: '$todayCount', label: s.today),
                _KpiBox(palette: p, value: '$weekCount', label: s.week),
                _KpiBox(palette: p, value: '$monthCount', label: s.month),
                _KpiBox(palette: p, value: '$bookCount', label: s.bookings),
                _KpiBox(palette: p, value: '$quoteCount', label: s.quotes),
              ],
            ),
            const SizedBox(height: 12),

            // Search & Filter Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: p.surfaceSub,
                      hintText: s.searchHint,
                      hintStyle: TextStyle(color: p.textMuted, fontSize: 13),
                      prefixIcon: Icon(Icons.search_rounded,
                          color: p.primaryStrong, size: 19),
                      isDense: true,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: p.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: p.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipPill(
                          palette: p,
                          label: s.all,
                          selected: _period == 'all',
                          onTap: () => setState(() => _period = 'all'),
                        ),
                        _FilterChipPill(
                          palette: p,
                          label: s.today,
                          selected: _period == 'today',
                          onTap: () => setState(() => _period = 'today'),
                        ),
                        _FilterChipPill(
                          palette: p,
                          label: s.yesterday,
                          selected: _period == 'yesterday',
                          onTap: () => setState(() => _period = 'yesterday'),
                        ),
                        _FilterChipPill(
                          palette: p,
                          label: s.week,
                          selected: _period == 'week',
                          onTap: () => setState(() => _period = 'week'),
                        ),
                        _FilterChipPill(
                          palette: p,
                          label: s.month,
                          selected: _period == 'month',
                          onTap: () => setState(() => _period = 'month'),
                        ),
                        _FilterChipPill(
                          palette: p,
                          label: s.year,
                          selected: _period == 'year',
                          onTap: () => setState(() => _period = 'year'),
                        ),
                        _FilterChipPill(
                          palette: p,
                          label: _period == 'custom' && _customRange != null
                              ? '${DateFormat('dd/MM').format(_customRange!.start)}–${DateFormat('dd/MM').format(_customRange!.end)}'
                              : s.customDates,
                          selected: _period == 'custom',
                          onTap: _pickCustomRange,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipPill(
                          palette: p,
                          label: s.all,
                          selected: _typeFilter == 'all',
                          onTap: () => setState(() => _typeFilter = 'all'),
                        ),
                        _FilterChipPill(
                          palette: p,
                          label: s.bookings,
                          selected: _typeFilter == 'reservation',
                          onTap: () =>
                              setState(() => _typeFilter = 'reservation'),
                        ),
                        _FilterChipPill(
                          palette: p,
                          label: s.quotes,
                          selected: _typeFilter == 'devis',
                          onTap: () => setState(() => _typeFilter = 'devis'),
                        ),
                        const SizedBox(width: 8),
                        ...['all', ...AdminSubmission.allStatuses].map(
                          (st) => _FilterChipPill(
                            palette: p,
                            label: st == 'all' ? 'Statut: ${s.all}' : st,
                            selected: _statusFilter == st,
                            accentSecondary: true,
                            onTap: () => setState(() => _statusFilter = st),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterChipPill(
                                palette: p,
                                label: s.groupList,
                                selected: _grouping == 'none',
                                accentSecondary: true,
                                onTap: () => setState(() => _grouping = 'none'),
                              ),
                              _FilterChipPill(
                                palette: p,
                                label: s.groupDay,
                                selected: _grouping == 'day',
                                accentSecondary: true,
                                onTap: () => setState(() => _grouping = 'day'),
                              ),
                              _FilterChipPill(
                                palette: p,
                                label: s.groupWeek,
                                selected: _grouping == 'week',
                                accentSecondary: true,
                                onTap: () => setState(() => _grouping = 'week'),
                              ),
                              _FilterChipPill(
                                palette: p,
                                label: s.groupMonth,
                                selected: _grouping == 'month',
                                accentSecondary: true,
                                onTap: () =>
                                    setState(() => _grouping = 'month'),
                              ),
                              _FilterChipPill(
                                palette: p,
                                label: s.groupYear,
                                selected: _grouping == 'year',
                                accentSecondary: true,
                                onTap: () => setState(() => _grouping = 'year'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${filtered.length}',
                        style: TextStyle(
                          color: p.primaryStrong,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (widget.controller.loading &&
                widget.controller.submissions.isEmpty)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(color: p.primaryStrong),
                ),
              )
            else if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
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
              ..._buildSubmissionWidgets(p, filtered),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSubmissionWidgets(
    AdminPalette p,
    List<AdminSubmission> list,
  ) {
    if (_grouping == 'none') {
      return list.map((sub) => _buildCard(p, sub)).toList();
    }
    final groups = <String, List<AdminSubmission>>{};
    for (final item in list) {
      final k = _groupKey(item);
      groups.putIfAbsent(k, () => []).add(item);
    }

    final widgets = <Widget>[];
    groups.forEach((key, items) {
      widgets.add(
        Container(
          margin: const EdgeInsets.only(top: 6, bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border(
              left: BorderSide(color: p.primaryStrong, width: 3.5),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  key,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(
                    color: p.primaryStrong,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      widgets.addAll(items.map((sub) => _buildCard(p, sub)));
    });
    return widgets;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Nouveau':
        return const Color(0xFFD97706);
      case 'Contacté':
        return const Color(0xFF2563EB);
      case 'Confirmé':
        return const Color(0xFF16A34A);
      case 'Terminé':
        return const Color(0xFF64748B);
      case 'Annulé':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFD4AF37);
    }
  }

  Widget _buildCard(AdminPalette p, AdminSubmission sub) {
    final s = widget.controller.strings;
    final isCity = sub.brand == TaxiSourceBrand.cityTaxis;
    final statusCol = _statusColor(sub.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: isCity
                      ? const Color(0xFFE8C88A)
                      : const Color(0xFFEBA43C),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  sub.brand.shortBadge,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  sub.requestType.toUpperCase(),
                  style: TextStyle(
                    color: p.isDark ? p.primary : p.secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  sub.timestamp,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: p.surfaceSub,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusCol),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: AdminSubmission.allStatuses.contains(sub.status)
                        ? sub.status
                        : 'Nouveau',
                    dropdownColor: p.surface,
                    isDense: true,
                    iconEnabledColor: statusCol,
                    style: TextStyle(
                      color: statusCol,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                    items: AdminSubmission.allStatuses
                        .map((st) => DropdownMenuItem(
                              value: st,
                              child: Text(st),
                            ))
                        .toList(),
                    onChanged: (val) async {
                      if (val == null || val == sub.status) return;
                      final ok =
                          await widget.controller.updateStatus(sub, val);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok ? s.statusSaved : s.statusError),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            sub.clientName,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (sub.cleanPhone.isNotEmpty)
                _ActionMiniBtn(
                  icon: Icons.call_rounded,
                  label: sub.phone,
                  bg: const Color(0xFF2563EB),
                  onTap: () =>
                      AdminApiService.openPhoneCall(phone: sub.cleanPhone),
                ),
              if (sub.whatsappPhone.isNotEmpty)
                _ActionMiniBtn(
                  icon: Icons.chat_rounded,
                  label: 'WhatsApp',
                  bg: const Color(0xFF16A34A),
                  onTap: () => AdminApiService.openWhatsApp(
                    'Bonjour ${sub.clientName}, concernant votre demande avec ${sub.brand.name}...',
                    phoneDigits: sub.whatsappPhone,
                  ),
                ),
              if (sub.email.isNotEmpty)
                _ActionMiniBtn(
                  icon: Icons.email_rounded,
                  label: 'E-mail',
                  bg: const Color(0xFF334155),
                  onTap: () => AdminApiService.openEmail(
                    to: sub.email,
                    subject: 'Votre demande ${sub.brand.name}',
                  ),
                ),
              _ActionMiniBtn(
                icon: Icons.copy_rounded,
                label: s.t('Copier', 'Copy'),
                bg: const Color(0xFF475569),
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: sub.buildCopySummary()),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.copied)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (sub.pickupAddress.isNotEmpty)
                _DetailChip(
                  palette: p,
                  label: s.t('Départ', 'Pickup'),
                  value: sub.pickupAddress,
                  highlight: true,
                ),
              if (sub.pickupCity.isNotEmpty)
                _DetailChip(
                  palette: p,
                  label: s.t('Ville', 'City'),
                  value: sub.pickupCity,
                  highlight: true,
                ),
              if (sub.destination.isNotEmpty)
                _DetailChip(
                  palette: p,
                  label: 'Destination',
                  value: sub.destination,
                  highlight: true,
                ),
              if (sub.rideDate.isNotEmpty || sub.rideTime.isNotEmpty)
                _DetailChip(
                  palette: p,
                  label: s.t('Date / Heure', 'Date / Time'),
                  value: '${sub.rideDate} ${sub.rideTime}'.trim(),
                  highlight: true,
                ),
              if (sub.vehicle.isNotEmpty)
                _DetailChip(
                  palette: p,
                  label: s.t('Véhicule', 'Vehicle'),
                  value: sub.vehicle,
                ),
              if (sub.passengers.isNotEmpty)
                _DetailChip(palette: p, label: 'Pax', value: sub.passengers),
              if (sub.tripType.isNotEmpty)
                _DetailChip(
                  palette: p,
                  label: s.t('Trajet', 'Trip'),
                  value: sub.tripType,
                ),
              if (sub.rideCategory.isNotEmpty)
                _DetailChip(
                  palette: p,
                  label: s.t('Course', 'Category'),
                  value: sub.rideCategory,
                ),
              if (sub.flight.isNotEmpty)
                _DetailChip(
                  palette: p,
                  label: s.t('Vol', 'Flight'),
                  value: sub.flight,
                ),
              if (sub.notes.isNotEmpty)
                _DetailChip(palette: p, label: 'Notes', value: sub.notes),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScopePill extends StatelessWidget {
  const _ScopePill({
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

class _KpiBox extends StatelessWidget {
  const _KpiBox({
    required this.palette,
    required this.value,
    required this.label,
  });

  final AdminPalette palette;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: palette.isDark ? palette.primary : palette.secondary,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: palette.textMuted,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
    this.accentSecondary = false,
  });

  final AdminPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool accentSecondary;

  @override
  Widget build(BuildContext context) {
    final activeBg = accentSecondary ? palette.secondary : palette.primary;
    final activeFg = accentSecondary ? Colors.white : palette.onPrimary;

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? activeBg : palette.surfaceSub,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? activeBg : palette.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? activeFg : palette.textMuted,
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionMiniBtn extends StatelessWidget {
  const _ActionMiniBtn({
    required this.icon,
    required this.label,
    required this.bg,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.palette,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final AdminPalette palette;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: highlight ? palette.highlightBg : palette.surfaceSub,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: highlight ? palette.highlightBorder : palette.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: palette.textMuted,
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: highlight ? palette.highlightText : palette.textPrimary,
              fontSize: 11.8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
