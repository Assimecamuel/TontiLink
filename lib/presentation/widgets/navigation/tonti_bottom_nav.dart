import 'package:flutter/material.dart' hide Text;
import '../../../core/i18n/tonti_text.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/public_palette.dart';
import '../../../core/theme/tonti_colors.dart';

/// Barre de navigation inférieure fixe avec les 4 modules principaux
/// et un bouton « Plus » (+) ouvrant un panneau Accordéon pour les autres services.
class TontiBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final String activeRole;

  const TontiBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.activeRole = 'Président',
  });

  void _showMoreModulesModal(BuildContext context) {
    showResponsiveBottomSheet<void>(
      context: context,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(
          20,
          24,
          20,
          20 + MediaQuery.viewPaddingOf(ctx).bottom,
        ),
        decoration: BoxDecoration(
          color: TontiColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [TontiColors.elevatedShadow],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: TontiColors.goldSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.grid_view_rounded, color: TontiColors.darkGold, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr('Autres modules & services'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: TontiColors.textPrimary),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: TontiColors.border),
            const SizedBox(height: 16),
            // Colonnes selon la largeur : 1 colonne sur très petit écran
            // (libellés entiers), 2 sinon. La hauteur suit le contenu.
            ResponsiveGrid(
              minTileWidth: 150,
              maxColumns: 2,
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildMoreModuleCard(ctx, 3, 'Distributions', Icons.sync_alt_rounded),
                _buildMoreModuleCard(ctx, 4, tr('Caisse & Trésorier'), Icons.savings_outlined),
                _buildMoreModuleCard(ctx, 5, tr('Prêts & Entraide'), Icons.handshake_outlined),
                _buildMoreModuleCard(ctx, 6, tr('Réunions'), Icons.groups_outlined),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreModuleCard(BuildContext context, int index, String label, IconData icon) {
    final isSelected = selectedIndex == index;
    return Material(
      color: isSelected ? TontiColors.goldSoft : TontiColors.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          onDestinationSelected(index);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? TontiColors.primaryGold : TontiColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: isSelected ? TontiColors.darkGold : TontiColors.textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? TontiColors.darkGold : TontiColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final isMoreActive = selectedIndex == 3 || selectedIndex == 4 || selectedIndex == 5 || selectedIndex == 6;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      // SafeArea : la barre ne passe jamais sous l'indicateur de geste (iOS)
      // ni sous la barre de navigation Android.
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            children: [
              Expanded(
                child: _buildNavItem(context, 0, tr('bn_home'), Icons.dashboard_outlined, Icons.dashboard),
              ),
              Expanded(
                child: _buildNavItem(context, 1, tr('bn_tontines'), Icons.account_balance_outlined, Icons.account_balance),
              ),
              Expanded(
                child: _buildNavItem(context, 2, tr('bn_contrib'), Icons.payments_outlined, Icons.payments),
              ),
              // Bouton Plus (+) avec panneau accordéon
              Expanded(
                child: InkWell(
                  onTap: () => _showMoreModulesModal(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isMoreActive ? p.gold : p.goldSoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: isMoreActive ? Colors.white : p.goldText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr('Plus'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isMoreActive ? FontWeight.w800 : FontWeight.w500,
                            color: isMoreActive ? p.gold : p.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _buildNavItem(context, 7, tr('bn_profile'), Icons.person_outline, Icons.person),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, String label, IconData icon, IconData activeIcon) {
    final isSelected = selectedIndex == index;
    final p = Pal.of(context);

    return InkWell(
      onTap: () => onDestinationSelected(index),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 20,
              color: isSelected ? p.gold : p.muted,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? p.gold : p.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
