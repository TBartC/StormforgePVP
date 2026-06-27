_G["BINDING_HEADER_STORMFORGEPVP"] = "StormforgePvP"
local L = StormforgePvPFrameLocalisation
local LDB = LibStub("LibDataBroker-1.1")
local LDBIcon = LibStub("LibDBIcon-1.0")

function ToggleStormforgePvP()
    if StormforgePvPFrame:IsShown() then
        StormforgePvPFrame:Hide()
    else
        StormforgePvPFrame:Show()
    end
end

-- function copied from LibDBIcon-1.0.lua
local function getAnchors(frame)
	local x, y = frame:GetCenter()
	if not x or not y then return "CENTER" end
	local hHalf = (x > UIParent:GetWidth()*2/3) and "RIGHT" or (x < UIParent:GetWidth()/3) and "LEFT" or ""
	local vHalf = (y > UIParent:GetHeight()/2) and "TOP" or "BOTTOM"
	return vHalf..hHalf, frame, (vHalf == "TOP" and "BOTTOM" or "TOP")..hHalf
end

local function tooltip_draw()
    local tooltip = GameTooltip
    tooltip:ClearLines()
    tooltip:AddDoubleLine("StormforgePvP", "1.0.0")
    tooltip:AddLine(" ")
    tooltip:AddLine(L["|cffeda55fLeft-Click or Right-Click|r to toggle showing the main window."], 0.2, 1, 0.2)
    tooltip:AddLine(L["|cffeda55fMiddle-Click|r to toggle the minimap icon on or off."], 0.2, 1, 0.2);
    tooltip:Show()
end

local function ScaleMinimapIcon()
    local icon = LDBIcon.objects["StormforgePvP"].icon
    icon:ClearAllPoints()
    icon:SetTexCoord(0, 1, 0, 1)
    icon:SetHeight(31)
    icon:SetWidth(31)
    icon:SetPoint("CENTER", 0, -1)
end

local function ToggleMinimap()
    StormforgePvPSaved.minimap.hide = not StormforgePvPSaved.minimap.hide
    if StormforgePvPSaved.minimap.hide then
        LDBIcon:Hide("StormforgePvP");
        print(L["Use /sfpvp minimap to show the minimap icon again."])
    else
        LDBIcon:Show("StormforgePvP");
        ScaleMinimapIcon()
    end
end

local Broker_StormforgePvP
local colorElapsed = 0
local colorDelay = 2
local r, g, b = 0.8, 0, 1
local r2, g2, b2 = random(2)-1, random(2)-1, random(2)-1
local colorFrame = CreateFrame("frame")
local tooltip_update_frame = CreateFrame("frame")
Broker_StormforgePvP = LDB:NewDataObject("StormforgePvP", {
    type = "launcher",
    text = "StormforgePvP",
    icon = "Interface\\BattlefieldFrame\\Battleground-" .. UnitFactionGroup("player"),
    OnClick = function(self, button)
        if(button == 'MiddleButton') then
            ToggleMinimap()
        else
            ToggleStormforgePvP()
        end
        tooltip_draw()
    end,
    OnEnter = function(self)
        colorFrame:SetScript("OnUpdate", function(self, elaps)
            colorElapsed = colorElapsed + elaps
            if(colorElapsed > colorDelay) then
                colorElapsed = colorElapsed - colorDelay
                r, g, b = r2, g2, b2
                r2, g2, b2 = random(2)-1, random(2)-1, random(2)-1
            end
            Broker_StormforgePvP.iconR = r + (r2 - r) * colorElapsed / colorDelay
            Broker_StormforgePvP.iconG = g + (g2 - g) * colorElapsed / colorDelay
            Broker_StormforgePvP.iconB = b + (b2 - b) * colorElapsed / colorDelay
        end);
        local elapsed = 0
        local delay = 1
        tooltip_update_frame:SetScript("OnUpdate", function(self, elap)
            elapsed = elapsed + elap
            if(elapsed > delay) then
                elapsed = 0
                tooltip_draw()
            end
        end);
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:SetPoint(getAnchors(self))
        tooltip_draw()
    end,
    OnLeave = function(self)
        colorFrame:SetScript("OnUpdate", nil)
        tooltip_update_frame:SetScript("OnUpdate", nil)
        GameTooltip:Hide()
    end,
    iconR = 0.6,
    iconG = 0,
    iconB = 1
})

local ARENA_TEAMS = {}
ARENA_TEAMS[1] = 2
ARENA_TEAMS[2] = 3
ARENA_TEAMS[3] = 5

local BATTLEGROUNDS = {}
-- COMMENT FOR RANDOM OPTION, StormforgePvP.xml lines: 158, 172, 175 
--BATTLEGROUNDS[1] = {name = L["Random Battleground"], maxPlayers = nil, desc = L["Join a random battleground."]}
BATTLEGROUNDS[2] = {name = L["Alterac Valley"], maxPlayers = 40, command = "av", desc = L["Hidden within the Alterac Mountains, Alterac Valley is the home of Thrall's own clan of orcs, the Frostwolves. The Stormpike dwarves have established a foothold in the valley and seek to plumb its depths for riches and links to their ancestral past. The territorial Frostwolves, unwilling to suffer the dwarven incursion, have rallied an army... an army eager for righteous slaughter."]}
BATTLEGROUNDS[3] = {name = L["Arathi Basin"], maxPlayers = 15, command = "ab", desc = L["The Arathi Basin is one of the main staging points of war between the humans and the Forsaken in Azeroth. The League of Arathor seek to reclaim lost lands for their benefactors in Stormwind, while the Defilers elite troopers under the watchful eye of Varimathras seek to sever the vital connection between the humans and their dwarven allies to the south."]}
BATTLEGROUNDS[4] = {name = L["Eye of the Storm"], maxPlayers = 20, command = "eots", desc = L["Hovering high above the ravaged landscape of Netherstorm is the island known as the Eye of the Storm.  This battlefield is coveted by the blood elves for its rich energy deposits - and the draenei seek to claim it due to its proximity to the naaru's mysterious vessel - Tempest Keep."]}
BATTLEGROUNDS[5] = {name = L["Warsong Gulch"], maxPlayers = 10, command = "wsg", desc = L["A valley bordering Ashenvale Forest and the Barrens, Warsong Gulch hosts a constant battle between the Horde and the Alliance. Orcs use their Warsong Mill to cut lumber reaped from Ashenvale, provoking the night elves of Silverwing Hold. Eager to aid their allies, members of every race in Azeroth rush to the Gulch to lend sword, or spell, to the conflict."]}

function StormforgePvPFrame_OnLoad()
    StormforgePvPFrame:RegisterEvent("ADDON_LOADED")

    -- Update tabs
    PanelTemplates_SetNumTabs(this, 2);
    StormforgePvPFrame.selectedTab = 1
    PanelTemplates_UpdateTabs(this);

    -- Fill arena frame
    for i,ts in pairs(ARENA_TEAMS) do
		local button = getglobal("StormforgePvPArenaFrameListboxButton"..i)
		button:SetText(format(PVP_TEAMTYPE, ts, ts).." ".. ARENA_RATED)
	end
    -- Fill bg frame
    for i,bg in pairs(BATTLEGROUNDS) do
		local button = getglobal("StormforgePvPBattlefieldFrameListboxButton"..i)
		button:SetText(bg.name)
	end
    local tab1 = getglobal("StormforgePvPFrameTab1")
    tab1:SetText(L["Battleground"])
    local tab2 = getglobal("StormforgePvPFrameTab2")
    tab2:SetText(L["Rated Arena"])
    StormforgePvPBattlefieldFrameListboxButton_OnClick(2)
    StormforgePvPArenaFrameListboxButton_OnClick(1)
end

local function StormforgePvPFrame_Update()
    local arenaFrame, bgFrame, joinButton = StormforgePvPFrame:GetChildren()
    local label, header, description = StormforgePvPFrame:GetRegions()
    local partyMembers = GetNumPartyMembers()
    local raidMembers = GetNumRaidMembers()
    local pl = IsPartyLeader()
    if StormforgePvPFrame.selectedTab == 2 then --arena
        label:SetText(ARENA_BATTLES)
        header:SetText(ARENA_RATED_BATTLE)
        description:SetText(ARENA_MASTER_TEXT)
        bgFrame:Hide()
        arenaFrame:Show()
        if (partyMembers + 1 == ARENA_TEAMS[arenaFrame.selection] or raidMembers == ARENA_TEAMS[arenaFrame.selection]) and pl then
            joinButton:Enable()
        else
            joinButton:Disable()
        end
    else -- battleground
        label:SetText(BATTLEFIELDS)
        header:SetText(BATTLEFIELD_NAME)
        description:SetText(BATTLEGROUNDS[bgFrame.selection].desc)
        arenaFrame:Hide()
        bgFrame:Show()
        joinButton:Enable()
        local joinGroupButton = bgFrame:GetChildren()
        if  ((partyMembers > 0) or (raidMembers > 0)) and pl then
            joinGroupButton:Enable();
        else
            joinGroupButton:Disable();
        end
    end
end

function StormforgePvPFrame_OnHide()
    StormforgePvPFrame:UnregisterEvent("RAID_ROSTER_CHANGED")
    StormforgePvPFrame:UnregisterEvent("PARTY_MEMBERS_CHANGED")
    StormforgePvPFrame_Update()
end

function StormforgePvPFrame_OnShow()
    StormforgePvPFrame:RegisterEvent("RAID_ROSTER_CHANGED")
    StormforgePvPFrame:RegisterEvent("PARTY_MEMBERS_CHANGED")
    StormforgePvPFrame_Update()
end

function StormforgePvPFrame_OnEvent(...)
    if ... == "StormforgePvP" then
        StormforgePvPFrame:UnregisterEvent("ADDON_LOADED")
        StormforgePvPSaved = StormforgePvPSaved or {}
        StormforgePvPSaved.minimap = StormforgePvPSaved.minimap or { hide = false}
        LDBIcon:Register("StormforgePvP", Broker_StormforgePvP, StormforgePvPSaved.minimap)
        -- icon customisation to make it look better
        if not StormforgePvPSaved.minimap.hide then
            ScaleMinimapIcon()
        end
    end
    StormforgePvPFrame_Update()
end

function StormforgePvPArenaFrameListboxButton_OnClick(id)
    local arenaFrame, _ = StormforgePvPFrame:GetChildren()
	getglobal("StormforgePvPArenaFrameListboxButton"..id):LockHighlight()
	arenaFrame.selection = id;
    for i,_ in pairs(ARENA_TEAMS) do
		local button = getglobal("StormforgePvPArenaFrameListboxButton"..i)
		if ( i == arenaFrame.selection ) then
			button:LockHighlight()
		else
			button:UnlockHighlight()
		end
	end
    StormforgePvPFrame_Update()
end

function StormforgePvPBattlefieldFrameListboxButton_OnClick(id)
    local _, bgFrame = StormforgePvPFrame:GetChildren()
	getglobal("StormforgePvPBattlefieldFrameListboxButton"..id):LockHighlight()
	bgFrame.selection = id
    for i,_ in pairs(BATTLEGROUNDS)  do
		local button = getglobal("StormforgePvPBattlefieldFrameListboxButton"..i)
		if ( i == bgFrame.selection ) then
			button:LockHighlight()
		else
			button:UnlockHighlight()
		end
	end
    StormforgePvPFrame_Update()
end

function StormforgePvPJoinButton_OnClick()
    if StormforgePvPFrame.selectedTab == 2 then --arena
        SendChatMessage(".join arena")
    else -- battleground
        local _, bgFrame = StormforgePvPFrame:GetChildren()
        if not BATTLEGROUNDS[bgFrame.selection].maxPlayers then --random
            SendChatMessage(".join " .. BATTLEGROUNDS[math.random(2, 5)].command .. " " .. 1)
        else
            SendChatMessage(".join " .. BATTLEGROUNDS[bgFrame.selection].command .. " " .. 1)
        end
    end
end

function StormforgePvPGroupJoinButton_OnClick()
    local _, bgFrame = StormforgePvPFrame:GetChildren()
    if not BATTLEGROUNDS[bgFrame.selection].maxPlayers then --random
        local raidMembers = GetNumRaidMembers()
        local eligibleBgs = {}
        local count = 0
        for k,v in pairs(BATTLEGROUNDS) do
            if v.maxPlayers and raidMembers <= v.maxPlayers then
                table.insert(eligibleBgs, v)
                count = count + 1
            end
        end
        SendChatMessage(".join " .. eligibleBgs[math.random(1, count)].command)
    else
        SendChatMessage(".join " .. BATTLEGROUNDS[bgFrame.selection].command)
    end
end

local function PrintHelp()
    print(L["Usage:"])
    print(L["/sfpvp help - Show this message"])
    print(L["/sfpvp toggle - Toggle the main window"])
    print(L["/sfpvp minimap - Toggle the minimap icon"])
end

SLASH_STORMFORGEPVP1, SLASH_STORMFORGEPVP2 = "/stormforgepvp", "/sfpvp";
function SlashCmdList.STORMFORGEPVP(input)
    local args, msg = {}, nil

    for v in string.gmatch(input, "%S+") do
        if not msg then
        msg = v
        else
        insert(args, v)
        end
    end

    if msg == "minimap" then
        ToggleMinimap()
    elseif msg == "toggle" then
        ToggleStormforgePvP()
    else
        PrintHelp()
    end
end