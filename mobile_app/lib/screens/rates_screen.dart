import 'package:material_ui/material_ui.dart';

import '../core/taxi_data.dart';
import '../state/app_controller.dart';

class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  int _mode = 0; // 0 = Airport Forfaits, 1 = Local Meter Calculator
  String _search = '';
  bool _genevaCity = false;
  bool _electric = false;

  // Calculator state
  double _distanceKm = 8;
  bool _insideCity = true;
  bool _nightOrHoliday = false;
  int _luggage = 0;
  bool _calcElectric = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;
    final isFr = s.isFr;

    final filteredForfaits = TaxiData.airportForfaits.where((f) {
      if (_search.trim().isEmpty) return true;
      final q = _search.toLowerCase().trim();
      return f.zoneFr.toLowerCase().contains(q) ||
          f.zoneEn.toLowerCase().contains(q) ||
          f.towns.any((t) => t.toLowerCase().contains(q));
    }).toList();

    final estimate = TaxiData.estimateLocalMeter(
      km: _distanceKm,
      insideCity: _insideCity,
      nightOrHoliday: _nightOrHoliday,
      luggageCount: _luggage,
      electricDiscount: _calcElectric,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
      children: [
        // Banner with official Geneva Airport image
        Container(
          height: 126,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.primary.withValues(alpha: 0.35)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/geneva_airport.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(color: p.surfaceElevated),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.82),
                      Colors.black.withValues(alpha: 0.42),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      s.ratesTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.ratesSub,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 12.2,
                        height: 1.35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Segmented toggle: Forfaits | Calculateur
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              _SegmentButton(
                label: s.tabForfaits,
                selected: _mode == 0,
                activeColor: p.primary,
                activeText: p.onPrimary,
                inactiveText: p.textMuted,
                onTap: () => setState(() => _mode = 0),
              ),
              _SegmentButton(
                label: s.tabCalculator,
                selected: _mode == 1,
                activeColor: p.primary,
                activeText: p.onPrimary,
                inactiveText: p.textMuted,
                onTap: () => setState(() => _mode = 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_mode == 0) ...[
          // Search town input
          TextField(
            onChanged: (v) => setState(() => _search = v),
            style: TextStyle(color: p.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: s.searchTownHint,
              prefixIcon: Icon(Icons.search_rounded, color: p.primary),
            ),
          ),
          const SizedBox(height: 10),

          // Live price modifiers
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                selected: _genevaCity,
                onSelected: (v) => setState(() => _genevaCity = v),
                selectedColor: p.accentSoft,
                checkmarkColor: p.primaryStrong,
                side: BorderSide(color: _genevaCity ? p.primary : p.border),
                label: Text(
                  s.genevaCityPlus10,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
              ),
              FilterChip(
                selected: _electric,
                onSelected: (v) => setState(() => _electric = v),
                selectedColor: const Color(0x2222C55E),
                checkmarkColor: const Color(0xFF16A34A),
                side: BorderSide(
                  color: _electric ? const Color(0xFF22C55E) : p.border,
                ),
                label: Text(
                  s.electricMinus10,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Forfait cards
          ...filteredForfaits.map((f) {
            final computed = f.computePrice(
              genevaCity: _genevaCity,
              electric: _electric,
            );
            final priceLabel = f.isLocalRange
                ? (f.priceRangeLabel ?? '15 – 25 CHF')
                : '${s.fromPrice} $computed CHF';

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isFr ? f.zoneFr : f.zoneEn,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isFr ? f.descFr : f.descEn,
                              style: TextStyle(
                                fontSize: 12,
                                color: p.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: p.accentSoft,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: p.primary.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Text(
                          priceLabel,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: p.isDark ? p.primary : p.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: f.towns.map((town) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.surfaceElevated,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.border),
                        ),
                        child: Text(
                          town,
                          style: TextStyle(
                            fontSize: 11,
                            color: p.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.isDark ? p.primary : p.secondary,
                        side: BorderSide(color: p.primary.withValues(alpha: 0.6)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      onPressed: () {
                        final defaultTown = f.towns.first;
                        final dest = f.isLocalRange
                            ? 'Nyon'
                            : (_genevaCity ? 'Genève Ville' : 'Aéroport de Genève (GVA)');
                        final note = f.isLocalRange
                            ? 'Course locale Nyon ($priceLabel)'
                            : 'Forfait ${f.zoneFr} → $dest ($priceLabel${_electric ? ', Véhicule électrique -10%' : ''})';
                        widget.controller.jumpToBooking(
                          pickupCity: defaultTown,
                          destination: dest,
                          notes: note,
                        );
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: Text(
                        s.reserveForfait,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ] else ...[
          // Official Meter Calculator Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.calcDistance,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_distanceKm.round()} km',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: p.primaryStrong,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _distanceKm,
                  min: 1,
                  max: 80,
                  divisions: 79,
                  activeColor: p.primary,
                  onChanged: (v) => setState(() => _distanceKm = v),
                ),
                const SizedBox(height: 8),

                // Inside vs Outside city
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        selected: _insideCity,
                        onSelected: (_) => setState(() => _insideCity = true),
                        selectedColor: p.accentSoft,
                        label: Text(
                          s.calcInsideCity,
                          style: TextStyle(
                              fontSize: 11.5,
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        selected: !_insideCity,
                        onSelected: (_) => setState(() => _insideCity = false),
                        selectedColor: p.accentSoft,
                        label: Text(
                          s.calcOutsideCity,
                          style: TextStyle(
                              fontSize: 11.5,
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: p.primary,
                  title: Text(
                    s.calcNightTariff,
                    style: TextStyle(fontSize: 13, color: p.textPrimary),
                  ),
                  value: _nightOrHoliday,
                  onChanged: (v) => setState(() => _nightOrHoliday = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: const Color(0xFF22C55E),
                  title: Text(
                    s.electricMinus10,
                    style: TextStyle(fontSize: 13, color: p.textPrimary),
                  ),
                  value: _calcElectric,
                  onChanged: (v) => setState(() => _calcElectric = v),
                ),
                const SizedBox(height: 6),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.calcLuggage,
                        style: TextStyle(fontSize: 12.8, color: p.textPrimary),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: _luggage > 0
                          ? () => setState(() => _luggage--)
                          : null,
                      icon: const Icon(Icons.remove_rounded, size: 18),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '$_luggage',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: _luggage < 15
                          ? () => setState(() => _luggage++)
                          : null,
                      icon: const Icon(Icons.add_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Estimate Result Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.isDark ? p.surfaceElevated : p.secondary,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.primary.withValues(alpha: 0.6)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        s.calcEstimateLabel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: p.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '~ ${estimate.toStringAsFixed(2)} CHF',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.calcOfficialNote,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.2,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      widget.controller.jumpToBooking(
                        pickupCity: 'Nyon',
                        notes:
                            'Estimation calculateur : ${_distanceKm.round()} km (~${estimate.toStringAsFixed(2)} CHF${_nightOrHoliday ? ', tarif nuit' : ''}${_luggage > 0 ? ', $_luggage bagage(s)' : ''}${_calcElectric ? ', électrique -10%' : ''})',
                      );
                    },
                    icon: const Icon(Icons.local_taxi_rounded, size: 18),
                    label: Text(s.bookEstimate),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.activeText,
    required this.inactiveText,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final Color activeText;
  final Color inactiveText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selected ? activeText : inactiveText,
            ),
          ),
        ),
      ),
    );
  }
}
