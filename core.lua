-- core.lua
-- Central addon bootstrap, DB defaults, event handling, and refresh pipeline.

local addonName = ...
WIIIUI = WIIIUI or {}
local ns = WIIIUI

ns.initialized = ns.initialized or false
ns.refreshQueued = ns.refreshQueued or false
ns.debugEnabled = true

local eventFrame = CreateFrame("Frame", "WIIIUI_EventFrame", UIParent)

--------------------------------------------------
-- Debug helpers
--------------------------------------------------

function ns:Debug(msg)
    if not self.debugEnabled then
        return
    end

    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff7fff7fWIIIUI:|r " .. tostring(msg))
    end
end

function ns:SafeCall(label, fn, ...)
    if type(fn) ~= "function" then
        self:Debug("Missing function: " .. tostring(label))
        return
    end

    local ok, err = pcall(fn, ...)
    if not ok then
        self:Debug(tostring(label) .. " failed: " .. tostring(err))
    end
end

--------------------------------------------------
-- Saved variables / defaults
--------------------------------------------------

function ns:InitDB()
    wc3UI_Options = wc3UI_Options or {}

    local db = wc3UI_Options

    if db.theme == nil then db.theme = "orc" end
    if db.uiScale == nil then db.uiScale = 540 end
    if db.resize == nil then db.resize = 0 end
    if db.extendNumber == nil then db.extendNumber = 0 end

    if db.hideGrid == nil then db.hideGrid = false end
    if db.hideMicro == nil then db.hideMicro = false end
    if db.hideBags == nil then db.hideBags = false end
    if db.chatTop == nil then db.chatTop = false end
    if db.ultrawide == nil then db.ultrawide = false end
    if db.centerSlim == nil then db.centerSlim = false end
    if db.centerSlimNoInv == nil then db.centerSlimNoInv = false end
    if db.castbarAlignment == nil then db.castbarAlignment = 0 end
    if db.buffPos == nil then db.buffPos = 0 end
    if db.hpThreshold == nil then db.hpThreshold = 0.35 end
    if db.hideChatArrows == nil then db.hideChatArrows = false end
    if db.zoneTextButtonsPos == nil then db.zoneTextButtonsPos = 0 end
    if db.stopPortraitAnimation == nil then db.stopPortraitAnimation = false end
    if db.showHPPercent == nil then db.showHPPercent = false end

    if db.MiniMapBattlefieldFrameX == nil then db.MiniMapBattlefieldFrameX = nil end
    if db.MiniMapBattlefieldFrameY == nil then db.MiniMapBattlefieldFrameY = nil end
	    if db.inventorySlotsOffsetX == nil then db.inventorySlotsOffsetX = 0 end
	    if db.inventorySlotsOffsetY == nil then db.inventorySlotsOffsetY = 0 end
end

--------------------------------------------------
-- Utility
--------------------------------------------------

function ns:IsReady()
    return wc3UI_Options ~= nil
end

function ns:GetUIScaleValue()
    local scale = UIParent and UIParent:GetScale() or 1
    if not scale or scale == 0 then
        scale = 1
    end
    return scale
end

function ns:GetPixel(value)
    return value / self:GetUIScaleValue()
end

--------------------------------------------------
-- Refresh / relayout pipeline
--------------------------------------------------

function ns:ApplyAll()
    if not self:IsReady() then
        return
    end

    -- Theme first
    if ChangeTheme then
        self:SafeCall("ChangeTheme", ChangeTheme)
    elseif self.ApplyTheme then
        self:SafeCall("ApplyTheme", function() self:ApplyTheme() end)
    end

    -- Global layout pass
    if AlignUI then
        self:SafeCall("AlignUI", AlignUI)
    elseif self.AlignUI then
        self:SafeCall("ns:AlignUI", function() self:AlignUI() end)
    end

    -- Optional resize helpers
    if AlignUltraWide then
        self:SafeCall("AlignUltraWide", AlignUltraWide)
    end

    -- Minimap battlefield position
    if PlaceMiniMapBattleFrame then
        self:SafeCall("PlaceMiniMapBattleFrame", PlaceMiniMapBattleFrame)
    end

    -- Drag support
    if ApplyOnDragFunction then
        self:SafeCall("ApplyOnDragFunction", ApplyOnDragFunction)
    end
end

function ns:QueueRefresh(reason)
    if self.refreshQueued then
        return
    end

    self.refreshQueued = true

    C_Timer.After(0.10, function()
        self.refreshQueued = false

        if InCombatLockdown and InCombatLockdown() then
            self:Debug("Refresh delayed by combat: " .. tostring(reason))
            return
        end

        self:Debug("Refreshing UI (" .. tostring(reason) .. ")")
        self:ApplyAll()
    end)
end

--------------------------------------------------
-- Game-state update hooks
--------------------------------------------------

function ns:UpdatePlayerState()
    if not self:IsReady() then
        return
    end

    if CheckIfInForm then
        self:SafeCall("CheckIfInForm", CheckIfInForm)
    end

    if SetWeaponIcon then
        self:SafeCall("SetWeaponIcon", SetWeaponIcon)
    end

    if SetArmorIcon then
        self:SafeCall("SetArmorIcon", SetArmorIcon)
    end

    if ModifyPlayerPortrait then
        self:SafeCall("ModifyPlayerPortrait", ModifyPlayerPortrait)
    elseif CreatePlayerPortrait then
        self:SafeCall("CreatePlayerPortrait", CreatePlayerPortrait)
    end
end

function ns:UpdateActionButtons()
    if not self:IsReady() then
        return
    end

    if not Minimap_ActionButtons then
        return
    end

    for i = 1, 3 do
        self:SafeCall("Minimap_ActionButtons(" .. i .. ")", Minimap_ActionButtons, i)
    end
end

--------------------------------------------------
-- Startup
--------------------------------------------------

function ns:Initialize()
    if self.initialized then
        return
    end

    self:InitDB()

    -- Optional old init functions if you keep them in other files.
    if InitiateSavedVariables then
        self:SafeCall("InitiateSavedVariables", InitiateSavedVariables)
    end

    if InitiateFrameNames then
        self:SafeCall("InitiateFrameNames", InitiateFrameNames)
    end

    if InitiateMiniMap then
        self:SafeCall("InitiateMiniMap", InitiateMiniMap)
    end

    self.initialized = true
    self:QueueRefresh("initialize")
    self:UpdatePlayerState()
    self:UpdateActionButtons()
end

--------------------------------------------------
-- Event handling
--------------------------------------------------

local function OnEvent(_, event, arg1, arg2)
    if event == "PLAYER_LOGIN" then
        ns:Initialize()
        return
    end

    if not ns.initialized then
        return
    end

    if event == "PLAYER_ENTERING_WORLD" then
        ns:QueueRefresh("entering_world")
        ns:UpdatePlayerState()
        ns:UpdateActionButtons()

    elseif event == "DISPLAY_SIZE_CHANGED" then
        ns:QueueRefresh("display_size_changed")

    elseif event == "UI_SCALE_CHANGED" then
        ns:QueueRefresh("ui_scale_changed")

    elseif event == "CVAR_UPDATE" then
        if arg1 == "useUiScale" or arg1 == "uiScale" then
            ns:QueueRefresh("cvar_update")
        end

    elseif event == "PLAYER_TARGET_CHANGED" then
        ns:UpdatePlayerState()

    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        ns:UpdatePlayerState()

    elseif event == "UPDATE_SHAPESHIFT_FORM" then
        ns:UpdatePlayerState()

    elseif event == "UNIT_DISPLAYPOWER" then
        if arg1 == "player" then
            ns:UpdatePlayerState()
        end

    elseif event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER" then
        if arg1 == "player" then
            ns:UpdatePlayerState()
        end

    elseif event == "BAG_UPDATE_DELAYED" then
        ns:UpdateActionButtons()

    elseif event == "ACTIONBAR_SLOT_CHANGED" then
        ns:UpdateActionButtons()
    end
end

eventFrame:SetScript("OnEvent", OnEvent)
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("DISPLAY_SIZE_CHANGED")
eventFrame:RegisterEvent("UI_SCALE_CHANGED")
eventFrame:RegisterEvent("CVAR_UPDATE")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
eventFrame:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
eventFrame:RegisterEvent("UNIT_DISPLAYPOWER")
eventFrame:RegisterEvent("UNIT_POWER_UPDATE")
eventFrame:RegisterEvent("UNIT_MAXPOWER")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")

--------------------------------------------------
-- XML-compatible global wrappers
--------------------------------------------------

function UpdateUI(extendNumber)
    if wc3UI_Options then
        wc3UI_Options.extendNumber = extendNumber or wc3UI_Options.extendNumber or 0
    end
    ns:QueueRefresh("UpdateUI")
end

--------------------------------------------------
-- Global functions that still make sense in core
--------------------------------------------------

function CustomKeyBindings(number)
    if(number == 1)then
		customActionButton1:Click()
	elseif(number == 2)then
		customActionButton2:Click()
	elseif(number == 3)then
		customActionButton3:Click()
	elseif(number == 4)then
		ActionButton_CustomInventory_1:Click()
	elseif(number == 5)then
		ActionButton_CustomInventory_2:Click()
	elseif(number == 6)then
		ActionButton_CustomInventory_3:Click()
	elseif(number == 7)then
		ActionButton_CustomInventory_4:Click()
	elseif(number == 8)then
		ActionButton_CustomInventory_5:Click()
	elseif(number == 9)then
		ActionButton_CustomInventory_6:Click()
	end
end

function InitiateFrameNames()
	actionbarMainFrame = _G['WIIIUI_alignActionBarFrame']
	-- Left frame parts
	leftFrame = _G['WIIIUI_leftpart']
	minimapFrame = _G['Wc3_UI_minimap']
	portraitFrame = _G['Wc3_UI_portrait']
	noMail = _G['Wc3_UI_minimapNoMail']
	
	-- Custom action buttons
	customActionButton1 = _G['ActionButton_Custom1']
	customActionButton2 = _G['ActionButton_Custom2']
	customActionButton3 = _G['ActionButton_Custom3']

	customActionButton4 = _G['ActionButton_CustomInventory_1']
	customActionButton5 = _G['ActionButton_CustomInventory_2']
	customActionButton6 = _G['ActionButton_CustomInventory_3']
	customActionButton7 = _G['ActionButton_CustomInventory_4']
	customActionButton8 = _G['ActionButton_CustomInventory_5']
	customActionButton9 = _G['ActionButton_CustomInventory_6']

	PortraitBackground = _G['Wc3_UI_portraitBackground']
	PortraitBackgroundMain = _G['WIIIUI_backgroundMain']

	barTextFrame = _G['WIIIUI_texts']
	extension1 = _G['Wc3_UI_extension1']
	extension2 = _G['Wc3_UI_extension2']
	extension3 = _G['Wc3_UI_extension3']
	extensionBackground = _G['Wc3_UI_extensionBackground']

	xpBarMainFrame = _G['Warcaft3_UI_xpFrame']
	xpBarLeft = _G['Wc3_UI_xp1']
	xpBarMiddle = _G['Wc3_UI_xp2']
	xpBarRight = _G['Wc3_UI_xp3']
	xpProgBar = _G['Wc3_UI_xpProgBar']
	xpProgBarRested = _G['Wc3_UI_xpProgBarRested']
	xpCharName = _G['WIIIUI_xpName']
	xpCurrLevel = _G['WIIIUI_xpCurrLevel']
	xpHoverFrame = _G['WIIIUI_xpHoverFrame']

	armorMainFrame = _G['WIIIUI_armorIcon']
	armorIconFrame = _G['Wc3_UI_armorIcon_frame']
	armorIcon = _G['Wc3_UI_armorIcon_tex']
	armorText = _G['WIIIUI_armorText']
	armorValue = _G['WIIIUI_armorValues']

	actionSlotGridMain = _G['WIIIUI_actionslotGrid']
	actionSlotGrid_1 = _G['WIIIUI_actionslotGrid_1']
	actionSlotGrid_2 = _G['WIIIUI_actionslotGrid_2']
	actionSlotGrid_3 = _G['WIIIUI_actionslotGrid_3']
	actionSlotGrid_4 = _G['WIIIUI_actionslotGrid_4']

	rightFrame = _G['WIIIUI_rightpart']
	rightPart_left = _G['Wc3_UI_right_left']
	rightPart_middle = _G['Wc3_UI_right_middle']
end

function InitiateMiniMap()
	Minimap:SetMaskTexture("Interface\\Addons\\WIIIUI\\art\\other\\MinimapMask")
	-- Enable zoom with mouse scroll
	Minimap:EnableMouseWheel(1) 
	WIIIUI_SetScript(Minimap, "OnMouseWheel", function()
		if(arg1 == -1)then
			if(Minimap:GetZoom() ~= 0)then
				Minimap:SetZoom(Minimap:GetZoom()-1)
			end
		else
			Minimap:SetZoom(Minimap:GetZoom()+1)
		end
	end)
	WIIIUI_SetParent(MinimapCluster, UIParent)
	MinimapCluster:Hide()
	MinimapBackdrop:Hide()
end


function Wc3UI_OnLoad()

	local time, time2

	if( not _G['WIIIUI_dummyFrame'] ) then
		dummyFrame = CreateFrame("Frame", "WIIIUI_dummyFrame", UIParent, nil)
	end

	dummyFrame:RegisterEvent("ADDON_LOADED")
	dummyFrame:RegisterEvent("PLAYER_LOGIN")
	dummyFrame:RegisterEvent("PLAYER_ALIVE")
	dummyFrame:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
	--dummyFrame:RegisterAllEvents()
	WIIIUI_SetScript(dummyFrame, "OnEvent", function()

		if(arg1 == "WIIIUI") then

			if(event == "ADDON_LOADED")then
				InitiateSavedVariables()
					WIIIUI_ApplyXMLBackdrops()
				InitiateFrameNames()
				CreatePlayerPortrait()
				InitiateMiniMap()

				-- Frame pos and size
				AlignMinimap()			-- Bottom left UI, Minimap Â½portrait
				AlignPortrait()			-- Bottom left UI, Â½portrait info area

				AlignMiddleExtension()	-- Middle UI, extension of grid area
				AlignActionBarUIGrid()	-- Middle UI, Grid area (does not align actionbar, only the GUI)
				AlignRightPart()		-- Right UI, The right part of the UI
				AlignInventorySlots()	-- Align main inventory frame
				
				leftFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", minimapFrame:GetWidth()/2 - 1, 0) -- UI is aligned based off this (mostly).

				infoBox = _G['WIIIUI_infoBox']
				WIIIUI_ApplyBackdrop(infoBox, {
					bgFile = "Interface/Tooltips/UI-Tooltip-Background",
					edgeFile = "Interface/Tooltips/UI-Tooltip-Border", tile = false, tileSize = 0, edgeSize = 15,
					insets = { left = 3, right = 3, top = 3, bottom = 3 }
				}, {0.1,0.1,0.1,1})
				ChangeTheme()
	
			end
		end

		
		if(event == "PLAYER_LOGIN")then

			UIHideFix()				-- We make a fix to hide some frames that do not want to be hidden by default when pressing alt + z
			ResetPowerBarColor() 	-- We set the power bar color since it bugs and becomes gray before a ui reload.
			AlignHealthMana() 		-- Delay this to later stages, either the proper way or through an update nil?
			AlignBags()
			AlignChatFrames()		-- We change where the input field is and increases the framestrata so it is displayed over our UI
			AlignXPBar()			-- Middle UI, XP bar
			for i=1, 3, 1 do
				AlignWeaponFrame(i)	-- Middle UI, Weapon icons
			end
			AlignArmorFrame()		-- Middle UI, Armor icon
			CheckIfInForm() 		-- Applies form icons on load
			
			CheckHideBags()			-- Check what saved option we got on 'HideBags'
			CheckHideMicro()		-- Check what saved option we got on 'HideMicro'
			CheckHideGride()		-- Check what saved option we got on 'HideGride'
			CheckChatTop()			-- Check what saved option we got on 'CheckChat'
			CheckCastbarOption()	-- Check what saved option we got on 'CastbarAlignment'
			CheckHPThreshold()
			CheckBuffPos()
			CheckChatArrows()
			CheckPortraitAnimationStop()
			CheckHPPercent()
			CheckPowerPercent()
			CheckMultiBarAxis()
			CheckEnableCustomize()
			CheckVPlus()
			CheckUltrawide()
			CheckRightBlackChatPart()
			CheckCenterSlim()
			CheckCenterSlimNoInv()

			InventorySlots()		-- Position our 2x3 inventory slots and edits the frames
			ModifyPlayerPortrait()	-- Changes size and so we get the face camera
			PutHearthstoneInActionBar()	-- Puts the hearthstone into the top actionbar besides the minimap if it is empty
			LowHPWarning()				-- Activates the low hp warning
			HPBarDamageGradiant()		-- Checks current HP and changes the bar color towards red
			CombatTextPortrait()
			EnableChatScroll()
			AlignMinimap()			-- Bottom left UI, Minimap Â½portrait
			SwitchMainActionBarEvent()	-- Creates events to check if BonusActionBar is displayed so we can Hide/Show the MainMenuBar buttons
			AlignZoneText()
			ApplyOnDragFunction()
			MultiBarAxis()

			time = 0
			-- We have to delay some frames
				WIIIUI_SetScript(dummyFrame, "OnUpdate", function()
				time = time + arg1
				if(time > 0.5)then
					AlignBuffFrame()		-- Buff position
					AlignMicroButtons()			-- Micro buttons aligner
					HideMainMenuBarComponents()	-- Hide Frames that we do not want to show from the MainMenuBar.

					AlignActionBars()			-- Align the actionbar grid
					AlignShapeshiftButtons()	-- Aligns the Shapeshift/Aura/Stealth position
					PlaceMiniMapBattleFrame()
					VisibilityChatArrows()
					AlignXPBar()			-- Middle UI, XP bar

						WIIIUI_SetScript(dummyFrame, "OnUpdate", nil)
						WIIIUI_SetScript(dummyFrame, "OnEvent", nil)

					time2 = 0
						WIIIUI_SetScript(dummyFrame, "OnUpdate", function()
						time2 = time2 + arg1
						if(time2 > 0)then
							
							AlignMicroButtons()
							AlignShapeshiftButtons()	
							AlignPlayerIcons()			-- Align the rested, combaet etc icons.
							AlignWeaponFrame(1)
							AlignWeaponFrame(2)
							AlignWeaponFrame(3)

							ChangeCastbarAlignment()	-- Align position of the cast bar, we have to nest the AlignCastBar() for some reason, otherwise the change does not get applied
							InitiateParentFrame()

							AlignTabs()
							HideAllFramesEvent()
							MainMenuBarPerformanceBar:Hide()
							ApplyCustomThemeOptions() -- We must use this last to apply customized positioning, size, transparency etc.
							CustomizationInfo()

							-- fix for texts not showing because scaling change the width which makes it not show properly
							xpCharName:SetHeight(100) -- dirty fix
							xpCharName:SetWidth(WIIIUI_xpHoverFrame:GetWidth()) -- dirty fix
							xpCurrLevel:SetWidth(WIIIUI_xpHoverFrame:GetWidth()) -- dirty fix
							WIIIUI_HealthText:SetWidth(WIIIUI_xpHoverFrame:GetWidth()) -- dirty fix
							WIIIUI_PowerText:SetWidth(WIIIUI_xpHoverFrame:GetWidth()) -- dirty fix

							ChangeRightBlackChatPart()
							if(wc3UI_Options.ultraWide or wc3UI_Options.centerSlim or wc3UI_Options.centerSlimNoInv)then
								RefreshUltraWideLayout()
							end

								WIIIUI_SetScript(dummyFrame, "OnUpdate", nil)
						end
					end)

					dummyFrame:RegisterEvent('UPDATE_BONUS_ACTIONBAR') -- used to check if we get a new actionbar from stealth, shapeshift etc
					dummyFrame:RegisterEvent('ACTIONBAR_PAGE_CHANGED') -- used to check if we get a new actionbar from stealth, shapeshift etc
					
						WIIIUI_SetScript(dummyFrame, "OnEvent", function()
						AlignMicroButtons()
						AlignShapeshiftButtons()
					end)

				end
			end)
		end

	end)

	-- Activate checking for pets
	if( not _G['WIIIUI_dummyPetFrame'] ) then
		dummyPetFrame = CreateFrame("Frame", "WIIIUI_dummyPetFrame", UIParent, nil)
	end
	WIIIUI_SetScript(dummyPetFrame, "OnEvent", function()

		if(event == "UNIT_PET")then
			if(arg1 == "player")then
				AlignPetFrames()			-- Middle Top UI, aligns pet frame
			end
		end

	end)
	dummyPetFrame:RegisterEvent("UNIT_PET")
end
