import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/game/game_controller.dart';

/// Greedy autoplay: prefer colors that are close to popping.
int greedy(int levelNumber) {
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

/// A careless player: taps any visible surface, without booster help.
int randomPlay(int levelNumber, int seed) {
  final c = GameController(levelNumber);
  final rng = math.Random(seed);
  var guard = 0;
  while (c.status == GameStatus.playing && guard++ < 4000) {
    final surfaces = c.level.surfaces
        .where((s) => s.active && !s.isGone)
        .toList();
    if (surfaces.isEmpty) break;
    c.tapSurface(surfaces[rng.nextInt(surfaces.length)].id);
  }
  return c.status == GameStatus.won ? 1 : 0;
}

void main() {
  test('greedy autoplay clears every level', () {
    final losses = <int>[];
    var wins = 0;
    for (var n = 1; n <= 340; n++) {
      final r = greedy(n);
      wins += r;
      if (r == 0) losses.add(n);
    }
    expect(
      losses,
      isEmpty,
      reason: 'greedy autoplay should clear all 340 levels ($wins/340 won)',
    );
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('careless play gets harder as levels grow', () {
    double rate(int from, int to) {
      var wins = 0;
      var total = 0;
      for (var n = from; n <= to; n += 5) {
        for (var t = 0; t < 10; t++) {
          wins += randomPlay(n, n * 100 + t);
          total++;
        }
      }
      return wins / total;
    }

    final easy = rate(1, 48);
    final medium = rate(49, 96);
    final hard = rate(97, 180);
    final late = rate(181, 340);
    expect(easy, greaterThanOrEqualTo(0.9), reason: 'early levels are gentle');
    expect(medium, lessThan(easy), reason: 'difficulty should ramp up');
    expect(hard, lessThan(medium), reason: 'difficulty should keep ramping');
    expect(late, lessThanOrEqualTo(0.1), reason: 'late levels should bite');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
