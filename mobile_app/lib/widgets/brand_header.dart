import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';
import '../state/app_controller.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.controller,
    required this.onOpenAdmin,
  });

  final AppController controller;
  final VoidCallback onOpenAdmin;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final lang = controller.lang;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: p.scaffoldBg,
        border: Border(bottom: BorderSide(color: p.border, width: 0.8)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Dual Brand Switcher Pill — preserves both City Taxis & Taxi Drive identities
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: p.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    _BrandPillOption(
                      label: 'City Taxis',
                      badge: 'CT',
                      selected: controller.brand == TaxiBrand.cityTaxis,
                      activeBg: const Color(0xFF14161D),
                      activeAccent: const Color(0xFFE8C88A),
                      activeText: const Color(0xFFECE7DC),
                      inactiveText: p.textMuted,
                      onTap: () => controller.setBrand(TaxiBrand.cityTaxis),
                    ),
                    _BrandPillOption(
                      label: 'Taxi Drive',
                      badge: 'TD',
                      selected: controller.brand == TaxiBrand.taxiDrive,
                      activeBg: const Color(0xFF123047),
                      activeAccent: const Color(0xFFEBA43C),
                      activeText: Colors.white,
                      inactiveText: p.textMuted,
                      onTap: () => controller.setBrand(TaxiBrand.taxiDrive),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),

            // FR / EN Language Switch
            InkWell(
              onTap: controller.toggleLanguage,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.language_rounded, size: 15, color: p.primary),
                    const SizedBox(width: 4),
                    Text(
                      lang.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Admin Pro Portal Button
            Tooltip(
              message: controller.strings.adminPro,
              child: InkWell(
                onTap: onOpenAdmin,
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: p.accentSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.primary.withValues(alpha: 0.45)),
                      ),
                      child: Icon(
                        Icons.admin_panel_settings_rounded,
                        size: 18,
                        color: p.isDark ? p.primary : p.secondary,
                      ),
                    ),
                    if (controller.adminAuthenticated)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            shape: BoxShape.circle,
                            border: Border.all(color: p.scaffoldBg, width: 1.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandPillOption extends StatelessWidget {
  const _BrandPillOption({
    required this.label,
    required this.badge,
    required this.selected,
    required this.activeBg,
    required this.activeAccent,
    required this.activeText,
    required this.inactiveText,
    required this.onTap,
  });

  final String label;
  final String badge;
  final bool selected;
  final Color activeBg;
  final Color activeAccent;
  final Color activeText;
  final Color inactiveText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            border: selected
                ? Border.all(color: activeAccent.withValues(alpha: 0.6), width: 1)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: selected ? activeAccent : inactiveText.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    color: selected ? const Color(0xFF0A0A0C) : inactiveText,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? activeText : inactiveText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
