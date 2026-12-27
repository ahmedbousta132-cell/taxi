import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';
import '../core/taxi_data.dart';
import '../services/taxi_api_service.dart';
import '../state/app_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  void _openAllCommunesSheet(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    String query = '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final filtered = TaxiData.allCommunes.where((c) {
            if (query.trim().isEmpty) return true;
            return c.name.toLowerCase().contains(query.toLowerCase().trim());
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            minChildSize: 0.45,
            maxChildSize: 0.92,
            builder: (_, scrollCtrl) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.nearbyTitle,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: (v) => setModalState(() => query = v),
                    style: TextStyle(color: p.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: s.searchTownHint,
                      prefixIcon: Icon(Icons.search_rounded, color: p.primary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollCtrl,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          Divider(color: p.border, height: 1),
                      itemBuilder: (_, i) {
                        final town = filtered[i];
                        final isAirport = town.name == 'Genève Aéroport';
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          leading: Icon(
                            isAirport
                                ? Icons.flight_takeoff_rounded
                                : Icons.location_on_rounded,
                            color: p.primary,
                          ),
                          title: Text(
                            town.name,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          subtitle: Text(
                            isAirport
                                ? s.t('Transferts privés depuis GVA',
                                    'Private transfers from GVA')
                                : '${s.fromPrice} ${town.gvaPriceChf} CHF → GVA',
                            style: TextStyle(color: p.textMuted, fontSize: 12),
                          ),
                          trailing: Icon(Icons.arrow_forward_ios_rounded,
                              size: 14, color: p.textMuted),
                          onTap: () {
                            Navigator.of(ctx).pop();
                            controller.jumpToBooking(
                              pickupCity: town.name,
                              destination: isAirport
                                  ? 'Nyon'
                                  : 'Aéroport de Genève (GVA)',
                              notes: isAirport
                                  ? 'Transfert depuis Genève Aéroport'
                                  : 'Forfait ${town.name} → GVA (dès ${town.gvaPriceChf} CHF)',
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    final isFr = s.isFr;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
      children: [
        // 1. City Taxis Signature Hero Card (adapts cleanly to Dark & Light Mode)
        _HeroCard(controller: controller),
        const SizedBox(height: 18),

        // 2. Quick Actions Row
        Row(
          children: [
            _QuickActionTile(
              palette: p,
              icon: Icons.flight_takeoff_rounded,
              label: s.airportRates,
              onTap: () => controller.setTab(2),
            ),
            const SizedBox(width: 10),
            _QuickActionTile(
              palette: p,
              icon: Icons.request_quote_rounded,
              label: s.getQuote,
              onTap: () => controller.setTab(3),
            ),
            const SizedBox(width: 10),
            _QuickActionTile(
              palette: p,
              icon: Icons.phone_in_talk_rounded,
              label: s.call247,
              onTap: () => TaxiApiService.openPhoneCall(),
            ),
            const SizedBox(width: 10),
            _QuickActionTile(
              palette: p,
              icon: Icons.chat_rounded,
              label: s.whatsappDirect,
              accentOverride: p.whatsappGreen,
              onTap: () => TaxiApiService.openWhatsApp(
                isFr
                    ? 'Bonjour City Taxis, je souhaite réserver un taxi.'
                    : 'Hello City Taxis, I would like to book a taxi.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // 3. Nearby — All 49 City Taxis Communes
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _SectionHeader(
                palette: p,
                eyebrow: s.nearbyEyebrow,
                title: s.nearbyTitle,
              ),
            ),
            TextButton(
              onPressed: () => _openAllCommunesSheet(context),
              child: Text(
                s.seeAllTowns,
                style: TextStyle(
                  color: p.primaryStrong,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 12,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final town = TaxiData.allCommunes[idx];
              return ActionChip(
                avatar: Icon(
                  town.name == 'Genève Aéroport'
                      ? Icons.flight_takeoff_rounded
                      : Icons.location_on_rounded,
                  size: 15,
                  color: p.primaryStrong,
                ),
                label: Text(
                  town.name,
                  style: TextStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                backgroundColor: p.surface,
                side: BorderSide(color: p.border),
                onPressed: () {
                  final isAir = town.name == 'Genève Aéroport';
                  controller.jumpToBooking(
                    pickupCity: town.name,
                    destination: isAir ? 'Nyon' : 'Aéroport de Genève (GVA)',
                    notes: isAir
                        ? 'Transfert depuis Genève Aéroport'
                        : 'Forfait ${town.name} → GVA (dès ${town.gvaPriceChf} CHF)',
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        // 4. Fleet Showcase Carousel
        _SectionHeader(
          palette: p,
          eyebrow: s.fleetEyebrow,
          title: s.fleetTitle,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 246,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: TaxiData.fleet.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, idx) {
              final v = TaxiData.fleet[idx];
              return _FleetCard(
                vehicle: v,
                palette: p,
                isFr: isFr,
                ctaLabel: s.bookThisVehicle,
                onSelect: () {
                  if (v.inQuickBooking) {
                    controller.jumpToBooking(vehicle: v.apiValue);
                  } else {
                    controller.jumpToQuote(
                      vehicle: v.apiValue,
                      rideCategory: 'Groupe / Événement',
                    );
                  }
                },
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // 5. Services Grid
        _SectionHeader(
          palette: p,
          eyebrow: s.servicesEyebrow,
          title: s.servicesTitle,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: TaxiData.services.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.24,
          ),
          itemBuilder: (context, idx) {
            final item = TaxiData.services[idx];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => controller.jumpToQuote(
                rideCategory: item.defaultCategory,
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: p.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        item.icon,
                        size: 20,
                        color: p.isDark ? p.primary : p.secondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      isFr ? item.titleFr : item.titleEn,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isFr ? item.descFr : item.descEn,
                      style: TextStyle(
                        fontSize: 11.2,
                        color: p.textMuted,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 22),

        // 6. Payment Methods Strip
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
                  Icon(Icons.credit_card_rounded, color: p.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.paymentsTitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                s.paymentsSub,
                style:
                    TextStyle(fontSize: 12.5, color: p.textMuted, height: 1.4),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  'TWINT',
                  'Apple Pay',
                  'Visa',
                  'Mastercard',
                  'CHF / EUR',
                  'Facture Pro',
                ].map((label) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.surfaceElevated,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: p.border),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 7. Client Reviews
        _SectionHeader(
          palette: p,
          eyebrow: '4.9 ★ GOOGLE',
          title: s.reviewsTitle,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: TaxiData.reviews.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final r = TaxiData.reviews[i];
              return Container(
                width: 270,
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
                      children: [
                        Text(
                          '★' * r.rating,
                          style: TextStyle(
                            color: p.primary,
                            fontSize: 13,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          r.route,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: p.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        '“${isFr ? r.textFr : r.textEn}”',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: p.textPrimary,
                          height: 1.38,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      r.author,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: p.primaryStrong,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        // 8. FAQ Accordion
        _SectionHeader(
          palette: p,
          eyebrow: 'FAQ',
          title: s.faqTitle,
        ),
        const SizedBox(height: 10),
        ...TaxiData.faqs.map(
          (faq) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border),
            ),
            child: Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                iconColor: p.primary,
                collapsedIconColor: p.textMuted,
                title: Text(
                  isFr ? faq.qFr : faq.qEn,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                children: [
                  Text(
                    isFr ? faq.aFr : faq.aEn,
                    style: TextStyle(
                      fontSize: 12.8,
                      color: p.textMuted,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    final isDark = p.isDark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.primary.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              p.heroImage,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: p.surfaceElevated),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          const Color(0xCC060607),
                          const Color(0xE608090C),
                          const Color(0xF7060607),
                        ]
                      : [
                          const Color(0xC8123047),
                          const Color(0xDF123047),
                          const Color(0xF50E2436),
                        ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: p.primary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4ADE80),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            s.available247,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => TaxiApiService.openPhoneCall(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.call_rounded,
                                size: 13, color: p.primary),
                            const SizedBox(width: 5),
                            Text(
                              BrandPalette.phoneDisplay,
                              style: TextStyle(
                                color: p.primary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  s.heroHeadline,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    height: 1.18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  s.heroSub,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => controller.setTab(1),
                        icon: const Icon(Icons.local_taxi_rounded, size: 18),
                        label: Text(s.bookNow),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.whatsappGreen,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => TaxiApiService.openWhatsApp(
                          s.isFr
                              ? 'Bonjour City Taxis, je souhaite réserver une course.'
                              : 'Hello City Taxis, I would like to book a ride.',
                        ),
                        icon: const Icon(Icons.chat_bubble_rounded, size: 17),
                        label: Text(s.whatsappDirect),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
    this.accentOverride,
  });

  final BrandPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? accentOverride;

  @override
  Widget build(BuildContext context) {
    final accent = accentOverride ??
        (palette.isDark ? palette.primary : palette.secondary);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: accent),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.palette,
    required this.eyebrow,
    required this.title,
  });

  final BrandPalette palette;
  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
            color: palette.primaryStrong,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: palette.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _FleetCard extends StatelessWidget {
  const _FleetCard({
    required this.vehicle,
    required this.palette,
    required this.isFr,
    required this.ctaLabel,
    required this.onSelect,
  });

  final FleetVehicle vehicle;
  final BrandPalette palette;
  final bool isFr;
  final String ctaLabel;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 112,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  vehicle.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: palette.surfaceElevated,
                    child: Icon(Icons.directions_car_rounded,
                        size: 40, color: palette.primary),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isFr ? vehicle.badgeFr : vehicle.badgeEn,
                      style: TextStyle(
                        color: palette.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isFr ? vehicle.nameFr : vehicle.nameEn,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: palette.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.people_alt_rounded,
                          size: 13, color: palette.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        vehicle.capacity,
                        style: TextStyle(
                            fontSize: 11,
                            color: palette.textMuted,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.luggage_rounded,
                          size: 13, color: palette.textMuted),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          vehicle.luggage,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11,
                              color: palette.textMuted,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.isDark
                            ? palette.primary
                            : palette.secondary,
                        side: BorderSide(
                            color: palette.primary.withValues(alpha: 0.65)),
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: onSelect,
                      child: Text(
                        ctaLabel,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
