import 'save_game.dart';

/// A local, cosmetic achievement. Nothing is awarded for unlocking it.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.progress,
  });

  final String id;
  final String title;
  final String description;
  final int target;
  final int Function(SaveGame save) progress;

  int progressOf(SaveGame save) => progress(save).clamp(0, target);
  bool isDone(SaveGame save) => progress(save) >= target;
}

/// Every achievement, shown in Settings.
final List<Achievement> achievements = [
  Achievement(
    id: 'first-win',
    title: 'First win',
    description: 'Clear your first level',
    target: 1,
    progress: (s) => s.levelsWon,
  ),
  Achievement(
    id: 'ten-wins',
    title: 'Getting cozy',
    description: 'Clear ten levels',
    target: 10,
    progress: (s) => s.levelsWon,
  ),
  Achievement(
    id: 'hundred-wins',
    title: 'Wool master',
    description: 'Clear one hundred levels',
    target: 100,
    progress: (s) => s.levelsWon,
  ),
  Achievement(
    id: 'streak-five',
    title: 'On a roll',
    description: 'Win five levels in a row',
    target: 5,
    progress: (s) => s.maxWinningStreak,
  ),
  Achievement(
    id: 'card-collector',
    title: 'Card collector',
    description: 'Own ten cards',
    target: 10,
    progress: (s) => s.ownedCards.length,
  ),
  Achievement(
    id: 'traveler',
    title: 'Traveler',
    description: 'Earn five postcards',
    target: 5,
    progress: (s) => s.postcards,
  ),
  Achievement(
    id: 'star-master',
    title: 'Star master',
    description: 'Collect one hundred stars',
    target: 100,
    progress: (s) => s.totalStars,
  ),
];
