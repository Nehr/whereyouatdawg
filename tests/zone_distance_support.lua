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

local test = { addon = {}, mapChildrenByRoot = {}, mapInfoByID = {} }

function CreateColor(red, green, blue)
    local color = { r = red, g = green, b = blue }
    function color:GetRGB()
        return self.r, self.g, self.b
    end
    return color
end

function UnitFactionGroup(unit)
    assert(unit == "player")
    return playerFaction
end

C_Map = {
    GetMapChildrenInfo = function(root)
        return test.mapChildrenByRoot[root]
    end,
    GetMapInfo = function(mapID)
        local name = zoneNames[mapID]
        return test.mapInfoByID[mapID] or (name and { name = name })
    end,
    GetAreaInfo = function(areaID)
        return areaNames[areaID]
    end,
}

-- The standalone Lua test runner provides loadfile.
---@diagnostic disable-next-line: undefined-global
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
