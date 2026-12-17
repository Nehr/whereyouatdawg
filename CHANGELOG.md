# Changelog

## 1.1.2

- Tooltips now show how far the group leader is from the entrance when a group queues for one dungeon.

## 1.1.1

- Tooltips now show the distance to the entrance for solo players queued for just one dungeon.

## 1.1.0

- Added distance dots for The Barrow Deeps, Hyjal Summit, and Onyxia's Lair.
- Tooltips now show the distance to each entrance when a listing has multiple activities.
- Improved routes around Blackrock Mountain and Loch Modan, and to Dalaran for Horde players.
- Fixed missing leader locations and misleading distances for places with the same name.

## 1.0.4

- Show distance on a Group Finder result when exactly one listed activity matches the filter, even when several activities are selected. With an empty filter, all listed activities count as matches.
- Add tests for activity filtering, solo location fallback, recycled result rows, and tooltips with duplicate localized activity names.
- Use named fields for instance entrance zones and area IDs.
- Include the README screenshot in the release ZIP.

## 1.0.3

- Make the Group Finder tooltip's early return explicit when a listing is unavailable.
- Configure VS Code's Lua diagnostics to recognize Blizzard's Forever Group Finder globals.
- Simplify the zone lookup test fixtures and add coverage for parent maps missing from the map listing.

## 1.0.2

- Reuse map data already supplied by the game when indexing zone names.
- Look up the solo player's zone only when the listing leader's zone is unavailable, and skip row distance calculations when the zone is missing.

## 1.0.1

- Add a custom icon to the in-game AddOns list.

## 1.0.0

First public release for World of Warcraft: Forever 1.60.1 (interface `16001`).

- Show the group leader’s or solo player’s reported zone in the Group Finder browse list.
- Use colors and distance dots to show proximity to supported dungeon entrances.
- Show per-activity proximity colors in tooltips for listings with multiple activities.
- Use a single selected dungeon to show that dungeon’s proximity on the result row.
- Account for selected shortcuts, including the Horde route from Booty Bay to Gnomeregan.
