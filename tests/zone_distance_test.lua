---@diagnostic disable-next-line: undefined-global
local test = dofile("tests/zone_distance_support.lua")
local addon, expectDots = test.addon, test.expectDots

local barrens = assert(addon.GetActivityEntrance({ mapID = 43 })) -- Wailing Caverns
local distanceCases = {
    { "The Barrens", 1 },     -- Same zone
    { "Durotar", 1 },         -- One transition
    { "Tanaris", 2 },         -- Two transitions
    { "Un'Goro Crater", 2 },  -- Three transitions
    { "Silithus", 3 },        -- Four transitions
    { "Dun Morogh", 4 },      -- Different continent
    { "Zephras Isle", 4 },    -- Separate world map
}
for _, case in ipairs(distanceCases) do
    local area, dots = case[1], case[2]
    expectDots(area .. " to Wailing Caverns", dots, area, barrens)
end

local unknownColor = expectDots("Unknown area", 0, "Unmapped area", barrens)
local multipleColor = expectDots("Multiple activities", 0, "Durotar", nil, nil, true)
assert(unknownColor ~= multipleColor, "Unknown and multiple-activity listings should use different colors")
