---@diagnostic disable-next-line: undefined-global
local test = dofile("tests/zone_distance_support.lua")
local addon, expectDots = test.addon, test.expectDots

local function checkGnomeregan(faction, expectedNearbyZone, expectedShortcutDots)
    test.setFaction(faction)
    local entrance, nearbyZone = addon.GetActivityEntrance({ mapID = 90 })
    assert(entrance == 1426, faction .. " Gnomeregan entrance should be in Dun Morogh")
    assert(nearbyZone == expectedNearbyZone, faction .. " Gnomeregan shortcut zone is incorrect")

    expectDots(faction .. " Stranglethorn Vale to Gnomeregan", expectedShortcutDots, "Stranglethorn Vale", entrance, nearbyZone)
    local _, distance = expectDots(faction .. " Booty Bay to Gnomeregan", expectedShortcutDots, "Booty Bay", entrance, nearbyZone)
    local expected = faction == "Horde" and "shortcut nearby" or "5+ zones away"
    assert(distance == expected, faction .. " Booty Bay to Gnomeregan should show " .. expected)
    expectDots(faction .. " Ironforge to Gnomeregan", 1, "Ironforge", entrance, nearbyZone)
    expectDots(faction .. " Duskwood to Gnomeregan", 3, "Duskwood", entrance, nearbyZone)
end

checkGnomeregan("Alliance", nil, 3)
checkGnomeregan("Horde", 1434, 1)

local deadmines, deadminesShortcut = addon.GetActivityEntrance({ mapID = 36 })
assert(deadmines == 1436 and deadminesShortcut == nil, "Deadmines should have its usual entrance and no Horde shortcut")
expectDots("Horde Stranglethorn Vale to Deadmines", 2, "Stranglethorn Vale", deadmines, deadminesShortcut)
