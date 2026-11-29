local addonName, addon = ...

local GROUP_FINDER_ADDON = "Blizzard_GroupFinder_VanillaStyle"
local DUNGEON_CATEGORY = 2
local LOCATION_UNAVAILABLE = "Location unavailable"
local LOCATION_RIGHT_INSET = 12
local ROLES_TOP_INSET = 10
local ROLES_DELIST_INSET = 38
local ROLE_ICON_SCALE = 0.9
local ROLE_ICON_OVERLAP = 2 -- The role textures have transparent margins.
local DOT_COUNT = 4
local DOT_SIZE = 7
local DOT_SPACING = 3
local DOT_BOTTOM_INSET = 9
local DOT_LABEL_GAP = 2
local DOT_TEXTURE = "Interface\\AddOns\\" .. addonName .. "\\Media\\DistanceDots.tga"
local rowLocations = {}
local scaledRoleIcons = {}

local function IsReadable(value)
    return not issecretvalue or not issecretvalue(value)
end

local function ReadText(value)
    if IsReadable(value) and type(value) == "string" and value ~= "" then
        return value
    end
end

local function GetListing(resultID)
    if not IsReadable(resultID) or type(resultID) ~= "number" then
        return
    end

    local listing = C_LFGList.GetSearchResultInfo(resultID)
    if IsReadable(listing) and listing and IsReadable(listing.isDelisted) and not listing.isDelisted
        and IsReadable(listing.numMembers) then
        return listing
    end
end

local function GetPlayerZone(player)
    if IsReadable(player) and player then
        return ReadText(player.areaName)
    end
end

local function GetLeaderZone(resultID, numMembers)
    local leader = C_LFGList.GetSearchResultLeaderInfo(resultID)
    local zone = GetPlayerZone(leader)
    if not zone and numMembers == 1 then
        return GetPlayerZone(C_LFGList.GetSearchResultPlayerInfo(resultID, 1))
    end
    return zone
end

local function GetListingColorContext(activityIDs)
    if not IsReadable(activityIDs) or type(activityIDs) ~= "table" then
        return
    end

    local browse = LFGBrowseFrame
    local dropdown = browse and browse.ActivityDropdown
    local hasFilter = dropdown and #dropdown.selectedValues > 0
    local singleDungeonFilter = hasFilter and #dropdown.selectedValues == 1
        and browse.CategoryDropdown:GetValue() == DUNGEON_CATEGORY
    local multipleActivities = #activityIDs > 1 and not singleDungeonFilter
    local destination, nearbyZone
    for _, activityID in ipairs(activityIDs) do
        if not IsReadable(activityID) then
            return
        end
        if multipleActivities or not hasFilter or dropdown:ValueIsSelected(activityID) then
            local activityInfo = C_LFGList.GetActivityInfoTable(activityID)
            local zone, nearby = addon.GetActivityEntrance(activityInfo)
            if not zone then
                return
            end
            destination, nearbyZone = zone, nearby
        end
    end
    if multipleActivities then
        return nil, nil, true
    end
    return destination, nearbyZone
end

local function ShouldShowDistanceDots(activityIDs)
    local browse = LFGBrowseFrame
    local dropdown = browse and browse.ActivityDropdown
    local selected = dropdown and dropdown.selectedValues
    if not selected or browse.CategoryDropdown:GetValue() ~= DUNGEON_CATEGORY
        or not IsReadable(activityIDs) or type(activityIDs) ~= "table" then
        return false
    end

    for _, activityID in ipairs(activityIDs) do
        if IsReadable(activityID) and (#selected == 0 or dropdown:ValueIsSelected(activityID)) then
            return true
        end
    end
    return false
end

local function CreateDistanceDots(row, label)
    local dots = {}
    for index = 1, DOT_COUNT do
        local dot = row:CreateTexture(nil, "ARTWORK", nil, 1)
        dot:SetTexture(DOT_TEXTURE)
        dot:SetSize(DOT_SIZE, DOT_SIZE)
        local offset = (DOT_COUNT - index) * (DOT_SIZE + DOT_SPACING)
        dot:SetPoint("TOPRIGHT", label, "BOTTOMRIGHT", -offset, -DOT_LABEL_GAP)
        dots[index] = dot
    end
    return dots
end

local function ScaleRoleIcon(icon)
    if not icon or scaledRoleIcons[icon] then
        return
    end

    local width, height = icon:GetWidth(), icon:GetHeight()
    if width > 0 and height > 0 then
        icon:SetSize(width * ROLE_ICON_SCALE, height * ROLE_ICON_SCALE)
        scaledRoleIcons[icon] = true
    end
end

local function PositionRoleIcon(icon, roles, previousIcon)
    ScaleRoleIcon(icon)
    icon:ClearAllPoints()
    if previousIcon then
        icon:SetPoint("RIGHT", previousIcon, "LEFT", ROLE_ICON_OVERLAP, 0)
    else
        icon:SetPoint("RIGHT", roles, "RIGHT", 0, 0)
    end
end

local function AlignSoloRoles(roles)
    local previousIcon
    for index = #roles.Roles, 1, -1 do
        local icon = roles.Roles[index]
        if icon:IsShown() then
            PositionRoleIcon(icon, roles, previousIcon)
            previousIcon = icon
        end
    end

    roles.RolesText:ClearAllPoints()
    roles.RolesText:SetPoint("RIGHT", previousIcon or roles, "LEFT", -4, 0)
end

local function PositionRoleIcons(row)
    local display = row.DataDisplay
    if not display then
        return
    end

    local roles, reservedWidth = display.Enumerate, 0
    if display.Solo and display.Solo:IsShown() then
        roles = display.Solo
    elseif display.RoleCount and display.RoleCount:IsShown() then
        roles, reservedWidth = display.RoleCount, 24
    end
    if not roles or not roles:IsShown() then
        return
    end

    local rightInset = LOCATION_RIGHT_INSET
    if display.DelistButton and display.DelistButton:IsShown() then
        rightInset = ROLES_DELIST_INSET
    end
    if roles == display.Solo then
        AlignSoloRoles(roles)
    elseif roles == display.Enumerate then
        -- Group slots are ordered from right to left.
        for index, icon in ipairs(roles.Icons) do
            PositionRoleIcon(icon, roles, roles.Icons[index - 1])
        end
    else
        ScaleRoleIcon(roles.TankIcon)
        ScaleRoleIcon(roles.HealerIcon)
        ScaleRoleIcon(roles.DamagerIcon)
        local rightmost
        for _, region in ipairs({ roles:GetRegions() }) do
            local edge = region:IsShown() and region:GetRight()
            if edge and (not rightmost or edge > rightmost) then
                rightmost = edge
            end
        end
        local frameRight = roles:GetRight()
        if rightmost and frameRight then
            rightInset = rightInset - (frameRight - rightmost)
        end
    end

    roles:ClearAllPoints()
    roles:SetSize(display:GetWidth() - reservedWidth, display:GetHeight())
    roles:SetPoint("TOPRIGHT", row, "TOPRIGHT", -rightInset, -ROLES_TOP_INSET)
end

local function UpdateRowLocation(row)
    local location = rowLocations[row]
    local listing = GetListing(row.resultID)
    if not listing then
        if location then
            location.label:Hide()
            if location.dots then
                for _, dot in ipairs(location.dots) do
                    dot:Hide()
                end
            end
        end
        return
    end

    PositionRoleIcons(row)

    if not location then
        local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        label:SetJustifyH("RIGHT")
        label:SetWordWrap(false)
        label:SetMaxLines(1)
        location = { label = label }
        rowLocations[row] = location
    end

    -- The full-height result rows have room underneath the location label.
    local showDots = row.PlaystyleLabel ~= nil and ShouldShowDistanceDots(listing.activityIDs)
    if location.showDots ~= showDots then
        local bottomMargin = row.PlaystyleLabel and 6 or 3
        if showDots then
            bottomMargin = DOT_BOTTOM_INSET + DOT_SIZE + DOT_LABEL_GAP
            location.dots = location.dots or CreateDistanceDots(row, location.label)
        end
        local label = location.label
        label:ClearAllPoints()
        label:SetPoint("BOTTOMLEFT", row, "BOTTOM", 0, bottomMargin)
        label:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -LOCATION_RIGHT_INSET, bottomMargin)
        location.showDots = showDots
    end

    local zone = GetLeaderZone(row.resultID, listing.numMembers)
    local color, filledDots
    if zone then
        color, filledDots = addon.GetZoneColor(zone, GetListingColorContext(listing.activityIDs))
    else
        color, filledDots = addon.GetZoneColor()
    end
    local red, green, blue = color:GetRGB()
    location.label:SetTextColor(red, green, blue)
    location.label:SetText(zone or LOCATION_UNAVAILABLE)
    location.label:Show()

    if location.dots then
        for index, dot in ipairs(location.dots) do
            dot:SetShown(showDots)
            if showDots then
                local filled = index <= filledDots
                local left = filled and 0 or 0.5
                dot:SetTexCoord(left, left + 0.5, 0, 1)
                if filled or filledDots == 0 then
                    dot:SetVertexColor(red, green, blue)
                else
                    dot:SetVertexColor(0.72, 0.72, 0.72)
                end
            end
        end
    end
end

local function ColorTooltipActivities(tooltip, resultID)
    local listing = GetListing(resultID)
    if not listing or not tooltip.activityPool then
        return
    end

    local activityIDs = listing.activityIDs
    if not IsReadable(activityIDs) or type(activityIDs) ~= "table" or #activityIDs < 2 then
        return
    end
    for _, activityID in ipairs(activityIDs) do
        if not IsReadable(activityID) then
            return
        end
    end

    -- Use Blizzard's localized labels and grouping because the pool has no activity IDs.
    local leaderZone = GetLeaderZone(resultID, listing.numMembers)
    local colorsByLabel = {}
    for groupID, groupActivities in pairs(LFGUtil_OrganizeActivitiesByActivityGroup(activityIDs)) do
        for _, activityID in ipairs(groupActivities) do
            local info = C_LFGList.GetActivityInfoTable(activityID)
            local name = info and ReadText(LFGUtil_GetActivityInfoName(info))
            if name then
                local label = groupID == 0 and name or string.format(LFG_LIST_INDENT, name)
                local destination, nearbyZone = addon.GetActivityEntrance(info)
                local color = addon.GetZoneColor(leaderZone, destination, nearbyZone)
                local existing = colorsByLabel[label]
                if existing == nil then
                    colorsByLabel[label] = color
                elseif existing ~= color then
                    colorsByLabel[label] = addon.GetZoneColor()
                end
            end
        end
    end

    for fontString in tooltip.activityPool:EnumerateActive() do
        local color = colorsByLabel[ReadText(fontString:GetText())]
        if color then
            fontString:SetTextColor(color:GetRGB())
        end
    end
end

local function InstallHooks()
    if not LFGBrowseSearchEntry_Update or not LFGBrowseSearchEntryTooltip_UpdateAndShow then
        return false
    end

    hooksecurefunc("LFGBrowseSearchEntry_Update", UpdateRowLocation)
    hooksecurefunc("LFGBrowseSearchEntryTooltip_UpdateAndShow", ColorTooltipActivities)
    return true
end

if not InstallHooks() then
    local loader = CreateFrame("Frame")
    loader:RegisterEvent("ADDON_LOADED")
    loader:SetScript("OnEvent", function(self, event, loadedAddonName)
        if loadedAddonName == GROUP_FINDER_ADDON and InstallHooks() then
            self:UnregisterEvent(event)
        end
    end)
end
