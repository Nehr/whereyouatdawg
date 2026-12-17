local playerFaction = "Alliance"
local zoneNames = {
    [1411] = "Durotar",
    [1413] = "The Barrens",
    [1416] = "Alterac Mountains",
    [1418] = "Badlands",
    [1420] = "Tirisfal Glades",
    [1421] = "Silverpine Forest",
    [1424] = "Hillsbrad Foothills",
    [1426] = "Dun Morogh",
    [1427] = "Searing Gorge",
    [1428] = "Burning Steppes",
    [1431] = "Duskwood",
    [1432] = "Loch Modan",
    [1433] = "Redridge Mountains",
    [1434] = "Stranglethorn Vale",
    [1445] = "Dustwallow Marsh",
    [1446] = "Tanaris",
    [1447] = "Azshara",
    [1448] = "Felwood",
    [1449] = "Un'Goro Crater",
    [1451] = "Silithus",
    [1452] = "Winterspring",
    [1455] = "Ironforge",
    [1458] = "Undercity",
    [2482] = "Mount Hyjal",
    [2521] = "Zephras Isle",
}
local areaNames = {
    [35] = "Booty Bay",
    [254] = "Blackrock Mountain",
    [796] = "Scarlet Monastery",
    [2159] = "Onyxia's Lair",
    [16544] = "City of Dalaran",
    [16554] = "Blackmaw Hold",
    [16597] = "Hyjal Summit",
    [16871] = "The Barrow Deeps",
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

local colorsByDots = {
    [1] = { 0.35, 1.00, 0.42 }, -- Green
    [2] = { 1.00, 0.88, 0.30 }, -- Yellow
    [3] = { 1.00, 0.56, 0.22 }, -- Orange
    [4] = { 1.00, 0.34, 0.34 }, -- Red
}

function test.expectDots(label, expectedDots, ...)
    local color, dots, distance = test.addon.GetZoneColor(...)
    assert(dots == expectedDots, ("%s: expected %d dots, got %s"):format(label, expectedDots, tostring(dots)))
    if dots > 0 then
        local expected = colorsByDots[dots]
        assert(color.r == expected[1] and color.g == expected[2] and color.b == expected[3],
            ("%s: wrong color for %d filled dots"):format(label, dots))
    else
        assert(distance == nil, label .. " should have no distance label")
    end
    return color, distance
end

return test
