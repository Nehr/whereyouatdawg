# Where You At, Dawg?

**See who's already close to the dungeon entrance while you browse Group Finder in World of Warcraft: Forever.**

Where You At, Dawg? adds the group leader's or solo player's reported zone to the built-in Looking For Group (LFG) browser. For supported dungeons, color and filled dots show how close they are to the entrance. The dot count conveys distance without relying on color alone.

I made this for myself and my friends, then released it in case other players found it useful. I'm a fan of small addons that do one thing well. It works automatically in Group Finder, with no settings, slash commands, or keybindings.

## Installation

The addon targets **World of Warcraft: Forever 1.60.1** (interface `16001`) and has no addon dependencies.

Download the addon from [CurseForge](https://www.curseforge.com/wow/addons/where-you-at-dawg).

## How it works

![Annotated Group Finder results showing reported zones, distance dots, and per-activity tooltip colors](assets/wuad-description.png)

1. **See the zone on the result row.** Compare group and solo listings while you browse.
2. **Read distance at a glance.** One filled dot means nearby. Four filled dots mean a different continent or world map.
3. **Hover over a listing with multiple activities.** The tooltip color-codes each activity by proximity to its entrance.

Full-height dungeon results show four dot positions below the zone name.

| Color | Filled dots | Meaning |
| --- | --- | --- |
| Green | 1 | In the entrance zone, one zone transition away, or near a supported shortcut |
| Yellow | 2 | Two or three zone transitions away |
| Orange | 3 | Four or more zone transitions away on a known route |
| Red | 4 | On a different continent or separate world map |
| Light blue | 0 | Known zone with multiple matching supported activities |
| Gray | 0 | Distance unavailable |

When exactly one activity on a listing matches the activity filter, the result row shows the distance to that activity. With an empty filter, all listed activities count as matches.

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

From the repository root, run `python scripts/build_dist.py`. The script reads `## Version` from `WhereYouAtDawg/WhereYouAtDawg.toc` and creates `dist/WhereYouAtDawg-<version>.zip`. A successful build replaces any ZIP with the same version.

## Running tests

With Python and Lua on your `PATH`, run `python scripts/run_tests.py` from the repository root. It reports a result for each suite and exits with a nonzero status if any suite fails.

GitHub Actions runs the same suites on pushes to `main` and pull requests targeting `main`. You can also run them from the **Tests** workflow in the **Actions** tab.

To run one suite directly, pass its file to Lua, for example `lua tests/zone_lookup_test.lua`. The tests use stubbed WoW APIs and run without the game client.

## License

Distributed under the [MIT License](LICENSE).
