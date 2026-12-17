---@diagnostic disable-next-line: undefined-global
local test = dofile("tests/zone_distance_support.lua")
local addon = test.addon

local listings = {
    [1] = { numMembers = 1, activityIDs = { 101 }, leader = { areaName = "" } },
    [2] = { numMembers = 2, activityIDs = { 101 }, leader = { areaName = "Durotar" } },
    [3] = { numMembers = 2, activityIDs = { 101, 102, 103, 104 }, leader = { areaName = "Tirisfal Glades" } },
}
local activities = {
    [101] = { mapID = 189, groupID = 0, localizedName = "Donjon" },
    [102] = { mapID = 189, groupID = 0, localizedName = "Donjon" },
    [103] = { mapID = 189, groupID = 1, localizedName = "Donjon" },
    [104] = { mapID = 90, groupID = 1, localizedName = "Donjon" },
}

C_LFGList = {
    GetSearchResultInfo = function(resultID) return listings[resultID] end,
    GetSearchResultLeaderInfo = function(resultID) return listings[resultID].leader end,
    GetSearchResultPlayerInfo = function(resultID, memberIndex)
        assert(resultID == 1 and memberIndex == 1, "Only a solo listing should fall back to its first member")
        return { areaName = "Tirisfal Glades" }
    end,
    GetActivityInfoTable = function(activityID) return activities[activityID] end,
}

local activityDropdown = { selectedValues = {} }
function activityDropdown:ValueIsSelected(activityID)
    for _, selectedID in ipairs(self.selectedValues) do
        if selectedID == activityID then
            return true
        end
    end
    return false
end

LFGBrowseFrame = {
    CategoryDropdown = { GetValue = function() return 2 end },
    ActivityDropdown = activityDropdown,
}
LFG_LIST_INDENT = "  %s"

function LFGUtil_GetActivityInfoName(activityInfo)
    return activityInfo.localizedName
end

function LFGUtil_OrganizeActivitiesByActivityGroup(activityIDs)
    local groups = {}
    for _, activityID in ipairs(activityIDs) do
        local groupID = activities[activityID].groupID
        groups[groupID] = groups[groupID] or {}
        table.insert(groups[groupID], activityID)
    end
    return groups
end

local function noop() end

LFGBrowseSearchEntry_Update = noop
LFGBrowseSearchEntryTooltip_UpdateAndShow = noop
local hooks = {}

function hooksecurefunc(name, callback)
    hooks[name] = callback
end

---@diagnostic disable-next-line: undefined-global
assert(loadfile("WhereYouAtDawg/WhereYouAtDawg.lua"))("WhereYouAtDawg", addon)

local updateRow = assert(hooks.LFGBrowseSearchEntry_Update, "Expected a Group Finder row update hook")
local updateTooltip = assert(hooks.LFGBrowseSearchEntryTooltip_UpdateAndShow,
    "Expected a Group Finder tooltip update hook")

local function newFontString(text)
    return {
        text = text,
        SetJustifyH = noop,
        SetWordWrap = noop,
        SetMaxLines = noop,
        ClearAllPoints = noop,
        SetPoint = noop,
        GetNumPoints = function() return 2 end,
        GetUnboundedStringWidth = function() return 0 end,
        GetText = function(self) return self.text end,
        SetText = function(self, value) self.text = value end,
        SetTextColor = function(self, ...) self.color = { ... } end,
        Show = function(self) self.shown = true end,
        Hide = function(self) self.shown = false end,
    }
end

local function expectColor(fontString, color, message)
    local red, green, blue = color:GetRGB()
    local actual = fontString.color
    assert(actual and actual[1] == red and actual[2] == green and actual[3] == blue, message)
end

local row = { resultID = 1, PlaystyleLabel = {}, dots = {} }

function row:CreateFontString()
    assert(not self.location, "A recycled row should reuse its location label")
    self.location = newFontString()
    return self.location
end

function row:CreateTexture()
    local dot = {
        SetTexture = noop,
        SetSize = noop,
        SetPoint = noop,
        SetTexCoord = function(self, left) self.left = left end,
        SetVertexColor = noop,
        SetShown = function(self, shown) self.shown = shown end,
        Hide = function(self) self.shown = false end,
    }
    table.insert(self.dots, dot)
    return dot
end

-- A solo listing can expose its location only through the member API.
local nearby = addon.GetZoneColor("Tirisfal Glades", 1420)
updateRow(row)
assert(row.location.shown and row.location.text == "Tirisfal Glades", "Expected the solo member's location")
expectColor(row.location, nearby, "Expected the solo location to be colored for the listing's destination")
assert(#row.dots == 4, "Expected four distance dots for a full-height dungeon row")
for index, dot in ipairs(row.dots) do
    assert(dot.shown and dot.left == (index == 1 and 0 or 0.5), "Expected one filled dot for a nearby listing")
end

-- Blizzard can update a row after the listing has vanished, then reuse it.
listings[1] = nil
updateRow(row)
assert(row.location.shown == false, "The location label should hide when its listing disappears")
for _, dot in ipairs(row.dots) do
    assert(dot.shown == false, "The distance dots should hide when their listing disappears")
end

row.resultID = 2
updateRow(row)
assert(row.location.shown and row.location.text == "Durotar", "The recycled row should show the new leader's location")
expectColor(row.location, addon.GetZoneColor("Durotar", 1420), "The recycled label should use the new location color")
assert(#row.dots == 4, "The recycled row should reuse its distance dots")
for _, dot in ipairs(row.dots) do
    assert(dot.shown and dot.left == 0, "The recycled row should show four filled dots for the new listing")
end

listings[2].leader = nil
updateRow(row)
assert(row.location.text == "Location unavailable", "Expected the unavailable label for a group without a leader location")

-- A listing's distance depends on how many of its activities match the filter.
row.resultID = 3
activityDropdown.selectedValues = { 101, 105 }
updateRow(row)
expectColor(row.location, nearby, "One matching activity should use its distance color")
for index, dot in ipairs(row.dots) do
    assert(dot.shown and dot.left == (index == 1 and 0 or 0.5), "One matching nearby activity should fill one dot")
end

activityDropdown.selectedValues = { 101, 104 }
updateRow(row)
local multipleActivities = addon.GetZoneColor("Tirisfal Glades", nil, nil, true)
expectColor(row.location, multipleActivities, "Multiple matching activities should use the multi-activity color")
for _, dot in ipairs(row.dots) do
    assert(dot.shown and dot.left == 0.5, "Multiple matching activities should show empty dots")
end

activityDropdown.selectedValues = { 105, 106 }
updateRow(row)
expectColor(row.location, addon.GetZoneColor(), "A listing without a matching activity should use gray")
for _, dot in ipairs(row.dots) do
    assert(dot.shown == false, "A listing without a matching activity should hide its dots")
end

activityDropdown.selectedValues = {}
updateRow(row)
expectColor(row.location, multipleActivities, "An empty filter should include all listed activities")

-- Matching colors survive a localized label collision. Conflicting colors use gray.
local ungrouped = newFontString("Donjon")
local heading = newFontString("Activités")
local grouped = newFontString("  Donjon")
local lines = { ungrouped, heading, grouped }
local tooltip = { activityPool = {}, GetWidth = function() return 0 end, SetWidth = noop }
function tooltip.activityPool:EnumerateActive()
    local index = 0
    return function()
        index = index + 1
        return lines[index]
    end
end

updateTooltip(tooltip, 3)
expectColor(ungrouped, nearby, "Matching distance colors should survive a localized label collision")
expectColor(grouped, addon.GetZoneColor(), "Conflicting distance colors should fall back to gray on the indented label")
assert(heading.color == nil, "The hook should leave activity group headings alone")
