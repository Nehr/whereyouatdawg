# Where You At, Dawg?

**See who's already close to the dungeon or raid entrance while you browse Group Finder in World of Warcraft: Forever.**

Where You At, Dawg? adds the group leader's or solo player's reported zone to the built-in Looking For Group (LFG) browser. For supported dungeons and raids, color and filled dots show how close they are to the entrance. The dot count conveys distance without relying on color alone.

I made this addon for myself and my friends, then released it in case other players found it useful. It does one useful thing, integrates naturally into the existing interface, and requires nothing from the player after installation. There are no settings, slash commands, or keybindings.

## Installation

The addon targets **World of Warcraft: Forever 1.60.1** (interface `16001`) and has no addon dependencies.

Download the addon from [CurseForge](https://www.curseforge.com/wow/addons/where-you-at-dawg).

## How it works

![Annotated Group Finder results showing reported zones, distance dots, and per-activity tooltip colors](assets/wuad-description.png)

1. **See the zone on the result row.** Compare group and solo listings while you browse.
2. **Read distance at a glance.** One filled dot means nearby. Four filled dots mean a different continent or world map.
3. **Hover to check the distance.** For solo players queued for one dungeon, the tooltip shows the distance beside the dungeon name. For listings with multiple activities, it shows the distance to each entrance.

Full-height dungeon and raid rows use four dots to show distance ranges. The tooltip counts zone transitions along the shortest known route, up to **5+ zones away**. For example, a three-zone trip shows **two yellow dots** on the row and **3 zones away** in yellow in the tooltip.

| Color | Filled dots | Meaning |
| --- | --- | --- |
| Green | 1 | In the entrance zone, one zone transition away, or near a supported shortcut |
| Yellow | 2 | Two or three zone transitions away |
| Orange | 3 | Four or more zone transitions away on a known route |
| Red | 4 | On a different continent or separate world map |
| Light blue | 0 | Known zone with multiple matching supported activities |
| Gray | 0 | Distance unavailable |

When exactly one activity on a listing matches the activity filter, the result row shows the distance to that activity. With an empty filter, all listed activities count as matches.

## Raids and special routes

- **The Barrow Deeps** uses the closer entrance in Mount Hyjal or Winterspring. Players reported inside Blackmaw Hold also count as nearby.
- **Hyjal Summit** uses Mount Hyjal. **Onyxia's Lair** uses Dustwallow Marsh.
- **Blackrock Depths and Blackrock Spire** use the closer approach from Searing Gorge or Burning Steppes. Routes from Loch Modan go through the Badlands because the direct gate is locked.
- **City of Dalaran** uses Alterac Mountains for Alliance and Silverpine Forest for Horde. The addon assumes someone can open the sewer gate, even for solo listings.
- **Gnomeregan** counts all of Stranglethorn Vale as nearby for Horde because of the Booty Bay teleporter.

## Limitations

- If Group Finder can't provide a readable zone, the row shows **Location unavailable**.
- A readable zone appears in gray when proximity can't be calculated, for example if the addon doesn't recognize the zone or the activity has no mapped entrance.
- Distance is a rough estimate based on zone transitions and selected shortcuts. A player in the entrance zone can still be a long ride away.

## Support the project

Where You At, Dawg? is free and open source. I build it in my spare time and plan to keep working on it as I play Forever.

- Star the project on GitHub, recommend it to friends and guildmates, or leave a comment on [CurseForge](https://www.curseforge.com/wow/addons/where-you-at-dawg).
- Report bugs or suggest improvements on [GitHub Issues](https://github.com/Nehr/whereyouatdawg/issues). For a location or distance issue, include the addon version, the activity, the zone shown, and a screenshot if you have one.
- Contributions to the code, translations, and documentation are welcome.

If you'd like to show your support with a donation, please consider a charity of your choice.

Thank you, and may the Dark Lady watch over you!

## Credits

This was my first Lua project. I used AI as a coding and documentation assistant while learning the language.

My wife created all the artwork, icons, and images. No AI-generated art is used in the project, and she deserves all the credit for it!

## Building a release

Update `## Version` in `WhereYouAtDawg/WhereYouAtDawg.toc` and add a matching version heading at the top of `CHANGELOG.md`. From the repository root, run `python scripts/release.py`.

The script runs all tests and checks that the versions match before creating `dist/WhereYouAtDawg-<version>.zip`. A successful build replaces any ZIP with the same version. A failed check leaves existing ZIPs untouched. The script builds locally and does not publish the addon.

## Running tests

With Python and Lua on your `PATH`, run `python scripts/run_tests.py` from the repository root to test without building. It finds Lua suites named `*_test.lua` and Python `unittest` files named `test*.py` in `tests/` and exits with a nonzero status if any suite fails.

GitHub Actions runs the same suites on pushes to `main` and pull requests targeting `main`. You can also run them from the **Tests** workflow in the **Actions** tab.

To run one suite directly, pass its file to Lua, for example `lua tests/zone_lookup_test.lua`. The tests use stubbed WoW APIs and run without the game client.

## License

Distributed under the [MIT License](LICENSE).
