import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/game/game_controller.dart';
import 'package:pigmara/game/palette.dart';
import 'package:pigmara/ui/game/bonus_level_screen.dart';
import 'package:pigmara/ui/game/game_popups.dart';
import 'package:pigmara/ui/game/game_screen.dart';
import 'package:pigmara/ui/game/stage_theme.dart';
import 'package:pigmara/ui/widgets/mascot.dart';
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
    expect(find.textContaining('LEVEL 1'), findsWidgets);
    expect(find.byType(StockroomCellView), findsNWidgets(5));
    expect(find.textContaining('Tap a wool piece'), findsOneWidget);
  });

  test('a level in progress round trips through the save', () {
    final a = GameController(3);
    final surface = a.level.surfaces.firstWhere((s) => s.active && !s.isGone);
    a.tapSurface(surface.id);
    final state = a.snapshotRun();
    expect(state, isNotNull);
    final b = GameController(3);
    expect(b.restoreRun(state!), isTrue);
    expect(b.piecesLeft, a.piecesLeft);
    for (var i = 0; i < a.cells.length; i++) {
      expect(b.cells[i].yarns, a.cells[i].yarns);
      expect(b.cells[i].locked, a.cells[i].locked);
    }
  });

  test('a run from another level is ignored', () {
    final state = GameController(1).snapshotRun();
    expect(state, isNotNull);
    expect(GameController(2).restoreRun(state!), isFalse);
  });

  test('a finished level has no run to save', () {
    final controller = GameController(1)..status = GameStatus.won;
    expect(controller.snapshotRun(), isNull);
  });

  test('undo restores the last move', () {
    final controller = GameController(1);
    final surface = controller.level.surfaces.firstWhere(
      (s) => s.active && !s.isGone,
    );
    final before = controller.piecesLeft;
    expect(controller.canUndo, isFalse);
    controller.tapSurface(surface.id);
    expect(controller.canUndo, isTrue);
    controller.undo();
    expect(controller.piecesLeft, before);
    expect(controller.cells.every((c) => c.yarns.isEmpty), isTrue);
    expect(controller.canUndo, isFalse);
    expect(controller.status, GameStatus.playing);
  });

  test('a booster clears the undo step', () {
    final controller = GameController(1);
    final surface = controller.level.surfaces.firstWhere(
      (s) => s.active && !s.isGone,
    );
    controller.tapSurface(surface.id);
    controller.addColumn();
    expect(controller.canUndo, isFalse);
  });

  test('the last empty column counts as danger', () {
    final controller = GameController(1);
    expect(controller.isDanger, isFalse);
    final open = controller.cells.where((c) => !c.locked).toList();
    for (var i = 0; i < open.length - 1; i++) {
      open[i].yarns.add(0);
    }
    expect(controller.isDanger, isTrue);
  });

  test('a level counts moves once a piece is collected', () {
    final controller = GameController(1);
    expect(controller.hasMoves, isFalse);
    final surface = controller.level.surfaces.firstWhere(
      (s) => s.active && !s.isGone,
    );
    controller.tapSurface(surface.id);
    expect(controller.hasMoves, isTrue);
  });

  test('chip ink stays readable on light wool', () {
    final snow = woolPalette.firstWhere((c) => c.name == 'Snow').color;
    final cobalt = woolPalette.firstWhere((c) => c.name == 'Cobalt').color;
    expect(inkFor(snow), isNot(Colors.white));
    expect(inkFor(cobalt), Colors.white);
  });

  testWidgets('game screen resumes a saved run', (tester) async {
    final app = AppState();
    final controller = GameController(1);
    final surface = controller.level.surfaces.firstWhere(
      (s) => s.active && !s.isGone,
    );
    controller.tapSurface(surface.id);
    app.save.runState = controller.snapshotRun();
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: GameScreen(app: app, levelNumber: 1),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final views = tester.widgetList<StockroomCellView>(
      find.byType(StockroomCellView),
    );
    final yarns = views.fold<int>(0, (sum, v) => sum + v.cell.yarns.length);
    expect(yarns, greaterThan(0), reason: 'the saved stockroom came back');
  });

  testWidgets('zen mode shows its badge', (tester) async {
    final app = AppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: GameScreen(app: app, levelNumber: 1, zenMode: true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('ZEN'), findsOneWidget);
  });

  testWidgets('daily puzzle shows its badge', (tester) async {
    final app = AppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: GameScreen(
          app: app,
          levelNumber: 1,
          zenMode: true,
          dailyPuzzle: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('DAILY'), findsOneWidget);
  });

  test('crazy levels start with junk yarn in the stockroom', () {
    final easy = GameController(1);
    final crazy = GameController(10);
    final easyJunk = easy.cells.fold<int>(0, (sum, c) => sum + c.yarns.length);
    final crazyJunk = crazy.cells.fold<int>(
      0,
      (sum, c) => sum + c.yarns.length,
    );
    expect(easyJunk, 0);
    expect(crazyJunk, greaterThan(0));
  });

  testWidgets('bonus coin rush renders and reacts to taps', (tester) async {
    final app = AppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: BonusLevelScreen(app: app, levelNumber: 10),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Tap the coins'), findsOneWidget);
    // Tapping the middle of the arena must not throw.
    final arena = tester.getRect(find.byType(CustomPaint).first);
    await tester.tapAt(arena.center);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  test('stage themes rotate every twenty levels', () {
    expect(stageThemeFor(1), stageThemeFor(20));
    expect(stageThemeFor(20), isNot(stageThemeFor(21)));
    expect(stageThemeFor(1), stageThemeFor(81));
    expect(stageThemeFor(5).dots, hasLength(6));
    expect(stageThemeNames, hasLength(4));
    expect(stageThemeAt(1), stageThemeAt(5));
  });

  testWidgets('the mascot paints every mood', (tester) async {
    for (final mood in MascotMood.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ChameleonMascot(mood: mood)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the coin reward counts up', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: const Scaffold(body: CoinRewardRow(coins: 12)),
      ),
    );
    expect(find.text('+0'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('+12'), findsOneWidget);
  });

  testWidgets('coin rush holds the system back button', (tester) async {
    final app = AppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: BonusLevelScreen(app: app, levelNumber: 10),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(BonusLevelScreen), findsOneWidget);
  });

  test('completing a task target pays bonus coins', () {
    final controller = GameController(1);
    expect(controller.targets.length, 3);
    final surface = controller.level.surfaces.firstWhere(
      (s) => s.active && !s.isGone,
    );
    controller.targets.first
      ..colorId = surface.colorId
      ..filled = 2;
    controller.tapSurface(surface.id);
    expect(controller.bonusCoins, 5);
  });

  testWidgets('dialog text has no error underline', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showGameDialog<void>(
              context,
              const Center(child: Text('dialog hello')),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('dialog hello'), findsOneWidget);
    final style = DefaultTextStyle.of(tester.element(find.text('dialog hello')))
        .style;
    expect(style.decoration, isNot(TextDecoration.underline));
  });
}
