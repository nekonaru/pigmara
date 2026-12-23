import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/app_state.dart';
import '../../data/live_ops.dart';
import '../../game/balance_config.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/countdown_text.dart';
import '../widgets/pills.dart';
import 'daily_reward_dialog.dart';
import 'purchase_helper.dart';
import '../widgets/localized_text.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  Future<void> _demoBuy(
    BuildContext context,
    AppState app, {
    required String title,
    required String price,
    required VoidCallback grant,
  }) async {
    final ok = await confirmDemoPurchase(context, title: title, price: price);
    if (!context.mounted || !ok) return;
    grant();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LText(
          '$title unlocked',
          style: bodyStyle(color: Colors.white),
        ),
        backgroundColor: PigTheme.mint,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final save = app.save;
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
                      'Shop',
                      style: titleStyle(size: 24),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  CoinPill(coins: save.coins),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GestureDetector(
                    onTap: app.claimShopFreeCoin,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [PigTheme.mint, PigTheme.sky],
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LText(
                                  'Daily free coins',
                                  style: titleStyle(
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ),
                                LText(
                                  app.shopFreeCoinAvailable
                                      ? 'Tap to claim 100 coins'
                                      : 'Already claimed, come back tomorrow',
                                  style: bodyStyle(
                                    size: 10.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: LText(
                              app.shopFreeCoinAvailable ? '+100' : 'DONE',
                              style: titleStyle(size: 12, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (!save.starterPackBought) ...[
                    _FeaturedDeal(
                      deal: starterPack,
                      badge: 'ONE TIME',
                      colors: const [PigTheme.mint, PigTheme.sky],
                      onBuy: () async {
                        final ok = await confirmDemoPurchase(
                          context,
                          title: 'Starter Pack',
                          price: starterPack.price,
                        );
                        if (!ok || !context.mounted) return;
                        app.grantDeal(starterPack);
                        app.markStarterPackBought();
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  _FeaturedDeal(
                    deal: app.currentSpecialDeal,
                    badge: app.specialDealBought ? 'CLAIMED' : 'LIMITED',
                    colors: const [PigTheme.honey, PigTheme.coral],
                    countdown: DateTime.now().add(app.specialDealRemaining),
                    onBuy: () async {
                      if (app.specialDealBought) return;
                      final deal = app.currentSpecialDeal;
                      final ok = await confirmDemoPurchase(
                        context,
                        title: deal.title,
                        price: deal.price,
                      );
                      if (!ok || !context.mounted) return;
                      app.grantDeal(deal);
                      app.markSpecialDealBought();
                    },
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: PigTheme.honey.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: PigTheme.cocoa,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LText(
                            'Demo build: purchases are free and do not charge money.',
                            style: bodyStyle(size: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(title: 'Coin packs'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ShopTile(
                          title: '500 coins',
                          subtitle: r'$0.99 · demo',
                          icon: Icons.monetization_on_rounded,
                          color: PigTheme.honey,
                          onTap: () => _demoBuy(
                            context,
                            app,
                            title: '500 coins',
                            price: r'$0.99',
                            grant: () => app.addCoins(500),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ShopTile(
                          title: '1 500 coins',
                          subtitle: r'$2.99 · demo',
                          icon: Icons.monetization_on_rounded,
                          color: PigTheme.honey,
                          highlight: true,
                          onTap: () => _demoBuy(
                            context,
                            app,
                            title: '1 500 coins',
                            price: r'$2.99',
                            grant: () => app.addCoins(1500),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ShopTile(
                          title: '5 000 coins',
                          subtitle: r'$7.99 · demo',
                          icon: Icons.monetization_on_rounded,
                          color: PigTheme.honey,
                          onTap: () => _demoBuy(
                            context,
                            app,
                            title: '5 000 coins',
                            price: r'$7.99',
                            grant: () => app.addCoins(5000),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(title: 'Hearts'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ShopTile(
                          title: '5 hearts',
                          subtitle: '300 coins',
                          icon: Icons.favorite_rounded,
                          color: PigTheme.coral,
                          enabled: !app.heartsFull,
                          onTap: () {
                            if (app.heartsFull) return;
                            if (app.spendCoins(300)) app.refillHearts();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ShopTile(
                          title: 'Heart pack',
                          subtitle: r'$0.99 · demo',
                          icon: Icons.favorite_border_rounded,
                          color: PigTheme.coral,
                          onTap: () => _demoBuy(
                            context,
                            app,
                            title: 'Heart pack',
                            price: r'$0.99',
                            grant: app.refillHearts,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(title: 'Boosters'),
                  const SizedBox(height: 10),
                  _BoosterRow(
                    title: 'Add Column',
                    icon: Icons.view_column_rounded,
                    color: PigTheme.sky,
                    count: app.boosterCount('addColumn'),
                    price: Balance.boosterPrices['addColumn']!,
                    onBuy: () => app.buyBooster('addColumn', 250),
                  ),
                  _BoosterRow(
                    title: 'Clear Column',
                    icon: Icons.cleaning_services_rounded,
                    color: PigTheme.lilac,
                    count: app.boosterCount('clearColumn'),
                    price: Balance.boosterPrices['clearColumn']!,
                    onBuy: () => app.buyBooster('clearColumn', 400),
                  ),
                  _BoosterRow(
                    title: 'Scissors',
                    icon: Icons.content_cut_rounded,
                    color: PigTheme.coral,
                    count: app.boosterCount('scissors'),
                    price: Balance.boosterPrices['scissors']!,
                    onBuy: () => app.buyBooster('scissors', 400),
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(title: 'Premium'),
                  const SizedBox(height: 10),
                  _PremiumRow(
                    title: save.removeAds ? 'Ads removed' : 'Remove ads',
                    subtitle: save.removeAds
                        ? 'Thank you for supporting Pigmara'
                        : r'$4.99 · demo',
                    icon: Icons.block_rounded,
                    color: PigTheme.mint,
                    done: save.removeAds,
                    onTap: () => _demoBuy(
                      context,
                      app,
                      title: 'Remove ads',
                      price: r'$4.99',
                      grant: app.enableRemoveAds,
                    ),
                  ),
                  _PremiumRow(
                    title: 'Battle Pass Premium',
                    subtitle: save.battlePassPremium
                        ? 'Premium track unlocked'
                        : r'$9.99 · demo',
                    icon: Icons.workspace_premium_rounded,
                    color: PigTheme.lilac,
                    done: save.battlePassPremium,
                    onTap: () => _demoBuy(
                      context,
                      app,
                      title: 'Battle Pass Premium',
                      price: r'$9.99',
                      grant: app.buyBattlePassPremium,
                    ),
                  ),
                  _PremiumRow(
                    title: 'Piggy Bank',
                    subtitle: '${save.piggyBankCoins} coins saved',
                    icon: Icons.savings_rounded,
                    color: PigTheme.coral,
                    onTap: () => showPiggyBank(context, app),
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

class _FeaturedDeal extends StatelessWidget {
  const _FeaturedDeal({
    required this.deal,
    required this.badge,
    required this.colors,
    required this.onBuy,
    this.countdown,
  });

  final SpecialDeal deal;
  final String badge;
  final List<Color> colors;
  final VoidCallback onBuy;
  final DateTime? countdown;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.card_giftcard_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: LText(
                        deal.title,
                        style: titleStyle(size: 16, color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: LText(
                        badge,
                        style: bodyStyle(size: 8.5, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                LText(
                  deal.blurb,
                  style: bodyStyle(size: 10.5, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (countdown != null) ...[
                  const SizedBox(height: 3),
                  CountdownText(
                    target: countdown!,
                    prefix: 'Ends in ',
                    style: bodyStyle(size: 9.5, color: Colors.white),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          ChunkyButton(
            label: deal.price,
            color: PigTheme.honey,
            height: 40,
            width: 88,
            fontSize: 13,
            onTap: onBuy,
          ),
        ],
      ),
    );
  }
}

class _ShopTile extends StatelessWidget {
  const _ShopTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.highlight = false,
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool highlight;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: highlight ? color.withValues(alpha: 0.18) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: highlight ? color : PigTheme.cocoa.withValues(alpha: 0.06),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 6),
              LText(
                title,
                style: titleStyle(size: 12),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              LText(subtitle, style: bodyStyle(size: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoosterRow extends StatelessWidget {
  const _BoosterRow({
    required this.title,
    required this.icon,
    required this.color,
    required this.count,
    required this.price,
    required this.onBuy,
  });

  final String title;
  final IconData icon;
  final Color color;
  final int count;
  final int price;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: PigTheme.cocoa.withValues(alpha: 0.06),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LText(title, style: titleStyle(size: 14)),
                LText('Owned: $count', style: bodyStyle(size: 11)),
              ],
            ),
          ),
          ChunkyButton(
            label: '$price',
            color: PigTheme.honey,
            height: 40,
            fontSize: 13,
            width: 96,
            icon: const Icon(
              Icons.monetization_on_rounded,
              color: Colors.white,
              size: 16,
            ),
            onTap: onBuy,
          ),
        ],
      ),
    );
  }
}

class _PremiumRow extends StatelessWidget {
  const _PremiumRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.done = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: PigTheme.cocoa.withValues(alpha: 0.06),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LText(title, style: titleStyle(size: 14)),
                  LText(subtitle, style: bodyStyle(size: 11)),
                ],
              ),
            ),
            Icon(
              done ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
              color: done ? PigTheme.mint : PigTheme.cocoaSoft,
            ),
          ],
        ),
      ),
    );
  }
}
