local test = dofile("tests/zone_distance_support.lua")
local addon, expectDots = test.addon, test.expectDots

local childrenByRoot = {
    [947] = { -- Azeroth
        { mapID = 20001, name = "Camp Interior", parentMapID = 20002 },
        { mapID = 20002, name = "Barrens Camp", parentMapID = 1413 },
        { mapID = 20003, name = "Shared Cave", parentMapID = 1413 },
        { mapID = 20004, name = "Shared Cave", parentMapID = 1426 },
        { mapID = 20005, name = "The Barrens", parentMapID = 1426 },
        { mapID = 20006, name = "City Interior", parentMapID = 1458 },
        { mapID = 20007, name = "Barrens Camp", parentMapID = 1413 },
        { mapID = 20008, name = "Unmapped Camp", parentMapID = 20009 },
    },
    [2521] = { -- Zephras Isle
        { mapID = 20010, name = "Island Camp", parentMapID = 2521 },
    },
}
local submapsByID = {}
for _, children in pairs(childrenByRoot) do
    for _, info in ipairs(children) do
        submapsByID[info.mapID] = info
    end
end

local getMapInfo = C_Map.GetMapInfo
function C_Map.GetMapInfo(mapID)
    return submapsByID[mapID] or getMapInfo(mapID)
end

function C_Map.GetMapChildrenInfo(root)
    return childrenByRoot[root]
end

local barrens = assert(addon.GetActivityEntrance({ mapID = 43 })) -- Wailing Caverns
local tirisfal = assert(addon.GetActivityEntrance({ mapID = 189 })) -- Scarlet Monastery
expectDots("Nested submap resolves to its zone", 1, "Camp Interior", barrens)
expectDots("Submaps with the same name and zone remain usable", 1, "Barrens Camp", barrens)
expectDots("Canonical zone name takes precedence over a submap", 1, "The Barrens", barrens)
expectDots("A submap inherits its city's zone", 1, "City Interior", tirisfal)
expectDots("Submaps on separate world maps are indexed", 4, "Island Camp", barrens)

local reportedZone = "tHe BaRrEnS"
expectDots("Zone lookup is case-insensitive", 1, reportedZone, barrens)

local unknownColor = expectDots("Missing location", 0, nil, barrens)
local noDistanceCases = {
    { "Ambiguous locations", "Shared Cave", barrens },
    { "A submap with an unknown parent", "Unmapped Camp", barrens },
    { "Empty location", "", barrens },
    { "Non-text location", 1413, barrens },
    { "Unknown destination", "The Barrens", 99999 },
    { "Unknown location in a multi-activity listing", "Unmapped Camp", nil, true },
}
for _, case in ipairs(noDistanceCases) do
    local label, location, destination, multiple = case[1], case[2], case[3], case[4]
    local color = expectDots(label, 0, location, destination, nil, multiple)
    assert(color == unknownColor, label .. " should use the unavailable color")
end

function issecretvalue(value)
    return value == reportedZone
end
local secretColor = expectDots("Unreadable location", 0, reportedZone, barrens)
assert(secretColor == unknownColor, "Unreadable locations should use the unavailable color")

assert(addon.GetActivityEntrance(nil) == nil, "Missing activity data should yield no entrance")
assert(addon.GetActivityEntrance({}) == nil, "An activity without a map ID should yield no entrance")
assert(addon.GetActivityEntrance({ mapID = 99999 }) == nil, "An unmapped activity should yield no entrance")
assert(addon.GetActivityEntrance({ mapID = 2981 }) == 2482, "Hyjal Summit should resolve without an area name")
