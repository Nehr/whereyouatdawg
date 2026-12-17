---@diagnostic disable-next-line: undefined-global
local test = dofile("tests/zone_distance_support.lua")
local addon = test.addon

local function check(mapID, origin, dots, text)
    local label = origin .. " to instance " .. mapID
    local destination, shortcut = addon.GetActivityEntrance({ mapID = mapID })
    local _, actual = test.expectDots(label, dots, origin, destination, shortcut)
    assert(actual == text, ("%s: expected %s, got %s"):format(label, text, tostring(actual)))
end

-- Dalaran's map stays in Alterac even when Horde players enter from Silverpine.
test.mapChildrenByRoot[947] = { { mapID = 20001, name = "City of Dalaran", parentMapID = 1416 } }
test.setFaction("Horde")
check(2959, "Silverpine Forest", 1, "same zone")
check(2959, "City of Dalaran", 1, "same zone")
check(2959, "Undercity", 1, "1 zone away")
test.setFaction("Alliance")
check(2959, "City of Dalaran", 1, "same zone")
check(2959, "Alterac Mountains", 1, "same zone")
check(2959, "Silverpine Forest", 2, "2 zones away")

-- A locked Stonewrought Pass sends players through the Badlands in either direction.
check(90, "Searing Gorge", 2, "3 zones away")
for _, id in ipairs({ 229, 230 }) do
    check(id, "Loch Modan", 2, "2 zones away")
    check(id, "Blackrock Mountain", 1, "same zone")
    check(id, "Searing Gorge", 1, "same zone")
    check(id, "Burning Steppes", 1, "same zone")
    check(id, "Badlands", 1, "1 zone away")
    check(id, "Redridge Mountains", 1, "1 zone away")
end

check(249, "Dustwallow Marsh", 1, "same zone")
check(249, "Onyxia's Lair", 1, "same zone")
check(2981, "Mount Hyjal", 1, "same zone")
check(2981, "Hyjal Summit", 1, "same zone")
check(2981, "Winterspring", 1, "1 zone away")
check(3052, "The Barrow Deeps", 1, "same zone")
check(3052, "Mount Hyjal", 1, "same zone")
check(3052, "Winterspring", 1, "same zone")
check(3052, "Felwood", 1, "1 zone away")
check(3052, "Blackmaw Hold", 1, "via Blackmaw Hold")
check(3052, "Azshara", 2, "3 zones away")
check(3052, "Dun Morogh", 4, "different continent")
check(2981, "Felwood", 2, "2 zones away")

for _, id in ipairs({ 309, 409, 469, 509, 531, 533, 2921 }) do
    assert(addon.GetActivityEntrance({ mapID = id }) == nil, "Unexpected raid mapping for " .. id)
end
