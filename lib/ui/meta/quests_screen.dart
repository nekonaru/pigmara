import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/app_state.dart';
import '../../data/live_ops.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/pills.dart';
import '../widgets/localized_text.dart';

/// Daily quest board, the Pigmara version of the Flower Quest.
class QuestsScreen extends StatelessWidget {
  const QuestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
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
                      'Quests',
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
                  LText(
                    'Three fresh quests every day. Finish them for coins.',
                    style: bodyStyle(size: 13),
                  ),
                  const SizedBox(height: 14),
                  for (final quest in app.todaysQuests) ...[
                    _QuestCard(app: app, quest: quest),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PigTheme.lilac.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.nights_stay_rounded,
                          color: PigTheme.lilacDark,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LText(
                            'Quests reset at midnight, local time.',
                            style: bodyStyle(size: 12),
                          ),
                        ),
                      ],
                    ),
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

class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.app, required this.quest});

  final AppState app;
  final QuestDef quest;

  @override
  Widget build(BuildContext context) {
    final progress = app.questProgressOf(quest.id).clamp(0, quest.target);
    final claimed = app.questClaimedOf(quest.id);
    final complete = progress >= quest.target;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: claimed
              ? PigTheme.mint.withValues(alpha: 0.4)
              : PigTheme.cocoa.withValues(alpha: 0.06),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: quest.color,
              shape: BoxShape.circle,
            ),
            child: Icon(quest.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LText(quest.title, style: titleStyle(size: 13.5)),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress / quest.target,
                    minHeight: 7,
                    backgroundColor: PigTheme.cocoa.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation(quest.color),
                  ),
                ),
                const SizedBox(height: 3),
                LText(
                  '$progress / ${quest.target}',
                  style: bodyStyle(size: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 86,
            child: ChunkyButton(
              label: claimed ? 'DONE' : '+${quest.coins}',
              color: complete ? PigTheme.mint : PigTheme.cocoaSoft,
              height: 38,
              fontSize: 13,
              enabled: complete && !claimed,
              icon: claimed
                  ? null
                  : const Icon(
                      Icons.monetization_on_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
              onTap: () => app.claimQuest(quest.id),
            ),
          ),
        ],
      ),
    );
  }
}
