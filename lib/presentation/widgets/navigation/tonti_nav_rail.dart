import 'package:flutter/material.dart' hide Text;

import '../../../core/i18n/l10n.dart';
import '../../../core/i18n/tonti_text.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/public_palette.dart';

/// Rail de navigation compact pour les TABLETTES (600 – 1023 px).
///
/// Il évite à la fois la sidebar de 268 px (trop large pour une tablette en
/// portrait) et la barre inférieure (peu pratique à pouce tendu sur grand
/// écran). La liste défile : aucune troncature en paysage ou sur petite hauteur.
/// Le menu complet (par rôle) reste accessible via le bouton ☰ de l'en-tête.
class TontiNavRail extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const TontiNavRail({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  static const List<_RailItem> _items = [
    _RailItem(0, 'bn_home', Icons.dashboard_outlined, Icons.dashboard),
    _RailItem(1, 'bn_tontines', Icons.account_balance_outlined, Icons.account_balance),
    _RailItem(2, 'bn_contrib', Icons.payments_outlined, Icons.payments),
    _RailItem(3, 'nav_distrib', Icons.sync_alt_rounded, Icons.sync_alt_rounded),
    _RailItem(4, 'nav_cash', Icons.savings_outlined, Icons.savings),
    _RailItem(5, 'nav_loans', Icons.handshake_outlined, Icons.handshake),
    _RailItem(6, 'nav_meetings', Icons.groups_outlined, Icons.groups),
    _RailItem(7, 'bn_profile', Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      width: Responsive.railWidth,
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(right: BorderSide(color: p.border)),
      ),
      child: SafeArea(
        right: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          children: [
            for (final item in _items) _buildItem(context, p, item),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, Pal p, _RailItem item) {
    final selected = selectedIndex == item.index;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? p.goldSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () => onDestinationSelected(item.index),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? item.activeIcon : item.icon,
                  size: 22,
                  color: selected ? p.gold : p.muted,
                ),
                const SizedBox(height: 4),
                Text(
                  tr(item.labelKey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.15,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    color: selected ? p.gold : p.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RailItem {
  final int index;
  final String labelKey;
  final IconData icon;
  final IconData activeIcon;

  const _RailItem(this.index, this.labelKey, this.icon, this.activeIcon);
}
