import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/live_ops.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/chunky_button.dart';
import '../widgets/pills.dart';
import '../widgets/localized_text.dart';

/// Ocean Race: a time boxed points race with a local leaderboard.
class OceanRaceScreen extends StatelessWidget {
  const OceanRaceScreen({super.key});

  String _remaining() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final left = raceEventDurationMs - (now % raceEventDurationMs);
    final d = Duration(milliseconds: left);
    if (d.inHours >= 1) return '${d.inHours}h ${d.inMinutes % 60}m';
    return '${d.inMinutes}m ${d.inSeconds % 60}s';
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final standings = app.raceStandings;
    final rank = app.raceRank;
    final pending = app.raceRewardPending;
    final pendingRank = app.pendingRaceRank;
    final pendingCoins = pending
        ? raceRankCoins[(pendingRank - 1).clamp(0, raceRankCoins.length - 1)]
        : 0;

    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: PigTheme.cocoa,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LText(
                      'Ocean Race',
                      style: titleStyle(size: 24),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  CoinPill(coins: app.save.coins),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4ECBF2), Color(0xFF4D6DF0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.sailing_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LText(
                                'Sailing Race',
                                style: titleStyle(
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: LText(
                                'Ends in ${_remaining()}',
                                style: bodyStyle(
                                  size: 10.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _StatChip(label: 'YOUR RANK', value: '#$rank'),
                            const SizedBox(width: 8),
                            _StatChip(
                              label: 'POINTS',
                              value: '${app.save.racePoints}',
                            ),
                            const SizedBox(width: 8),
                            _StatChip(
                              label: 'PRIZE',
                              value: '${raceRankCoins[(rank - 1).clamp(0, 7)]}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LText(
                          'Every level you clear earns race points. Beat the other sailors before the tide turns.',
                          style: bodyStyle(size: 11.5, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  if (pending) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: PigTheme.honey.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: PigTheme.honey, width: 2),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: PigTheme.honeyDark,
                            size: 34,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LText(
                                  'Last race reward',
                                  style: titleStyle(size: 14),
                                ),
                                LText(
                                  'Rank #$pendingRank  +$pendingCoins coins',
                                  style: bodyStyle(size: 12),
                                ),
                              ],
                            ),
                          ),
                          ChunkyButton(
                            label: 'CLAIM',
                            color: PigTheme.honey,
                            height: 40,
                            width: 100,
                            fontSize: 13,
                            onTap: app.claimRaceReward,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      LText('Leaderboard', style: titleStyle(size: 17)),
                      const Spacer(),
                      LText(
                        '${raceRivalNames.length + 1} sailors',
                        style: bodyStyle(size: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < standings.length; i++)
                    _RacerRow(
                      rank: i + 1,
                      name: standings[i].name,
                      points: standings[i].points,
                      isPlayer: standings[i].isPlayer,
                      avatarIndex: standings[i].isPlayer
                          ? app.save.avatarIndex
                          : (i * 3) % 10,
                    ),
                  const SizedBox(height: 12),
                  LText(
                    'Ranking is computed from points earned during the running event. Rivals are computer sailors, so the race works fully offline.',
                    style: bodyStyle(size: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            LText(label, style: bodyStyle(size: 8.5, color: Colors.white)),
            LText(value, style: titleStyle(size: 15, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _RacerRow extends StatelessWidget {
  const _RacerRow({
    required this.rank,
    required this.name,
    required this.points,
    required this.isPlayer,
    required this.avatarIndex,
  });

  final int rank;
  final String name;
  final int points;
  final bool isPlayer;
  final int avatarIndex;

  @override
  Widget build(BuildContext context) {
    final medalColor = switch (rank) {
      1 => const Color(0xFFFFD84D),
      2 => const Color(0xFFC9D2DC),
      3 => const Color(0xFFE0A46B),
      _ => PigTheme.cocoa.withValues(alpha: 0.12),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isPlayer ? PigTheme.coral.withValues(alpha: 0.12) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPlayer
              ? PigTheme.coral.withValues(alpha: 0.5)
              : PigTheme.cocoa.withValues(alpha: 0.05),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: medalColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: LText(
                '$rank',
                style: titleStyle(size: 12, color: PigTheme.cocoa),
              ),
            ),
          ),
          const SizedBox(width: 8),
          PlayerAvatar(index: avatarIndex, size: 32),
          const SizedBox(width: 8),
          Expanded(
            child: LText(
              isPlayer ? '$name (you)' : name,
              style: titleStyle(size: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          LText(
            '$points pts',
            style: bodyStyle(size: 12, color: PigTheme.cocoa),
          ),
        ],
      ),
    );
  }
}
