# Refonte responsive — TontiLink

## Système central : `lib/core/responsive/responsive.dart`
| Élément | Rôle |
|---|---|
| `Breakpoints`, `ScreenType`, `LayoutClass` | 8 catégories d'appareils (320 → 1920+) ; classes `compact` (<600), `medium` (600–1023), `expanded` (≥1024) |
| `Responsive` / `context.xxx` | marges, espacements, colonnes de grille, largeur sidebar/dialogue, `isShortScreen`, `keyboardInset`… |
| `ResponsiveBuilder`, `ResponsiveVisibility` | choisir / masquer selon la largeur **disponible** |
| `ResponsivePage` | page défilante, centrée, bornée à 1440 px, clavier pris en compte |
| `ResponsiveGrid` | grille dont les colonnes suivent la largeur, hauteur = contenu (plus de `childAspectRatio`) |
| `SplitRow` | en-tête « titre + action » : empile l'action sous 420 px au lieu de déborder |
| `AdaptiveRow` + `ShrinkChild` | `Row` qui ne déborde pas, sûre même en largeur non bornée |
| `ResponsiveFormRow` | champs côte à côte ≥ 520 px, empilés sinon |
| `AdaptiveDataView`, `ScrollableTable` | tableau ↔ cartes ; défilement horizontal seulement si nécessaire |
| `ResponsiveDialog`, `showResponsiveBottomSheet` | dialogue / feuille bornés, scrollables, zone sûre |
| `ResponsiveScope` | borne le texte système à 0,85–1,35× (branché dans `MaterialApp.builder`) |

`core/utils/responsive_helper.dart` est conservé (même API) et ré-exporte le système central.

## Navigation
* `< 600` : barre inférieure (désormais `Expanded` par item + `SafeArea`, feuille « Plus » défilable) + tiroir.
* `600–1023` : **nouveau** `TontiNavRail` (défilant) + tiroir.
* `≥ 1024` : sidebar fixe, largeur 232 px (< 1280) ou 268 px.
* En-tête : `SafeArea` (barre d'état / encoche), hauteur réduite en paysage bas.

## Défauts corrigés
* ~50 `Row` sans élément flexible (en-têtes de pages, lignes libellé/valeur, cartes) → `SplitRow`, `AdaptiveRow`, `Flexible`, `Wrap`.
* 15 `AlertDialog` rendus `scrollable` (clavier, paysage) ; marges de dialogue réduites (thème).
* Dialogue profil du shell défilable.
* Tableaux (cotisations, transactions) : choix tableau/cartes selon la largeur du **conteneur**.
* Grilles à ratio fixe (tontines, KPI du dashboard) → `ResponsiveGrid`.
* `TontiButton` : libellé long réduit (`FittedBox`) au lieu de déborder ; `TontiStatCard` : badge tendance flexible.
* Wizard : champs côte à côte → `ResponsiveFormRow`.
* Détail tontine : hauteur d'onglet proportionnelle à l'écran (plus de 600 px fixes).
* Test « compteur » par défaut (qui échouait) remplacé par `test/responsive_test.dart` (14 tailles × composants).

## Règle à respecter pour la suite
`AlertDialog` enveloppe son contenu dans un `IntrinsicWidth` : **ne pas** y placer `LayoutBuilder`, `SplitRow`, `AdaptiveRow`, `ResponsiveGrid`, `ResponsiveFormRow` (utiliser `Row` + `Flexible`).
