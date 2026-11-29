# Where You At, Dawg?

**See where group leaders or solo players are relative to the dungeon entrance right in the Group Finder.**

---

Looking for a dungeon run? See who’s already close to the entrance while you browse.

The addon adds the reported zone of the group leader or solo player to the built-in Looking For Group browser. For supported dungeons, color and distance dots show whether they’re nearby, a few zones away, or on another continent. When a listing covers several activities, hover over it to check proximity for each entrance.

## How does it work?

![Annotated Group Finder results showing reported zones, distance dots, and per-activity tooltip colors](assets/wuad-description.png)

1. **See the zone on the result row.** Compare group and solo listings while you browse.
2. **Read distance at a glance.** One green dot means nearby. Four red dots mean a different continent or world map.
3. **Check each activity in the tooltip.** A group listing several dungeons can be close to one entrance and far from another.

Distance is based on zone connections and reflects the reported location of the group leader or solo player. It’s a quick way to judge who’s already close to the entrance.

## Compatibility

World of Warcraft: Forever 1.60.1 (interface `16001`). No other addons are required.

## Using the addon

Full-height dungeon results show four dot positions below the zone name.

| Color | Filled dots | Meaning |
| --- | --- | --- |
| Green | 1 | In the entrance zone or one zone transition away |
| Yellow | 2 | Two or three zone transitions away |
| Orange | 3 | Four or more zone transitions away on a known route |
| Red | 4 | On a different continent or separate world map |
| Light blue | 0 | Known zone with multiple supported activities in the listing |
| Gray | 0 | Distance unavailable |

Select a single dungeon in the activity filter to show its distance color on the result row.

## Commands and settings

The addon runs automatically. There are no slash commands or settings.

## Limitations

- Group Finder supplies the reported location. If that information is missing or unreadable, the row shows **Location unavailable**.
- Proximity requires a recognized zone and an activity with a mapped entrance. The addon shows the reported zone in gray when it cannot estimate distance.
- Distance counts zone transitions along a built-in set of routes, including selected shortcuts. It does not estimate travel time, exact position, or readiness to enter.

## Building a release

From the repository root, run `python scripts/build_dist.py`. The script reads `## Version` from `WhereYouAtDawg/WhereYouAtDawg.toc` and creates `dist/WhereYouAtDawg-<version>.zip`. A successful build replaces any ZIP with the same version.

## Running tests

With Python and Lua on your `PATH`, run `python scripts/run_tests.py` from the repository root. It reports a result for each suite and exits with a nonzero status if any suite fails.

GitHub Actions runs the same suites on pushes to `main` and pull requests targeting `main`. You can also run them from the **Tests** workflow in the **Actions** tab.

To run one suite directly, pass its file to Lua, for example `lua tests/zone_lookup_test.lua`. The tests use stubbed WoW APIs and run without the game client.

## AI disclaimer

I am a software developer by day and enjoy writing code. However I have never coded something in Lua before, so this has been a learning experience. I've used AI as a coding assistant throughout this project as well as for documentation.

But all artwork, icons and images were created by my wife. No AI-generated art is used in this project, and she deserves all the credit for it!

## License

Distributed under the [MIT License](LICENSE).
