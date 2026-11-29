local _, addon = ...
local STRANGLETHORN_VALE_MAP_ID = 1434

-- Each route is bidirectional and listed once, using Forever UI map IDs.
local zoneConnections = {
    [1415] = { -- Eastern Kingdoms
        [1416] = { 1422, 1424 },       -- Alterac Mountains
        [1417] = { 1424, 1437 },       -- Arathi Highlands
        [1418] = { 1427, 1432, 2548 }, -- Badlands
        [1419] = { 1435 },             -- Blasted Lands
        [1420] = { 1421, 1422 },       -- Tirisfal Glades
        [1421] = { 1424 },             -- Silverpine Forest
        [1422] = { 1423, 1425 },       -- Western Plaguelands
        [1424] = { 1425 },             -- Hillsbrad Foothills
        [1426] = { 1432 },             -- Dun Morogh
        [1427] = { 1428, 1432 },       -- Searing Gorge
        [1428] = { 1433, 2548 },       -- Burning Steppes
        [1429] = { 1431, 1433, 1436 }, -- Elwynn Forest
        [1430] = { 1431, 1435 },       -- Deadwind Pass
        [1431] = { 1433, 1434, 1436 }, -- Duskwood
        [1432] = { 1437 },             -- Loch Modan
        [1433] = { 2548 },             -- Redridge Mountains
        [1435] = { 2548 },             -- Swamp of Sorrows
    },
    [1414] = { -- Kalimdor
        [1411] = { 1413 },                   -- Durotar
        [1412] = { 1413 },                   -- Mulgore
        [1413] = { 1440, 1441, 1442, 1445 }, -- The Barrens
        [1438] = { 1439 },                   -- Teldrassil (Auberdine ferry)
        [1439] = { 1440 },                   -- Darkshore
        [1440] = { 1442, 1447, 1448 },       -- Ashenvale
        [1441] = { 1444, 1446 },             -- Thousand Needles
        [1442] = { 1443 },                   -- Stonetalon Mountains
        [1443] = { 1444, 2652 },             -- Desolace
        [1446] = { 1449 },                   -- Tanaris
        [1448] = { 1450, 1452 },             -- Felwood
        [1449] = { 1451 },                   -- Un'Goro Crater
        [1450] = { 1452 },                   -- Moonglade
        [1452] = { 2482 },                   -- Winterspring
    },
    [2521] = { [2521] = {} }, -- Zephras Isle has its own world map.
}

local cityZones = {
    [1453] = 1429, -- Stormwind City
    [1454] = 1411, -- Orgrimmar
    [1455] = 1426, -- Ironforge
    [1456] = 1412, -- Thunder Bluff
    [1457] = 1438, -- Darnassus
    [1458] = 1420, -- Undercity
}

-- Localized AreaTable ID -> parent zone UI map ID.
local areaZones = {
    [35] = STRANGLETHORN_VALE_MAP_ID, -- Booty Bay
    [279] = 1416,                   -- Dalaran (Alterac Mountains)
}

-- Instance game map ID -> { entrance zone UI map ID, localized AreaTable ID }.
local instances = {
    [33] = { 1421, 209 },     -- Shadowfang Keep
    [34] = { 1429, 717 },     -- The Stockade
    [36] = { 1436, 1581 },    -- The Deadmines
    [43] = { 1413, 718 },     -- Wailing Caverns
    [47] = { 1413, 491 },     -- Razorfen Kraul
    [48] = { 1440, 719 },     -- Blackfathom Deeps
    [70] = { 1418, 1337 },    -- Uldaman
    [90] = { 1426, 721, hordeNearbyZone = STRANGLETHORN_VALE_MAP_ID }, -- Gnomeregan
    [109] = { 1435, 1477 },   -- The Temple of Atal'Hakkar
    [129] = { 1413, 722 },    -- Razorfen Downs
    [189] = { 1420, 796 },    -- Scarlet Monastery (all wings)
    [209] = { 1446, 1176 },   -- Zul'Farrak
    [229] = { 1427, 1583 },   -- Blackrock Spire
    [230] = { 1427, 1584 },   -- Blackrock Depths
    [249] = { 1445, 2159 },   -- Onyxia's Lair
    [289] = { 1422, 2057 },   -- Scholomance
    [309] = { 1434, 1977 },   -- Zul'Gurub
    [329] = { 1423, 2017 },   -- Stratholme
    [349] = { 1443, 2100 },   -- Maraudon
    [389] = { 1411, 2437 },   -- Ragefire Chasm
    [409] = { 1427, 2717 },   -- Molten Core
    [429] = { 1444, 2557 },   -- Dire Maul
    [469] = { 1427, 2677 },   -- Blackwing Lair
    [509] = { 1451, 3429 },   -- Ruins of Ahn'Qiraj
    [531] = { 1451, 3428 },   -- Temple of Ahn'Qiraj
    [533] = { 1423, 3456 },   -- Naxxramas
    [2921] = { 1423, 16394 }, -- Naxxramas (Forever map)
    [2959] = { 1416, 16544 }, -- City of Dalaran
    [2970] = { 1434, 16550 }, -- The Drowned City
    [2974] = { 1447, 16554 }, -- Blackmaw Hold
    [2981] = { 2482 },        -- Hyjal Summit
    [2994] = { 1445, 16620 }, -- Alcaz Prison
    [2998] = { 1437, 16732 }, -- Excavation Site: Wetlands
    [2999] = { 1420, 16611 }, -- Ruins of Lordaeron
    [3001] = { 1449, 16667 }, -- The Shaper's Terrace
    [3039] = { 2548, 16842 }, -- Krol'dok Stronghold
    [3065] = { 1426, 16919 }, -- The Hall of Thanes
}

local UNKNOWN = CreateColor(0.65, 0.65, 0.65)
local MULTIPLE_ACTIVITIES = CreateColor(0.56, 0.83, 1)
local NEAR = CreateColor(0.35, 1.00, 0.42)
local MEDIUM = CreateColor(1.00, 0.88, 0.30)
local FAR = CreateColor(1.00, 0.56, 0.22)
local OTHER_CONTINENT = CreateColor(1.00, 0.34, 0.34)

local continentByZone = {}
local neighborsByZone = {}
for continent, connections in pairs(zoneConnections) do
    for zone, neighbors in pairs(connections) do
        continentByZone[zone] = continent
        neighborsByZone[zone] = neighborsByZone[zone] or {}
        for _, neighbor in ipairs(neighbors) do
            continentByZone[neighbor] = continent
            neighborsByZone[neighbor] = neighborsByZone[neighbor] or {}
            table.insert(neighborsByZone[zone], neighbor)
            table.insert(neighborsByZone[neighbor], zone)
        end
    end
end

local zonesByName
local stepsByDestination = {}

local function GetNameKey(name)
    if (not issecretvalue or not issecretvalue(name)) and type(name) == "string" and name ~= "" then
        return name:lower()
    end
end

local function GetZoneForMap(mapID, mapsByID)
    while mapID and mapID > 0 do
        if cityZones[mapID] or continentByZone[mapID] then
            return cityZones[mapID] or mapID
        end

        local info = mapsByID[mapID] or C_Map.GetMapInfo(mapID)
        mapID = info and info.parentMapID
    end
end

local function AddZoneName(name, zone)
    local key = GetNameKey(name)
    if key then
        local existing = zonesByName[key]
        -- Some cave maps share names. Leave ambiguous names uncolored.
        if existing == nil then
            zonesByName[key] = zone
        elseif existing ~= zone then
            zonesByName[key] = false
        end
    end
end

local function IndexZones()
    zonesByName = {}
    local mapsByID = {}
    for _, root in ipairs({ 947, 2521 }) do -- Azeroth and Zephras Isle
        for _, info in ipairs(C_Map.GetMapChildrenInfo(root, nil, true) or {}) do
            mapsByID[info.mapID] = info
        end
    end
    for mapID, info in pairs(mapsByID) do
        local zone = GetZoneForMap(mapID, mapsByID)
        if zone then
            AddZoneName(info.name, zone)
        end
    end

    for _, instance in pairs(instances) do
        if instance[2] then
            AddZoneName(C_Map.GetAreaInfo(instance[2]), instance[1])
        end
    end
    for areaID, zone in pairs(areaZones) do
        local key = GetNameKey(C_Map.GetAreaInfo(areaID))
        if key then
            zonesByName[key] = zone
        end
    end

    -- Prefer the actual zone and city names over any similarly named submaps.
    for zone in pairs(continentByZone) do
        local info = mapsByID[zone] or C_Map.GetMapInfo(zone)
        local key = info and GetNameKey(info.name)
        if key then
            zonesByName[key] = zone
        end
    end
    for city, zone in pairs(cityZones) do
        local info = mapsByID[city] or C_Map.GetMapInfo(city)
        local key = info and GetNameKey(info.name)
        if key then
            zonesByName[key] = zone
        end
    end
end

function addon.GetActivityEntrance(activityInfo)
    local instance = activityInfo and instances[activityInfo.mapID]
    if not instance then
        return
    end

    local nearbyZone
    if instance.hordeNearbyZone and UnitFactionGroup("player") == "Horde" then
        nearbyZone = instance.hordeNearbyZone
    end
    return instance[1], nearbyZone
end

local function GetZoneSteps(destination)
    local steps = stepsByDestination[destination]
    if steps then
        return steps
    end

    steps = { [destination] = 0 }
    local queue = { destination }
    local head = 1
    while head <= #queue do
        local current = queue[head]
        head = head + 1
        for _, neighbor in ipairs(neighborsByZone[current]) do
            if not steps[neighbor] then
                steps[neighbor] = steps[current] + 1
                queue[#queue + 1] = neighbor
            end
        end
    end
    stepsByDestination[destination] = steps
    return steps
end

function addon.GetZoneColor(areaName, destination, nearbyZone, multipleActivities)
    local destinationContinent = continentByZone[destination]
    local name = GetNameKey(areaName)
    if not name or (not destinationContinent and not multipleActivities) then
        return UNKNOWN, 0
    end
    if not zonesByName then
        IndexZones()
    end
    local zone = zonesByName[name]
    if not zone then
        return UNKNOWN, 0
    end
    if multipleActivities then
        return MULTIPLE_ACTIVITIES, 0
    end
    if zone == nearbyZone then
        return NEAR, 1
    end
    if continentByZone[zone] ~= destinationContinent then
        return OTHER_CONTINENT, 4
    end

    local steps = GetZoneSteps(destination)[zone]
    if not steps then
        return UNKNOWN, 0
    elseif steps <= 1 then
        return NEAR, 1
    elseif steps <= 3 then
        return MEDIUM, 2
    end
    return FAR, 3
end
