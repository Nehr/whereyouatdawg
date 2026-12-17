---@diagnostic disable-next-line: undefined-global
local test = dofile("tests/zone_distance_support.lua")
local addon, expectDots = test.addon, test.expectDots

local barrens = assert(addon.GetActivityEntrance({ mapID = 43 })) -- Wailing Caverns
local distanceCases = {
    { "The Barrens", 1, "same zone" },
    { "Durotar", 1, "1 zone away" },
    { "Tanaris", 2, "2 zones away" },
    { "Un'Goro Crater", 2, "3 zones away" },
    { "Silithus", 3, "4 zones away" },
    { "Dun Morogh", 4, "different continent" },
    { "Zephras Isle", 4, "different world map" },
}
for _, case in ipairs(distanceCases) do
    local area, dots, expected = case[1], case[2], case[3]
    local _, distance = expectDots(area .. " to Wailing Caverns", dots, area, barrens)
    assert(distance == expected, area .. " should show " .. expected)
end

-- From Silithus it takes four transitions to the Barrens, five to Durotar and six to Azshara.
local ragefire = assert(addon.GetActivityEntrance({ mapID = 389 }))
local blackmaw = assert(addon.GetActivityEntrance({ mapID = 2974 }))
local _, five = expectDots("Silithus to Ragefire Chasm", 3, "Silithus", ragefire)
local _, six = expectDots("Silithus to Blackmaw Hold", 3, "Silithus", blackmaw)
assert(five == "5+ zones away" and six == five, "Five or more transitions should share the capped label")

local unknown = expectDots("Unknown area", 0, "Unmapped area", barrens)
local multiple = expectDots("Multiple activities", 0, "Durotar", nil, nil, true)
assert(unknown.r == 0.65 and unknown.g == 0.65 and unknown.b == 0.65, "Unknown distances should be gray")
assert(multiple.r == 0.56 and multiple.g == 0.83 and multiple.b == 1, "Multiple activities should be light blue")
