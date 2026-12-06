import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontilink/core/responsive/responsive.dart';
import 'package:tontilink/presentation/widgets/navigation/tonti_bottom_nav.dart';
import 'package:tontilink/presentation/widgets/navigation/tonti_nav_rail.dart';

/// Tailles demandées (portrait) + paysage.
const List<Size> kSizes = [
  Size(320, 568),
  Size(360, 800),
  Size(390, 844),
  Size(430, 932),
  Size(600, 960),
  Size(768, 1024),
  Size(1024, 768),
  Size(1280, 720),
  Size(1366, 768),
  Size(1440, 900),
  Size(1920, 1080),
  // paysage téléphone / tablette
  Size(568, 320),
  Size(844, 390),
  Size(1024, 600),
];

Future<void> pumpAt(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, c) => ResponsiveScope(child: c!),
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

void main() {
  group('Breakpoints & calculs', () {
    test('typeOf couvre toutes les plages demandées', () {
      expect(Responsive.typeOf(320), ScreenType.smallPhone);
      expect(Responsive.typeOf(360), ScreenType.phone);
      expect(Responsive.typeOf(430), ScreenType.largePhone);
      expect(Responsive.typeOf(600), ScreenType.tablet);
      expect(Responsive.typeOf(900), ScreenType.largeTablet);
      expect(Responsive.typeOf(1200), ScreenType.laptop);
      expect(Responsive.typeOf(1440), ScreenType.desktop);
      expect(Responsive.typeOf(1921), ScreenType.ultraWide);
    });

    test('layoutOf : compact / medium / expanded', () {
      expect(Responsive.layoutOf(599), LayoutClass.compact);
      expect(Responsive.layoutOf(600), LayoutClass.medium);
      expect(Responsive.layoutOf(1023), LayoutClass.medium);
      expect(Responsive.layoutOf(1024), LayoutClass.expanded);
    });

    test('columnsFor reste dans les bornes', () {
      expect(Responsive.columnsFor(280, minTileWidth: 280), 1);
      expect(Responsive.columnsFor(0), 1);
      expect(Responsive.columnsFor(double.infinity), 1);
      expect(Responsive.columnsFor(2000, minTileWidth: 280, maxColumns: 4), 4);
    });

    test('dialogWidth ne dépasse jamais l\'écran', () {
      expect(Responsive.dialogWidth(320, 480), lessThanOrEqualTo(320 - 24));
      expect(Responsive.dialogWidth(1920, 480), 480);
    });
  });

  group('Widgets responsive : aucun débordement', () {
    for (final size in kSizes) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('SplitRow avec texte long ($label)', (tester) async {
        await pumpAt(
          tester,
          size,
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SplitRow(
              stackBelow: 420,
              start: const Text(
                'Un titre de page très long qui doit passer à la ligne '
                'plutôt que déborder de l\'écran',
                style: TextStyle(fontSize: 24),
              ),
              end: ElevatedButton(
                onPressed: () {},
                child: const Text('Enregistrer une cotisation'),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('ResponsiveGrid ($label)', (tester) async {
        await pumpAt(
          tester,
          size,
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ResponsiveGrid(
              minTileWidth: 260,
              children: [
                for (var i = 0; i < 7; i++)
                  Card(child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('Carte $i ' * 6),
                  )),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('ResponsiveFormRow + AdaptiveRow ($label)', (tester) async {
        await pumpAt(
          tester,
          size,
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const ResponsiveFormRow(children: [
                  TextField(decoration: InputDecoration(labelText: 'Montant (FCFA)')),
                  TextField(decoration: InputDecoration(labelText: 'Nombre de membres prévu')),
                ]),
                AdaptiveRow(children: [
                  const Icon(Icons.person),
                  const SizedBox(width: 8),
                  ShrinkChild(child: Text('Nom très long ' * 8)),
                ]),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('ScrollableTable ($label)', (tester) async {
        await pumpAt(
          tester,
          size,
          ScrollableTable(
            minWidth: 720,
            child: Table(children: [
              TableRow(children: [
                for (var i = 0; i < 6; i++) Text('Colonne $i'),
              ]),
            ]),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('AdaptiveDataView : cartes < 860, tableau ≥ 860', (tester) async {
      Widget build() => AdaptiveDataView<int>(
            items: const [1, 2, 3],
            tableBuilder: (_, items) => const Text('TABLE'),
            cardBuilder: (_, i) => Text('CARD $i'),
          );
      await pumpAt(tester, const Size(390, 844), build());
      expect(find.text('CARD 1'), findsOneWidget);
      expect(find.text('TABLE'), findsNothing);
      await pumpAt(tester, const Size(1280, 720), build());
      expect(find.text('TABLE'), findsOneWidget);
    });

    testWidgets('ResponsiveScope borne l\'agrandissement du texte', (tester) async {
      late double scale;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue = 3.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(MaterialApp(
        builder: (c, child) => ResponsiveScope(child: child!),
        home: Builder(builder: (context) {
          scale = MediaQuery.textScalerOf(context).scale(10) / 10;
          return const SizedBox();
        }),
      ));
      expect(scale, lessThanOrEqualTo(1.35 + 1e-6));
    });
  });

  group('Navigation', () {
    // La barre inférieure ne s'affiche que sur téléphone (< 600).
    for (final size in const [Size(320, 568), Size(360, 800), Size(390, 844), Size(430, 932), Size(568, 320)]) {
      testWidgets('TontiBottomNav ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        await pumpAt(
          tester,
          size,
          Align(
            alignment: Alignment.bottomCenter,
            child: TontiBottomNav(
              selectedIndex: 0,
              activeRole: 'Président',
              onDestinationSelected: (_) {},
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }

    for (final size in const [Size(600, 960), Size(768, 1024), Size(1000, 360)]) {
      testWidgets('TontiNavRail ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        await pumpAt(
          tester,
          size,
          Row(children: [
            TontiNavRail(selectedIndex: 2, onDestinationSelected: (_) {}),
            const Expanded(child: SizedBox()),
          ]),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
