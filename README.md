# Where You At, Dawg?

See where players are before you invite them or join their group. The addon shows the reported zone of the group leader or solo player in WoW’s built-in Group Finder. For supported activities, it estimates how close they are to the instance entrance.

## Compatibility

World of Warcraft: Forever 1.60.1 (interface `16001`). No other addons are required.

## Using the addon

Open Group Finder and browse listings. The zone appears on the right side of each result. Full-height dungeon results also show four dot positions below the zone name.

| Color | Filled dots | Meaning |
| --- | --- | --- |
| Green | 1 | In the entrance zone or one zone transition away |
| Yellow | 2 | Two or three zone transitions away |
| Orange | 3 | Four or more zone transitions away on a known route |
| Red | 4 | On a different continent or separate world map |
| Light blue | 0 | Known zone with multiple supported activities in the listing |
| Gray | 0 | Distance unavailable |

Hover over a multi-activity listing to see proximity colors for individual activities. Select a single dungeon in the activity filter to show its distance color on the result row.

## Commands and settings

The addon runs automatically. There are no slash commands or settings.

## Limitations

- Group Finder supplies the reported location. If that information is missing or unreadable, the row shows **Location unavailable**.
- Proximity requires a recognized zone and an activity with a mapped entrance. The addon shows the reported zone in gray when it cannot estimate distance.
- Distance counts zone transitions along a built-in set of routes, including selected shortcuts. It does not estimate travel time, exact position, or readiness to enter.

## License

Distributed under the [MIT License](LICENSE).
