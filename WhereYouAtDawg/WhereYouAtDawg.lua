local addonName, addon = ...

local GROUP_FINDER_ADDON = "Blizzard_GroupFinder_VanillaStyle"
local DUNGEON_CATEGORY = 2
local RAID_CATEGORY = 114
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
local TOOLTIP_HORIZONTAL_PADDING = 22 -- Group Finder leaves 11 pixels on each side.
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
    if IsReadable(listing) and listing and IsReadable(listing.isDelisted) and not listing.isDelisted then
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
    if not zone and IsReadable(numMembers) and numMembers == 1 then
        return GetPlayerZone(C_LFGList.GetSearchResultPlayerInfo(resultID, 1))
    end
    return zone
end

local function GetMatchingActivities(activityIDs, activeFilter)
    local matches = {}
    if not IsReadable(activityIDs) or type(activityIDs) ~= "table" then
        return matches, false
    end

    local allReadable = true
    for _, activityID in ipairs(activityIDs) do
        if not IsReadable(activityID) then
            allReadable = false
        elseif not activeFilter or activeFilter:ValueIsSelected(activityID) then
            matches[#matches + 1] = activityID
        end
    end
    return matches, allReadable
end

local function GetListingColorContext(matchingActivities)
    local destination, nearbyZone
    for _, activityID in ipairs(matchingActivities) do
        local activityInfo = C_LFGList.GetActivityInfoTable(activityID)
        local zone, nearby = addon.GetActivityEntrance(activityInfo)
        if not zone then
            return
        end
        destination, nearbyZone = zone, nearby
    end
    if #matchingActivities > 1 then
        return nil, nil, true
    end
    return destination, nearbyZone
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

    local browse = LFGBrowseFrame
    local dropdown = browse and browse.ActivityDropdown
    local selected = dropdown and dropdown.selectedValues
    local activeFilter = selected and #selected > 0 and dropdown
    local matchingActivities, allReadable = GetMatchingActivities(listing.activityIDs, activeFilter)

    -- The full-height result rows have room underneath the location label.
    local category = browse and browse.CategoryDropdown and browse.CategoryDropdown:GetValue()
    local showDots = row.PlaystyleLabel ~= nil and #matchingActivities > 0 and selected ~= nil
        and (category == DUNGEON_CATEGORY or category == RAID_CATEGORY)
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
    -- An unreadable activity can hide another match, leaving the distance unknown.
    if zone and allReadable then
        color, filledDots = addon.GetZoneColor(zone, GetListingColorContext(matchingActivities))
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

local function UpdateTooltipActivities(tooltip, resultID)
    local listing = GetListing(resultID)
    if not listing or not tooltip.activityPool then
        return
    end

    local activityIDs = listing.activityIDs
    if not IsReadable(activityIDs) or type(activityIDs) ~= "table" or #activityIDs == 0 then
        return
    end
    if #activityIDs == 1 then
        local category = LFGBrowseFrame and LFGBrowseFrame.CategoryDropdown
        if not IsReadable(listing.numMembers) or listing.numMembers ~= 1
            or not category or category:GetValue() ~= DUNGEON_CATEGORY then
            return
        end
    end
    for _, activityID in ipairs(activityIDs) do
        if not IsReadable(activityID) then
            return
        end
    end

    -- Use Blizzard's localized labels and grouping because the pool has no activity IDs.
    local leaderZone = GetLeaderZone(resultID, listing.numMembers)
    local distancesByLabel = {}
    for groupID, groupActivities in pairs(LFGUtil_OrganizeActivitiesByActivityGroup(activityIDs)) do
        for _, activityID in ipairs(groupActivities) do
            local info = C_LFGList.GetActivityInfoTable(activityID)
            local name = info and ReadText(LFGUtil_GetActivityInfoName(info))
            if name then
                local label = groupID == 0 and name or string.format(LFG_LIST_INDENT, name)
                local destination, nearbyZone = addon.GetActivityEntrance(info)
                local color, _, distance = addon.GetZoneColor(leaderZone, destination, nearbyZone)
                local existing = distancesByLabel[label]
                if existing == nil then
                    distancesByLabel[label] = { color = color, text = distance }
                elseif existing.color ~= color then
                    existing.color = addon.GetZoneColor()
                    existing.text = nil
                elseif existing.text ~= distance then
                    -- Two localized names can share a color but have different distances.
                    existing.text = nil
                end
            end
        end
    end

    local width = tooltip:GetWidth()
    for fontString in tooltip.activityPool:EnumerateActive() do
        local label = ReadText(fontString:GetText())
        local distance = distancesByLabel[label]
        -- Activity lines also have a right anchor. Group headings only have a left anchor.
        if distance and fontString:GetNumPoints() > 1 then
            fontString:SetTextColor(distance.color:GetRGB())
            if distance.text then
                fontString:SetText(label .. " (" .. distance.text .. ")")
                width = math.max(width, fontString:GetUnboundedStringWidth() + TOOLTIP_HORIZONTAL_PADDING)
            end
        end
    end
    if width > tooltip:GetWidth() then
        tooltip:SetWidth(math.ceil(width))
    end
end

local function InstallHooks()
    if not LFGBrowseSearchEntry_Update or not LFGBrowseSearchEntryTooltip_UpdateAndShow then
        return false
    end

    hooksecurefunc("LFGBrowseSearchEntry_Update", UpdateRowLocation)
    hooksecurefunc("LFGBrowseSearchEntryTooltip_UpdateAndShow", UpdateTooltipActivities)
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
