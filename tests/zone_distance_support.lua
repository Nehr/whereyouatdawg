local playerFaction = "Alliance"
local zoneNames = {
    [1411] = "Durotar",
    [1413] = "The Barrens",
    [1420] = "Tirisfal Glades",
    [1421] = "Silverpine Forest",
    [1424] = "Hillsbrad Foothills",
    [1426] = "Dun Morogh",
    [1431] = "Duskwood",
    [1434] = "Stranglethorn Vale",
    [1446] = "Tanaris",
    [1449] = "Un'Goro Crater",
    [1451] = "Silithus",
    [1455] = "Ironforge",
    [1458] = "Undercity",
    [2521] = "Zephras Isle",
}
local areaNames = {
    [35] = "Booty Bay",
    [796] = "Scarlet Monastery",
}

function CreateColor(red, green, blue)
    return { r = red, g = green, b = blue }
end

function UnitFactionGroup(unit)
    assert(unit == "player")
    return playerFaction
end

C_Map = {
    GetMapChildrenInfo = function()
        return {}
    end,
    GetMapInfo = function(mapID)
        local name = zoneNames[mapID]
        return name and { name = name }
    end,
    GetAreaInfo = function(areaID)
        return areaNames[areaID]
    end,
}

local test = { addon = {} }
assert(loadfile("WhereYouAtDawg/ZoneDistance.lua"))("WhereYouAtDawg", test.addon)

function test.setFaction(faction)
    playerFaction = faction
end

function test.expectDots(label, expectedDots, ...)
    local color, dots = test.addon.GetZoneColor(...)
    assert(dots == expectedDots, ("%s: expected %d dots, got %s"):format(label, expectedDots, tostring(dots)))
    return color
end

return test
