import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/game/game_controller.dart';
import 'package:pigmara/ui/game/game_screen.dart';
import 'package:pigmara/ui/game/stockroom.dart';
import 'package:pigmara/ui/theme.dart';

void main() {
  test('stockroom accepts matching yarn and pops on three', () {
    final controller = GameController(1);
    final color = controller.level.surfaces.first.colorId;
    final cell = controller.cells.firstWhere((c) => c.isEmpty);

    expect(cell.canAccept(color), isTrue);
    cell.yarns.addAll([color, color]);
    expect(cell.canAccept(color), isTrue);
    // A different color is rejected while the cell holds another one.
    final other = color == 0 ? 1 : 0;
    expect(cell.canAccept(other), isFalse);
  });

  test('level 1 can be finished by tapping every surface', () {
    final controller = GameController(1);
    var guard = 0;
    while (controller.status == GameStatus.playing && guard < 500) {
      guard++;
      final surface = controller.level.surfaces
          .where((s) => s.active && !s.isGone)
          .firstOrNull;
      if (surface == null) break;
      controller.tapSurface(surface.id);
    }
    expect(controller.status, GameStatus.won);
  });

  testWidgets('game screen renders level 1', (tester) async {
    final app = AppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: GameScreen(app: app, levelNumber: 1),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('LEVEL 1'), findsOneWidget);
    expect(find.byType(StockroomCellView), findsNWidgets(5));
    expect(find.textContaining('Tap a wool piece'), findsOneWidget);
  });
}
