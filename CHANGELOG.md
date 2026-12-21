## v1.24.0

Readable stockroom columns.

## Improvements

- **Capacity dots.** Every column shows three dots so you can see how full it is at a glance.

## v1.23.0

One motion language across the app.

## Improvements

- **Fade through navigation.** Every pushed screen now fades and settles in with the shared motion tokens instead of a default slide.

## v1.22.0

A celebratory popup that arrives in steps.

## Improvements

- **Staggered win popup.** The mascot, title, stars, coins and buttons fade and slide in one after another instead of all at once.

## v1.21.0

Layouts that survive big text.

## Improvements

- **Text scale support.** Every screen is now checked at 1.5x and 2x text size, and the screens that overflowed (home cards, travel header) were fixed.

## v1.20.0

Colorblind friendly colors and one source for balance numbers.

## New features

- **Colorblind letters.** An optional setting labels every yarn with a unique letter, in the stockroom and the color chips, so colors never rely on hue alone.

## Improvements

- **One balance file.** Column counts, rewards, booster prices and Coin Rush values live in `balance_config.dart` instead of being repeated across screens.

## v1.19.0

Hardier saves and a sharper picker.

## Improvements

- **Tolerant saves.** One damaged field falls back to its default instead of discarding the whole save, and values are range checked.
- **Save on leave.** Progress is written when the app goes to the background and hearts refresh on return.
- **Allocation free picking.** Wool picking no longer creates an object per triangle.
- **iPad ready.** The iOS app declares full screen mode so portrait only is valid on iPad.

## v1.18.0

The second audit wave: balance guarantees and a calmer render loop.

## Improvements

- **Every color is a multiple of three.** Generated levels top up each color so its column can always clear.
- **Fewer cached levels.** The cache holds six levels instead of sixteen, saving memory on phones.
- **Idle repaints stop.** The 3D scene only repaints when something can actually change, and not at all while a dialog is open.
- **Wins are saved first.** The level reward is stored before the Coin Rush bonus round.
- **Fresh rivals.** Ocean Race opponents no longer repeat their strength every five events.
- **No rating reward.** The rating prompt no longer pays coins, matching store policy.
- **Pinned CI.** The workflow builds with Flutter 3.47.0 instead of a moving stable channel.

## v1.17.0

An audit pass over hearts, boosters, input and stability.

## Improvements

- **Hearts are honest.** A failed level now costs one heart and resets the win streak, once, instead of being charged again on retry.
- **Boosters never waste.** A booster is only consumed when it actually does something.
- **Scissors follow the rules.** They only cut visible wool and go through the normal collection path for targets, stockroom and quests.
- **Frame rate independent spin.** Inertia is measured in radians per second, so 60 and 120 Hz devices feel the same.
- **Dialogs block Back.** The Android back button can no longer leave a dead board behind a win popup.
- **Super charge kept.** Restarting a level no longer throws the Super bonus away.
- **Safer state.** Serialized saves, a quest lookup that cannot throw, emoji safe name trimming, and a retry button if level loading fails.
- **Bonus haptics.** Coin Rush respects the vibration setting.

## v1.16.0

Respecting the system motion setting.

## Improvements

- **Reduce motion.** When the system asks for reduced motion, the idle sculpture spin and the mascot color cycle stop.

## v1.15.0

A motion and layout foundation.

## New features

- **Animated counters.** Coin and heart numbers roll smoothly when they change.
- **Turntable inertia.** Swiping the sculpture keeps it spinning and slowly settling.

## Improvements

- **Shared design tokens.** Spacing, radius, curves and durations now come from one place.
- **Flexible headers.** Every screen title shrinks with an ellipsis instead of overflowing on small phones.
- **Layout guard.** A new test renders every screen at three sizes with the real Roboto font and fails on any overflow.

## v1.14.0

The Mini Pass event.

## New features

- **Mini Pass.** A five tier event track inside the battle pass, with its own rewards earned from cleared levels.

## v1.13.0

Small courtesies from the original game.

## New features

- **Daily free coins.** The shop hands out 100 coins once a day.
- **Rate prompt.** After a few wins Pigmara asks for a rating, and four stars or more pays 100 coins.
- **Auto rotate setting.** You can stop the idle sculpture spin in Settings.
- **Quit confirmation.** Leaving a level now asks first.

## v1.12.0

A wider safety net for the game rules.

## Improvements

- **More automated checks.** Hearts, daily rewards, cards, battle pass, boosters, deals and level revive now have their own tests.
- **Reachable card stars.** Duplicate cards finally turn into stars once the collection is complete, and a premium pack falls back to any missing card when no rare one is left.

## v1.11.0

Three new sculptures and a lighter render loop.

## New features

- **Planet, Ghost and Sun.** Three new sculpture families join the rotation.

## Improvements

- **Less garbage per frame.** The 3D renderer reuses its vertex buffers instead of allocating half a megabyte every frame.
- **Full content check.** A test now generates all 340 levels to prove none of them is broken.

## v1.10.0

An endgame screen and an automated balance guard.

## New features

- **Endgame screen.** After level 340 the play button celebrates your run and points to the level browser for replays.

## Improvements

- **Balance simulation.** An autoplay test now plays sampled levels across the whole range to catch impossible levels.

## v1.9.0

A level intro and a stats page.

## New features

- **Level intro.** Every level opens with its number and sculpture name fading over the stage.
- **Stats.** Settings shows levels won, stars, cards, postcards and your best win streak.
- **Content guard.** A new test samples levels across the whole 340 level range to catch broken sculpture data.

## v1.8.0

A more grounded stage and a celebratory win screen.

## Improvements

- **Grounded sculptures.** A soft rug and a tighter contact shadow sit under every model.
- **Stage vignette.** The play area gets a gentle darkened edge that keeps the eye on the wool.
- **Celebration.** The win popup now shows the chameleon mascot and the stars bounce in.

## v1.7.0

2D task targets and a retry that truly starts over.

## New features

- **Task targets.** Three 2D order cards sit above the stockroom; each fills three holes of its color and pays bonus coins when complete.

## Bug fixes

- **Clean retries.** Replaying a level now always starts from untouched wool instead of reusing a partly solved model.

## v1.6.0

Cleaner dialog text and wool that visibly absorbs color from the bottom up.

## New features

- **Color focus.** A 2D row of yarn chips shows every color left; tap one to spotlight its patches on the sculpture.

## Improvements

- **Bottom-up absorption.** As you pull yarn, the remaining color drains patch by patch from the bottom, with a glowing edge.
- **Clean dialog text.** Dialogs now sit inside a transparent Material, so no stray underline appears under their text.

## v1.5.0

Sculptures with a crisp outline and a calmer, more designed palette.

## Improvements

- **Soft outline.** Every sculpture is drawn with a warm dark rim that makes the shape read clearly against the background.
- **No seams.** Neighboring wool triangles overlap by a fraction of a pixel, so hairline cracks between patches are gone.
- **Harmonized colors.** Each level picks an analogous color family plus one contrasting accent, and small decorations always use the accent.

## v1.4.0

A coin catching bonus round and trickier Crazy levels.

## New features

- **Coin Rush.** Every tenth level ends with a 15 second bonus round: catch coins, dodge bombs, keep what you catch.
- **Junk yarn hazards.** Crazy levels start with yarn already clogging two columns.

## Improvements

- **Bonus coins.** Coins caught in Coin Rush are added to the level reward.

## v1.3.0

Faster level loading, a warmer first launch and sturdier saves.

## New features

- **Welcome screen.** The first launch asks for a name and one of ten wool avatars.
- **Fifteen sculpture families.** Strawberry, frog and moon joined the set.
- **Rotating quests.** The three daily quests are drawn from a pool of five.

## Improvements

- **Smooth level entry.** Levels are generated off the main thread behind a short loading screen, and the next level is prepared while you celebrate.
- **Crash safe saves.** Writes are atomic and the previous save is kept as a backup.
- **Portrait lock.** The game stays upright on phones.
- **Polite music.** Music pauses when the app leaves the foreground.

## v1.2.0

Wool that looks knitted, with livelier feedback.

## New features

- **Knitted texture.** Every sculpture now shows a seamless stitch pattern that follows its surface.
- **Pop bursts.** Clearing a column throws a ring of sparks in the yarn color.

## Improvements

- **Grounded sculptures.** A soft contact shadow sits under every model.
- **Clearer labels.** Travel build buttons show their price and shop packs say what they grant.

## v1.1.0

Smoother wool sculptures and a friendlier touch.

## Improvements

- **Smooth wool shading.** Lighting is now computed per vertex with a key light, a fill light, a soft rim and a highlight.
- **Denser sculptures.** Meshes are generated at a higher resolution, so silhouettes read rounder.
- **Mosaic colors.** Patches cycle through the level palette like real mixed yarn.
- **Forgiving taps.** A near miss around a small patch now still picks it.

## v1.0.0

Pigmara is out: a cozy 3D yarn sorting puzzle with 340 levels.

## New features

- **3D wool sculptures.** Twelve sculpture families are generated as soft knitted shapes that you unwind patch by patch.
- **Stockroom sorting.** Collected yarn drops into matching columns, and three strands of one color pop the column.
- **Touch controls.** Swipe to rotate the sculpture, hold to peek through a patch, and use the zoom slider on crowded levels.
- **340 levels.** Easy, Hard and Crazy levels add colors, pieces, locked columns and inner wool layers.
- **Boosters.** Add Column, Clear Column, Scissors and a free hint.
- **Progression.** Hearts, coins, daily rewards, collectible cards, a travel album, a battle pass, a shop and a piggy bank.
- **Daily quests.** Three quests per day for clearing levels, collecting yarn and popping columns.
- **Ocean Race.** A three day points race against seven computer sailors with a live leaderboard and rank prizes.
- **Super Mode.** Five wins in a row charge a boosted level with an extra column and double coins.
- **Rotating offers.** A one time Starter Pack, a limited deal every three days and a free pick every ten levels.
- **Player profile.** A name and ten wool avatars, shown on the leaderboard.
- **Deeper collection.** Card stars from duplicates, premium packs and buildable travel scenes.
- **Original presentation.** A custom 3D renderer, synthesized sound effects, music and haptics.
- **Offline saves.** Progress lives in a local file with no account and no tracking.
