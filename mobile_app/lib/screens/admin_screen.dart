import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../core/brand.dart';
import '../models/submission.dart';
import '../services/taxi_api_service.dart';
import '../state/app_controller.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _pwdCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  bool _obscurePwd = true;

  // Filters
  TaxiBrand? _brandFilter; // null = Both (City Taxis + Taxi Drive)
  String _period = 'all'; // all, today, yesterday, week, month, year, custom
  DateTimeRange? _customRange;
  String _typeFilter = 'all'; // all, reservation, devis, contact
  String _statusFilter = 'all';
  String _grouping = 'none'; // none, day, week, month, year

  @override
  void dispose() {
    _pwdCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  static int _isoWeekNumber(DateTime date) {
    final utc = DateTime.utc(date.year, date.month, date.day);
    final dayNum = utc.weekday;
    final thursday = utc.add(Duration(days: 4 - dayNum));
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
          return '${s.adminToday} (${DateFormat('dd/MM/yyyy').format(d)})';
        }
        if (_isSameDay(d, now.subtract(const Duration(days: 1)))) {
          return '${s.adminYesterday} (${DateFormat('dd/MM/yyyy').format(d)})';
        }
        return DateFormat('dd/MM/yyyy').format(d);
      case 'week':
        return '${s.t('Semaine', 'Week')} ${_isoWeekNumber(d)} (${d.year})';
      case 'month':
        return DateFormat('MM / yyyy').format(d);
      case 'year':
        return '${s.t('Année', 'Year')} ${d.year}';
      default:
        return s.adminAll;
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
    await widget.controller.loginAdmin(pwd);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        const bgDark = Color(0xFF08090C);
        const cardBg = Color(0xFF111319);
        const border = Color(0xFF232732);
        const gold = Color(0xFFD4AF37);

        if (!widget.controller.adminAuthenticated) {
          return Scaffold(
            backgroundColor: bgDark,
            appBar: AppBar(
              backgroundColor: bgDark,
              foregroundColor: Colors.white,
              title: Text(
                s.adminPro,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              actions: [
                TextButton(
                  onPressed: widget.controller.toggleLanguage,
                  child: Text(
                    widget.controller.lang.name.toUpperCase(),
                    style: const TextStyle(
                        color: gold, fontWeight: FontWeight.w800),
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
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: gold,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Text(
                          'ESPACE PRO • CT & TD',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.adminLoginTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.adminLoginSub,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (widget.controller.adminError != null) ...[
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
                            widget.controller.adminError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Color(0xFFFCA5A5), fontSize: 12.5),
                          ),
                        ),
                      ],
                      TextField(
                        controller: _pwdCtrl,
                        obscureText: _obscurePwd,
                        onSubmitted: (_) => _doLogin(),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFF0B0C10),
                          hintText: s.adminPasswordHint,
                          hintStyle: const TextStyle(color: Color(0xFF64748B)),
                          prefixIcon: const Icon(Icons.lock_outline_rounded,
                              color: gold),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePwd
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              color: const Color(0xFF94A3B8),
                            ),
                            onPressed: () =>
                                setState(() => _obscurePwd = !_obscurePwd),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: gold, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gold,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed:
                              widget.controller.adminLoading ? null : _doLogin,
                          child: widget.controller.adminLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.2, color: Colors.black),
                                )
                              : Text(
                                  s.adminSignIn,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900),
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

        // Authenticated Dashboard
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

        return Scaffold(
          backgroundColor: bgDark,
          appBar: AppBar(
            backgroundColor: bgDark,
            foregroundColor: Colors.white,
            titleSpacing: 8,
            title: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: gold,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Text(
                    'PRO',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.adminLoginTitle,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'CSV',
                icon: const Icon(Icons.download_rounded, color: gold),
                onPressed: () {
                  final csv = AdminSubmission.toCsv(filtered);
                  Clipboard.setData(ClipboardData(text: csv));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.adminCsvCopied)),
                  );
                },
              ),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: widget.controller.adminLoading
                    ? null
                    : widget.controller.refreshAdminSubmissions,
              ),
              IconButton(
                tooltip: s.adminLogout,
                icon: const Icon(Icons.logout_rounded, color: Color(0xFFF87171)),
                onPressed: widget.controller.logoutAdmin,
              ),
            ],
          ),
          body: RefreshIndicator(
            color: gold,
            onRefresh: widget.controller.refreshAdminSubmissions,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 40),
              children: [
                // Brand Scope Selector (All / City Taxis / Taxi Drive)
                Row(
                  children: [
                    _AdminScopePill(
                      label: '${s.adminAll} (${widget.controller.submissions.length})',
                      selected: _brandFilter == null,
                      onTap: () => setState(() => _brandFilter = null),
                    ),
                    const SizedBox(width: 6),
                    _AdminScopePill(
                      label:
                          'City Taxis (${widget.controller.submissions.where((x) => x.brand == TaxiBrand.cityTaxis).length})',
                      selected: _brandFilter == TaxiBrand.cityTaxis,
                      onTap: () =>
                          setState(() => _brandFilter = TaxiBrand.cityTaxis),
                    ),
                    const SizedBox(width: 6),
                    _AdminScopePill(
                      label:
                          'Taxi Drive (${widget.controller.submissions.where((x) => x.brand == TaxiBrand.taxiDrive).length})',
                      selected: _brandFilter == TaxiBrand.taxiDrive,
                      onTap: () =>
                          setState(() => _brandFilter = TaxiBrand.taxiDrive),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // KPI Grid (6 metrics matching admin.php)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.55,
                  children: [
                    _KpiBox(value: '${allForKpi.length}', label: s.adminTotal),
                    _KpiBox(value: '$todayCount', label: s.adminToday),
                    _KpiBox(value: '$weekCount', label: s.adminWeek),
                    _KpiBox(value: '$monthCount', label: s.adminMonth),
                    _KpiBox(value: '$bookCount', label: s.adminBookings),
                    _KpiBox(value: '$quoteCount', label: s.adminQuotes),
                  ],
                ),
                const SizedBox(height: 12),

                // Search & Filters Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white, fontSize: 13.5),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFF0B0C10),
                          hintText: s.adminSearchHint,
                          hintStyle: const TextStyle(
                              color: Color(0xFF64748B), fontSize: 13),
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: gold, size: 19),
                          isDense: true,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: gold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Period chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _DarkFilterChip(
                              label: s.adminAll,
                              selected: _period == 'all',
                              onTap: () => setState(() => _period = 'all'),
                            ),
                            _DarkFilterChip(
                              label: s.adminToday,
                              selected: _period == 'today',
                              onTap: () => setState(() => _period = 'today'),
                            ),
                            _DarkFilterChip(
                              label: s.adminYesterday,
                              selected: _period == 'yesterday',
                              onTap: () =>
                                  setState(() => _period = 'yesterday'),
                            ),
                            _DarkFilterChip(
                              label: s.adminWeek,
                              selected: _period == 'week',
                              onTap: () => setState(() => _period = 'week'),
                            ),
                            _DarkFilterChip(
                              label: s.adminMonth,
                              selected: _period == 'month',
                              onTap: () => setState(() => _period = 'month'),
                            ),
                            _DarkFilterChip(
                              label: s.adminYear,
                              selected: _period == 'year',
                              onTap: () => setState(() => _period = 'year'),
                            ),
                            _DarkFilterChip(
                              label: _period == 'custom' && _customRange != null
                                  ? '${DateFormat('dd/MM').format(_customRange!.start)}–${DateFormat('dd/MM').format(_customRange!.end)}'
                                  : s.adminCustom,
                              selected: _period == 'custom',
                              onTap: _pickCustomRange,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Type & Status chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _DarkFilterChip(
                              label: s.adminAll,
                              selected: _typeFilter == 'all',
                              onTap: () => setState(() => _typeFilter = 'all'),
                            ),
                            _DarkFilterChip(
                              label: s.adminBookings,
                              selected: _typeFilter == 'reservation',
                              onTap: () =>
                                  setState(() => _typeFilter = 'reservation'),
                            ),
                            _DarkFilterChip(
                              label: s.adminQuotes,
                              selected: _typeFilter == 'devis',
                              onTap: () =>
                                  setState(() => _typeFilter = 'devis'),
                            ),
                            const SizedBox(width: 8),
                            ...['all', ...AdminSubmission.allStatuses].map(
                              (st) => _DarkFilterChip(
                                label: st == 'all' ? 'Statut: ${s.adminAll}' : st,
                                selected: _statusFilter == st,
                                accentBlue: true,
                                onTap: () =>
                                    setState(() => _statusFilter = st),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Grouping bar + count
                      Row(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _DarkFilterChip(
                                    label: s.adminGroupList,
                                    selected: _grouping == 'none',
                                    accentBlue: true,
                                    onTap: () =>
                                        setState(() => _grouping = 'none'),
                                  ),
                                  _DarkFilterChip(
                                    label: s.adminGroupDay,
                                    selected: _grouping == 'day',
                                    accentBlue: true,
                                    onTap: () =>
                                        setState(() => _grouping = 'day'),
                                  ),
                                  _DarkFilterChip(
                                    label: s.adminGroupWeek,
                                    selected: _grouping == 'week',
                                    accentBlue: true,
                                    onTap: () =>
                                        setState(() => _grouping = 'week'),
                                  ),
                                  _DarkFilterChip(
                                    label: s.adminGroupMonth,
                                    selected: _grouping == 'month',
                                    accentBlue: true,
                                    onTap: () =>
                                        setState(() => _grouping = 'month'),
                                  ),
                                  _DarkFilterChip(
                                    label: s.adminGroupYear,
                                    selected: _grouping == 'year',
                                    accentBlue: true,
                                    onTap: () =>
                                        setState(() => _grouping = 'year'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${filtered.length}',
                            style: const TextStyle(
                              color: gold,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (widget.controller.adminLoading &&
                    widget.controller.submissions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(color: gold),
                    ),
                  )
                else if (filtered.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: border),
                    ),
                    child: Text(
                      s.adminNoResults,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF94A3B8)),
                    ),
                  )
                else
                  ..._buildSubmissionWidgets(filtered),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildSubmissionWidgets(List<AdminSubmission> list) {
    if (_grouping == 'none') {
      return list.map(_buildCard).toList();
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
            color: const Color(0xFF141720),
            borderRadius: BorderRadius.circular(10),
            border: const Border(
              left: BorderSide(color: Color(0xFFD4AF37), width: 3.5),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  key,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0x2ED4AF37),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${items.length}',
                  style: const TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      widgets.addAll(items.map(_buildCard));
    });
    return widgets;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Nouveau':
        return const Color(0xFFFACC15);
      case 'Contacté':
        return const Color(0xFF60A5FA);
      case 'Confirmé':
        return const Color(0xFF4ADE80);
      case 'Terminé':
        return const Color(0xFF94A3B8);
      case 'Annulé':
        return const Color(0xFFF87171);
      default:
        return const Color(0xFFD4AF37);
    }
  }

  Widget _buildCard(AdminSubmission sub) {
    final s = widget.controller.strings;
    final isCity = sub.brand == TaxiBrand.cityTaxis;
    final statusCol = _statusColor(sub.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111319),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF232732)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Brand + Type + Timestamp + Status Dropdown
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
                  isCity ? 'CT' : 'TD',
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
                  color: const Color(0x26D4AF37),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  sub.requestType.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFE8C88A),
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
                  style: const TextStyle(
                      color: Color(0xFF64748B), fontSize: 10.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B0C10),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusCol),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: AdminSubmission.allStatuses.contains(sub.status)
                        ? sub.status
                        : 'Nouveau',
                    dropdownColor: const Color(0xFF161922),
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
                      final ok = await widget.controller
                          .updateSubmissionStatus(sub, val);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok ? s.adminStatusSaved : s.adminStatusError,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Client Name
          Text(
            sub.clientName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),

          // 1-Tap Action Buttons (Call, WhatsApp, Email, Copy)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (sub.cleanPhone.isNotEmpty)
                _ActionMiniBtn(
                  icon: Icons.call_rounded,
                  label: sub.phone,
                  bg: const Color(0xFF2563EB),
                  onTap: () => TaxiApiService.openPhoneCall(phone: sub.cleanPhone),
                ),
              if (sub.whatsappPhone.isNotEmpty)
                _ActionMiniBtn(
                  icon: Icons.chat_rounded,
                  label: 'WhatsApp',
                  bg: const Color(0xFF16A34A),
                  onTap: () => TaxiApiService.openWhatsApp(
                    'Bonjour ${sub.clientName}, concernant votre demande avec ${isCity ? 'City Taxis' : 'Taxi Drive'}...',
                    phoneDigits: sub.whatsappPhone,
                  ),
                ),
              if (sub.email.isNotEmpty)
                _ActionMiniBtn(
                  icon: Icons.email_rounded,
                  label: 'E-mail',
                  bg: const Color(0xFF334155),
                  onTap: () => TaxiApiService.openEmail(
                    to: sub.email,
                    subject:
                        'Votre demande ${isCity ? 'City Taxis' : 'Taxi Drive'}',
                  ),
                ),
              _ActionMiniBtn(
                icon: Icons.copy_rounded,
                label: s.t('Copier', 'Copy'),
                bg: const Color(0xFF1E293B),
                onTap: () {
                  Clipboard.setData(
                      ClipboardData(text: sub.buildCopySummary()));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.adminCopied)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Info details grid
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (sub.pickupAddress.isNotEmpty)
                _DetailChip(
                  label: s.t('Départ', 'Pickup'),
                  value: sub.pickupAddress,
                  highlight: true,
                ),
              if (sub.pickupCity.isNotEmpty)
                _DetailChip(
                  label: s.t('Ville', 'City'),
                  value: sub.pickupCity,
                  highlight: true,
                ),
              if (sub.destination.isNotEmpty)
                _DetailChip(
                  label: 'Destination',
                  value: sub.destination,
                  highlight: true,
                ),
              if (sub.rideDate.isNotEmpty || sub.rideTime.isNotEmpty)
                _DetailChip(
                  label: s.t('Date / Heure', 'Date / Time'),
                  value: '${sub.rideDate} ${sub.rideTime}'.trim(),
                  highlight: true,
                ),
              if (sub.vehicle.isNotEmpty)
                _DetailChip(label: s.vehicleLabel, value: sub.vehicle),
              if (sub.passengers.isNotEmpty)
                _DetailChip(label: 'Pax', value: sub.passengers),
              if (sub.tripType.isNotEmpty)
                _DetailChip(label: s.t('Trajet', 'Trip'), value: sub.tripType),
              if (sub.rideCategory.isNotEmpty)
                _DetailChip(
                    label: s.t('Course', 'Category'), value: sub.rideCategory),
              if (sub.flight.isNotEmpty)
                _DetailChip(label: s.t('Vol', 'Flight'), value: sub.flight),
              if (sub.notes.isNotEmpty)
                _DetailChip(label: 'Notes', value: sub.notes),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminScopePill extends StatelessWidget {
  const _AdminScopePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
            color: selected
                ? const Color(0xFFD4AF37)
                : const Color(0xFF141720),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? const Color(0xFFD4AF37)
                  : const Color(0xFF232732),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? Colors.black : const Color(0xFFCBD5E1),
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
  const _KpiBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF111319),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1F232D)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFE8C88A),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkFilterChip extends StatelessWidget {
  const _DarkFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.accentBlue = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool accentBlue;

  @override
  Widget build(BuildContext context) {
    final activeBg =
        accentBlue ? const Color(0xFF2563EB) : const Color(0xFFD4AF37);
    final activeFg = accentBlue ? Colors.white : Colors.black;

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? activeBg : const Color(0xFF161922),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? activeBg : const Color(0xFF262C3B),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? activeFg : const Color(0xFF94A3B8),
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
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFF111520) : const Color(0xFF0B0C10),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: highlight ? const Color(0xFF2A3346) : const Color(0xFF181C26),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: highlight ? const Color(0xFF38BDF8) : const Color(0xFFF1F5F9),
              fontSize: 11.8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
