import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/game/game_controller.dart';

/// Greedy autoplay: prefer colors that are close to popping.
int simulate(int levelNumber) {
  final c = GameController(levelNumber);
  var guard = 0;
  while (c.status == GameStatus.playing && guard++ < 8000) {
    final surfaces = c.level.surfaces
        .where((s) => s.active && !s.isGone)
        .toList();
    if (surfaces.isEmpty) break;
    int? best;
    var bestScore = -1e9;
    for (final s in surfaces) {
      if (!c.canPlace(s.colorId)) continue;
      var held = 0;
      for (final cell in c.cells) {
        if (cell.color == s.colorId) held = cell.yarns.length;
      }
      var score = held * 10.0 + (1 - s.fractionLeft) * 5;
      if (held == 2) score += 100;
      if (score > bestScore) {
        bestScore = score;
        best = s.id;
      }
    }
    if (best == null) {
      c.tapSurface(surfaces.first.id); // triggers the jam
      break;
    }
    c.tapSurface(best);
  }
  return c.status == GameStatus.won ? 1 : 0;
}

void main() {
  test('greedy autoplay clears every sampled level', () {
    var wins = 0;
    var total = 0;
    final losses = <int>[];
    for (var n = 1; n <= 340; n += 10) {
      final r = simulate(n);
      wins += r;
      total++;
      if (r == 0) losses.add(n);
    }
    expect(
      losses,
      isEmpty,
      reason:
          'greedy autoplay should clear every sampled level '
          '($wins/$total won)',
    );
  });
}
