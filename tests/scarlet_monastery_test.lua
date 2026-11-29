---@diagnostic disable-next-line: undefined-global
local test = dofile("tests/zone_distance_support.lua")
local addon, expectDots = test.addon, test.expectDots

-- Graveyard, Library, Armory, and Cathedral share instance map 189.
test.setFaction("Horde")
local monastery, monasteryShortcut = addon.GetActivityEntrance({ mapID = 189 })
assert(monastery == 1420, "Scarlet Monastery wings should have their entrance in Tirisfal Glades")
assert(monasteryShortcut == nil, "Scarlet Monastery should have no Horde shortcut")

local monasteryNear = expectDots("Tirisfal Glades to Scarlet Monastery", 1, "Tirisfal Glades", monastery)
assert(monasteryNear.g > monasteryNear.r and monasteryNear.g > monasteryNear.b, "Scarlet Monastery nearby color should be green")
for _, area in ipairs({ "Undercity", "Scarlet Monastery", "Silverpine Forest" }) do
    local color = expectDots(area .. " to Scarlet Monastery", 1, area, monastery)
    assert(color == monasteryNear, area .. " should use the same nearby color as Tirisfal Glades")
end
expectDots("Hillsbrad Foothills to Scarlet Monastery", 2, "Hillsbrad Foothills", monastery)
expectDots("Durotar to Scarlet Monastery", 4, "Durotar", monastery)
