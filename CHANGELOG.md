# Changelog

## [Unreleased]

## [1.19.0] - 2026-12-31

- Fix crash when Circe has less than 3 options to choose from.
- Allow Hephaestus to scale beyond 2 second cooldown. Each pom after hitting the 2 second limit will reduce the cooldown by 0.03 sec.

## [1.18.0] - 2026-12-27

- Fix Circe's Primal Psychic Connection not showing the correctly scaled values in the preview despite being properly scaled once you click it.
- Further increase Scorch cap to 9999999.
- Add option to increase plasma speed cap to +300% (disabled by default).

## [1.17.1] - 2026-12-11

- Adjust scaling for ZJ bosses' speed.
- Dodge cap reduces by 1% in endless mode after each region.
- Fix duplicate biomes showing up more than the intended amount with certain custom orders.

## [1.17.0] - 2026-12-04

- Add scaling for damage done by Nemesis, Icarus and Heracles in their encounters; effective from region 5.
- Add missing scaling data for supporting Furies in the Vow of Rivals verison of the Fury bosses.
- Add dream dive scaling for TyphonTail's drill mines.

## [1.16.1] - 2026-11-30

- Fix Moon Beam not giving bonus Path of Star points immediately.
- Fix Moon Beam prioritizing Selene in the second room instead of the first.
- Fix duplicate Styx and Ephyra biomes being broken if they repeat more than once per save load.

## [1.16.0] - 2026-11-25

- Add option to allow Blood Triad to be boosted by global damage bonuses. This will only take effect from region 5.

## [1.15.0] - 2026-11-24

- Combo breakers now trigger based on ratio of max health instead of a flat damage amount.
- Custom order bug fixes.

## [1.14.0] - 2026-11-17

- Expand the `Random` option in custom order to include stuff like `Random - Surface` or `Random - Depth 1`.
- Allow duplicate biomes in custom order.

## [1.13.8] - 2026-10-29

- Adjust scaling for Hades and Minotaur.

## [1.13.7] - 2026-10-29

- Block Gift Gift Gift from appearing in the last biome.
- Fix `CurrentRun.Cleared` flag being set in endless mode, causing issues with expected behavior.

## [1.13.6] - 2026-10-24

- Fix endless being broken for Underworld, Surface and Zagreus Journey routes.

## [1.13.5] - 2026-10-22

- Fix Moon Beam not prioritising Path of Stars if the next biome is Tartarus or Summit.

#### Endless
- The region visit order is now displayed behind the trait tray tabs on the run end screen.
- Add MultiDressHelper dependency to handle multiple active Arachne dresses properly.

## [1.13.4] - 2026-10-19

- Update Hades' scaling to match the new scaling in ZJ.
- Clarify when purging wells can show up in the ImGui menu.
- Endless: Fix Zagreus' contract showing up even if you already beat him.

## [1.13.3] - 2026-10-03

- Show an announcement screen explaining endless mode the first time a user starts one.

## [1.13.2] - 2026-10-01

- Block endless button in ZJ victory screen until 10 wins have been achieved.

## [1.13.1] - 2026-09-20

- Fix Vow of Menace scaling bug for ZJ enemies.

## [1.13.0] - 2026-09-20

- Fix Vow of Menace scaling up enemies when no replacement is found.
- Add a way to end an endless run by holding down `Gift + Salute`.

## [1.12.0] - 2026-09-11

- Add endless option for regular runs.

## [1.11.0] - 2026-09-08

- Allow the dodge cap in endless to be configurable.
- Fix normal runs being affected by the `biome_count` setting.

## [1.10.0] - 2026-09-02

- Allow configuring how frequently new gods/hammers are added to the loot pool.
- Fix Worry Free staying visisble after triggering endless mode.

## [1.9.0] - 2026-08-25

- Allow configuring how endless scales enemy health and damage after 12 regions.
- Fix some voice lines not playing at the appropriate run depth.
- Cleanup more stuff on triggering endless mode.

## [1.8.1] - 2026-08-16

- Allow repeat NPC encounters in endless mode.

## [1.8.0] - 2026-08-16

- Added endless mode. Can activate it in the Victory screen of a Dream Dive to continue that run.

## [1.7.5] - 2026-08-13

- Minor GameOverScreen compat (failed runs will show the remaining biomes as ?)
- ImGui perf improvements
- Optional ZJ dependency

## [1.7.4] - 2026-08-01

- Minor compat update for Zagreus Journey v1.2.0
- Minor UI fix

#### Dev

- Replace Context.Wrap.Static with Context.Env

## [1.7.3] - 2026-07-22

- Fix the "Hard last biome" setting sometimes picking an already vistied biome

## [1.7.2] - 2026-07-20

- Fig lag when opening keepsake and chaos trial menus

## [1.7.1] - 2026-07-18

- BoonOverflowFix is now a dependency, as boons are very likely to overflow in 8+ zone runs
- Nerf Circe's shrink/dodge boon
- Dream Purging Wells now have a shadow tile :)

## [1.7.0] - 2026-07-05

- Add support for dependant mods to draw their ImGui in this mod's ImGui window
- Potential fix for shop music
- Block purging well from spawning if normal well shop is not eligible

## [1.6.5] - 2026-07-02

- Fix Chronos and Typhon shops never scaling up in the second half of the run.

## [1.6.4] - 2026-06-26

- Fix enabling/disabling ZJ biomes not working properly for Custom Order.
- Fix Chronos and Typhon shops scaling up earlier than expected.

## [1.6.3] - 2026-06-23

- Bump h2m and remove vsync workaround

## [1.6.2] - 2026-06-19

- More perf improvements for the ImGui menu
- Fix scorch cap being removed outside Dream Dives
- Fix Shrine of Hermes delivering rewards a bit too far in Hypnos rooms

## [1.6.1] - 2026-06-17

- Fix nil reference

## [1.6.0] - 2026-06-17

- Add trap scaling for H1 biomes
- Allow configuring damage and health scaling ramp up

## [1.5.0] - 2026-06-10

- Change scorch cap to 9999 in Dream Dives
- Allow Random biome selection in custom order fields

## [1.4.0] - 2026-06-05

- Fix Hermes early delivery in longer/shorter runs after Post Launch Patch 2 - Hotfix 3
- Add toggle for H1 biomes to appear in dream dives.
- Add a soft cap to Wisply Wiles and Hasty Retreat during Dream Dives.

## [1.3.2] - 2026-05-31

- Plentiful Forage overrides now part of Resources_In_Chaos_Trials

## [1.3.1] - 2026-05-29

- Fix HUD being disabled during Typhon tiny Mel phase
- Give better feedback whenever a config is automatically changed when certain requirements are not met

## [1.3.0] - 2026-05-28

- Add NPC boon scaling for biomes 5-12
- Fix Unrivaled Eris not equipping the correct rail model when visage forms are disabled

## [1.2.0] - 2026-05-26

- Adjust scaling for various enemies
- Add 6th god and 4th hammer after 8 regions
- Initial support for future Dream Dives x Chaos Trials

## [1.1.1] - 2026-05-21

- Fix readme

## [1.1.0] - 2026-05-21

- Add scaling for secret boss fights
- Add more options to configure random biome pool selection behavior
- Fix scaling for biomes 9-12
- Fix mod not working if Zagreus' Journey is not installed

## [1.0.2] - 2026-05-18

- Add additional chceks for max biome count allowed when ZJ is installed

## [1.0.1] - 2026-05-18

- Add a minimum required version check (1.1.0) for Zagreus Journey support
- Patch enemy scaling in a better way to avoid conflicts with mods like Dx2_Enemies, etc.

## [1.0.0] - 2026-05-17

- First version of the mod!

[unreleased]: https://github.com/adi1998/DreamDiveTweaks/compare/1.19.0...HEAD
[1.19.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.18.0...1.19.0
[1.18.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.17.1...1.18.0
[1.17.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.17.0...1.17.1
[1.17.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.16.1...1.17.0
[1.16.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.16.0...1.16.1
[1.16.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.15.0...1.16.0
[1.15.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.14.0...1.15.0
[1.14.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.8...1.14.0
[1.13.8]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.7...1.13.8
[1.13.7]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.6...1.13.7
[1.13.6]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.5...1.13.6
[1.13.5]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.4...1.13.5
[1.13.4]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.3...1.13.4
[1.13.3]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.2...1.13.3
[1.13.2]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.1...1.13.2
[1.13.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.13.0...1.13.1
[1.13.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.12.0...1.13.0
[1.12.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.11.0...1.12.0
[1.11.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.10.0...1.11.0
[1.10.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.9.0...1.10.0
[1.9.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.8.1...1.9.0
[1.8.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.8.0...1.8.1
[1.8.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.7.5...1.8.0
[1.7.5]: https://github.com/adi1998/DreamDiveTweaks/compare/1.7.4...1.7.5
[1.7.4]: https://github.com/adi1998/DreamDiveTweaks/compare/1.7.3...1.7.4
[1.7.3]: https://github.com/adi1998/DreamDiveTweaks/compare/1.7.2...1.7.3
[1.7.2]: https://github.com/adi1998/DreamDiveTweaks/compare/1.7.1...1.7.2
[1.7.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.7.0...1.7.1
[1.7.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.6.5...1.7.0
[1.6.5]: https://github.com/adi1998/DreamDiveTweaks/compare/1.6.4...1.6.5
[1.6.4]: https://github.com/adi1998/DreamDiveTweaks/compare/1.6.3...1.6.4
[1.6.3]: https://github.com/adi1998/DreamDiveTweaks/compare/1.6.2...1.6.3
[1.6.2]: https://github.com/adi1998/DreamDiveTweaks/compare/1.6.1...1.6.2
[1.6.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.6.0...1.6.1
[1.6.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.5.0...1.6.0
[1.5.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.4.0...1.5.0
[1.4.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.3.2...1.4.0
[1.3.2]: https://github.com/adi1998/DreamDiveTweaks/compare/1.3.1...1.3.2
[1.3.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.3.0...1.3.1
[1.3.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.2.0...1.3.0
[1.2.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.1.1...1.2.0
[1.1.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.1.0...1.1.1
[1.1.0]: https://github.com/adi1998/DreamDiveTweaks/compare/1.0.2...1.1.0
[1.0.2]: https://github.com/adi1998/DreamDiveTweaks/compare/1.0.1...1.0.2
[1.0.1]: https://github.com/adi1998/DreamDiveTweaks/compare/1.0.0...1.0.1
[1.0.0]: https://github.com/adi1998/DreamDiveTweaks/compare/...1.0.0