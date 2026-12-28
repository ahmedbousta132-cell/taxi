import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';
import '../state/app_controller.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    final lang = controller.lang;
    final isDark = controller.isDarkMode;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
      decoration: BoxDecoration(
        color: p.scaffoldBg,
        border: Border(bottom: BorderSide(color: p.border, width: 0.8)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // City Taxis Official Medallion Logo
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: p.primary.withValues(alpha: 0.75),
                  width: 1.3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: p.primary.withValues(alpha: 0.22),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/app_logo.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: isDark ? p.primary : p.secondary,
                  alignment: Alignment.center,
                  child: Text(
                    BrandPalette.shortBadge,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: isDark ? p.onPrimary : p.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    BrandPalette.brandName,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                      color: p.textPrimary,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          s.available247,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: p.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Light / Dark Mode Toggle Pill
            Tooltip(
              message: isDark ? s.lightModeTooltip : s.darkModeTooltip,
              child: InkWell(
                key: const Key('theme_mode_toggle'),
                onTap: controller.toggleThemeMode,
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: p.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: p.primary.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 16,
                        color: isDark ? p.primary : p.secondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isDark ? s.t('Clair', 'Light') : s.t('Sombre', 'Dark'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? p.primary : p.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),

            // FR / EN Language Switch
            InkWell(
              key: const Key('lang_toggle'),
              onTap: controller.toggleLanguage,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
          ],
        ),
      ),
    );
  }
}
