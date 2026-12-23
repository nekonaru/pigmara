import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'balance_config.dart';
import 'level_generator.dart';
import 'wool_level.dart';

enum GameStatus { playing, won, lost }

enum Booster { addColumn, clearColumn, scissors }

/// One color slot in the stockroom. Holds yarn of a single color and pops
/// when three strands of that color are together.
class QueueCell {
  QueueCell({required this.id, this.capacity = Balance.cellCapacity});

  final int id;
  final int capacity;
  final List<int> yarns = <int>[];
  bool locked = false;

  int? get color => yarns.isEmpty ? null : yarns.first;
  bool get isEmpty => yarns.isEmpty;
  bool get isFull => yarns.length >= capacity;

  bool canAccept(int colorId) =>
      !locked &&
      yarns.length < capacity &&
      (yarns.isEmpty || yarns.first == colorId);
}

class TapOutcome {
  const TapOutcome({
    required this.surfaceId,
    required this.colorId,
    required this.cellIndex,
    this.cellCleared = false,
    this.surfaceGone = false,
    this.won = false,
    this.targetCompleted = false,
  });

  final int surfaceId;
  final int colorId;
  final int cellIndex;
  final bool cellCleared;
  final bool surfaceGone;
  final bool won;
  final bool targetCompleted;
}

/// A 2D order card: fill three holes of its color for bonus coins.
class TaskTarget {
  TaskTarget(this.colorId);

  int colorId;
  int filled = 0;
  static const int need = 3;

  bool get done => filled >= need;
}

/// Runs one level: the stockroom, matching rules, boosters and win state.
class GameController extends ChangeNotifier {
  GameController(this.levelNumber, {this.superMode = false}) {
    spec = specForLevel(levelNumber);
    level = LevelGenerator.generate(levelNumber).clone();
    final openColumns = Balance.baseColumns - spec.lockedColumns;
    cells = <QueueCell>[
      for (var i = 0; i < openColumns; i++) QueueCell(id: i),
      for (var i = 0; i < spec.lockedColumns; i++)
        QueueCell(id: openColumns + i)..locked = true,
    ];
    if (superMode) {
      cells.add(QueueCell(id: cells.length));
    }
    // Hazards: Crazy levels start with junk yarn in the stockroom.
    if (spec.levelType == 2 && !superMode) {
      final colorPool = level.surfaces.map((s) => s.colorId).toSet().toList()
        ..sort();
      final rng = math.Random(levelNumber * 31 + 7);
      for (var i = 0; i < 2 && i < cells.length; i++) {
        final cell = cells[i];
        final color = colorPool[rng.nextInt(colorPool.length)];
        final count = 1 + rng.nextInt(2);
        for (var k = 0; k < count; k++) {
          cell.yarns.add(color);
        }
      }
    }
    _initTargets();
  }

  final int levelNumber;
  final bool superMode;
  late final LevelSpec spec;
  late final WoolLevel level;
  late final List<QueueCell> cells;

  GameStatus status = GameStatus.playing;
  int clearedGroups = 0;
  int boostersUsed = 0;
  int reviveCount = 0;
  int? hintedSurfaceId;
  final List<TaskTarget> targets = [];
  int bonusCoins = 0;

  void _initTargets() {
    final counts = <int, int>{};
    for (final s in level.surfaces) {
      counts[s.colorId] = (counts[s.colorId] ?? 0) + s.piecesTotal;
    }
    final ranked = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (var i = 0; i < 3 && i < ranked.length; i++) {
      targets.add(TaskTarget(ranked[i].key));
    }
  }

  bool _advanceTargets(int colorId) {
    var completed = false;
    for (final target in targets) {
      if (target.colorId != colorId || target.done) continue;
      target.filled++;
      if (target.done) {
        bonusCoins += Balance.targetCoins;
        completed = true;
        _replaceTarget(target);
      }
      break;
    }
    return completed;
  }

  void _replaceTarget(TaskTarget target) {
    final remaining = remainingByColor;
    if (remaining.isEmpty) return;
    final busy = targets.where((t) => !t.done).map((t) => t.colorId).toSet();
    final options =
        remaining.entries.where((e) => !busy.contains(e.key)).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    if (options.isEmpty) return;
    target.colorId = options.first.key;
    target.filled = 0;
  }

  int get stars => (3 - boostersUsed - reviveCount).clamp(1, 3);

  int get coinReward {
    final reward =
        Balance.levelTypeCoins[spec.levelType] + stars * Balance.starCoins;
    return (superMode ? reward * Balance.superMultiplier : reward) + bonusCoins;
  }

  List<int> get activeColors {
    final set = <int>{};
    for (final surface in level.surfaces) {
      if (!surface.isGone) set.add(surface.colorId);
    }
    return set.toList()..sort();
  }

  Map<int, int> get remainingByColor {
    final map = <int, int>{};
    for (final surface in level.surfaces) {
      if (surface.isGone) continue;
      map[surface.colorId] = (map[surface.colorId] ?? 0) + surface.piecesLeft;
    }
    return map;
  }

  int get piecesLeft {
    var total = 0;
    for (final s in level.surfaces) {
      total += s.piecesLeft;
    }
    return total;
  }

  double get progress => 1 - piecesLeft / math.max(1, level.totalPieces);

  /// True once the player has done something in this level.
  bool get hasMoves => piecesLeft < level.totalPieces || boostersUsed > 0;

  int? _cellFor(int colorId) {
    // Prefer a cell already holding this color.
    for (var i = 0; i < cells.length; i++) {
      final c = cells[i];
      if (!c.locked && c.canAccept(colorId) && c.color == colorId) return i;
    }
    for (var i = 0; i < cells.length; i++) {
      final c = cells[i];
      if (!c.locked && c.canAccept(colorId) && c.isEmpty) return i;
    }
    return null;
  }

  bool canPlace(int colorId) => _cellFor(colorId) != null;

  /// True when no remaining yarn can be placed in the stockroom.
  bool get isStuck {
    if (status != GameStatus.playing) return false;
    if (cells.any((c) => !c.locked && c.isEmpty)) return false;
    for (final s in level.surfaces) {
      if (s.active && !s.isGone && canPlace(s.colorId)) return false;
    }
    return true;
  }

  /// True when only one open column is left, so the next color can jam.
  bool get isDanger {
    if (status != GameStatus.playing) return false;
    final empty = cells.where((c) => !c.locked && c.isEmpty).length;
    return empty <= 1;
  }

  TapOutcome? tapSurface(int surfaceId) {
    if (status != GameStatus.playing) return null;
    final surface = level.surfaces[surfaceId];
    if (!surface.active || surface.isGone) return null;

    final cellIndex = _cellFor(surface.colorId);
    if (cellIndex == null) {
      status = GameStatus.lost;
      hintSurfaceForFailure(surfaceId);
      notifyListeners();
      return null;
    }
    _remember();
    return _collect(surface, cellIndex);
  }

  /// Places a surface's yarn in one specific cell, used by drag and drop.
  TapOutcome? placeSurfaceInCell(int surfaceId, int cellIndex) {
    if (status != GameStatus.playing) return null;
    final surface = level.surfaces[surfaceId];
    if (!surface.active || surface.isGone) return null;
    if (cellIndex < 0 || cellIndex >= cells.length) return null;
    if (!cells[cellIndex].canAccept(surface.colorId)) return null;
    _remember();
    return _collect(surface, cellIndex);
  }

  TapOutcome? _collect(WoolSurface surface, int cellIndex) {
    final cell = cells[cellIndex];
    surface.piecesLeft--;
    cell.yarns.add(surface.colorId);
    final targetDone = _advanceTargets(surface.colorId);

    var cleared = false;
    if (cell.yarns.length >= cell.capacity) {
      cell.yarns.clear();
      clearedGroups++;
      cleared = true;
      _unlockNextCell();
    }

    final gone = surface.isGone;
    if (gone) {
      _revealChildren(surface);
    }

    final won = level.surfaces.every((s) => s.isGone);
    if (won) {
      status = GameStatus.won;
    } else if (isStuck) {
      status = GameStatus.lost;
    }

    notifyListeners();
    return TapOutcome(
      surfaceId: surface.id,
      colorId: surface.colorId,
      cellIndex: cellIndex,
      cellCleared: cleared,
      surfaceGone: gone,
      won: won,
      targetCompleted: targetDone,
    );
  }

  void _revealChildren(WoolSurface gone) {
    for (final s in level.surfaces) {
      if (s.blockerId == gone.id) s.active = true;
    }
  }

  void _unlockNextCell() {
    for (final c in cells) {
      if (c.locked) {
        c.locked = false;
        return;
      }
    }
  }

  int hintCount = 0;

  int? hint() {
    if (status != GameStatus.playing) return null;
    // Prefer a surface whose color already sits in a cell.
    final occupied = <int>{};
    for (final c in cells) {
      if (!c.locked && c.color != null) occupied.add(c.color!);
    }
    int? best;
    var bestScore = -1.0;
    for (final s in level.surfaces) {
      if (!s.active || s.isGone) continue;
      if (!canPlace(s.colorId)) continue;
      var score = s.radius;
      if (occupied.contains(s.colorId)) score += 10;
      if (score > bestScore) {
        bestScore = score;
        best = s.id;
      }
    }
    hintedSurfaceId = best;
    hintCount++;
    notifyListeners();
    return best;
  }

  void clearHint() {
    if (hintedSurfaceId == null) return;
    hintedSurfaceId = null;
    notifyListeners();
  }

  void hintSurfaceForFailure(int surfaceId) {
    hintedSurfaceId = surfaceId;
  }

  bool addColumn() {
    if (status != GameStatus.playing) return false;
    _undo = null;
    // Unlock a locked cell first, then add a brand new cell.
    for (final c in cells) {
      if (c.locked) {
        c.locked = false;
        boostersUsed++;
        notifyListeners();
        return true;
      }
    }
    if (cells.where((c) => !c.locked).length >= Balance.maxColumns) {
      return false;
    }
    cells.add(QueueCell(id: cells.length));
    boostersUsed++;
    notifyListeners();
    return true;
  }

  bool clearColumn() {
    if (status != GameStatus.playing) return false;
    _undo = null;
    var any = false;
    for (final c in cells) {
      if (c.yarns.isNotEmpty) any = true;
      c.yarns.clear();
    }
    if (!any) return false;
    boostersUsed++;
    notifyListeners();
    return true;
  }

  List<TapOutcome> scissors() {
    final outcomes = <TapOutcome>[];
    if (status != GameStatus.playing) return outcomes;
    _undo = null;
    // Pick the color with most remaining pieces and collect up to three
    // through the normal placement path (active surfaces only).
    final remaining = remainingByColor;
    if (remaining.isEmpty) return outcomes;
    final color = remaining.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
    for (
      var guard = 0;
      guard < level.surfaces.length && outcomes.length < 3;
      guard++
    ) {
      final s = level.surfaces
          .where((s) => s.active && !s.isGone && s.colorId == color)
          .firstOrNull;
      if (s == null) break;
      final cellIndex = _cellFor(color);
      if (cellIndex == null) break;
      final outcome = _collect(s, cellIndex);
      if (outcome == null) break;
      outcomes.add(outcome);
      if (status != GameStatus.playing) break;
    }
    if (outcomes.isEmpty) return outcomes;
    boostersUsed++;
    notifyListeners();
    return outcomes;
  }

  void revive() {
    if (status != GameStatus.lost) return;
    reviveCount++;
    _undo = null;
    // A second chance: clear the stockroom and open a fresh column.
    for (final c in cells) {
      c.yarns.clear();
    }
    _addColumn();
    status = GameStatus.playing;
    notifyListeners();
  }

  _UndoState? _undo;

  bool get canUndo => _undo != null;

  void _remember() {
    _undo = _UndoState(
      cellYarns: [for (final c in cells) List<int>.of(c.yarns)],
      cellLocked: [for (final c in cells) c.locked],
      piecesLeft: [for (final s in level.surfaces) s.piecesLeft],
      active: [for (final s in level.surfaces) s.active],
      targetColors: [for (final t in targets) t.colorId],
      targetFilled: [for (final t in targets) t.filled],
      boostersUsed: boostersUsed,
      reviveCount: reviveCount,
      clearedGroups: clearedGroups,
      bonusCoins: bonusCoins,
    );
  }

  /// Steps back one collected strand. Only one step is kept.
  void undo() {
    final u = _undo;
    if (u == null) return;
    while (cells.length > u.cellYarns.length) {
      cells.removeLast();
    }
    for (var i = 0; i < cells.length; i++) {
      cells[i].yarns
        ..clear()
        ..addAll(u.cellYarns[i]);
      cells[i].locked = u.cellLocked[i];
    }
    for (var i = 0; i < level.surfaces.length; i++) {
      level.surfaces[i]
        ..piecesLeft = u.piecesLeft[i]
        ..active = u.active[i];
    }
    for (var i = 0; i < targets.length; i++) {
      targets[i]
        ..colorId = u.targetColors[i]
        ..filled = u.targetFilled[i];
    }
    boostersUsed = u.boostersUsed;
    reviveCount = u.reviveCount;
    clearedGroups = u.clearedGroups;
    bonusCoins = u.bonusCoins;
    status = GameStatus.playing;
    _undo = null;
    notifyListeners();
  }

  /// Serializes a level in progress, or null when it cannot be resumed.
  String? snapshotRun() {
    if (status != GameStatus.playing) return null;
    return jsonEncode({
      'level': levelNumber,
      'super': superMode,
      'cells': [
        for (final c in cells) {'yarns': c.yarns, 'locked': c.locked},
      ],
      'pieces': [for (final s in level.surfaces) s.piecesLeft],
      'active': [for (final s in level.surfaces) s.active],
      'targets': [
        for (final t in targets) {'color': t.colorId, 'filled': t.filled},
      ],
      'boosters': boostersUsed,
      'revive': reviveCount,
      'cleared': clearedGroups,
      'bonus': bonusCoins,
    });
  }

  /// Restores a run saved by [snapshotRun]. Returns false when it does not
  /// fit this level.
  bool restoreRun(String state) {
    try {
      final data = jsonDecode(state) as Map<String, dynamic>;
      if (data['level'] != levelNumber || data['super'] != superMode) {
        return false;
      }
      final cellsJson = (data['cells'] as List).cast<Map<String, dynamic>>();
      final pieces = (data['pieces'] as List).cast<int>();
      final active = (data['active'] as List).cast<bool>();
      if (cellsJson.length != cells.length ||
          pieces.length != level.surfaces.length ||
          active.length != level.surfaces.length) {
        return false;
      }
      for (var i = 0; i < cells.length; i++) {
        final c = cellsJson[i];
        final yarns = (c['yarns'] as List).cast<int>();
        if (yarns.length > cells[i].capacity) return false;
        cells[i].yarns
          ..clear()
          ..addAll(yarns);
        cells[i].locked = c['locked'] as bool;
      }
      for (var i = 0; i < level.surfaces.length; i++) {
        final s = level.surfaces[i];
        if (pieces[i] < 0 || pieces[i] > s.piecesTotal) return false;
        s
          ..piecesLeft = pieces[i]
          ..active = active[i];
      }
      final targetsJson = (data['targets'] as List)
          .cast<Map<String, dynamic>>();
      for (var i = 0; i < targets.length && i < targetsJson.length; i++) {
        targets[i]
          ..colorId = targetsJson[i]['color'] as int
          ..filled = targetsJson[i]['filled'] as int;
      }
      boostersUsed = data['boosters'] as int? ?? 0;
      reviveCount = data['revive'] as int? ?? 0;
      clearedGroups = data['cleared'] as int? ?? 0;
      bonusCoins = data['bonus'] as int? ?? 0;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Adds one column, respecting the maximum. Returns true when added.
  bool _addColumn() {
    if (cells.where((c) => !c.locked).length >= Balance.maxColumns) {
      return false;
    }
    cells.add(QueueCell(id: cells.length));
    return true;
  }
}

class _UndoState {
  _UndoState({
    required this.cellYarns,
    required this.cellLocked,
    required this.piecesLeft,
    required this.active,
    required this.targetColors,
    required this.targetFilled,
    required this.boostersUsed,
    required this.reviveCount,
    required this.clearedGroups,
    required this.bonusCoins,
  });

  final List<List<int>> cellYarns;
  final List<bool> cellLocked;
  final List<int> piecesLeft;
  final List<bool> active;
  final List<int> targetColors;
  final List<int> targetFilled;
  final int boostersUsed;
  final int reviveCount;
  final int clearedGroups;
  final int bonusCoins;
}
