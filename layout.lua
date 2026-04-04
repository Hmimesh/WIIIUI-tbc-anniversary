local function HideFrameIfPresent(frame)
	if frame and frame.Hide then
		frame:Hide()
	end
end

local function SetScriptIfPresent(frame, scriptType, handler)
	if frame and frame.SetScript then
		WIIIUI_SetScript(frame, scriptType, handler)
	end
end

local function SetTextureIfPresent(region, texture)
	if region and region.SetTexture then
		region:SetTexture(texture)
	end
end

local function SetAlphaIfPresent(frame, alpha)
	if frame and frame.SetAlpha then
		frame:SetAlpha(alpha)
	end
end

local function AddFrameIfPresent(list, frame)
	if frame then
		table.insert(list, frame)
	end
end

local function HideStatusTrackingFrameIfPresent(frame)
	if not frame then
		return
	end

	SetAlphaIfPresent(frame, 0)
	HideFrameIfPresent(frame)

	if(frame.HookScript and not frame.WIIIUIStatusTrackingHideHooked)then
		WIIIUI_HookScript(frame, "OnShow", function(self)
			SetAlphaIfPresent(self, 0)
			HideFrameIfPresent(self)
		end)
		frame.WIIIUIStatusTrackingHideHooked = true
	elseif(frame.SetScript and not frame.WIIIUIStatusTrackingHideHooked)then
		WIIIUI_SetScript(frame, "OnShow", function(self)
			SetAlphaIfPresent(self, 0)
			HideFrameIfPresent(self)
		end)
		frame.WIIIUIStatusTrackingHideHooked = true
	end
end

local function HideOldXPBarArtifacts()
	local framesToHide = {}
	local defaultExpBar = MainMenuExpBar or MainMenuBarExpBar
	local mainStatusTrackingBarContainer = _G['MainStatusTrackingBarContainer']
	local statusTrackingBarManager = _G['StatusTrackingBarManager']

	AddFrameIfPresent(framesToHide, defaultExpBar)
	AddFrameIfPresent(framesToHide, MainMenuBarMaxLevelBar)
	AddFrameIfPresent(framesToHide, ExhaustionTick)
	AddFrameIfPresent(framesToHide, _G['StatusTrackingBarManagerSingleBarContainer'])
	AddFrameIfPresent(framesToHide, _G['StatusTrackingBarManagerDoubleBarContainer'])
	AddFrameIfPresent(framesToHide, mainStatusTrackingBarContainer)
	AddFrameIfPresent(framesToHide, statusTrackingBarManager)

	if(mainStatusTrackingBarContainer)then
		AddFrameIfPresent(framesToHide, mainStatusTrackingBarContainer.Bar)
		AddFrameIfPresent(framesToHide, mainStatusTrackingBarContainer.StatusBar)
		AddFrameIfPresent(framesToHide, mainStatusTrackingBarContainer.LeftBar)
		AddFrameIfPresent(framesToHide, mainStatusTrackingBarContainer.RightBar)
	end

	if(statusTrackingBarManager)then
		AddFrameIfPresent(framesToHide, statusTrackingBarManager.SingleBarContainer)
		AddFrameIfPresent(framesToHide, statusTrackingBarManager.DoubleBarContainer)
		AddFrameIfPresent(framesToHide, statusTrackingBarManager.SingleBarLarge)
		AddFrameIfPresent(framesToHide, statusTrackingBarManager.SingleBarSmall)
	end

	for _, frame in ipairs(framesToHide) do
		HideStatusTrackingFrameIfPresent(frame)
	end

	SetTextureIfPresent(MainMenuXPBarTexture0, '')
	SetTextureIfPresent(MainMenuXPBarTexture1, '')
	SetTextureIfPresent(MainMenuXPBarTexture2, '')
	SetTextureIfPresent(MainMenuXPBarTexture3, '')
end

local function SuppressBasePlayerFrameArt()
	if(not PlayerFrame)then
		return
	end

	if(PlayerFrame.SetBackdrop)then
		WIIIUI_SetBackdrop(PlayerFrame, nil)
	end

	SetTextureIfPresent(PlayerFrameBackground, "")
	SetTextureIfPresent(PlayerPortrait, "")
	SetTextureIfPresent(PlayerFrameTexture, "")
	SetTextureIfPresent(PlayerStatusTexture, "")
	SetTextureIfPresent(PlayerFrameFlash, "")
	SetAlphaIfPresent(PlayerFrameGroupIndicator, 0)
	SetAlphaIfPresent(PlayerAttackBackground, 0)
	HideFrameIfPresent(PlayerPortrait)
	HideFrameIfPresent(PlayerName)
	HideFrameIfPresent(PlayerLevelText)
	SetAlphaIfPresent(PlayerFrameHealthBar, 0)
	SetAlphaIfPresent(PlayerFrameManaBar, 0)
	SetAlphaIfPresent(PlayerFrameHealthBarAnimatedLossBar, 0)
	SetAlphaIfPresent(PlayerFrameManaBarAnimatedLossBar, 0)
	HideFrameIfPresent(PlayerFrameHealthBar)
	HideFrameIfPresent(PlayerFrameManaBar)
	HideFrameIfPresent(PlayerFrameHealthBarAnimatedLossBar)
	HideFrameIfPresent(PlayerFrameManaBarAnimatedLossBar)
	HideFrameIfPresent(PlayerFrameManaBarText)
	HideFrameIfPresent(PlayerFrameHealthBarText)

	if(PlayerFrameManaBarText and PlayerFrameManaBarText.SetPoint)then
		PlayerFrameManaBarText:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, -300)
	end
	if(PlayerFrameHealthBarText and PlayerFrameHealthBarText.SetPoint)then
		PlayerFrameHealthBarText:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, -300)
	end
end

local function HidePlayerFrameIconArtifacts()
	SetAlphaIfPresent(PlayerStatusGlow, 0)
	SetAlphaIfPresent(PlayerRestGlow, 0)
	SetAlphaIfPresent(PlayerAttackGlow, 0)
	HideFrameIfPresent(PlayerStatusGlow)
	HideFrameIfPresent(PlayerLeaderIcon)
	HideFrameIfPresent(PlayerMasterIcon)
	HideFrameIfPresent(PlayerPVPIcon)
	HideFrameIfPresent(PlayerRestIcon)
	HideFrameIfPresent(PlayerRestGlow)
	HideFrameIfPresent(PlayerAttackIcon)
	HideFrameIfPresent(PlayerAttackGlow)
	HideFrameIfPresent(PlayerHitIndicator)
	HideFrameIfPresent(PlayerFrameAlternateManaBar)
	HideFrameIfPresent(PlayerFrameMyHealPredictionBar)
	HideFrameIfPresent(PlayerFrameOtherHealPredictionBar)
end

local function GetPlayerCastBar()
	return _G['PlayerCastingBarFrame'] or _G['CastingBarFrame']
end

local function FormatPlayerHealthText()
	local currentHealth = UnitHealth("player") or 0
	local maxHealth = UnitHealthMax("player") or 0
	local percentBase = math.max(maxHealth, 1)

	if(wc3UI_Options.HealthPercent)then
		return string.format("%.0f%%", (currentHealth / percentBase) * 100)
	end

	return currentHealth.." / "..maxHealth
end

local function FormatPlayerPowerText()
	local currentPower = UnitPower("player") or 0
	local maxPower = UnitPowerMax("player") or 0
	local percentBase = math.max(maxPower, 1)

	if(wc3UI_Options.PowerPercent)then
		return string.format("%.0f%%", (currentPower / percentBase) * 100)
	end

	return currentPower.." / "..maxPower
end

local function GetPlayerPowerBarColor()
	local powerType = UnitPowerType("player") or 0

	if(powerType == 1)then		-- Rage
		return 0.85, 0.12, 0.12
	elseif(powerType == 3)then	-- Energy
		return 0.95, 0.82, 0.12
	end

	return 0.15, 0.45, 1		-- Mana and safe default
end

local function EnsureResourceBarBackdrop(statusBar)
	if(not statusBar)then
		return
	end

	if(not statusBar.WIIIUI_Backdrop)then
		statusBar.WIIIUI_Backdrop = statusBar:CreateTexture(nil, "BACKGROUND")
		statusBar.WIIIUI_Backdrop:SetAllPoints(statusBar)
	end

	statusBar.WIIIUI_Backdrop:SetTexture("Interface\\AddOns\\WIIIUI\\art\\other\\black_background")
	statusBar.WIIIUI_Backdrop:SetVertexColor(0, 0, 0, 0.75)
end

local function EnsurePaintedPlayerResourceBars()
	local parentFrame = barTextFrame or UIParent
	local healthBar = _G['WIIIUI_PlayerHealthBar']
	local powerBar = _G['WIIIUI_PlayerPowerBar']

	if(not healthBar)then
		healthBar = CreateFrame("StatusBar", "WIIIUI_PlayerHealthBar", parentFrame)
	end
	if(not powerBar)then
		powerBar = CreateFrame("StatusBar", "WIIIUI_PlayerPowerBar", parentFrame)
	end

	if(healthBar:GetParent() ~= parentFrame)then
		healthBar:SetParent(parentFrame)
	end
	if(powerBar:GetParent() ~= parentFrame)then
		powerBar:SetParent(parentFrame)
	end

	healthBar:SetStatusBarTexture("Interface\\AddOns\\WIIIUI\\art\\other\\white_background")
	powerBar:SetStatusBarTexture("Interface\\AddOns\\WIIIUI\\art\\other\\white_background")
	EnsureResourceBarBackdrop(healthBar)
	EnsureResourceBarBackdrop(powerBar)

	if(healthBar.SetOrientation)then
		healthBar:SetOrientation("HORIZONTAL")
	end
	if(powerBar.SetOrientation)then
		powerBar:SetOrientation("HORIZONTAL")
	end

	healthBar:SetReverseFill(false)
	powerBar:SetReverseFill(false)

	return healthBar, powerBar
end

local function UpdatePaintedPlayerResources()
	local healthBar, powerBar = EnsurePaintedPlayerResourceBars()
	local currentHealth, maxHealth
	local currentPower, maxPower
	local powerR, powerG, powerB

	if(not healthBar or not powerBar)then
		return
	end

	currentHealth = UnitHealth("player") or 0
	maxHealth = math.max(UnitHealthMax("player") or 0, 1)
	currentPower = UnitPower("player") or 0
	maxPower = math.max(UnitPowerMax("player") or 0, 1)
	powerR, powerG, powerB = GetPlayerPowerBarColor()

	healthBar:SetMinMaxValues(0, maxHealth)
	healthBar:SetValue(currentHealth)
	healthBar:SetStatusBarColor(0.12, 0.72, 0.18, 1)
	healthBar:Show()

	powerBar:SetMinMaxValues(0, maxPower)
	powerBar:SetValue(currentPower)
	powerBar:SetStatusBarColor(powerR, powerG, powerB, 1)
	if(maxPower <= 0)then
		powerBar:Hide()
	else
		powerBar:Show()
	end

	if(WIIIUI_HealthText and WIIIUI_HealthText.SetText)then
		WIIIUI_HealthText:SetText(FormatPlayerHealthText())
	end
	if(WIIIUI_PowerText and WIIIUI_PowerText.SetText)then
		WIIIUI_PowerText:SetText(FormatPlayerPowerText())
	end
end

local function RegisterPaintedPlayerResourceEvents()
	local resourceEventFrame = _G['WIIIUI_PlayerResourceEventFrame']

	if(not resourceEventFrame)then
		resourceEventFrame = CreateFrame("Frame", "WIIIUI_PlayerResourceEventFrame", UIParent, nil)
	end

	resourceEventFrame:UnregisterAllEvents()
	resourceEventFrame:RegisterEvent("PLAYER_LOGIN")
	resourceEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
	resourceEventFrame:RegisterEvent("UNIT_HEALTH")
	resourceEventFrame:RegisterEvent("UNIT_MAXHEALTH")
	resourceEventFrame:RegisterEvent("UNIT_POWER_UPDATE")
	resourceEventFrame:RegisterEvent("UNIT_MAXPOWER")
	resourceEventFrame:RegisterEvent("UNIT_DISPLAYPOWER")

	WIIIUI_SetScript(resourceEventFrame, "OnEvent", function(self, currentEvent, unit)
		if(unit and unit ~= "player")then
			return
		end

		UpdatePaintedPlayerResources()
	end)
end

function ApplyOnDragFunction()
	if MiniMapBattlefieldFrame then
		MiniMapBattlefieldFrame:RegisterForDrag("LeftButton")

		if WIIIUI_SetMovable then
			WIIIUI_SetMovable(MiniMapBattlefieldFrame, true)
		else
			MiniMapBattlefieldFrame:SetMovable(true)
		end

		local function onStart()
			if MiniMapBattlefieldFrame.StartMoving then
				MiniMapBattlefieldFrame:StartMoving()
			end
		end

		local function onStop()
			if MiniMapBattlefieldFrame.StopMovingOrSizing then
				MiniMapBattlefieldFrame:StopMovingOrSizing()
			end

			MiniMapBattlefieldFrame:SetUserPlaced(true)

			local _, _, _, x, y = MiniMapBattlefieldFrame:GetPoint()
			wc3UI_Options.MiniMapBattlefieldFrameX = x
			wc3UI_Options.MiniMapBattlefieldFrameY = y
		end

		if WIIIUI_SetScript then
			WIIIUI_SetScript(MiniMapBattlefieldFrame, "OnDragStart", onStart)
			WIIIUI_SetScript(MiniMapBattlefieldFrame, "OnDragStop", onStop)
		else
			MiniMapBattlefieldFrame:SetScript("OnDragStart", onStart)
			MiniMapBattlefieldFrame:SetScript("OnDragStop", onStop)
		end
	end

	if(WIIIUI_inventorySlots and not WIIIUI_inventorySlots.WIIIUIInventorySlotsDragHooked)then
		local dragStartCursorX, dragStartCursorY
		local dragStartOffsetX, dragStartOffsetY

		local function stopInventorySlotsDrag()
			if WIIIUI_SetScript then
				WIIIUI_SetScript(WIIIUI_inventorySlots, "OnUpdate", nil)
			else
				WIIIUI_inventorySlots:SetScript("OnUpdate", nil)
			end

			if(AlignInventorySlots)then
				AlignInventorySlots()
			end
		end

		local function updateInventorySlotsDrag()
			local cursorX, cursorY, scale

			if (InCombatLockdown and InCombatLockdown()) or (IsAltKeyDown and not IsAltKeyDown()) or (IsMouseButtonDown and not IsMouseButtonDown("RightButton")) then
				stopInventorySlotsDrag()
				return
			end

			if not GetCursorPosition then
				return
			end

			scale = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
			cursorX, cursorY = GetCursorPosition()
			cursorX = cursorX / scale
			cursorY = cursorY / scale

			wc3UI_Options.inventorySlotsOffsetX = dragStartOffsetX + (cursorX - dragStartCursorX)
			wc3UI_Options.inventorySlotsOffsetY = dragStartOffsetY + (cursorY - dragStartCursorY)

			if(AlignInventorySlots)then
				AlignInventorySlots()
			end
		end

		local function startInventorySlotsDrag(_, button)
			local cursorX, cursorY, scale

			if button ~= "RightButton" or (InCombatLockdown and InCombatLockdown()) or (IsAltKeyDown and not IsAltKeyDown()) then
				return
			end

			wc3UI_Options = wc3UI_Options or {}
			scale = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
			cursorX, cursorY = GetCursorPosition()
			dragStartCursorX = cursorX / scale
			dragStartCursorY = cursorY / scale
			dragStartOffsetX = tonumber(wc3UI_Options.inventorySlotsOffsetX) or 0
			dragStartOffsetY = tonumber(wc3UI_Options.inventorySlotsOffsetY) or 0

			if WIIIUI_SetScript then
				WIIIUI_SetScript(WIIIUI_inventorySlots, "OnUpdate", updateInventorySlotsDrag)
			else
				WIIIUI_inventorySlots:SetScript("OnUpdate", updateInventorySlotsDrag)
			end
		end

		for inventoryNumber = 1, 6, 1 do
			local inventoryActionSlot = _G['ActionButton_CustomInventory_'..inventoryNumber]
			if inventoryActionSlot and not inventoryActionSlot.WIIIUIInventorySlotsDragHooked then
				WIIIUI_HookScript(inventoryActionSlot, "OnMouseDown", startInventorySlotsDrag)
				WIIIUI_HookScript(inventoryActionSlot, "OnHide", stopInventorySlotsDrag)
				inventoryActionSlot.WIIIUIInventorySlotsDragHooked = true
			end
		end

		WIIIUI_inventorySlots.WIIIUIInventorySlotsDragHooked = true
	end

	if not WIIIUI_MinimapActionSlotsDragHooked then
		local dragStartCursorX, dragStartCursorY
		local dragStartOffsetX, dragStartOffsetY

		local function refreshMinimapActionSlots()
			Minimap_ActionButtons(1)
			Minimap_ActionButtons(2)
			Minimap_ActionButtons(3)
		end

		local function stopMinimapActionSlotsDrag()
			if WIIIUI_DragFrame_MinimapActionSlots then
				if WIIIUI_SetScript then
					WIIIUI_SetScript(WIIIUI_DragFrame_MinimapActionSlots, "OnUpdate", nil)
				else
					WIIIUI_DragFrame_MinimapActionSlots:SetScript("OnUpdate", nil)
				end
			end

			refreshMinimapActionSlots()
		end

		local function updateMinimapActionSlotsDrag()
			local cursorX, cursorY, scale

			if (InCombatLockdown and InCombatLockdown()) or (IsAltKeyDown and not IsAltKeyDown()) or (IsMouseButtonDown and not IsMouseButtonDown("RightButton")) then
				stopMinimapActionSlotsDrag()
				return
			end

			if not GetCursorPosition then
				return
			end

			scale = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
			cursorX, cursorY = GetCursorPosition()
			cursorX = cursorX / scale
			cursorY = cursorY / scale

			wc3UI_Options.minimapActionSlotsOffsetX = dragStartOffsetX + (cursorX - dragStartCursorX)
			wc3UI_Options.minimapActionSlotsOffsetY = dragStartOffsetY + (cursorY - dragStartCursorY)

			refreshMinimapActionSlots()
		end

		local function startMinimapActionSlotsDrag(_, button)
			local cursorX, cursorY, scale

			if button ~= "RightButton" or (InCombatLockdown and InCombatLockdown()) or (IsAltKeyDown and not IsAltKeyDown()) then
				return
			end

			wc3UI_Options = wc3UI_Options or {}
			scale = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
			cursorX, cursorY = GetCursorPosition()
			dragStartCursorX = cursorX / scale
			dragStartCursorY = cursorY / scale
			dragStartOffsetX = tonumber(wc3UI_Options.minimapActionSlotsOffsetX) or 0
			dragStartOffsetY = tonumber(wc3UI_Options.minimapActionSlotsOffsetY) or 0

			if not WIIIUI_DragFrame_MinimapActionSlots then
				WIIIUI_DragFrame_MinimapActionSlots = CreateFrame("Frame", "WIIIUI_DragFrame_MinimapActionSlots", UIParent)
			end

			if WIIIUI_SetScript then
				WIIIUI_SetScript(WIIIUI_DragFrame_MinimapActionSlots, "OnUpdate", updateMinimapActionSlotsDrag)
			else
				WIIIUI_DragFrame_MinimapActionSlots:SetScript("OnUpdate", updateMinimapActionSlotsDrag)
			end
		end

		for minimapActionNumber = 1, 3, 1 do
			local minimapActionSlot = _G['ActionButton_Custom'..minimapActionNumber]
			if minimapActionSlot and not minimapActionSlot.WIIIUIMinimapActionSlotsDragHooked then
				WIIIUI_HookScript(minimapActionSlot, "OnMouseDown", startMinimapActionSlotsDrag)
				WIIIUI_HookScript(minimapActionSlot, "OnHide", stopMinimapActionSlotsDrag)
				minimapActionSlot.WIIIUIMinimapActionSlotsDragHooked = true
			end
		end

		WIIIUI_MinimapActionSlotsDragHooked = true
	end
end

function PlaceMiniMapBattleFrame()
	if not MiniMapBattlefieldFrame then
		return
	end

	if wc3UI_Options and wc3UI_Options.MiniMapBattlefieldFrameX ~= nil then
		local x = wc3UI_Options.MiniMapBattlefieldFrameX
		local y = wc3UI_Options.MiniMapBattlefieldFrameY

		MiniMapBattlefieldFrame:ClearAllPoints()
		MiniMapBattlefieldFrame:SetPoint("BOTTOMLEFT", UIParent, "TOPLEFT", x, y - 33)
	end

	MiniMapBattlefieldFrame:SetFrameStrata("HIGH")
end

function PutHearthstoneInActionBar()
	local actionBarID = 115
	if HasAction and HasAction(actionBarID) then
		return
	end

	for bag = 0, 4 do
		local numberOfSlots = GetContainerNumSlots and GetContainerNumSlots(bag) or 0

		for inventorySlot = 1, numberOfSlots do
			local itemLink = GetContainerItemLink and GetContainerItemLink(bag, inventorySlot)
			if itemLink then
				local itemName = GetItemInfo(itemLink)
				if itemName == "Hearthstone" then
					if PickupContainerItem then
						PickupContainerItem(bag, inventorySlot)
					end
					if PlaceAction then
						PlaceAction(actionBarID)
					end
					return
				end
			end
		end
	end
end

function HideMinimapActionButtonFrame(number)

	local actionButtonFrameNormalTexture = _G['ActionButton_Custom'..number..'NormalTexture']
	actionButtonFrameNormalTexture:SetTexture("")
	actionButtonFrameNormalTexture:SetWidth(-1)
	actionButtonFrameNormalTexture:SetHeight(-1)

end

function Minimap_ActionButtons(number)
	
	local hsCD_Center, hsMain_Center, offsetPixels
	local customActionButton, ActionButton_CustomCooldown, actionButtonNormalTexture
	local actionButtonIcon, zoomInPixels
	local anchorX, anchorY
	local actionSlotsOffsetX, actionSlotsOffsetY


	local resizeIcon = 0 -- width and height
	local addWidth = 0 -- add width alignment
	local addHeight = 0	-- add heigh alignment

	customActionButton = _G['ActionButton_Custom'..number]
	ActionButton_CustomCooldown = _G['ActionButton_Custom'..number..'Cooldown']
	if(not customActionButton or not ActionButton_CustomCooldown or not Minimap)then
		return
	end

	if(wc3UI_Options.theme == "orc")then

		resizeIcon = 3
		addWidth = 2
		addHeight = 1
	elseif(wc3UI_Options.theme == "human")then

		resizeIcon = 4
		addWidth = 2
		addHeight = 2

	elseif(wc3UI_Options.theme == "undead")then
		resizeIcon = 4
		addWidth = 2
		addHeight = 2

	elseif(wc3UI_Options.theme == "nightelf")then
		resizeIcon = 4
		addWidth = 2
		addHeight = 2
	end

	anchorX = (Minimap:GetRight() or 0) + wc3UI_Options.uiScale*0.01851 + addWidth
	anchorY = (Minimap:GetBottom() or 0) + wc3UI_Options.uiScale*0.455555 - ((number-1) * (wc3UI_Options.uiScale*0.08518)) - (floor(number*0.34)) + addHeight
	actionSlotsOffsetX = tonumber(wc3UI_Options.minimapActionSlotsOffsetX) or 0
	actionSlotsOffsetY = tonumber(wc3UI_Options.minimapActionSlotsOffsetY) or 0

	customActionButton:ClearAllPoints()
	customActionButton:SetWidth(wc3UI_Options.uiScale*0.08518 - resizeIcon)
	customActionButton:SetHeight(wc3UI_Options.uiScale*0.08518 - resizeIcon)
	customActionButton:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", anchorX + actionSlotsOffsetX, anchorY + actionSlotsOffsetY)
	WIIIUI_SetBackdrop(customActionButton, {
		bgFile = "",
		edgeFile = ""
	})

	ActionButton_CustomCooldown:SetAllPoints()
	WIIIUI_SetBackdrop(ActionButton_CustomCooldown, nil)

	-- We calculate to put the cooldown frame on the center position of customActionButton
	if ActionButton_CustomCooldown.SetPosition then
		hsCD_Center = ActionButton_CustomCooldown:GetWidth()/2
		hsMain_Center = customActionButton:GetWidth()/2
		offsetPixels = (hsCD_Center - hsMain_Center) / GetScreenWidth()
		ActionButton_CustomCooldown:SetPosition( -offsetPixels, -offsetPixels, 0 )
	end

	-- Normal texture 
	actionButtonNormalTexture = _G['ActionButton_Custom'..number..'NormalTexture']
	
	-- Hide icon frames
	if(true) then
		actionButtonNormalTexture:SetWidth(-1)
		actionButtonNormalTexture:SetHeight(-1)
		--Zoom in
		actionButtonIcon = _G['ActionButton_Custom'..number..'Icon']
		zoomInPixels = wc3UI_Options.uiScale*0.01851
		zoomInPixels = (zoomInPixels/actionButtonIcon:GetWidth())

		actionButtonIcon:SetTexCoord(zoomInPixels, 1-zoomInPixels, zoomInPixels, 1-zoomInPixels);
	end

	ActionButton_Custom1NormalTexture:Hide()
	HideMinimapActionButtonFrame(number)
end

function CheckIfInForm()

	local icon, name, active, castable
	local foundShapeshift
	local iconWeapon, iconArmor, iconName

	if(UnitClass("player") == "Druid") then		

		for counter = 1, 10, 1 do
			icon, name, active, castable = GetShapeshiftFormInfo(counter);
			if(name == nil)then
				return false
			end

			foundShapeshift = false
			if(active)then
				if(name == "Bear Form")then
					foundShapeshift = true
					iconWeapon = "Interface\\Icons\\INV_Misc_MonsterClaw_04"
					iconArmor = "Interface\\Icons\\Ability_Racial_BearForm"

				elseif(name == "Dire Bear Form")then
					foundShapeshift = true
					iconWeapon = "Interface\\AddOns\\WIIIUI\\art\\other\\direbear_claw"
					iconArmor = "Interface\\Icons\\Ability_Racial_BearForm"
					
				elseif(name == "Cat Form") then
					foundShapeshift = true
					iconWeapon = "Interface\\Icons\\Ability_Druid_Rake"
					iconArmor = "Interface\\Icons\\Ability_Druid_CatForm"

				elseif(name == "Aquatic Form") then
					foundShapeshift = true
					iconWeapon = "Interface\\Icons\\ABILITY_SEAL"
					iconArmor = "Interface\\Icons\\Ability_Druid_AquaticForm"

				elseif(name == "Travel Form") then
					foundShapeshift = true
					iconWeapon = "Interface\\Icons\\Spell_Shadow_VampiricAura"
					iconArmor = "Interface\\Icons\\Ability_Druid_TravelForm"

				elseif(name == "Moonkin Form") then
					foundShapeshift = true
					SetWeaponIcon()
					SetArmorIcon()
					--iconArmor = "Interface\\Icons\\Ability_Druid_ImprovedMoonkinForm"
					--SetArmorIcon(iconArmor)
					return true
				end

				if(foundShapeshift) then
					SetWeaponIcon(iconWeapon)
					SetArmorIcon(iconArmor)

					return true
				end
			end
		end
	end

	if(UnitClass("player") == "Shaman") then

		-- check if ghost wolf buff is up
		for counter = 1, 40, 1 do
			foundShapeshift = false

			iconName = UnitBuff("player", counter)
			if(iconName == nil)then
				return false
			end

			if(iconName == "Interface\\Icons\\Spell_Nature_SpiritWolf")then
				iconWeapon = "Interface\\Icons\\Ability_Hunter_Pet_Wolf"
				iconArmor = "Interface\\Icons\\Spell_Nature_SpiritWolf"
				SetWeaponIcon(iconWeapon)
				SetArmorIcon(iconArmor)
				foundShapeshift = true
				return true
			end
		end
	end
end

function SetWeaponIcon(custom)

	local icon

	if(custom and weaponIconSelected == 16)then
		icon = custom
	else
		if(weaponIconSelected == nil)then
			icon = GetInventoryItemTexture("player", 16)
		else
			if(weaponIconSelected == "none")then
				weaponMainFrame:Hide()
			else
				weaponMainFrame:Show()
				if(weaponIconSelected == 98 or weaponIconSelected == 99)then

					if(weaponIconSelected == 98)then
						icon = "Interface\\Icons\\Spell_Holy_Heal"
					elseif(weaponIconSelected == 99)then
						icon = "Interface\\Icons\\INV_Staff_07"
					end

				else
					icon = GetInventoryItemTexture("player", weaponIconSelected)
				end
			end
		end
	end

	WIIIUI_SetBackdrop(weaponIcon, {
		bgFile = (icon or "Interface\\AddOns\\WIIIUI\\art\\other\\fist" )
	})
	if(icon == nil)then
		if( weaponIconSelected == 17 or  weaponIconSelected == 18 or weaponIconSelected == 0)then
			weaponNumbersText:SetText( "N/A" )
		end
	else
		
		if(weaponIconSelected == 0) then
			
		end
	end
end

function SetArmorIcon(custom)

	local icon

	if(custom)then
		icon = custom
	else
		icon = GetInventoryItemTexture("player", 5)
	end
	WIIIUI_SetBackdrop(armorIcon, {
		bgFile = (icon or "Interface/Icons/INV_Misc_Cape_10" )
	})
end

function CreatePlayerPortrait()
	if (_G['CustomPlayerModelPortrait']) then
		-- already created.
	else
		PortraitCustom = CreateFrame("PlayerModel", "CustomPlayerModelPortrait", leftFrame)
	end
end


function ResetPowerBarColor()
	UpdatePaintedPlayerResources()
end

function LowHPWarning()

	local healthPercent
	local evenStarted = false
	local fullRedTime
	local blackToRed
	local number

	if( not _G['WIIIUI_lowHPEvent'] ) then
		lowHPEvent = CreateFrame("Frame", "WIIIUI_lowHPEvent", UIParent, nil)
	end
	
	lowHPEvent:RegisterEvent("UNIT_HEALTH");
	lowHPEvent:RegisterEvent("UNIT_MAXHEALTH");
	lowHPEvent:RegisterEvent("PLAYER_DEAD");
	WIIIUI_SetScript(lowHPEvent, "OnEvent", function()	

		if(event == "PLAYER_DEAD")then
			WIIIUI_SetScript(lowHPEvent, "OnUpdate", nil)
		end

		if(arg1 == "player")then

			healthPercent = UnitHealth("player") / UnitHealthMax("player");	
			if(healthPercent <= (wc3UI_Options.hpWarning / 100))then

				fullRedTime = 1
				blackToRed = true
				if(not evenStarted)then
			
					--if(not wc3UI_Options.EnableCustomize)then
					PortraitBackground:SetTexture("Interface\\AddOns\\WIIIUI\\art\\other\\white_background")
					--end

					evenStarted = true 
					number = 0


					WIIIUI_SetScript(lowHPEvent, "OnUpdate", function()
						if(blackToRed)then
							number = number + (arg1 / fullRedTime)
							PortraitBackground:SetVertexColor(number,0,0,1)
							if(number >= 1)then
								blackToRed = false
							end
						else
							number = number - (arg1 / fullRedTime)
							PortraitBackground:SetVertexColor(number,0,0,1)
							if(number <= 0)then
								blackToRed = true
							end
						end
			
					end)
				end
			else
				evenStarted = false
				WIIIUI_SetScript(lowHPEvent, "OnUpdate", nil)
				PortraitBackground:SetTexture("Interface\\AddOns\\WIIIUI\\art\\other\\black_background")
				--if(not wc3UI_Options.EnableCustomize)then
					--PortraitBackground:SetTexture("Interface\\AddOns\\WIIIUI\\art\\other\\black_background")
				--else
				--	PortraitBackground:SetVertexColor(1,1,1,1)
				--end
			end
		end

	end)
end

function VisibilityChatArrows()

	ChatFrameMenuButton:SetFrameStrata("HIGH")
	ChatFrameMenuButton:SetFrameLevel(505)

	if(wc3UI_Options.HideChatArrows)then
		ChatFrameMenuButton:Hide()
		ChatFrameMenuButton.Show = function() end

		for i=1, 20, 1 do

			local chatFrameDown = _G['ChatFrame'..i..'DownButton']
			local chatFrameUp = _G['ChatFrame'..i..'UpButton']
			local chatFrameBottom = _G['ChatFrame'..i..'BottomButton']

			if(chatFrameDown ~= nil)then
				chatFrameDown:Hide()
				chatFrameUp:Hide()
				chatFrameBottom:Hide()
				
				chatFrameDown.Show = function() end
				chatFrameUp.Show = function() end
				chatFrameBottom.Show = function() end
			else
				break;
			end
		end
	end
end

function HPBarDamageGradiant()
	RegisterPaintedPlayerResourceEvents()
	UpdatePaintedPlayerResources()
end

function SwitchMainActionBarEvent()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		RestoreManagedActionBarState()
		return
	end

	local bonusActionBar = _G['BonusActionBarFrame']

	if not bonusActionBar then
		SetMainActionBarState(true)
		return
	end

	SetMainActionBarState(not bonusActionBar:IsVisible())

	WIIIUI_SetScript(bonusActionBar, "OnShow", function()
		SetMainActionBarState(false)
	end)
	WIIIUI_SetScript(bonusActionBar, "OnHide", function()
		SetMainActionBarState(true)
	end)
end

function MapActionBarFix()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		RestoreManagedActionBarState()
		return
	end

	local bonusActionBar = _G['BonusActionBarFrame']
	SetMainActionBarState(not (bonusActionBar and bonusActionBar:IsVisible()))
end

function ModifyPlayerPortrait()

	local time
	local animId

	PortraitCustom:SetFrameStrata("LOW")
	PortraitCustom:SetFrameLevel(0)
	
	PortraitCustom:SetUnit("player")
	PortraitCustom:SetCamera(0)
	PortraitCustom:SetSequenceTime(4, 1)

	-- If stop animation
	if(wc3UI_Options.StopAnimation == true)then
		time = 0
		animId = 3
		WIIIUI_SetScript(PortraitCustom, "OnUpdate", function(self)

            PortraitCustom:SetSequenceTime(animId, time)
            time = time + 8	
        end)
	else
		WIIIUI_SetScript(PortraitCustom, "OnUpdate", nil)
	end

	WIIIUI_SetScript(PortraitCustom, "OnEvent", function()

		if(arg1 == "player")then
			PortraitCustom:SetUnit("player")
			PortraitCustom:SetCamera(0)

			WIIIUI_HealthText:SetText(FormatPlayerHealthText());
			WIIIUI_PowerText:SetText(FormatPlayerPowerText());
		end
	end)

	PortraitCustom:RegisterEvent("PLAYER_LOGIN");
	PortraitCustom:RegisterEvent("UNIT_MODEL_CHANGED")
	-- background for player Portrait
	PortraitBackground:SetPoint("CENTER", CustomPlayerModelPortrait, "CENTER", 0, 0)

	PortraitCustom:SetPoint("BOTTOMLEFT", minimapFrame, "BOTTOMLEFT", wc3UI_Options.uiScale*0.86 - (100 - wc3UI_Options.PortraitAlignmentX), wc3UI_Options.uiScale*0.10 - (100 - wc3UI_Options.PortraitAlignmentY))
	PortraitCustom:SetWidth(wc3UI_Options.uiScale*0.27 + wc3UI_Options.portraitScale)
	PortraitCustom:SetHeight(wc3UI_Options.uiScale*0.27 + wc3UI_Options.portraitScale)
	
	PortraitBackground:SetWidth(wc3UI_Options.uiScale*0.35)
	PortraitBackground:SetHeight(wc3UI_Options.uiScale*0.35 + 20)
end

function AlignMinimap()

	local extraAlign, zoomInPixels
	local trackingFrame

	minimapFrame:SetWidth(wc3UI_Options.uiScale)
	minimapFrame:SetHeight(wc3UI_Options.uiScale)

	Minimap:ClearAllPoints()
	WIIIUI_SetParent(Minimap, UIParent)
	Minimap:Show()
	Minimap:SetPoint("CENTER", minimapFrame, "CENTER", wc3UI_Options.uiScale*-0.189, wc3UI_Options.uiScale*-0.20)
	Minimap:SetFrameStrata("LOW")
	Minimap:SetFrameLevel(1)
	Minimap:SetWidth(wc3UI_Options.uiScale*0.55)
	Minimap:SetHeight(wc3UI_Options.uiScale*0.55)
	Minimap:SetZoom(Minimap:GetZoom()+1)
	Minimap:SetZoom(Minimap:GetZoom()-1)

	trackingFrame = MiniMapTrackingFrame or MiniMapTracking or MinimapTrackingButton or (MinimapCluster and (MinimapCluster.Tracking or MinimapCluster.TrackingButton))
	if(trackingFrame)then
		trackingFrame:ClearAllPoints()
		trackingFrame:SetPoint("CENTER", minimapFrame, "CENTER", wc3UI_Options.uiScale*0.14, wc3UI_Options.uiScale*-0.34)
	end

	MinimapZoneTextButton:ClearAllPoints()
	WIIIUI_SetParent(MinimapZoneTextButton, Minimap)
	MinimapZoneTextButton:SetPoint("BOTTOM", Minimap, "BOTTOM", 0, 1)
	MinimapZoneTextButton:Show()

	MiniMapMailBorder:Hide()
	MiniMapMailFrame:ClearAllPoints()
	MiniMapMailFrame:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMRIGHT",wc3UI_Options.uiScale*-0.0054,wc3UI_Options.uiScale*0.18)
	MiniMapMailIcon:SetWidth(wc3UI_Options.uiScale*0.085 - 3)
	MiniMapMailIcon:SetHeight(wc3UI_Options.uiScale*0.085 - 3)

	extraAlign = 0
	if(wc3UI_Options.theme == "human")then
		if( wc3UI_Options.uiScale > 256 and wc3UI_Options.uiScale <= 263)then
			extraAlign = 1
		elseif( wc3UI_Options.uiScale > 243 and wc3UI_Options.uiScale <= 256)then
			extraAlign = 2
		elseif( wc3UI_Options.uiScale >= 240 and wc3UI_Options.uiScale <= 243)then
			extraAlign = 3
		end
		MiniMapMailFrame:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMRIGHT", 0, wc3UI_Options.uiScale*0.17037037 - extraAlign)
	elseif(wc3UI_Options.theme == "orc")then
		if( wc3UI_Options.uiScale > 256 and wc3UI_Options.uiScale <= 263)then
			extraAlign = 1
		elseif( wc3UI_Options.uiScale > 243 and wc3UI_Options.uiScale <= 256)then
			extraAlign = 2
		elseif( wc3UI_Options.uiScale >= 240 and wc3UI_Options.uiScale <= 243)then
			extraAlign = 3
		end
		MiniMapMailFrame:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMRIGHT", 0, wc3UI_Options.uiScale*0.17037037 - extraAlign)
	end
	-- Hide icon frames
	--MiniMapMailNormalTexture:SetWidth(-1)
	--MiniMapMailNormalTexture:SetHeight(-1)
	--Zoom in
	zoomInPixels =2
	zoomInPixels = (zoomInPixels/MiniMapMailIcon:GetWidth())
	MiniMapMailIcon:SetTexCoord(zoomInPixels, 1-zoomInPixels, zoomInPixels, 1-zoomInPixels);


	noMail:SetWidth(wc3UI_Options.uiScale*0.085)
	noMail:SetHeight(wc3UI_Options.uiScale*0.085)
	noMail:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMRIGHT", wc3UI_Options.uiScale * 0.01851, wc3UI_Options.uiScale * 0.19259)
	noMail:SetVertexColor(0.25, 0.25, 0.25, 1)

	Minimap_ActionButtons(1)
	Minimap_ActionButtons(2)
	Minimap_ActionButtons(3)
end

function AlignZoneText()

	MinimapZoneTextButton:Show()
	
	if(wc3UI_Options.ZoneTextPos == 1)then
		MinimapZoneTextButton:SetPoint("BOTTOM", Minimap, "BOTTOM", 0, 1)
	elseif(wc3UI_Options.ZoneTextPos == 2)then
		MinimapZoneTextButton:SetPoint("BOTTOM", Minimap, "BOTTOM", 0, wc3UI_Options.uiScale*0.5)
	elseif(wc3UI_Options.ZoneTextPos == 3)then
		MinimapZoneTextButton:Hide()
	end
end

function AlignBuffFrame()
	local tempEnchant1 = _G['TempEnchant1'] or _G['BuffFrameTempEnchant1']
	local tempEnchant2 = _G['TempEnchant2'] or _G['BuffFrameTempEnchant2']
	local firstBuffButton = _G['BuffButton0'] or _G['BuffButton1']
	local secondRowBuffButton = _G['BuffButton16'] or _G['BuffButton17']

	local function Aligner()

		local tempEnchantCount = 0
		local spacing = 35

		if(tempEnchant1 and tempEnchant1:IsVisible())then
			tempEnchantCount = tempEnchantCount + 1
			tempEnchant1:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -10, -10)
		end
		if(tempEnchant2 and tempEnchant2:IsVisible())then
			tempEnchantCount = tempEnchantCount + 1
			tempEnchant2:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -10 - ((tempEnchantCount - 1) * spacing), -10)
		end
		if firstBuffButton then
			firstBuffButton:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -10 - ((tempEnchantCount) * spacing), -10)
		end
		if secondRowBuffButton then
			secondRowBuffButton:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -10, -100)
		end

	end

		SetScriptIfPresent(tempEnchant1, "OnShow", function()
			Aligner()
		end)
		SetScriptIfPresent(tempEnchant1, "OnHide", function()
			Aligner()
		end)

		SetScriptIfPresent(tempEnchant2, "OnShow", function()
			Aligner()
		end)
		SetScriptIfPresent(tempEnchant2, "OnHide", function()
			Aligner()
		end)

	if(wc3UI_Options.buffTopRight)then
		Aligner()
	end
end

function ReAlignBuffFrame()

	if(wc3UI_Options.buffTopRight)then
		AlignBuffFrame()
	else
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO APPLY BUFF POSITION CHANGE")
	end
end

function AlignPortrait()

	portraitFrame:SetWidth(wc3UI_Options.uiScale)
	portraitFrame:SetHeight(wc3UI_Options.uiScale)
	portraitFrame:SetPoint("BOTTOMLEFT", minimapFrame, "BOTTOMRIGHT", 0, 0)

	PortraitCustom:EnableMouse()
	WIIIUI_SetScript(PortraitCustom, "OnMouseDown", function()

		if(arg1 == "RightButton")then
			ToggleDropDownMenu(1, nil, PlayerFrameDropDown, "PortraitCustom", 0, 27)

		elseif(arg1 == "LeftButton")then
			TargetUnit("player")
		end
	end)
end

function UIHideFix()

	local elapsedTime

	WIIIUI_SetScript(dummyFrame, "OnHide", function()
		PortraitBackgroundMain:Hide()
		barTextFrame:Hide()
	end)
	WIIIUI_SetScript(dummyFrame, "OnShow", function()
		PortraitBackgroundMain:Show()
		barTextFrame:Show()
		elapsedTime = 0
		WIIIUI_SetScript(dummyFrame, "OnUpdate", function()
			
			elapsedTime = elapsedTime + arg1
			if(elapsedTime > 0) then
				PortraitCustom:SetCamera(0)
				WIIIUI_SetScript(dummyFrame, "OnUpdate", nil)
			end
		end)
	end)
end

function AlignHealthMana()
	local healthBar, powerBar = EnsurePaintedPlayerResourceBars()

	if(not healthBar or not powerBar or not minimapFrame or not barTextFrame)then
		return
	end

	if(WIIIUI_HealthText and WIIIUI_HealthText.Show)then
		WIIIUI_HealthText:Show()
	end
	if(WIIIUI_PowerText and WIIIUI_PowerText.Show)then
		WIIIUI_PowerText:Show()
	end

	barTextFrame:SetFrameLevel(5)
	barTextFrame:SetFrameStrata("LOW")

	healthBar:ClearAllPoints()
	healthBar:SetPoint("BOTTOMLEFT", minimapFrame, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.147, wc3UI_Options.uiScale*0.072)
	healthBar:SetFrameStrata("LOW")
	healthBar:SetFrameLevel(3)
	healthBar:SetWidth(wc3UI_Options.uiScale*0.27)
	healthBar:SetHeight(wc3UI_Options.uiScale*0.03)

	WIIIUI_HealthText:ClearAllPoints()
	WIIIUI_HealthText:SetPoint("CENTER", healthBar, 0, 0)
	WIIIUI_HealthText:SetFont("Interface\\AddOns\\WIIIUI\\art\\other\\fonts\\blq55.TTF", 10, "")
	WIIIUI_HealthText:SetText(FormatPlayerHealthText())
		
	powerBar:ClearAllPoints()
	powerBar:SetPoint("BOTTOMLEFT", minimapFrame, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.147, wc3UI_Options.uiScale*0.022)
	powerBar:SetFrameStrata("LOW")
	powerBar:SetFrameLevel(4)
	powerBar:SetWidth(wc3UI_Options.uiScale*0.27)
	powerBar:SetHeight(wc3UI_Options.uiScale*0.03)

	WIIIUI_PowerText:ClearAllPoints()
	WIIIUI_PowerText:SetPoint("CENTER", powerBar, 0, 0)
	WIIIUI_PowerText:SetFont("Interface\\AddOns\\WIIIUI\\art\\other\\fonts\\blq55.TTF", 9, "")
	WIIIUI_PowerText:SetText(FormatPlayerPowerText())

	RegisterPaintedPlayerResourceEvents()
	UpdatePaintedPlayerResources()

	healthBar:Show()
	powerBar:Show()

end

function CombatTextPortrait()
	if(WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD())then
		if(PortraitBackground and PortraitBackground.ClearAllPoints)then
			PortraitBackground:ClearAllPoints()
			PortraitBackground:SetPoint("CENTER", CustomPlayerModelPortrait, "CENTER", 0, 0)
		end
		if(PortraitBackgroundMain and PortraitBackgroundMain.Show)then
			PortraitBackgroundMain:Show()
		end
		if(barTextFrame and barTextFrame.Show)then
			barTextFrame:Show()
		end
		if(PortraitCustom and PortraitCustom.Show)then
			PortraitCustom:Show()
		end
		SuppressBasePlayerFrameArt()
		HidePlayerFrameIconArtifacts()
		return
	end

	if(not PlayerFrame)then
		return
	end

	PlayerFrame:Show()
	WIIIUI_SetParent(PlayerFrame, UIParent)
	PlayerFrame:ClearAllPoints()

	-- Create dummy frame to align combat chat text properly
	if(not _G['dummyFrameCombatText'] )then
		dummyFrameCombatText = CreateFrame("Frame", "dummyFrameCombatText", UIParent, nil)
	end
	dummyFrameCombatText:SetWidth(wc3UI_Options.uiScale*0.27)
	dummyFrameCombatText:SetHeight(wc3UI_Options.uiScale*0.27)
	dummyFrameCombatText:ClearAllPoints()
	dummyFrameCombatText:SetPoint("BOTTOMLEFT", minimapFrame, "BOTTOMLEFT", wc3UI_Options.uiScale*0.86, wc3UI_Options.uiScale*0.10)
	PortraitBackground:SetPoint("CENTER", dummyFrameCombatText, "CENTER", 0, 0)

	if(PlayerHitIndicator and PlayerHitIndicator.SetPoint)then
		PlayerHitIndicator:SetPoint("CENTER", dummyFrameCombatText, "CENTER", 0, wc3UI_Options.uiScale*0.022222222)
	end

	PlayerFrame:SetPoint("BOTTOMLEFT", minimapFrame, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.20, wc3UI_Options.uiScale*0.01)
	PlayerFrame:SetWidth(wc3UI_Options.uiScale*0.44230769)
	PlayerFrame:SetFrameStrata("LOW")
	PlayerFrame:SetFrameLevel(500)
	SuppressBasePlayerFrameArt()
end

function AlignXPBar()

	local xpScaling, xpTime
	local restedXpCalc

	xpScaling = 0.375
	xpBarMainFrame:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMLEFT", wc3UI_Options.uiScale*0.23, wc3UI_Options.uiScale*0.3)
	xpBarLeft:SetWidth( (wc3UI_Options.uiScale*0.05924) * xpScaling)
	xpBarLeft:SetHeight( (wc3UI_Options.uiScale*0.2370) * xpScaling)
	xpBarMiddle:SetPoint("BOTTOMLEFT", xpBarLeft, "BOTTOMRIGHT", 0, 0)
	xpBarMiddle:SetWidth( (wc3UI_Options.uiScale*1.70) * xpScaling)
	xpBarMiddle:SetHeight( (wc3UI_Options.uiScale*0.2370) * xpScaling)
	xpBarRight:SetPoint("BOTTOMLEFT", xpBarLeft, "BOTTOMRIGHT", xpBarMiddle:GetWidth(), 0)
	xpBarRight:SetWidth( (wc3UI_Options.uiScale*0.05924) * xpScaling)
	xpBarRight:SetHeight( (wc3UI_Options.uiScale*0.2370) * xpScaling)
	
	xpHoverFrame:SetPoint("BOTTOMLEFT", xpBarLeft, "BOTTOMRIGHT", 0, 0)
	xpHoverFrame:SetWidth(xpBarLeft:GetWidth() + xpBarMiddle:GetWidth() + xpBarRight:GetWidth() )
	xpHoverFrame:SetHeight(wc3UI_Options.uiScale*0.08)

	xpProgBar:SetPoint("CENTER", xpBarMiddle, "CENTER", 0, wc3UI_Options.uiScale*0.0)
	xpProgBar:SetHeight(wc3UI_Options.uiScale*0.083)

	if(UnitXP("player") == 0) then
		xpProgBar:SetWidth(1)
		if(UnitLevel("player") == MAX_LEVEL) then
			xpProgBar:SetWidth(xpProgBarMax)
		end
	else
		if(UnitXP("player") == UnitXPMax("player"))then
			xpProgBar:SetWidth(1)
		else
			xpProgBar:SetWidth( xpProgBarMax * ( UnitXP("player")/UnitXPMax("player") ) )
		end
	end
	xpProgBar:SetVertexColor(0.5, 0, 0.5, 1)

	HideOldXPBarArtifacts()
	
	WIIIUI_SetScript(xpBarMainFrame, 'OnEvent', function()
		if(UnitXP("player") == 0) then
			xpProgBar:SetWidth( 1 )
			if(UnitLevel("player") == MAX_LEVEL) then
				xpProgBar:SetWidth(xpProgBarMax)
			end
		else
			xpProgBar:SetWidth( xpProgBarMax * ( UnitXP("player")/UnitXPMax("player") ) )
		end
		xpCurrLevel:SetText("Level "..UnitLevel("player").." "..UnitClass("player"))
		HideOldXPBarArtifacts()

		if(event == "PLAYER_LEVEL_UP")then

			HideOldXPBarArtifacts()
			
			xpTime = 0
				WIIIUI_SetScript(xpBarMainFrame, 'OnUpdate', function()

				HideOldXPBarArtifacts()

				if(wc3UI_Options.hideMicroButtons)then
					TalentMicroButton:Hide()
				else
					if(UnitLevel("player") >= 10)then
						TalentMicroButton:Show()
						AlignMicroButtons()
					end
				end	
				
				xpTime = xpTime + arg1
				if(xpTime > 3)then
						WIIIUI_SetScript(xpBarMainFrame, 'OnUpdate', nil)
				end
			end)
		end

		if(event == "UPDATE_EXHAUSTION")then
			if( GetXPExhaustion() or 0 ~= 0)then
				restedXpCalc = (xpProgBarMax * ( UnitXP("player")/UnitXPMax("player")) + xpProgBarMax * ( GetXPExhaustion()/UnitXPMax("player") ))
			else
				restedXpCalc = 0
			end
		
			if(restedXpCalc >= xpProgBarMax) then
				xpProgBarRested:SetWidth(xpProgBarMax)
			else
				xpProgBarRested:SetWidth( max( restedXpCalc, 1) )
			end
		end

	end)
	xpBarMainFrame:RegisterEvent("PLAYER_XP_UPDATE")
	xpBarMainFrame:RegisterEvent("PLAYER_LEVEL_UP")
	xpBarMainFrame:RegisterEvent("UPDATE_EXHAUSTION")

	xpProgBarRested:SetPoint("CENTER", xpBarMiddle, "CENTER", 0, wc3UI_Options.uiScale*0.0)
	xpProgBarRested:SetHeight(wc3UI_Options.uiScale*0.083)
	xpProgBarRested:SetVertexColor(wc3UI_Options.xpRestedXpColor[1], wc3UI_Options.xpRestedXpColor[2], wc3UI_Options.xpRestedXpColor[3], wc3UI_Options.xpRestedXpColor[4]) -- purple rested 
	

	if( GetXPExhaustion() or 0 ~= 0)then
		restedXpCalc = (xpProgBarMax * ( UnitXP("player")/UnitXPMax("player")) + xpProgBarMax * ( GetXPExhaustion()/UnitXPMax("player") ))
	else
		restedXpCalc = 0
	end

	if(restedXpCalc >= xpProgBarMax) then
		xpProgBarRested:SetWidth(xpProgBarMax)
	else
		xpProgBarRested:SetWidth( max( restedXpCalc, 1) )
	end

	xpCharName:SetFont("Interface\\AddOns\\WIIIUI\\art\\other\\fonts\\blq55.TTF", 16, "")
	xpCharName:ClearAllPoints()
	xpCharName:SetPoint("CENTER", xpBarMiddle, "CENTER", 0, wc3UI_Options.uiScale*0.080)
	xpCharName:SetText(GetUnitName("player"))
	xpCharName:SetHeight(100)

	xpCurrLevel:SetFont("Interface\\AddOns\\WIIIUI\\art\\other\\fonts\\blq55.TTF", 12, "")
	xpCurrLevel:ClearAllPoints()
	xpCurrLevel:SetPoint("CENTER", xpBarMiddle, "CENTER", 0, wc3UI_Options.uiScale*0.0)
	xpCurrLevel:SetText("Level "..UnitLevel("player").." "..UnitClass("player"))


end

local function GetWeaponTooltipLeftText(prefix, line)
	local left = _G[prefix .. "TextLeft" .. line]

	if(left and left.GetText)then
		return left:GetText()
	end
end

local function GetOffhandPropertyText()
	local prefix = "WIIIUI_OffhandTooltipScan"
	local tooltip = _G[prefix] or CreateFrame("GameTooltip", prefix, nil, "GameTooltipTemplate")
	tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	if(not tooltip:SetInventoryItem("player", 17))then
		return "None"
	end

	local fallbackText

	for line=2, tooltip:NumLines() do
		local leftText = GetWeaponTooltipLeftText(prefix, line)

		if(leftText and leftText ~= "")then
			local _, _, value = strfind(leftText, "^Equip: Increases damage and healing done by magical spells and effects by up to (%d+)")
			if(value)then
				return "Spell +"..value
			end

			_, _, value = strfind(leftText, "^Equip: Increases healing done by spells and effects by up to (%d+)")
			if(value)then
				return "Heal +"..value
			end

			_, _, value = strfind(leftText, "^Equip: Restores (%d+) mana per 5 sec")
			if(value)then
				return "MP5 +"..value
			end

			_, _, value = strfind(leftText, "^Equip: Improves your chance to hit by (%d+)%%")
			if(value)then
				return "Hit +"..value.."%"
			end

			_, _, value = strfind(leftText, "^Equip: Improves your chance to get a critical strike by (%d+)%%")
			if(value)then
				return "Crit +"..value.."%"
			end

			if(not strfind(leftText, "^Held In Off%-hand$")
			and not strfind(leftText, "^Off Hand$")
			and not strfind(leftText, "^Soulbound$")
			and not strfind(leftText, "^Binds ")
			and not strfind(leftText, "^Unique")
			and not strfind(leftText, "^Requires ")
			and not strfind(leftText, "^Durability ")
			and not strfind(leftText, "^%d+ Armor$")
			and not strfind(leftText, "^%d+ Block$")
			and not strfind(leftText, "^%d+ %- %d+ Damage$")
			and not strfind(leftText, "^Speed "))then
				if(strfind(leftText, "^Equip:%s*"))then
					return gsub(leftText, "^Equip:%s*", "")
				elseif(strfind(leftText, "^Use:%s*"))then
					return gsub(leftText, "^Use:%s*", "")
				elseif(strfind(leftText, "^Chance on hit:%s*"))then
					return gsub(leftText, "^Chance on hit:%s*", "")
				elseif(not fallbackText)then
					fallbackText = leftText
				end
			end
		end
	end

	return fallbackText or "Equipped"
end

function AlignWeaponFrame(frameNumber)

	local alignerX, alignerY
	local weaponFrameScaling
	local lowDmg, highDmg, offLowDmg, offHiDmg, posBuff, negBuff, percentMod, percent, speed
	local text
	local value, isShield, blockChance
	local hp, sp
	local ammoSlot, currentAmmo
	local extraSpace
	local time
	local displayLowDmg, displayHighDmg
	local useDamageSplit = false
	local offhandLink

	local function UpdateAmmo()
		-- Ammo part
		ammoSlot = CharacterAmmoSlot:GetID();
		local rangedCount = GetInventoryItemCount("player", CharacterRangedSlot:GetID());
		if (rangedCount > 1) then
			ammoSlot = CharacterRangedSlot:GetID();
		end
		currentAmmo = GetInventoryItemCount("player", ammoSlot);
		-- End

		weaponDamageText:SetText("|cffffd100Ammo:|r")
		if(currentAmmo < 200)then
			text = "|cffff0000"
		elseif(currentAmmo < 400)then
			text = "|cffffff00"
		else
			text = ""
		end
		if(GetInventoryItemTexture("player", ammoSlot) == nil) then
			text = "|cffff0000".."No ammo"
		else
			text = text .. tostring(currentAmmo)
		end
	end

	weaponMainFrame = _G['WIIIUI_weaponIcon_'..frameNumber]
	weaponIconFrame = _G['Wc3_UI_weaponIcon_frame_'..frameNumber]
	weaponIcon = _G['Wc3_UI_weaponIcon_tex_'..frameNumber]
	weaponDamageText = _G['WIIIUI_weaponDamage_'..frameNumber]
	weaponNumbersText = _G['WIIIUI_weaponNumbers_'..frameNumber]

	if(frameNumber == 1)then
		alignerX = 0
		alignerY = 0
		weaponIconSelected = wc3UI_Options.weaponIconSelected1
	elseif(frameNumber == 2)then
		alignerX = wc3UI_Options.uiScale * 0.3607
		alignerY = 0
		weaponIconSelected = wc3UI_Options.weaponIconSelected2
	elseif(frameNumber == 3)then
		alignerX = wc3UI_Options.uiScale * 0.3607
		alignerY = wc3UI_Options.uiScale * -0.1412
		weaponIconSelected = wc3UI_Options.weaponIconSelected3
	end

	weaponFrameScaling = (xpBarLeft:GetWidth() + xpBarMiddle:GetWidth() + xpBarRight:GetWidth())*0.17
	weaponIconFrame:SetWidth( weaponFrameScaling )
	weaponIconFrame:SetHeight(weaponFrameScaling )
	weaponIconFrame:SetPoint("BOTTOMLEFT", xpBarLeft, "BOTTOMLEFT", 1 + alignerX, wc3UI_Options.uiScale*-0.14 + alignerY)
	weaponIconFrame:SetFrameLevel(10)
	-- GetInventoryItemTexture
	-- 16 = Mainhand
	-- 17 = Offhand
	-- 18 = ranged slot
	SetWeaponIcon()
	CheckIfInForm()
	weaponIcon:SetPoint("BOTTOMLEFT", weaponIconFrame, "BOTTOMLEFT", 0, 0)
	weaponIcon:SetWidth( weaponFrameScaling )
	weaponIcon:SetHeight(weaponFrameScaling )
	weaponDamageText:SetText("|cffffd100Damage:|r")
	weaponDamageText:SetWidth(100)
	weaponDamageText:SetHeight(15)
	weaponDamageText:SetJustifyH("LEFT")
	weaponDamageText:SetJustifyV("TOP")
	weaponDamageText:SetPoint("BOTTOMLEFT", weaponIconFrame, "TOPLEFT", wc3UI_Options.uiScale * 0.1294, wc3UI_Options.uiScale*-0.065)

	if(weaponIconSelected == 16)then
		lowDmg, highDmg, offLowDmg, offHiDmg, posBuff, negBuff, percentMod = UnitDamage("player")
		text = floor(lowDmg).." - "..ceil(highDmg)
		displayLowDmg = lowDmg
		displayHighDmg = highDmg
		useDamageSplit = true
	elseif(weaponIconSelected == 17) then

		value, isShield = GetBlockValue()
		offhandLink = GetInventoryItemLink("player", 17)

		if(isShield)then
			weaponDamageText:SetText("|cffffd100Block:|r")
			blockChance = string.format("%.1f%%", GetBlockChance())
			text = blockChance.."\n (".. value..")"
		elseif(not offhandLink)then
			weaponDamageText:SetText("|cffffd100Offhand:|r")
			text = "None"
		else
			lowDmg, highDmg, offLowDmg, offHiDmg, posBuff, negBuff, percentMod = UnitDamage("player")
			if(OffhandHasWeapon and OffhandHasWeapon() and offLowDmg and offHiDmg)then
				text = floor(offLowDmg).." - "..ceil(offHiDmg)
				displayLowDmg = offLowDmg
				displayHighDmg = offHiDmg
				useDamageSplit = true
			else
				weaponDamageText:SetText("|cffffd100Offhand:|r")
				text = GetOffhandPropertyText()
			end
		end

	elseif(weaponIconSelected == 18) then
		speed, lowDmg, highDmg, posBuff, negBuff, percent = UnitRangedDamage("player");
		if(GetInventoryItemTexture("player", 18) == nil)then
			text = "N/A"
		else
			text = floor(lowDmg).." - "..ceil(highDmg)
			displayLowDmg = lowDmg
			displayHighDmg = highDmg
			useDamageSplit = true
		end

	-- 98 is heal
	elseif(weaponIconSelected == 98) then
		sp = GetSpellpowerValue()
		hp = GetHealingpowerValue()
		text = (hp + sp)
		weaponDamageText:SetText("|cffffd100Healing:|r")
		
		-- 99 is spell power
	elseif(weaponIconSelected == 99)then
		text = GetSpellpowerValue()
		weaponDamageText:SetText("|cffffd100Spell:|r")

	elseif(weaponIconSelected == 0)then

		UpdateAmmo()
	end

	-- If damage numbers are to high we split up the rows
	if(text ~= nil)then
		if(useDamageSplit and displayLowDmg and displayHighDmg and string.len(text) >= 10 and isShield ~= true and weaponIconSelected ~= 0)then
			if(weaponIconSelected == 16 or weaponIconSelected == 17 or weaponIconSelected == 18)then
				text = floor(displayLowDmg).." -\n "..ceil(displayHighDmg)
				weaponNumbersText:SetText( text )
			end
		else
			weaponNumbersText:SetText( text )
		end
	end

	weaponNumbersText:SetWidth(100)
	weaponNumbersText:SetHeight(30)
	weaponNumbersText:SetJustifyH("LEFT")
	weaponNumbersText:SetJustifyV("TOP")
	if(wc3UI_Options.uiScale <= 250)then
		extraSpace = 1
	else
		extraSpace = 0
	end
	weaponNumbersText:SetPoint("BOTTOMLEFT", weaponIconFrame, "TOPLEFT", wc3UI_Options.uiScale * 0.1294, (wc3UI_Options.uiScale * -0.1667) - extraSpace + (wc3UI_Options.uiScale <= 210 and -3 or 0))

		WIIIUI_SetScript(weaponMainFrame, "OnEvent", function()

		if(event == "UPDATE_SHAPESHIFT_FORM" or event == "SPELLS_CHANGED" or event == "CHARACTER_POINTS_CHANGED" ) then -- I don't remember why I have this here to begin with :(
			AlignWeaponFrame(frameNumber)
		elseif(event == "UNIT_ATTACK_POWER" or event == "UNIT_RANGED_ATTACK_POWER" or event == "UNIT_INVENTORY_CHANGED"or event == "UNIT_AURA") then
			if(arg1 == "player")then
				AlignWeaponFrame(frameNumber)

				-- Update the ammo count
				if(event == "UNIT_INVENTORY_CHANGED")then
					
					if(weaponIconSelected == 0)then

						UpdateAmmo()
						time = 0
							WIIIUI_SetScript(weaponMainFrame, "OnUpdate", function()
							time = time + arg1
						
							if(time > 2)then
								UpdateAmmo()
									WIIIUI_SetScript(weaponMainFrame, "OnUpdate", nil)
							end
						end)
					end
				end
			end
		end

	end)
	weaponMainFrame:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
	weaponMainFrame:RegisterEvent("UNIT_RANGED_ATTACK_POWER")
	weaponMainFrame:RegisterEvent("UNIT_ATTACK_POWER")
	weaponMainFrame:RegisterEvent("UNIT_INVENTORY_CHANGED")
	weaponMainFrame:RegisterEvent("SPELLS_CHANGED")
	weaponMainFrame:RegisterEvent("CHARACTER_POINTS_CHANGED")
	weaponMainFrame:RegisterEvent("UNIT_AURA")
		
end

function AlignArmorFrame()

	local armorFrameScaling
	local base, effectiveArmor, armor, posBuff, negBuff
	local dr
	local isInForm

	armorFrameScaling = (xpBarLeft:GetWidth() + xpBarMiddle:GetWidth() + xpBarRight:GetWidth())*0.17
	armorIconFrame:SetWidth( armorFrameScaling )
	armorIconFrame:SetHeight(armorFrameScaling )
	armorIconFrame:SetPoint("BOTTOMLEFT", xpBarLeft, "BOTTOMLEFT", 1, wc3UI_Options.uiScale*-0.280)
	armorIconFrame:SetFrameLevel(10)
	-- GetInventoryItemTexture
	-- 16 = Mainhand
	-- 17 = Offhand
	-- 18 = ranged slot
	SetArmorIcon(iconArmor)

	armorIcon:SetPoint("BOTTOMLEFT", armorIconFrame, "BOTTOMLEFT", 0, 0)
	armorIcon:SetWidth( armorFrameScaling )
	armorIcon:SetHeight(armorFrameScaling )

	armorText:SetText("|cffffd100Armor:|r")
	armorText:SetWidth(100)
	armorText:SetHeight(15)
	armorText:SetJustifyH("LEFT")
	armorText:SetJustifyV("TOP")
	armorText:SetPoint("BOTTOMLEFT", armorIconFrame, "TOPLEFT", wc3UI_Options.uiScale*0.14, wc3UI_Options.uiScale*-0.065)
	base, effectiveArmor, armor, posBuff, negBuff = UnitArmor("player");
	if( UnitLevel("player") < 60 ) then
		dr = effectiveArmor / (effectiveArmor + 400 + 85 * UnitLevel("player"))
	else
		dr = effectiveArmor / (effectiveArmor + 400 + 85 * (UnitLevel("player") + 4.5 * (59 - 59)))
	end
	dr = string.format("%.1f%%", dr * 100)

	armorValue:SetText( dr )
	armorValue:SetWidth(100)
	armorValue:SetHeight(15)
	armorValue:SetJustifyH("LEFT")
	armorValue:SetJustifyV("TOP")
	--armorValue:SetPoint("BOTTOMLEFT", armorIconFrame, "TOPLEFT", wc3UI_Options.uiScale*0.14, wc3UI_Options.uiScale * -0.1111111111111) 
	armorValue:SetPoint("BOTTOMLEFT", armorIconFrame, "TOPLEFT", wc3UI_Options.uiScale*0.14, wc3UI_Options.uiScale * -0.1111111111111 + (wc3UI_Options.uiScale <= 210 and -3 or 0)) 
	--armorValue:SetFont("Interface\\AddOns\\WIIIUI\\art\\other\\fonts\\blq55.TTF", 10, "")
	
		WIIIUI_SetScript(armorMainFrame, "OnEvent", function()

		if(arg1 == "player")then

			if(event == "UNIT_RESISTANCES" or event == "UNIT_INVENTORY_CHANGED") then

				base, effectiveArmor, armor, posBuff, negBuff = UnitArmor("player");
				if( UnitLevel("player") < 60 ) then
					dr = effectiveArmor / (effectiveArmor + 400 + 85 * UnitLevel("player"))
				else
					-- Saved for future references, doesn't calculate correctly but the one below this one does.
					--dr = effectiveArmor / (effectiveArmor + 400 + 85 * (UnitLevel("player") + 4.5 * (UnitLevel("player") - 59)))
					dr = effectiveArmor / (effectiveArmor + 400 + 85 * (UnitLevel("player") + 4.5 * (59 - 59)))
				end
				dr = string.format("%.1f%%", dr * 100)
				armorValue:SetText( dr )
	
				SetArmorIcon()
	
			elseif( event == "UNIT_AURA") then
				
				isInForm = CheckIfInForm()
				if(isInForm == false)then
					SetWeaponIcon()
					SetArmorIcon()
				end
			end
		end

	end)
	armorMainFrame:RegisterEvent("UNIT_RESISTANCES")
	armorMainFrame:RegisterEvent("UNIT_INVENTORY_CHANGED")
	armorMainFrame:RegisterEvent("UNIT_AURA")
end

function HideMainMenuBarComponents()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		return
	end

	HideFrameIfPresent(MainMenuBarOverlayFrame)
	SetScriptIfPresent(MainMenuBarOverlayFrame, "OnLoad", nil)
	
	HideFrameIfPresent(MainMenuBarPerformanceBarFrameButton)

	HideFrameIfPresent(MainMenuBarTexture0)
	HideFrameIfPresent(MainMenuBarTexture1)
	HideFrameIfPresent(MainMenuBarTexture2)
	HideFrameIfPresent(MainMenuBarTexture3)

	HideFrameIfPresent(MainMenuBarLeftEndCap)
	HideFrameIfPresent(MainMenuBarRightEndCap)
	HideFrameIfPresent(MainMenuBarPageNumber)

	HideOldXPBarArtifacts()
	--MainMenuBarArtFrame:Hide()

	HideFrameIfPresent(ActionBarUpButton)
	HideFrameIfPresent(ActionBarDownButton)

	HideFrameIfPresent(BonusActionBarTexture0)
	HideFrameIfPresent(BonusActionBarTexture1)
end

function AlignActionBars()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		return
	end
	
	function AlignActionSlot(buttonName, number, extraY)
		
		local previousAB
		local actionButtonNormalTexture, ActionButton_Cooldown, actionButtonIcon
		local hsCD_Center, hsMain_Center, offsetPixels, zoomInPixels

		-- Pixel perfect spacing
		
		if(number == 2)then
			if(wc3UI_Options.uiScale <= 245)then
				-- Not needed.
			else
				if(wc3UI_Options.theme == "human")then
					--extraSpacing = extraSpacing + 1
				end
				extraSpacing = extraSpacing + 0
			end

		elseif(number == 3)then
			if(wc3UI_Options.theme == "human")then
				--extraSpacing = extraSpacing - 1
			end

		elseif(number == 4)then
			extraSpacing = extraSpacing - 3
		elseif(number == 5)then
			extraSpacing = extraSpacing + 2

		elseif(number == 7 )then
			if(wc3UI_Options.uiScale == 260) then
				--spacing = spacing - 1
			end
		elseif(number == 10 )then
			extraSpacing = extraSpacing + 1
		elseif(number == 12)then
			if(wc3UI_Options.uiScale >= 240 and wc3UI_Options.uiScale <= 260 ) then
				extraSpacing = extraSpacing + 1
				if(wc3UI_Options.theme == "human")then
					--extraSpacing = extraSpacing - 2
				end
			elseif(wc3UI_Options.uiScale >= 260 and wc3UI_Options.uiScale <= 270 ) then
				
			end
		end

		if(actionButton ~= nil)then
			previousAB = actionButton
		else
			previousAB = MainMenuBarArtFrame
		end

		actionButton = _G[buttonName..number]
		actionButton:ClearAllPoints()
		if(number == 1)then
			actionButton:SetPoint("BOTTOMLEFT", MainMenuBarArtFrame, "BOTTOMLEFT", -6, extraY)
		else
			actionButton:SetPoint("BOTTOMLEFT", previousAB, "BOTTOMLEFT", (spacing)+extraSpacing, 0)
		end
		
		actionButton:SetWidth(size)
		actionButton:SetHeight(size)
		-- UI design thingy

		-- Normal texture 
		actionButtonNormalTexture = _G[buttonName..number..'NormalTexture']
		actionButtonNormalTexture:SetWidth(size + extraSize)
		actionButtonNormalTexture:SetHeight(size + extraSize)

		-- Cooldown
		ActionButton_Cooldown = _G[buttonName..number..'Cooldown']
		-- We calculate to put the cooldown frame on the center position of customActionButton
		if ActionButton_Cooldown and ActionButton_Cooldown.SetPosition then
			hsCD_Center = ActionButton_Cooldown:GetWidth()/2
			hsMain_Center = actionButton:GetWidth()/2
			offsetPixels = (hsCD_Center - hsMain_Center) / GetScreenWidth()
			ActionButton_Cooldown:SetPosition( -offsetPixels, -offsetPixels, 0 )
		end

		-- Hide icon frames
		if(hideActionFrame) then
			actionButtonNormalTexture:SetWidth(-1)
			actionButtonNormalTexture:SetHeight(-1)
			--Zoom in
			actionButtonIcon = _G[buttonName..number..'Icon']
			zoomInPixels = wc3UI_Options.uiScale*0.01851
			zoomInPixels = (zoomInPixels/actionButtonIcon:GetWidth())
			actionButtonIcon:SetTexCoord(zoomInPixels, 1-zoomInPixels, zoomInPixels, 1-zoomInPixels);
		end

		-- Resize the icon
			WIIIUI_SetScript(actionButton, "OnDragStop", function()
				WIIIUI_SetScript(dummyFrame, "OnUpdate", function()
				if(arg1 > 0)then
					AlignActionBars()
						WIIIUI_SetScript(dummyFrame, "OnUpdate", nil)
				end
			end)
		end)
	end

	local parentFrame
	local counter
	local extraY

	hideActionFrame = true
	parentFrame = MainMenuBar
	parentFrame:SetPoint("BOTTOMLEFT", actionSlotGridMain, "BOTTOMLEFT", wc3UI_Options.uiScale*0.037037, -1)
	
	yPos = wc3UI_Options.uiScale * 0.07037
	size = wc3UI_Options.uiScale*0.11111
	extraSize = size*0.7667
	spacing = wc3UI_Options.uiScale*0.159259
	extraSpacing = 0
	
	-- Bottom row
	counter = 1
	for actionButtonNumber = 1, 12, 1 do
		-- This is a fix so the BonusActionBar does not show itself when it shouldnt
		if(counter == 2)then
			-- The first ActionButton must be a parent of MainMenuBarArtFrame, otherwise it starts to bug out.
			-- We do a ClearAllPoints() and re-attach it to MainMenuBarArtFrame. Now we can move it and the bug is fixed.
			actionButton:SetPoint("BOTTOMLEFT", MainMenuBarArtFrame, "BOTTOMLEFT", -6, 5)
		end
		counter = counter + 1
		AlignActionSlot("ActionButton", actionButtonNumber, 0)
	end

	-- Multi bar left
	extraSpacing = 0
	extraY = actionButton:GetHeight() + wc3UI_Options.uiScale*0.0667
	for actionButtonNumber = 1, 12, 1 do
		AlignActionSlot("MultiBarBottomLeftButton", actionButtonNumber, extraY)
	end

	-- Multi bar right
	extraSpacing = 0
	extraY = extraY + actionButton:GetHeight() + wc3UI_Options.uiScale*0.04444
	for actionButtonNumber = 1, 12, 1 do
		AlignActionSlot("MultiBarBottomRightButton", actionButtonNumber, extraY)
	end

	-- Bonus action bar 
	extraSpacing = 0
	parentFrame = BonusActionBarFrame
	for actionButtonNumber = 1, 12, 1 do
		AlignActionSlot("BonusActionButton", actionButtonNumber, 5)
	end
end

function AlignCastBar()
	local castBar
	
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		return
	end

	local cBarPos
	castBar = GetPlayerCastBar()
	if(not castBar)then
		return
	end

	cBarPos = tonumber(wc3UI_Options.castbarAlignmentOption) or 190
	cBarPos = cBarPos / 270
	cBarPos = wc3UI_Options.uiScale * cBarPos
	castBar:ClearAllPoints()
	castBar:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, cBarPos)

	if(castBar.HookScript and not castBar.WIIIUICompatCastbarHooked)then
		WIIIUI_HookScript(castBar, "OnShow", function(self)
			local castbarOffset = tonumber(wc3UI_Options.castbarAlignmentOption) or 190
			castbarOffset = wc3UI_Options.uiScale * (castbarOffset / 270)
			self:ClearAllPoints()
			self:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, castbarOffset)
		end)
		castBar.WIIIUICompatCastbarHooked = true
	elseif(castBar.SetScript)then
			WIIIUI_SetScript(castBar, "OnShow", function(self)
		
		-- force position, possible fix against blizzard's own setpoint
			self:ClearAllPoints()
			self:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, cBarPos)
		end)
	end
end

function AlignActionBarUIGrid()
	local useBlizzardEditModeHUD = WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD()

	local size

	size = wc3UI_Options.uiScale * 0.91851
	actionSlotGridMain:SetWidth(size)
	actionSlotGridMain:SetHeight(size)
	actionSlotGridMain:SetPoint("BOTTOMLEFT", extensionBackground, "BOTTOMLEFT", wc3UI_Options.uiScale*0.2 - wc3UI_Options.uiScale*0.01666666667, 1)
	
	actionSlotGrid_1:SetWidth(actionSlotGridMain:GetWidth())
	actionSlotGrid_1:SetHeight(actionSlotGridMain:GetHeight())

	actionSlotGrid_2:SetWidth(actionSlotGridMain:GetWidth())
	actionSlotGrid_2:SetHeight(actionSlotGridMain:GetHeight())
	actionSlotGrid_2:SetPoint("BOTTOMLEFT", actionSlotGrid_1, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.4518, 0)
	
	actionSlotGrid_3:SetWidth(actionSlotGridMain:GetWidth())
	actionSlotGrid_3:SetHeight(actionSlotGridMain:GetHeight())
	actionSlotGrid_3:SetPoint("BOTTOMLEFT", actionSlotGrid_2, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.4518, 0)

	actionSlotGrid_4:SetWidth(actionSlotGridMain:GetWidth())
	actionSlotGrid_4:SetHeight(actionSlotGridMain:GetHeight())
	actionSlotGrid_4:SetPoint("BOTTOMLEFT", actionSlotGrid_3, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.6115 + 2, 0)

	if not useBlizzardEditModeHUD then
		HideFrameIfPresent(PetActionBarFrame)
		SetScriptIfPresent(PetActionBarFrame, "OnShow", function()
			HideFrameIfPresent(PetActionBarFrame)
		end)
	end

	if(wc3UI_Options.hideGride)then

		if(wc3UI_Options.theme == "nightelf")then
				WIIIUI_SetParent(Wc3_UI_extension1, "WIIIUI_leftpart")
				WIIIUI_SetParent(Wc3_UI_extension2, "WIIIUI_leftpart")
				WIIIUI_SetParent(Wc3_UI_extension3, "WIIIUI_leftpart")
		end

		actionSlotGridMain:Hide()
	else
		actionSlotGridMain:Show()

		if(wc3UI_Options.theme == "nightelf")then
				WIIIUI_SetParent(Wc3_UI_extension1, "WIIIUI_actionslotGrid")
				WIIIUI_SetParent(Wc3_UI_extension2, "WIIIUI_actionslotGrid")
				WIIIUI_SetParent(Wc3_UI_extension3, "WIIIUI_actionslotGrid")
		end
	end
end

function AlignMiddleExtension()

	extension1:ClearAllPoints()
	extension1:SetWidth(wc3UI_Options.uiScale)
	extension1:SetHeight(wc3UI_Options.uiScale * 0.12592)
	extension1:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.15, wc3UI_Options.uiScale*0.45)

	--extension2:ClearAllPoints()
	extension2:SetWidth(wc3UI_Options.uiScale)
	extension2:SetHeight(wc3UI_Options.uiScale * 0.12592)
	extension2:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.05, 0)
	extension2:Hide()

	extension3:ClearAllPoints()
	extension3:SetWidth(wc3UI_Options.uiScale * 0.9481)
	extension3:SetHeight(wc3UI_Options.uiScale * 0.12592)

	if(wc3UI_Options.theme == "human")then
		extension3:SetWidth( 144 )
		extension3:SetHeight( 144/4 )
	end


	if(wc3UI_Options.uiScale >= 260 )then
		extension2:Show()
		extension2:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.17, 0)
		extension3:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", wc3UI_Options.uiScale*0.15, wc3UI_Options.uiScale*0.013)

	elseif( wc3UI_Options.uiScale < 260) then
		extension2:Show()
		extension2:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.05, 0)
		if(wc3UI_Options.uiScale >= 240)then
			extension2:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.40, 0)
			extension3:SetPoint("BOTTOMLEFT", extension2, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.50, wc3UI_Options.uiScale*0.013)
		elseif(wc3UI_Options.uiScale >= 250) then
			extension3:SetPoint("BOTTOMLEFT", extension2, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.50, wc3UI_Options.uiScale*0.013)
		else	
			extension3:SetPoint("BOTTOMLEFT", extension2, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.55, wc3UI_Options.uiScale*0.013)
		end
		
	end

	-- Human UI alignments etc
	if(wc3UI_Options.theme == "human")then

		extension2:SetTexCoord(0.265625, 1, 0 ,1)
		extension2:SetWidth(wc3UI_Options.uiScale*0.8148148)
		extension2:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", 0, 0)

		extension3:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", wc3UI_Options.uiScale*0.73333, wc3UI_Options.uiScale*0.01481481)
		extension3:SetWidth( wc3UI_Options.uiScale*0.26667 )
		extension3:SetHeight( wc3UI_Options.uiScale*0.13333334 )
		extension3:SetTexCoord(0.5 ,1, 0, 1)
	else
		extension2:SetTexCoord(0.0, 1, 0 ,1)
		extension3:SetTexCoord(0.0 ,1, 0, 1)
	end

	extensionBackground:ClearAllPoints()
	extensionBackground:SetWidth(wc3UI_Options.uiScale*2.1)
	extensionBackground:SetHeight(wc3UI_Options.uiScale*0.5)
	extensionBackground:SetPoint("BOTTOMLEFT", "Wc3_UI_portrait", "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.18, 0)

end

function AlignInventorySlots()
	local anchorLeft, anchorBottom, parentScale
	local inventorySlotsOffsetX, inventorySlotsOffsetY

	if not WIIIUI_inventorySlots or (InCombatLockdown and InCombatLockdown()) then
		return
	end

	if not rightPart_middle or not rightPart_middle.GetLeft or not rightPart_middle.GetBottom then
		return
	end

	anchorLeft = rightPart_middle:GetLeft()
	anchorBottom = rightPart_middle:GetBottom()
	if not anchorLeft or not anchorBottom then
		return
	end

	inventorySlotsOffsetX = tonumber(wc3UI_Options.inventorySlotsOffsetX) or 0
	inventorySlotsOffsetY = tonumber(wc3UI_Options.inventorySlotsOffsetY) or 0
	parentScale = UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
	WIIIUI_inventorySlots:ClearAllPoints()
	WIIIUI_inventorySlots:SetPoint(
		"BOTTOMLEFT",
		UIParent,
		"BOTTOMLEFT",
		(anchorLeft / parentScale) + wc3UI_Options.uiScale*0.02 + inventorySlotsOffsetX,
		(anchorBottom / parentScale) + wc3UI_Options.uiScale*0.016 + inventorySlotsOffsetY
	)
end

function InventorySlots()

	local inventoryActionSlot, ActionButton_Cooldown, normalTexture, actionButtonIcon
	local hsCD_Center, hsMain_Center, offsetPixels, zoomInPixels
	local column = 0
	local row = 0

	for inventoryNumber = 1, 6, 1 do

		inventoryActionSlot = _G['ActionButton_CustomInventory_'..inventoryNumber]
		inventoryActionSlot:SetWidth(wc3UI_Options.uiScale*0.1185185)
		inventoryActionSlot:SetHeight(wc3UI_Options.uiScale*0.1185185)
		inventoryActionSlot:ClearAllPoints()
		inventoryActionSlot:SetPoint( 
			"BOTTOMLEFT",
			WIIIUI_inventorySlots, 
			"CENTER", 
			column* (wc3UI_Options.uiScale*0.156)- (1-column),  
			row*(wc3UI_Options.uiScale*0.148) 
		)
		
		if( math.mod(inventoryNumber, 2) == 1 )then
			
			column = 0
			if(inventoryNumber == 1)then
				column = 1
			end
		else
			column = 1
			row = row + 1
		end

		-- Cooldown
		ActionButton_Cooldown = _G['ActionButton_CustomInventory_'..inventoryNumber..'Cooldown']
		-- We calculate to put the cooldown frame on the center position of customActionButton
		if ActionButton_Cooldown and ActionButton_Cooldown.SetPosition then
			hsCD_Center = ActionButton_Cooldown:GetWidth()/2
			hsMain_Center = inventoryActionSlot:GetWidth()/2
			offsetPixels = (hsCD_Center - hsMain_Center) / GetScreenWidth()
			ActionButton_Cooldown:SetPosition( -offsetPixels, -offsetPixels, 0 )
		end

		-- Hide frame etc
		normalTexture = _G['ActionButton_CustomInventory_'..inventoryNumber.."NormalTexture"]
		normalTexture:SetWidth(-1)
		normalTexture:SetHeight(-1)
		--Zoom in
		actionButtonIcon = _G['ActionButton_CustomInventory_'..inventoryNumber..'Icon']
		zoomInPixels = wc3UI_Options.uiScale * 0.018518
		zoomInPixels = (zoomInPixels/actionButtonIcon:GetWidth())
		actionButtonIcon:SetTexCoord(zoomInPixels, 1-zoomInPixels, zoomInPixels, 1-zoomInPixels);

		-- Resize the icon
			WIIIUI_SetScript(inventoryActionSlot, "OnDragStop", function()
				WIIIUI_SetScript(dummyFrame, "OnUpdate", function()
				if(arg1 > 0)then
					InventorySlots()
						WIIIUI_SetScript(dummyFrame, "OnUpdate", nil)
				end
			end)
		end)

	end
end

function AlignChatFrames()
	local chatEditBox
	local function PositionChatEditBox()
		local chatFrameLevel
		local editBoxHeight

		chatFrameLevel = (ChatFrame1 and ChatFrame1.GetFrameLevel and ChatFrame1:GetFrameLevel()) or 0
		editBoxHeight = max(chatEditBox:GetHeight() or 0, 20)

		chatEditBox:SetFrameStrata("DIALOG")
		chatEditBox:SetFrameLevel(chatFrameLevel + 20)
		chatEditBox:SetHeight(editBoxHeight)
		if(chatEditBox.SetTextInsets)then
			chatEditBox:SetTextInsets(8, 8, 2, 2)
		end
		if(chatEditBox.SetTextColor)then
			chatEditBox:SetTextColor(1, 1, 1, 1)
		end
		chatEditBox:ClearAllPoints()

		if(wc3UI_Options.chatInputAbove) then
			chatEditBox:SetPoint("BOTTOMLEFT", ChatFrame1Tab, "TOPLEFT", -5, 0)
			chatEditBox:SetPoint("BOTTOMRIGHT", ChatFrame1, "TOPRIGHT", 10, 2)
		else
			chatEditBox:SetPoint("TOPLEFT", ChatFrame1, "BOTTOMLEFT", -5, -2)
			chatEditBox:SetPoint("TOPRIGHT", ChatFrame1, "BOTTOMRIGHT", 10, -2)
		end

		chatEditBox:Show()
	end

	ChatFrame1:SetFrameStrata("DIALOG")
	ChatFrame1Tab:SetFrameStrata("DIALOG")
	ChatFrame2:SetFrameStrata("DIALOG")
	ChatFrame2Tab:SetFrameStrata("DIALOG")
	chatEditBox = ChatFrameEditBox or ChatFrame1EditBox or (ChatFrame1 and ChatFrame1.editBox)
	if(not chatEditBox)then
		return
	end

	PositionChatEditBox()

	if(chatEditBox.HookScript and not chatEditBox.WIIIUIChatEditBoxHooked)then
		WIIIUI_HookScript(chatEditBox, "OnShow", function()
			PositionChatEditBox()
		end)
		chatEditBox.WIIIUIChatEditBoxHooked = true
	end
end

function AlignBags()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		return
	end

	-- Lazy implemantion of blizzards container anchor function
	function updateContainerAnchors()
		CONTAINER_WIDTH = 192;
		CONTAINER_SPACING = 0;
		VISIBLE_CONTAINER_SPACING = 3;

		CONTAINER_OFFSET_Y = 263 -- Change this to trigger when a bag is moved to another column
		CONTAINER_OFFSET_X = 0

		CONTAINER_SCALE = 0.75;

		local frame, xOffset, yOffset, screenHeight, freeScreenHeight, leftMostPoint, column;
		local screenWidth = GetScreenWidth();
		local containerScale = 1;
		local leftLimit = 0;
		if ( BankFrame:IsShown() ) then
			leftLimit = BankFrame:GetRight() - 25;
		end
		
		while ( containerScale > CONTAINER_SCALE ) do
			screenHeight = GetScreenHeight() / containerScale;
			-- Adjust the start anchor for bags depending on the multibars
			xOffset = CONTAINER_OFFSET_X / containerScale; 
			yOffset = CONTAINER_OFFSET_Y / containerScale; 
			-- freeScreenHeight determines when to start a new column of bags
			freeScreenHeight = screenHeight - yOffset;
			leftMostPoint = screenWidth - xOffset;
			column = 1;
			local frameHeight;
			for index, frameName in ipairs(ContainerFrame1.bags) do
				frameHeight = getglobal(frameName):GetHeight();
				if ( freeScreenHeight < frameHeight ) then
					-- Start a new column
					column = column + 1;
					leftMostPoint = screenWidth - ( column * CONTAINER_WIDTH * containerScale ) - xOffset;
					freeScreenHeight = screenHeight - yOffset;
				end
				freeScreenHeight = freeScreenHeight - frameHeight - VISIBLE_CONTAINER_SPACING;
			end
			if ( leftMostPoint < leftLimit ) then
				containerScale = containerScale - 0.01;
			else
				break;
			end
		end
		
		if ( containerScale < CONTAINER_SCALE ) then
			containerScale = CONTAINER_SCALE;
		end
		
		screenHeight = GetScreenHeight() / containerScale;
		-- Adjust the start anchor for bags depending on the multibars
		xOffset = CONTAINER_OFFSET_X / containerScale;
		yOffset = CONTAINER_OFFSET_Y / containerScale;
		-- freeScreenHeight determines when to start a new column of bags
		freeScreenHeight = screenHeight - yOffset;
		column = 0;
		for index, frameName in ipairs(ContainerFrame1.bags) do
			frame = getglobal(frameName);
			frame:SetScale(containerScale);
			if ( index == 1 ) then
				-- First bag
				frame:SetPoint("BOTTOMRIGHT", frame:GetParent(), "BOTTOMRIGHT", -xOffset, yOffset );
			elseif ( freeScreenHeight < frame:GetHeight() ) then
				-- Start a new column
				column = column + 1;
				freeScreenHeight = screenHeight - yOffset;
				frame:SetPoint("BOTTOMRIGHT", frame:GetParent(), "BOTTOMRIGHT", -(column * CONTAINER_WIDTH) - xOffset, yOffset );
			else
				-- Anchor to the previous bag
				frame:SetPoint("BOTTOMRIGHT", ContainerFrame1.bags[index - 1], "TOPRIGHT", 0, CONTAINER_SPACING);	
			end
			freeScreenHeight = freeScreenHeight - frame:GetHeight() - VISIBLE_CONTAINER_SPACING;
		end
	end

	StackSplitFrame:SetFrameStrata("DIALOG")
	StackSplitFrame:SetFrameLevel(1250)
	StackSplitLeftButton:SetFrameStrata("DIALOG")
	StackSplitLeftButton:SetFrameLevel(1500)
	StackSplitRightButton:SetFrameStrata("DIALOG")
	StackSplitRightButton:SetFrameLevel(1500)
	StackSplitOkayButton:SetFrameStrata("DIALOG")
	StackSplitOkayButton:SetFrameLevel(1500)
	StackSplitCancelButton:SetFrameStrata("DIALOG")
	StackSplitCancelButton:SetFrameLevel(1500)

	ContainerFrame1:SetFrameStrata("DIALOG")
	ContainerFrame2:SetFrameStrata("DIALOG")
	ContainerFrame3:SetFrameStrata("DIALOG")
	ContainerFrame4:SetFrameStrata("DIALOG")
	ContainerFrame5:SetFrameStrata("DIALOG")

	WIIIUI_SetParent(MainMenuBarBackpackButton, UIParent)
	MainMenuBarBackpackButton:SetFrameStrata("DIALOG")
	MainMenuBarBackpackButton:ClearAllPoints()

	WIIIUI_SetParent(CharacterBag0Slot, UIParent)
	CharacterBag0Slot:SetFrameStrata("DIALOG")
	CharacterBag0Slot:SetFrameLevel(500)
	CharacterBag0Slot:ClearAllPoints()

	WIIIUI_SetParent(CharacterBag1Slot, UIParent)
	CharacterBag1Slot:SetFrameStrata("DIALOG")
	CharacterBag1Slot:ClearAllPoints()

	WIIIUI_SetParent(CharacterBag2Slot, UIParent)
	CharacterBag2Slot:SetFrameStrata("DIALOG")
	CharacterBag2Slot:ClearAllPoints()

	WIIIUI_SetParent(CharacterBag3Slot, UIParent)
	CharacterBag3Slot:SetFrameStrata("DIALOG")
	CharacterBag3Slot:ClearAllPoints()

	WIIIUI_SetParent(KeyRingButton, CharacterBag0Slot)
	KeyRingButton:SetFrameStrata("DIALOG")
	KeyRingButton:ClearAllPoints()

	if(wc3UI_Options.hideBagsAboveChatFrame)then
		MainMenuBarBackpackButton:Hide()
		CharacterBag0Slot:Hide()
		CharacterBag1Slot:Hide()
		CharacterBag2Slot:Hide()
		CharacterBag3Slot:Hide()
		KeyRingButton:Hide()
		--MainMenuBarBackpackButton:SetPoint("TOPRIGHT", bottomRight_Top, "BOTTOMRIGHT", uiScale*-0.2769, 63)
			WIIIUI_SetScript(MainMenuBarBackpackButton, "OnUpdate", function() 
			MainMenuBarBackpackButton:SetPoint("TOPRIGHT", bottomRight_Top, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.2769, 63)
			if(wc3UI_Options.theme == "nightelf")then
				MainMenuBarBackpackButton:SetPoint("TOPRIGHT", bottomRight_Top, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.192592, 63)
			end
			ContainerFrame1:SetPoint("BOTTOMLEFT", MainMenuBarBackpackButton, "BOTTOMRIGHT", 0, 38)
				WIIIUI_SetScript(MainMenuBarBackpackButton, "OnUpdate", nil)

		end)
		--MainMenuBarBackpackButton:SetPoint("BOTTOMLEFT", bottomRight_Top, "BOTTOMLEFT", -39, 0)
		CharacterBag0Slot:SetPoint("BOTTOMLEFT", MainMenuBarBackpackButton, "BOTTOMLEFT", -39, 0)
		CharacterBag1Slot:SetPoint("BOTTOMLEFT", CharacterBag0Slot, "BOTTOMLEFT", -39, 0)
		CharacterBag2Slot:SetPoint("BOTTOMLEFT", CharacterBag1Slot, "BOTTOMLEFT", -39, 0)
		CharacterBag3Slot:SetPoint("BOTTOMLEFT", CharacterBag2Slot, "BOTTOMLEFT", -39, 0)
		KeyRingButton:SetPoint("BOTTOMLEFT", CharacterBag3Slot, "BOTTOMLEFT", -20, -1)
	else

			WIIIUI_SetScript(MainMenuBarBackpackButton, "OnUpdate", function() 
			MainMenuBarBackpackButton:SetPoint("TOPRIGHT", bottomRight_Top, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.2769, 63)
			if(wc3UI_Options.theme == "nightelf")then
				MainMenuBarBackpackButton:SetPoint("TOPRIGHT", bottomRight_Top, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.192592, 63)
			end
				WIIIUI_SetScript(MainMenuBarBackpackButton, "OnUpdate", nil)
		end)
		CharacterBag0Slot:SetPoint("BOTTOMLEFT", MainMenuBarBackpackButton, "BOTTOMLEFT", -39, 0)
		CharacterBag1Slot:SetPoint("BOTTOMLEFT", CharacterBag0Slot, "BOTTOMLEFT", -39, 0)
		CharacterBag2Slot:SetPoint("BOTTOMLEFT", CharacterBag1Slot, "BOTTOMLEFT", -39, 0)
		CharacterBag3Slot:SetPoint("BOTTOMLEFT", CharacterBag2Slot, "BOTTOMLEFT", -39, 0)
		KeyRingButton:SetPoint("BOTTOMLEFT", CharacterBag3Slot, "BOTTOMLEFT", -20, -1)
		ContainerFrame1:SetPoint("BOTTOMLEFT", MainMenuBarBackpackButton, "BOTTOMRIGHT", 0, 38)

		MainMenuBarBackpackButton:SetFrameStrata("LOW")
		CharacterBag0Slot:SetFrameStrata("LOW")
		CharacterBag1Slot:SetFrameStrata("LOW")
		CharacterBag2Slot:SetFrameStrata("LOW")
		CharacterBag3Slot:SetFrameStrata("LOW")
		KeyRingButton:SetFrameStrata("LOW")

		MainMenuBarBackpackButton:Show()
		CharacterBag0Slot:Show()
		CharacterBag1Slot:Show()
		CharacterBag2Slot:Show()
		CharacterBag3Slot:Show()
		KeyRingButton:Show()
	end

	WIIIUI_SetScript(ContainerFrame1Item1, "OnShow", function()
		MainMenuBarBackpackButton:Show()
		CharacterBag0Slot:Show()
		CharacterBag1Slot:Show()
		CharacterBag2Slot:Show()
		CharacterBag3Slot:Show()
		KeyRingButton:Show()
		updateContainerAnchors()
	end)
	WIIIUI_SetScript(ContainerFrame1Item1, "OnHide", function()
		if(wc3UI_Options.hideBagsAboveChatFrame)then
			MainMenuBarBackpackButton:Hide()
			CharacterBag0Slot:Hide()
			CharacterBag1Slot:Hide()
			CharacterBag2Slot:Hide()
			CharacterBag3Slot:Hide()
			KeyRingButton:Hide()
		end

	end)
end

function AlignMicroButtons()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		return
	end

	local moveY, moveX
	local skip
	local talentTime

	microButtons = {	
		'HelpMicroButton',
		'MainMenuMicroButton',
		'WorldMapMicroButton',
		'SocialsMicroButton',
		'QuestLogMicroButton',
		'TalentMicroButton',
		'SpellbookMicroButton',
		'CharacterMicroButton',
	}

	moveY = 0
	if(wc3UI_Options.uiScale < 245)then
		moveX = -3
	elseif(wc3UI_Options.uiScale < 253)then
		moveX = -4
	elseif(wc3UI_Options.uiScale < 260)then
		moveX = -6
	elseif(wc3UI_Options.uiScale < 264)then
		moveX = -8
	else
		moveX = -8
	end

	if(wc3UI_Options.theme == "human")then
		moveX = -8
	elseif(wc3UI_Options.theme == "undead")then
		moveX = -5
		moveY = 7
	elseif(wc3UI_Options.theme == "nightelf")then
		moveX = -12
		moveY = 11
	end

	skip = 0
	for i=0, 7, 1 do
		microButton = _G[microButtons[i+1]]
		
		if(UnitLevel("player") < 10 and microButton:GetName() == "TalentMicroButton" ) then
			talentTime = 0
			WIIIUI_SetScript(TalentMicroButton, "OnUpdate", function()
				
				talentTime = talentTime + arg1
				if(wc3UI_Options.hideMicroButtons)then
					TalentMicroButton:Hide()
				else
					TalentMicroButton:Show()
				end

				if(arg1 > 2)then
					WIIIUI_SetScript(TalentMicroButton, "OnUpdate", nil)
				end
			end)
			
			skip = 1
		end
			
			WIIIUI_SetParent(microButton, UIParent)
		microButton:ClearAllPoints()
		microButton:SetPoint("BOTTOMLEFT", actionSlotGrid_4, "TOPRIGHT", -27*(i - skip) + (moveX), wc3UI_Options.uiScale*-0.3916 + moveY)
		if(wc3UI_Options.hideMicroButtons)then
			microButton:Hide()
			microButton.Show = function() end
		else
			if(microButton:IsVisible() == nil and i == 1)then
				ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO DISPLAY MICROBUTTONS AGAIN")
			end
			microButton:Show()
		end
	end

end

function AlignPetFrames()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		return
	end

	local hasActionBar
	local petActionSlot, petDebuffFrame	
	local extraSpace

	hasActionBar = PetHasActionBar()

	if(hasActionBar == nil)then
		return
	end

	WIIIUI_SetParent(PetFrame, UIParent)
	PetFrame:Show()
	PetFrame:ClearAllPoints()
	PetFrame:SetPoint("BOTTOMLEFT", PortraitCustom, "BOTTOMLEFT", -50, wc3UI_Options.uiScale*0.5625)
	if(wc3UI_Options.theme == "human")then
		PetFrame:SetPoint("BOTTOMLEFT", PortraitCustom, "BOTTOMLEFT", -58, wc3UI_Options.uiScale*0.5625)
	elseif(wc3UI_Options.theme == "undead")then
		PetFrame:SetPoint("BOTTOMLEFT", PortraitCustom, "BOTTOMLEFT", -42, wc3UI_Options.uiScale*0.5625 + wc3UI_Options.uiScale*0.0185185)
	elseif(wc3UI_Options.theme == "nightelf")then
		PetFrame:SetPoint("BOTTOMLEFT", PortraitCustom, "BOTTOMLEFT", -40, wc3UI_Options.uiScale*0.5625)
	end

	for i=0, 9, 1 do
		petActionSlot = _G['PetActionButton'..(i+1)]
		WIIIUI_SetParent(petActionSlot, UIParent)
		petActionSlot:Show()
		petActionSlot:ClearAllPoints()
		petActionSlot:SetPoint("BOTTOMLEFT", PetFrame, "BOTTOMLEFT", (35*i) + 45, -25)
	end

	if(PetFrameHappiness:IsVisible())then
		extraSpace = 20
	else
		extraSpace = -7
	end

	for i=0, 3, 1 do
		petDebuffFrame = _G['PetFrameDebuff'..(i+1)]
		if(petDebuffFrame)then
			WIIIUI_SetParent(petDebuffFrame, PetFrame)
			petDebuffFrame:ClearAllPoints()
			petDebuffFrame:SetPoint("BOTTOMLEFT", PetFrame, "BOTTOMRIGHT", (19*i) + extraSpace, 15)
		end
	end
end

function EnableChatScroll()

	local chatFrame

	for i=1, 20, 1 do
		chatFrame = _G['ChatFrame'..i]
		if(chatFrame ~= nil)then

			chatFrameTab = _G['ChatFrame'..i.."Tab"]
			chatFrameTab:SetFrameStrata("DIALOG")
			chatFrame:SetFrameStrata("DIALOG")

			chatFrame:EnableMouseWheel(1)
			WIIIUI_SetScript(chatFrame, "OnMouseWheel", function()
				if(arg1 == 1)then
					this:ScrollUp()
				else
					this:ScrollDown()
				end
			end)

		else
			break;
		end
	end
end

function AlignShapeshiftButtons()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		return
	end

	local alignX
	local count
	local button
	local buttonBorder, buttonNormal
	local shapeshiftPosOption
	local themeAlignerX, themeAlignerY

	WIIIUI_SetParent(ShapeshiftBarFrame, UIParent)
	ShapeshiftBarFrame:Show()
	ShapeshiftBarFrame:SetFrameStrata("BACKGROUND")

	ShapeshiftBarLeft:Hide()
	ShapeshiftBarMiddle:Hide()
	ShapeshiftBarRight:Hide()

	alignX = 0
	count = 0
	for i=0, 10, 1 do
		button = _G['ShapeshiftButton'..i+1]

		if(i+1 == 1)then
			button:SetPoint("BOTTOMLEFT", ShapeshiftBarFrame, "BOTTOMLEFT", 10, 3)
		else
			button:SetPoint("LEFT", _G['ShapeshiftButton'..i], "RIGHT", 1, 0)
		end

		buttonBorder = _G['ShapeshiftButton'..(i+1) ..'Border']
		buttonNormal = _G['ShapeshiftButton'..(i+1) ..'NormalTexture']
		buttonNormal:SetWidth(51)
		buttonNormal:SetHeight(51)

		if(button == nil or button:IsVisible() == nil)then
			break
		end

		count = count + 1
		alignX = alignX + button:GetWidth()
		
	end
	alignX = (alignX / 2) + 13
	if(count == 1)then
		alignX = -2
	end

	shapeshiftPosOption = wc3UI_Options.shapeshiftAuraPos
	if(shapeshiftPosOption == 1) then
		
		if(Minimap:IsVisible())then
			ShapeshiftBarFrame:SetPoint("BOTTOMLEFT", Minimap, "TOPLEFT", wc3UI_Options.uiScale*-0.057692, wc3UI_Options.uiScale*0.080769)
		else
			ShapeshiftBarFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", wc3UI_Options.uiScale*-0.02592, wc3UI_Options.uiScale*0.65555)
		end

	elseif(shapeshiftPosOption == 2) then

		themeAlignerX = 0
		themeAlignerY = 0
		if(wc3UI_Options.theme == "human")then
			themeAlignerX = wc3UI_Options.uiScale*0.046153846
			themeAlignerY = -wc3UI_Options.uiScale*0.003846153
		elseif(wc3UI_Options.theme == "undead")then
			themeAlignerX = -wc3UI_Options.uiScale*0.0192307 
			themeAlignerY = -wc3UI_Options.uiScale*0.0115384
		elseif(wc3UI_Options.theme == "nightelf")then
			themeAlignerX = -wc3UI_Options.uiScale*0.0192307
		end
		if(CustomPlayerModelPortrait:IsVisible())then
			ShapeshiftBarFrame:SetPoint("BOTTOMLEFT", CustomPlayerModelPortrait, "TOPLEFT", -wc3UI_Options.uiScale*0.05 - themeAlignerX, wc3UI_Options.uiScale*0.16730769 - themeAlignerY)
		else
			ShapeshiftBarFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", wc3UI_Options.uiScale*0.8037 - themeAlignerX, wc3UI_Options.uiScale*0.5377 - themeAlignerY)
		end

	elseif(shapeshiftPosOption == 3) then
		
		local width = _G['ShapeshiftButton'..count]:GetRight() - _G['ShapeshiftButton1']:GetLeft()
		ShapeshiftBarFrame:ClearAllPoints()
		ShapeshiftBarFrame:SetPoint("BOTTOM", WIIIUI_xpHoverFrame, "TOP", -width/2, wc3UI_Options.uiScale*0.1461538)

	elseif(shapeshiftPosOption == 4) then
		
		local shapeshift_size = _G['ShapeshiftButton'..count]:GetRight() - _G['ShapeshiftButton1']:GetLeft()

		ShapeshiftBarFrame:SetWidth(shapeshift_size)
		ShapeshiftBarFrame:ClearAllPoints()
		if(count == 1)then
			ShapeshiftBarFrame:SetPoint("BOTTOM", UIParent, "BOTTOM", -10, wc3UI_Options.uiScale*0.5407)
		else
			-- its -10 because the parent frame (ShapeshiftBarFrame) is 10 pixels to the left of the first shapeshift button
			ShapeshiftBarFrame:SetPoint("BOTTOM", UIParent, "BOTTOM", -10, wc3UI_Options.uiScale*0.5407)
		end

	elseif(shapeshiftPosOption == 5)then
		ShapeshiftBarFrame:Hide()
	end

	-- Ugly fix
	WIIIUI_SetScript(rightFrame, "OnEvent", function()
		if(event == "SPELLS_CHANGED")then
			AlignShapeshiftButtons()
		end
	end)
	rightFrame:RegisterEvent("SPELLS_CHANGED")
	
end

function AlignPlayerIcons()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		HidePlayerFrameIconArtifacts()
		return
	end
	
	WIIIUI_SetParent(PlayerStatusGlow, UIParent)
	PlayerStatusGlow:ClearAllPoints()

	-- Leader icon
	WIIIUI_SetParent(PlayerLeaderIcon, UIParent)
	PlayerLeaderIcon:ClearAllPoints()
	PlayerLeaderIcon:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMLEFT", wc3UI_Options.uiScale*0.0784313, wc3UI_Options.uiScale*0.368627)
	-- Master loot icon
	WIIIUI_SetParent(PlayerMasterIcon, UIParent)
	PlayerMasterIcon:ClearAllPoints()
	PlayerMasterIcon:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMLEFT", wc3UI_Options.uiScale*0.0784313, wc3UI_Options.uiScale*0.3137254)
	-- PVP icon
	PlayerPVPIcon:ClearAllPoints()
	WIIIUI_SetParent(PlayerPVPIcon, UIParent)
	PlayerPVPIcon:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMLEFT", wc3UI_Options.uiScale*-0.2307692, 0)
	PlayerPVPIcon:Show()
	-- Rest icon
	WIIIUI_SetParent(PlayerRestIcon, UIParent)
	PlayerRestIcon:ClearAllPoints()
	PlayerRestIcon:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMLEFT", wc3UI_Options.uiScale*-0.188235, wc3UI_Options.uiScale*0.32941)
	-- Rest Glow
	WIIIUI_SetParent(PlayerRestGlow, UIParent)
	PlayerRestGlow:ClearAllPoints()
	PlayerRestGlow:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMLEFT",  wc3UI_Options.uiScale*-0.188235, wc3UI_Options.uiScale*0.32941)
	if(PlayerRestIcon:IsVisible())then
		PlayerRestGlow:Show()
	else
		PlayerRestGlow:Hide()
	end
	-- In combat icon
	WIIIUI_SetParent(PlayerAttackIcon, UIParent)
	PlayerAttackIcon:ClearAllPoints()
	PlayerAttackIcon:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMLEFT",  wc3UI_Options.uiScale*-0.188235, wc3UI_Options.uiScale*0.32941)
	-- Script events to hide the attack glow, this is a fix.
	dummyGlowFrame = _G['DummyGlowFrame'] or CreateFrame("Frame", "DummyGlowFrame", PlayerStatusGlow, nil)
	WIIIUI_SetScript(dummyGlowFrame, "OnHide", function()
		PlayerAttackGlow:Hide()
		PlayerRestGlow:Hide()
	end)
	-- Attack glow icon
	WIIIUI_SetParent(PlayerAttackGlow, UIParent)
	PlayerAttackGlow:ClearAllPoints()
	PlayerAttackGlow:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMLEFT",  wc3UI_Options.uiScale*-0.188235, wc3UI_Options.uiScale*0.32941)
	PlayerAttackGlow:Hide()

end

function MultiBarAxis()
	if WIIIUI_UseBlizzardEditModeHUD and WIIIUI_UseBlizzardEditModeHUD() then
		return
	end

	local multiButton

	if(wc3UI_Options.MultiBarRightHorizontal)then
		MultiBarRight:ClearAllPoints()
		MultiBarRight:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		for i=1, 12, 1 do
			multiButton = _G['MultiBarRightButton'..i]
			multiButton:ClearAllPoints()
			multiButton:SetPoint("CENTER", MultiBarRight, "CENTER", 43*(i - 1), 0)
		end
	end

	if(wc3UI_Options.MultiBarLeftHorizontal)then
		MultiBarLeft:ClearAllPoints()
		MultiBarLeft:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		for i=1, 12, 1 do
			multiButton = _G['MultiBarLeftButton'..i]
			multiButton:ClearAllPoints()
			multiButton:SetPoint("CENTER", MultiBarLeft, "CENTER", 43*(i - 1), 0)
		end
	end

end

local function GetBottomRightTopExtraWidth()
	if(not wc3UI_Options or not wc3UI_Options.uiScale)then
		return 0
	end

	if(wc3UI_Options.theme == "human")then
		return wc3UI_Options.uiScale * 0.055555
	elseif(wc3UI_Options.theme == "orc")then
		return wc3UI_Options.uiScale * 0.044444
	elseif(wc3UI_Options.theme == "undead")then
		return wc3UI_Options.uiScale * 0.03
	end

	return 0
end

local function GetBottomRightTopAnchorOffset()
	local extraWidth

	extraWidth = GetBottomRightTopExtraWidth()

	if(wc3UI_Options.theme == "nightelf")then
		return -wc3UI_Options.uiScale*0.9
	elseif(wc3UI_Options.theme == "undead")then
		return (-wc3UI_Options.uiScale*0.75) - extraWidth
	end

	return (wc3UI_Options.uiScale * -0.725833) - extraWidth
end

function AlignRightPart()

	local extraX, extraHeight
	local shiftWidth
	local offset, offset2
	local alignExtraHorizontal, alignExtraHorizontal2
	local offsetExtension1
	local extension2Height
		local fillerStartX, fillerTopY, fillerSpanWidth, fillerWidth, fillerEndInset
		local fillerOverlap, fillerCapOverlap
		local middleFillerWidthOffset, middleFillerWidth, firstFillerWidth
		local defaultRightPartWidth, extraRightPartWidth, forceExtendedFill, useSingleExtendedFiller, useConfiguredSegmentedFiller
	local rightPartStretchBonus, rightPartBackgroundBonus, rightPartVisualWidth, rightPartLidWidth
	local rightPartOffsetX, rightPartOffsetY
	local bottomRightTopExtraWidth

	rightPartOffsetX = 0
	rightPartOffsetY = 0
	bottomRightTopExtraWidth = GetBottomRightTopExtraWidth()
	rightFrame:ClearAllPoints()
	rightFrame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 0)

	if( wc3UI_Options.uiScale <= 250)then
		extraX = wc3UI_Options.uiScale * 0.3388
	else
		extraX = 0
	end

	rightPart_middle:SetWidth(wc3UI_Options.uiScale + (wc3UI_Options.uiScale*0.01851) )
	rightPart_middle:SetHeight(wc3UI_Options.uiScale)
	rightPart_middle:SetPoint("BOTTOMLEFT", actionSlotGrid_4, "BOTTOMRIGHT", wc3UI_Options.uiScale * -0.2479 - 0 + rightPartOffsetX, -1 + rightPartOffsetY)

	rightPart_left:SetWidth(wc3UI_Options.uiScale/2)
	rightPart_left:SetHeight(wc3UI_Options.uiScale)
	rightPart_left:SetPoint("BOTTOMRIGHT", rightPart_middle,"BOTTOMLEFT", (rightPart_left:GetWidth())/2 + (wc3UI_Options.uiScale * 0.1) - 0, 0)
	defaultRightPartWidth = GetDefaultRightPartWidth and GetDefaultRightPartWidth(wc3UI_Options.uiScale) or math.floor((wc3UI_Options.uiScale * 2.2) + 0.5)
	extraRightPartWidth = math.max((wc3UI_Options.rightPartWidth or defaultRightPartWidth) - defaultRightPartWidth, 0)
	forceExtendedFill = extraRightPartWidth > 0
		useSingleExtendedFiller = forceExtendedFill and wc3UI_Options.theme ~= "undead"
		useConfiguredSegmentedFiller = not forceExtendedFill and (wc3UI_Options.theme == "human" or wc3UI_Options.theme == "orc")
	rightPartStretchBonus = max(16, math.floor((wc3UI_Options.uiScale * 0.075) + 0.5))
	rightPartBackgroundBonus = max(8, math.floor((wc3UI_Options.uiScale * 0.03) + 0.5))
	rightPartVisualWidth = (wc3UI_Options.rightPartWidth or defaultRightPartWidth) + rightPartStretchBonus + rightPartBackgroundBonus
	rightPartLidWidth = wc3UI_Options.uiScale + math.min(extraRightPartWidth * 0.22, wc3UI_Options.uiScale * 0.12) + math.min(rightPartBackgroundBonus * 1.25, wc3UI_Options.uiScale * 0.04)
	
	if(wc3UI_Options.theme == "human")then
		rightPart_middle:SetPoint("BOTTOMLEFT", actionSlotGrid_4, "BOTTOMRIGHT", wc3UI_Options.uiScale * -0.2479 - 2 + rightPartOffsetX, -1 + rightPartOffsetY)
		rightPart_left:SetPoint("BOTTOMRIGHT", rightPart_middle,"BOTTOMLEFT", (rightPart_left:GetWidth())/2 + (wc3UI_Options.uiScale * 0.1) - 2, 0)
	elseif(wc3UI_Options.theme == "orc")then
		rightPart_middle:SetPoint("BOTTOMLEFT", actionSlotGrid_4, "BOTTOMRIGHT", wc3UI_Options.uiScale * -0.2479 - 1 + rightPartOffsetX, -1 + rightPartOffsetY)
		rightPart_left:SetPoint("BOTTOMRIGHT", rightPart_middle,"BOTTOMLEFT", (rightPart_left:GetWidth())/2 + (wc3UI_Options.uiScale * 0.1) - 1, 0)

	elseif(wc3UI_Options.theme == "undead")then
		rightPart_middle:SetPoint("BOTTOMLEFT", actionSlotGrid_4, "BOTTOMRIGHT", wc3UI_Options.uiScale * -0.2479 - 1 + rightPartOffsetX, -1 + rightPartOffsetY)
		rightPart_left:SetPoint("BOTTOMRIGHT", rightPart_middle,"BOTTOMLEFT", (rightPart_left:GetWidth())/2 + (wc3UI_Options.uiScale * 0.1) - 0, 0)
	end
	-- Increase the size of the lower right area (chat area)
	bottomRight_Top = _G['Wc3_UI_bottom_right_top']
		bottomRight_Top:SetWidth(wc3UI_Options.uiScale + bottomRightTopExtraWidth)
	bottomRight_Top:SetHeight(wc3UI_Options.uiScale/4)

	extraHeight = 0
	if(wc3UI_Options.theme == "human")then
		extraHeight = wc3UI_Options.uiScale * 0.022222
	elseif(wc3UI_Options.theme == "undead")then
		extraHeight = wc3UI_Options.uiScale * 0.022222
	end

	bottomRight_Middle = _G['Wc3_UI_bottom_right_middle']
	bottomRight_Middle:SetWidth(wc3UI_Options.uiScale/16)
	bottomRight_Middle:SetHeight( (wc3UI_Options.uiScale - (wc3UI_Options.uiScale*0.5)) + wc3UI_Options.moveChatAreaUp + extraHeight + (wc3UI_Options.uiScale*0.0208333)) 
	bottomRight_Middle:SetTexCoord(0, 1, 0, 1)

	if(wc3UI_Options.theme == "human")then
		bottomRight_Middle:SetHeight( (wc3UI_Options.uiScale - (wc3UI_Options.uiScale*0.5)) + wc3UI_Options.moveChatAreaUp + extraHeight) 
	end
	
	bottomRight_Bottom = _G['Wc3_UI_bottom_right_bottom']
	bottomRight_Bottom:SetWidth(wc3UI_Options.uiScale)
	bottomRight_Bottom:SetHeight(wc3UI_Options.uiScale/8)

	shiftWidth = 0
	if(wc3UI_Options.theme == "undead")then
		shiftWidth = wc3UI_Options.uiScale * 0.0185185
	end

	Wc3_UI_right_lid:SetWidth(rightPartLidWidth)
	Wc3_UI_right_lid:SetHeight(wc3UI_Options.uiScale)
	Wc3_UI_right_lid:SetPoint("BOTTOMLEFT", rightPart_middle, "BOTTOMLEFT", wc3UI_Options.uiScale*0.2833333333 - shiftWidth, wc3UI_Options.uiScale * -0.3166 + wc3UI_Options.moveChatAreaUp)
	Wc3_UI_right_lid:SetTexCoord(0,1,0,1)

	WIIIUI_rightpartBackground:SetWidth(rightPartVisualWidth)
	WIIIUI_rightpartBackground:SetHeight(wc3UI_Options.uiScale * 0.5578 + wc3UI_Options.moveChatAreaUp)
	WIIIUI_rightpartBackground:ClearAllPoints()
	WIIIUI_rightpartBackground:SetPoint("BOTTOMLEFT", rightPart_left,"BOTTOMRIGHT", 3, 0)
	rightFrame:SetWidth((rightPart_left:GetWidth() or 0) + (rightPart_middle:GetWidth() or 0) + (WIIIUI_rightpartBackground:GetWidth() or 0) + 16)
	rightFrame:SetHeight(max((rightPart_middle:GetHeight() or 0), (WIIIUI_rightpartBackground:GetHeight() or 0) + (bottomRight_Top:GetHeight() or 0) + 16))

	bottomRight_Top:ClearAllPoints()
		bottomRight_Top:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground, "TOPRIGHT", GetBottomRightTopAnchorOffset(), -wc3UI_Options.uiScale*0.03846153)
	bottomRight_Middle:ClearAllPoints()
	bottomRight_Middle:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground, "BOTTOMRIGHT", wc3UI_Options.uiScale * -0.0625, 0)
	bottomRight_Bottom:ClearAllPoints()
	bottomRight_Bottom:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground, "BOTTOMRIGHT", wc3UI_Options.uiScale * -0.725833, 0)

	if(wc3UI_Options.uiScale >= 250 and wc3UI_Options.uiScale <= 259)then
		alignExtraHorizontal = -3
	elseif(wc3UI_Options.uiScale > 259)then
		alignExtraHorizontal = -6
	else
		alignExtraHorizontal = 0
	end

	fillerStartX = wc3UI_Options.uiScale * 0.03
	fillerTopY = -wc3UI_Options.uiScale * 0.0375
	fillerEndInset = wc3UI_Options.uiScale * 0.01
	fillerEndInset = math.max(0, fillerEndInset - math.floor((rightPartStretchBonus + rightPartBackgroundBonus) * 1.0))
		fillerOverlap = 0
		fillerCapOverlap = 0
		-- Visible-art ratio: orc/human filler textures have transparent right padding (162 of 256px)
		local fillerTexRight = 1
		if(wc3UI_Options.theme == "human" or wc3UI_Options.theme == "orc")then
			fillerTexRight = 0.625
		end
		if(useConfiguredSegmentedFiller)then
			fillerOverlap = max(10, math.floor((wc3UI_Options.uiScale * 0.04) + 0.5))
		end
	if(forceExtendedFill)then
		fillerEndInset = math.max(0, fillerEndInset - (extraRightPartWidth * 0.5))
			if(wc3UI_Options.theme == "undead")then
				fillerOverlap = max(2, math.floor((wc3UI_Options.uiScale * 0.0125) + 0.5))
				fillerCapOverlap = max(4, math.floor((wc3UI_Options.uiScale * 0.02) + 0.5))
			elseif(wc3UI_Options.theme ~= "nightelf")then
				fillerCapOverlap = max(6, math.floor((wc3UI_Options.uiScale * 0.028) + 0.5))
			end
	end
		fillerSpanWidth = max(rightPartVisualWidth - fillerStartX - fillerEndInset + fillerCapOverlap, 1)
		if(useSingleExtendedFiller)then
			fillerWidth = fillerSpanWidth
		else
			fillerWidth = max((fillerSpanWidth + (fillerOverlap * 2)) / 3, 1)
		end
		middleFillerWidthOffset = tonumber(wc3UI_Options.middleFillerWidthOffset) or 0
		if(NormalizeMiddleFillerWidthOffset)then
			middleFillerWidthOffset = NormalizeMiddleFillerWidthOffset(middleFillerWidthOffset)
		end
		middleFillerWidth = max(fillerWidth + middleFillerWidthOffset, 1)
		firstFillerWidth = fillerWidth
		if(useSingleExtendedFiller)then
			firstFillerWidth = middleFillerWidth
		end

	bottomRightExtensionTop_1 = _G['Wc3_UI_right_right_extendedFillerTop_1']
		bottomRightExtensionTop_1:SetWidth(firstFillerWidth)
	bottomRightExtensionTop_1:SetHeight(wc3UI_Options.uiScale/4)
	bottomRightExtensionTop_1:ClearAllPoints()
	bottomRightExtensionTop_1:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground,"TOPLEFT", fillerStartX, fillerTopY)
	bottomRightExtensionTop_1:SetTexCoord(0, fillerTexRight, 0, 1)
	bottomRightExtensionBottom_1 = _G['Wc3_UI_right_right_extendedFillerBottom_1']
		bottomRightExtensionBottom_1:SetWidth(firstFillerWidth)
	bottomRightExtensionBottom_1:SetHeight(wc3UI_Options.uiScale/16)
	bottomRightExtensionBottom_1:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground,"BOTTOMLEFT", fillerStartX, 0)
		if(forceExtendedFill or useConfiguredSegmentedFiller)then
		bottomRightExtensionTop_1:Show()
	elseif(wc3UI_Options.uiScale >= 269)then
		--bottomRightExtensionTop_1:Hide()
		if(wc3UI_Options.theme == "human")then
			bottomRightExtensionTop_1:Hide()
		elseif(wc3UI_Options.theme == "undead")then
			bottomRightExtensionTop_1:Hide()
		end
	else
		bottomRightExtensionTop_1:Show()
	end

	bottomRightExtensionTop_2 = _G['Wc3_UI_right_right_extendedFillerTop_2']
		bottomRightExtensionTop_2:SetWidth(middleFillerWidth)
	bottomRightExtensionTop_2:SetHeight(wc3UI_Options.uiScale/4)
	bottomRightExtensionTop_2:ClearAllPoints()
			bottomRightExtensionTop_2:SetPoint("BOTTOMLEFT", bottomRightExtensionTop_1,"BOTTOMLEFT", firstFillerWidth - fillerOverlap, 0)
	bottomRightExtensionTop_2:SetTexCoord(0, fillerTexRight, 0, 1)
	bottomRightExtensionBottom_2 = _G['Wc3_UI_right_right_extendedFillerBottom_2']
		bottomRightExtensionBottom_2:SetWidth(middleFillerWidth)
	bottomRightExtensionBottom_2:SetHeight(wc3UI_Options.uiScale/16)
			bottomRightExtensionBottom_2:SetPoint("BOTTOMLEFT", bottomRightExtensionBottom_1,"BOTTOMLEFT", firstFillerWidth - fillerOverlap, 0)
	if(useSingleExtendedFiller)then
		bottomRightExtensionTop_2:Hide()
		bottomRightExtensionBottom_2:Hide()
		elseif(forceExtendedFill or useConfiguredSegmentedFiller)then
		bottomRightExtensionTop_2:Show()
		bottomRightExtensionBottom_2:Show()
	elseif(wc3UI_Options.uiScale >= 258)then
		bottomRightExtensionTop_2:Hide()
		bottomRightExtensionBottom_2:Hide()
	else
		bottomRightExtensionTop_2:Show()
		bottomRightExtensionBottom_2:Show()
	end

	bottomRightExtensionTop_3 = _G['Wc3_UI_right_right_extendedFillerTop_3']
	bottomRightExtensionTop_3:SetWidth(fillerWidth)
	bottomRightExtensionTop_3:SetHeight(wc3UI_Options.uiScale/4)
	bottomRightExtensionTop_3:ClearAllPoints()
			bottomRightExtensionTop_3:SetPoint("BOTTOMLEFT", bottomRightExtensionTop_2,"BOTTOMLEFT", middleFillerWidth - fillerOverlap, 0)
	bottomRightExtensionTop_3:SetTexCoord(0, fillerTexRight, 0, 1)
	bottomRightExtensionBottom_3 = _G['Wc3_UI_right_right_extendedFillerBottom_3']
	bottomRightExtensionBottom_3:SetWidth(fillerWidth)
	bottomRightExtensionBottom_3:SetHeight(wc3UI_Options.uiScale/16)
			bottomRightExtensionBottom_3:SetPoint("BOTTOMLEFT", bottomRightExtensionBottom_2,"BOTTOMLEFT", middleFillerWidth - fillerOverlap, 0)
	bottomRightExtensionTop_3:Hide()
	bottomRightExtensionBottom_3:Hide()
	if(useSingleExtendedFiller)then
		bottomRightExtensionTop_3:Hide()
		bottomRightExtensionBottom_3:Hide()
		elseif(forceExtendedFill or useConfiguredSegmentedFiller)then
		bottomRightExtensionTop_3:Show()
		bottomRightExtensionBottom_3:Show()
	elseif(wc3UI_Options.uiScale >= 246) then
		
		bottomRightExtensionTop_3:Hide()
		bottomRightExtensionBottom_3:Hide()
		
	elseif(wc3UI_Options.uiScale <= 245)then
		bottomRightExtensionTop_3:Show()
		bottomRightExtensionBottom_3:Show()
	end

	-- Undead aligner for bottom right
	if(wc3UI_Options.theme == "undead")then

		offset = 15
		offset2 = 0

		shiftExtra = 270 - wc3UI_Options.uiScale

		if(forceExtendedFill)then
			bottomRightExtensionTop_1:Show()
			bottomRightExtensionTop_2:Show()
			bottomRightExtensionTop_3:Show()
		else
			bottomRightExtensionTop_1:Hide()
			bottomRightExtensionTop_2:Hide()
			bottomRightExtensionTop_3:Hide()
		end

		alignExtraHorizontal = 0
		alignExtraHorizontal2 = 0

		offsetExtension1 = wc3UI_Options.uiScale * 0.083333333

		extension3:SetWidth(wc3UI_Options.uiScale - 0)
		extension3:SetHeight(wc3UI_Options.uiScale/8)
		extension3:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.088888888 + 2, 2)

		if(wc3UI_Options.uiScale == 270)then
			offset = 0
		elseif(wc3UI_Options.uiScale == 269)then
			offset = 17
		elseif(wc3UI_Options.uiScale == 268)then
			offset = 23
		elseif(wc3UI_Options.uiScale == 267)then
			offset = 27
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2
		elseif(wc3UI_Options.uiScale == 266)then
			offset = 33
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2
		elseif(wc3UI_Options.uiScale == 265)then
			offset = 40
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2
		elseif(wc3UI_Options.uiScale == 264)then
			offset = 45
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2
		elseif(wc3UI_Options.uiScale == 263)then
			offset = 51
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2
		elseif(wc3UI_Options.uiScale == 262)then
			offset = 59
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2
		elseif(wc3UI_Options.uiScale == 261)then
			offset = 68
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2
		elseif(wc3UI_Options.uiScale == 260)then
			offset = 77
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2
		elseif(wc3UI_Options.uiScale >= 257)then
			bottomRightExtensionTop_1:Show()
			
			shiftExtra = 261 - wc3UI_Options.uiScale
			alignExtraHorizontal = 25
			bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 - 0)
		elseif(wc3UI_Options.uiScale <= 256)then
			bottomRightExtensionTop_1:Show()
			
			shiftExtra = 258 - wc3UI_Options.uiScale
			offset = 25
			offset2 = wc3UI_Options.uiScale * 0.014981 - 2

			alignExtraHorizontal = 40
			bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 - (10 - (shiftExtra*2 + 5)))
			if(wc3UI_Options.uiScale == 253)then
				offset = 28
			elseif(wc3UI_Options.uiScale >= 250 and wc3UI_Options.uiScale <= 252)then
				offset = 40
				bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 + 35)
			elseif(wc3UI_Options.uiScale <= 249)then
				offset = 53
				alignExtraHorizontal = 53
				if(wc3UI_Options.uiScale == 249)then
					bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 + 35)
				elseif(wc3UI_Options.uiScale >= 247 and wc3UI_Options.uiScale <= 248)then

					bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 + 45)
				elseif(wc3UI_Options.uiScale == 246)then
					offset = 65
					alignExtraHorizontal = 60
					bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 + 45)
				elseif(wc3UI_Options.uiScale == 245)then
					offset = 65
					alignExtraHorizontal = 61
					bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 + 52)
				else
					bottomRightExtensionTop_2:Show()	
					shiftExtra = 0
					offset = 0
					alignExtraHorizontal = 20
					alignExtraHorizontal2 = 87
					bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 + 0)
						bottomRightExtensionTop_2:SetWidth(max((wc3UI_Options.uiScale/2 + 25) + middleFillerWidthOffset, 1))
					if(wc3UI_Options.uiScale >= 242 and wc3UI_Options.uiScale <= 243)then
							bottomRightExtensionTop_2:SetWidth(max((wc3UI_Options.uiScale/2 + 38) + middleFillerWidthOffset, 1))

					elseif(wc3UI_Options.uiScale <= 241)then
						alignExtraHorizontal = 23
						bottomRightExtensionTop_1:SetWidth(wc3UI_Options.uiScale/2 + 25)
						alignExtraHorizontal2 = 102
							bottomRightExtensionTop_2:SetWidth(max((wc3UI_Options.uiScale/2 + 35) + middleFillerWidthOffset, 1))


					end
				end
			end
		end

		if(forceExtendedFill)then
			bottomRightExtensionTop_1:SetWidth(fillerWidth)
				bottomRightExtensionTop_2:SetWidth(middleFillerWidth)
			bottomRightExtensionTop_3:SetWidth(fillerWidth)
		end

		extension1:SetWidth(wc3UI_Options.uiScale)
		extension1:SetHeight(wc3UI_Options.uiScale * 0.12592)
		extension1:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.15 + offsetExtension1, wc3UI_Options.uiScale*0.45)

		extension2:SetWidth(wc3UI_Options.uiScale + wc3UI_Options.uiScale*0.54166666)
		if(wc3UI_Options.uiScale <= 255)then
			extension2:SetWidth(wc3UI_Options.uiScale + 145)
		end

		extension2Height = 1
		if(wc3UI_Options.uiScale <= 269)then
			extension2Height = 1
		end

		extension2:SetHeight(wc3UI_Options.uiScale * 0.12592 - extension2Height)
		extension2:SetTexCoord(0.09, 1, 0, 1)
		extension2:SetPoint("BOTTOMLEFT", extension1, "BOTTOMRIGHT", -125, 0)


		if(forceExtendedFill)then
			bottomRightExtensionTop_1:ClearAllPoints()
			bottomRightExtensionTop_1:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground,"TOPLEFT", fillerStartX, fillerTopY)
				bottomRightExtensionTop_2:ClearAllPoints()
				bottomRightExtensionTop_2:SetPoint("BOTTOMLEFT", bottomRightExtensionTop_1,"BOTTOMLEFT", fillerWidth - fillerOverlap, 0)
		else
			bottomRightExtensionTop_1:ClearAllPoints()
			bottomRightExtensionTop_1:SetPoint("BOTTOMLEFT", rightPart_middle,"BOTTOMRIGHT", wc3UI_Options.uiScale * -0.09 + alignExtraHorizontal, wc3UI_Options.uiScale * 0.5206 + wc3UI_Options.moveChatAreaUp + 1)
				bottomRightExtensionTop_2:ClearAllPoints()
				bottomRightExtensionTop_2:SetPoint("BOTTOMLEFT", rightPart_middle,"BOTTOMRIGHT", wc3UI_Options.uiScale * -0.09 + alignExtraHorizontal2 + 2, wc3UI_Options.uiScale * 0.5206 + wc3UI_Options.moveChatAreaUp + 1)
		end

		Wc3_UI_right_lid:SetWidth(max(wc3UI_Options.uiScale + offset, rightPartLidWidth))
		Wc3_UI_right_lid:SetPoint("BOTTOMLEFT", rightPart_middle, "BOTTOMLEFT", wc3UI_Options.uiScale*0.2833333333 - shiftWidth - shiftExtra, wc3UI_Options.uiScale * -0.3166 + wc3UI_Options.moveChatAreaUp)

			bottomRight_Top:SetWidth(wc3UI_Options.uiScale + offset2 + bottomRightTopExtraWidth)
				bottomRight_Top:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMRIGHT", wc3UI_Options.uiScale * -0.7259  - offset2 - fillerCapOverlap - bottomRightTopExtraWidth + rightPartOffsetX, (wc3UI_Options.uiScale * 0.5208) + wc3UI_Options.moveChatAreaUp + rightPartOffsetY)
	end

	-- Night elf aligner for bottom right
	if(wc3UI_Options.theme == "nightelf")then

		extension1:ClearAllPoints()
		WIIIUI_SetParent(extension1, "WIIIUI_leftpart")
		extension1:SetWidth(wc3UI_Options.uiScale)
		extension1:SetHeight(wc3UI_Options.uiScale/4)
		extension1:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.096296, wc3UI_Options.uiScale*0.43333)

		extension2:SetWidth(wc3UI_Options.uiScale)
		extension2:SetHeight(wc3UI_Options.uiScale/4)
		extension2:SetPoint("BOTTOMLEFT", portraitFrame, "BOTTOMRIGHT", wc3UI_Options.uiScale*0.685185 - 5, wc3UI_Options.uiScale*0.43333)
		WIIIUI_SetParent(extension2, "WIIIUI_leftpart")
	
		extension3:ClearAllPoints()
		extension3:SetWidth(wc3UI_Options.uiScale/2)
		extension3:SetHeight(wc3UI_Options.uiScale/4)
		extension3:SetPoint("BOTTOMLEFT", extension2, "BOTTOMRIGHT", wc3UI_Options.uiScale*-0.296296, 0)
		WIIIUI_SetParent(extension3, "WIIIUI_leftpart")
		extension3:SetDrawLayer("OVERLAY")

		if(wc3UI_Options.uiScale >= 267)then
			Wc3_UI_right_lid:SetWidth(wc3UI_Options.uiScale*0.7890625)
			if(wc3UI_Options.uiScale == 267)then
				Wc3_UI_right_lid:SetWidth(wc3UI_Options.uiScale*0.7890625 + 3)
			end
			Wc3_UI_right_lid:SetTexCoord(0,0.7890625,0,1)
		end

		bottomRight_Top:SetWidth(wc3UI_Options.uiScale + wc3UI_Options.uiScale*0.088888)
		bottomRight_Top:SetHeight(wc3UI_Options.uiScale/4 + wc3UI_Options.uiScale*0.088888/4)
		bottomRight_Top:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMRIGHT", wc3UI_Options.uiScale * -0.7259 - wc3UI_Options.uiScale*0.17037037 + rightPartOffsetX, (wc3UI_Options.uiScale * 0.5208) + wc3UI_Options.moveChatAreaUp + rightPartOffsetY)
		
		extraHeight = wc3UI_Options.uiScale * 0.022222
		makeSmaller = 0
		if(wc3UI_Options.uiScale > 252 and wc3UI_Options.uiScale <= 260)then
			makeSmaller = 1
		elseif(wc3UI_Options.uiScale > 250 and wc3UI_Options.uiScale <= 252)then
			makeSmaller = 2
		elseif(wc3UI_Options.uiScale == 250)then
			makeSmaller = 3
		elseif(wc3UI_Options.uiScale <= 249	)then
			makeSmaller = 4
		end
		bottomRight_Middle:SetWidth(270/8 + wc3UI_Options.uiScale*0.088888/8 - makeSmaller)
		bottomRight_Middle:SetHeight( (wc3UI_Options.uiScale - (wc3UI_Options.uiScale*0.5)) + wc3UI_Options.moveChatAreaUp + extraHeight + 1) 

		emptySpace = 0.04296875
		cutTexCoord = 0
		top = emptySpace
		if(wc3UI_Options.moveChatAreaUp > 90 and wc3UI_Options.moveChatAreaUp < 100)then
			cutTexCoord = 0.05
		elseif(wc3UI_Options.moveChatAreaUp > 70 and wc3UI_Options.moveChatAreaUp <= 90 )then
			cutTexCoord = 0.1
		elseif(wc3UI_Options.moveChatAreaUp > 40 and wc3UI_Options.moveChatAreaUp <= 70 )then
			cutTexCoord = 0.25
		elseif(wc3UI_Options.moveChatAreaUp > 30 and wc3UI_Options.moveChatAreaUp <= 40 )then
			cutTexCoord = 0.38
		elseif(wc3UI_Options.moveChatAreaUp <= 30 )then
			cutTexCoord = 0.475
		end
		top = top + cutTexCoord
		bottomRight_Middle:SetTexCoord(0, 1, top, 1 )

		bottomRight_Middle:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMRIGHT", -37 + makeSmaller + rightPartOffsetX, rightPartOffsetY)
		
		shiftWidth = 6
		Wc3_UI_right_lid:SetPoint("BOTTOMLEFT", rightPart_middle, "BOTTOMLEFT", wc3UI_Options.uiScale*0.2833333333 - shiftWidth, wc3UI_Options.uiScale * -0.3166 + wc3UI_Options.moveChatAreaUp + 6)

		if(useSingleExtendedFiller)then
			bottomRightExtensionTop_1:Show()
			bottomRightExtensionBottom_1:Show()
			bottomRightExtensionTop_2:Hide()
			bottomRightExtensionBottom_2:Hide()
			bottomRightExtensionTop_3:Hide()
			bottomRightExtensionBottom_3:Hide()
		else
			bottomRightExtensionTop_1:Hide()
			bottomRightExtensionTop_2:Hide()
			bottomRightExtensionTop_3:Hide()

			if(wc3UI_Options.uiScale <= 260)then
				bottomRightExtensionTop_1:Show()

				if(wc3UI_Options.uiScale >= 250)then
					alignExtraHorizontal = 50
				elseif(wc3UI_Options.uiScale >= 247 and wc3UI_Options.uiScale <= 249)then
					alignExtraHorizontal = 60
				else
					alignExtraHorizontal = 35
					alignExtraHorizontal2 = 5
					bottomRightExtensionTop_2:Show()
					bottomRightExtensionTop_2:ClearAllPoints()
					bottomRightExtensionTop_2:SetPoint("BOTTOMLEFT", bottomRightExtensionBottom_1,"BOTTOMLEFT", wc3UI_Options.uiScale * 0.2291 + alignExtraHorizontal2, wc3UI_Options.uiScale * 0.5206 + wc3UI_Options.moveChatAreaUp)
					bottomRightExtensionTop_2:SetTexCoord(1,0,0,1)
				end
				bottomRightExtensionTop_1:ClearAllPoints()
				bottomRightExtensionTop_1:SetPoint("BOTTOMLEFT", rightPart_middle,"BOTTOMRIGHT", wc3UI_Options.uiScale * -0.09 + alignExtraHorizontal, wc3UI_Options.uiScale * 0.5206 + wc3UI_Options.moveChatAreaUp)
			end
		end
	end

	if(not rightFrame.WIIIUI_undeadSeamCover)then
		rightFrame.WIIIUI_undeadSeamCover = rightFrame:CreateTexture(nil, "OVERLAY")
		rightFrame.WIIIUI_undeadSeamCover:SetDrawLayer("OVERLAY", 2)
	end

	if(wc3UI_Options.theme == "undead")then
		local undeadSeamCover
		local seamCoverWidth, seamCoverOverlap

		undeadSeamCover = rightFrame.WIIIUI_undeadSeamCover
			seamCoverWidth = max(26, math.floor((wc3UI_Options.uiScale * 0.34) + 0.5))
			seamCoverOverlap = max(10, math.floor((wc3UI_Options.uiScale * 0.045) + 0.5))

		undeadSeamCover:ClearAllPoints()
		undeadSeamCover:SetTexture("Interface\\Addons\\WIIIUI\\art\\undead\\bottom right\\BottomRightFillerTop")
		undeadSeamCover:SetWidth(seamCoverWidth)
		undeadSeamCover:SetHeight(wc3UI_Options.uiScale/4)
		undeadSeamCover:SetTexCoord(0.12, 0.88, 0, 1)
		undeadSeamCover:SetPoint("BOTTOMRIGHT", bottomRight_Top, "BOTTOMLEFT", seamCoverOverlap, 0)
		undeadSeamCover:Show()
	else
		rightFrame.WIIIUI_undeadSeamCover:Hide()
	end

end

local function AlignCogwheel()
	local cogwheel, cogwheelHover
	local edgeInsetX, edgeInsetY

	cogwheel = _G['WIIIUI_cogwheel']
	cogwheelHover = _G['WIIIUI_cogwheel_hover']
	edgeInsetX = -6
	edgeInsetY = 12

	if(cogwheel)then
		cogwheel:ClearAllPoints()
		cogwheel:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", edgeInsetX, edgeInsetY)
	end

	if(cogwheelHover)then
		cogwheelHover:ClearAllPoints()
		cogwheelHover:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", edgeInsetX, edgeInsetY)
	end
end

-- Re-align things on edit
function AlignUI()

	local elapsedTime

	elapsedTime = 0
	WIIIUI_SetScript(dummyFrame, 'OnUpdate', function(self)
		elapsedTime = elapsedTime + arg1
		if(elapsedTime > 0) then
			
			-- Frame pos and size
			AlignBuffFrame()		-- Buff position
			
			AlignMinimap()			-- Bottom left UI, Minimap Â½portrait
			AlignPortrait()			-- Bottom left UI, Â½portrait info area
			AlignZoneText()

			AlignMiddleExtension()	-- Middle UI, extension of grid area
			AlignActionBarUIGrid()	-- Middle UI, Grid area
			
			AlignRightPart()		-- Right UI, The right part of the UI

			leftFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", minimapFrame:GetWidth()/2 - 1, 0) -- UI is aligned based off this (mostly).
			WIIIUI_SetParent(leftFrame, UIParent)
			AlignInventorySlots()	-- Align main inventory frame

			AlignHealthMana() 		-- Delay this to later stages, either the proper way or through an update nil?
			AlignPetFrames()		-- Middle Top UI, aligns pet frame
			AlignBags()
			AlignChatFrames()		-- We change where the input field is and increases the framestrata so it is displayed over our UI
			AlignActionBars()		-- Align the actionbar grid
			AlignMicroButtons()		-- Micro buttons aligner

			xpProgBarMax = wc3UI_Options.uiScale*0.6814
			AlignXPBar()			-- Middle UI, XP bar
			for i=1, 3, 1 do
				AlignWeaponFrame(i)	-- Middle UI, Weapon icons
			end
			AlignArmorFrame()		-- Middle UI, Armor icon
			CheckIfInForm() 		-- Applies form icons on load

			InventorySlots()		-- Position our 2x3 inventory slots and edits the frames
			ModifyPlayerPortrait()	-- Changes size and so we get the face camera
			PutHearthstoneInActionBar() -- Puts the hearthstone into the top actionbar besides the minimap if it is empty
			AlignPlayerIcons()			-- Align the rested, combaet etc icons.

			AlignShapeshiftButtons()
			SwitchMainActionBarEvent()
			ChangeCastbarAlignment()	-- Align position of the cast bar, we have to nest the AlignCastBar() for some reason, otherwise the change does not get applied
			AlignActionBars()
			CombatTextPortrait()

			if(wc3UI_Options.ultraWide or wc3UI_Options.centerSlim or wc3UI_Options.centerSlimNoInv)then
					ResetUltraWideAlignmentState()
				if(wc3UI_Options.theme == "nightelf" and WIIIUI_leftpart.night_elf_tree)then
					WIIIUI_leftpart.night_elf_tree:SetWidth(wc3UI_Options.uiScale*0.9846153)
					WIIIUI_leftpart.night_elf_tree:SetHeight(wc3UI_Options.uiScale*1.03461538)
				end
				AlignUltraWide()
			end
				AlignCogwheel()
		
			WIIIUI_SetScript(dummyFrame, "OnUpdate", nil)
		end
	end)	


end


function ResetUltraWideAlignmentState()
	if(not rightPart_middle)then
		return
	end

	rightPart_middle.centerSlimDone = nil
	rightPart_middle.centerSlimNoInvDone = nil
end


function RefreshUltraWideLayout()
	ResetUltraWideAlignmentState()
	AlignMiddleExtension()
	AlignActionBarUIGrid()
	AlignRightPart()
	AlignInventorySlots()
	AlignUltraWide()
	AlignCogwheel()
end


function IsUltraWideAspectRatio()
	local screenWidth = GetScreenWidth and GetScreenWidth() or nil
	local screenHeight = GetScreenHeight and GetScreenHeight() or nil

	if(not screenWidth or not screenHeight or screenWidth <= 0 or screenHeight <= 0)then
		return false
	end

	return (screenWidth / screenHeight) >= 2
end


function AlignUltraWide()

	if(rightPart_middle.centerSlimDone or rightPart_middle.centerSlimNoInvDone)then
		return
	end

	if(wc3UI_Options.ultraWide and not wc3UI_Options.centerSlim and not wc3UI_Options.centerSlimNoInv and not IsUltraWideAspectRatio())then
		return
	end

	if(wc3UI_Options.centerSlim)then
		WIIIUI_rightpartBackground:Hide()
		Wc3_UI_right_lid:Hide()
		Wc3_UI_bottom_right_top:Hide()
		Wc3_UI_bottom_right_middle:Hide()
		Wc3_UI_bottom_right_bottom:Hide()
		Wc3_UI_right_right_extendedFillerTop_1:Hide()
		Wc3_UI_right_right_extendedFillerTop_2:Hide()
		Wc3_UI_right_right_extendedFillerTop_3:Hide()
		Wc3_UI_right_right_extendedFillerBottom_1:Hide()
		Wc3_UI_right_right_extendedFillerBottom_2:Hide()
		Wc3_UI_right_right_extendedFillerBottom_3:Hide()
		if(rightFrame.WIIIUI_undeadSeamCover)then
			rightFrame.WIIIUI_undeadSeamCover:Hide()
		end

	elseif(wc3UI_Options.centerSlimNoInv)then

		WIIIUI_rightpart:Hide()
		if(wc3UI_Options.theme == "nightelf")then
			WIIIUI_leftpart.night_elf_tree = WIIIUI_leftpart:CreateTexture()
			WIIIUI_leftpart.night_elf_tree:SetWidth(wc3UI_Options.uiScale*0.9846153)
			WIIIUI_leftpart.night_elf_tree:SetHeight(wc3UI_Options.uiScale*1.03461538)
			WIIIUI_leftpart.night_elf_tree:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..wc3UI_Options.theme.."\\inventory\\inventory")
			WIIIUI_leftpart.night_elf_tree:SetPoint("BOTTOMLEFT", Wc3_UI_right_left, "BOTTOMLEFT", wc3UI_Options.uiScale*0.1615384, -wc3UI_Options.uiScale*0.02692307)
			WIIIUI_leftpart.night_elf_tree:SetDrawLayer("BACKGROUND")
		end

	end

	local UIParent_left = UIParent:GetLeft()
	local UIParent_right = UIParent:GetRight()
	local right_point = nil

	-- We check by frame so it can work with customized UI tool
	if(Wc3_UI_bottom_right_middle:IsVisible())then

		Wc3_UI_bottom_right_top:ClearAllPoints()
			Wc3_UI_bottom_right_top:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground, "TOPRIGHT", GetBottomRightTopAnchorOffset(), -wc3UI_Options.uiScale*0.03846153)
		
		Wc3_UI_bottom_right_bottom:ClearAllPoints()
		Wc3_UI_bottom_right_bottom:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground, "BOTTOMRIGHT", wc3UI_Options.uiScale* -0.725833, 0)
	
		Wc3_UI_bottom_right_middle:ClearAllPoints()
		if(wc3UI_Options.theme == "nightelf")then
			Wc3_UI_bottom_right_middle:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground, "BOTTOMRIGHT", -37, 0)
		else
			Wc3_UI_bottom_right_middle:SetPoint("BOTTOMLEFT", WIIIUI_rightpartBackground, "BOTTOMRIGHT", wc3UI_Options.uiScale* -0.0625, 0)
		end

		right_point = WIIIUI_rightpartBackground:GetRight()
	
	-- If Inventory part is hidden
	elseif(WIIIUI_rightpart:IsVisible() == nil)then
		
		--Wc3_UI_right_left
		local bg_right_point = Wc3_UI_extensionBackground:GetRight()
		local ui_right = Wc3_UI_right_left:GetRight()

		if(bg_right_point > ui_right)then 
			Wc3_UI_extensionBackground:SetWidth(Wc3_UI_extensionBackground:GetWidth() - (bg_right_point - ui_right))
		end

		right_point = Wc3_UI_right_left:GetRight()
		rightPart_middle.centerSlimNoInvDone = true

		if(wc3UI_Options.theme == "nightelf")then
			right_point = right_point + 18
		end

	-- If Chat part is hidden and not inventory
	elseif(WIIIUI_rightpartBackground:IsVisible() == nil)then

		local pixel = (1/512)
		local remove_width = 0
		
		if(wc3UI_Options.theme == "human")then
			remove_width = (512-209)

		elseif(wc3UI_Options.theme == "orc")then
			remove_width = 512-210

		elseif(wc3UI_Options.theme == "undead")then
			remove_width = 512-221

		elseif(wc3UI_Options.theme == "nightelf")then
			remove_width = 512-254

		else
			remove_width = 302
		end
		
		local base_1 = wc3UI_Options.uiScale*0.0038461
		local base_2 = wc3UI_Options.uiScale*0.00769230
		local base_5 = wc3UI_Options.uiScale*0.0192307
		local base_6 = wc3UI_Options.uiScale*0.023076923
		local base_7 = wc3UI_Options.uiScale*0.0269230
		local nightelf_5 = wc3UI_Options.uiScale*0.0192307
		local undead_7 = wc3UI_Options.uiScale*0.026923

		rightPart_middle:SetTexCoord(0, (1 - pixel*remove_width), 0, 1)
		rightPart_middle:SetWidth((512 - remove_width)/2) -- + 

		if(wc3UI_Options.theme == "nightelf" or wc3UI_Options.theme == "undead")then
			rightPart_middle:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..wc3UI_Options.theme.."\\inventory\\slim")
		end

		local column = 0
		local row = 0
		for inventoryNumber = 1, 6, 1 do

			local inventoryActionSlot = _G['ActionButton_CustomInventory_'..inventoryNumber]
			local inv_width = rightPart_middle:GetWidth()
			local offset_slot = inv_width*0.3714285714
			local slot_size = inv_width*0.28571428 + (
				(wc3UI_Options.theme == "undead" and wc3UI_Options.uiScale >= 245 and wc3UI_Options.uiScale <= 250 and -wc3UI_Options.uiScale*(0.3/110))
				or (wc3UI_Options.theme == "undead" and wc3UI_Options.uiScale < 245 and -wc3UI_Options.uiScale*(0.5/110))
				or (wc3UI_Options.theme == "nightelf" and wc3UI_Options.uiScale < 243 and -wc3UI_Options.uiScale*(4/127))
				or (wc3UI_Options.theme == "nightelf" and wc3UI_Options.uiScale < 250 and -wc3UI_Options.uiScale*(3.5/127))
				or (wc3UI_Options.theme == "nightelf" and -wc3UI_Options.uiScale*(3/127))
				or 0
			)
			local extra_offset_y = (
				( wc3UI_Options.theme == "human" and (wc3UI_Options.uiScale*(1/260)) ) 
				or (wc3UI_Options.theme == "undead" and wc3UI_Options.uiScale*(1/250) )
				or 0
			)
			local extra_offset_x = (
				( wc3UI_Options.theme == "undead" and -wc3UI_Options.uiScale*(3/260) )
				or ( wc3UI_Options.theme == "nightelf" and -wc3UI_Options.uiScale*(8/260) )
				or 0 
			)
			local extra_offset_nightelf_x = (
				( wc3UI_Options.theme == "nightelf" and wc3UI_Options.uiScale < 250 and wc3UI_Options.uiScale*(2/260) )
				or wc3UI_Options.theme == "nightelf" and wc3UI_Options.uiScale*(1/260)
				or 0
			)

			inventoryActionSlot:SetWidth(slot_size)
			inventoryActionSlot:SetHeight(slot_size)
			inventoryActionSlot:ClearAllPoints()
			inventoryActionSlot:SetPoint(
				"BOTTOMLEFT", 
				WIIIUI_inventorySlots, 
				"CENTER", 
				--column* (wc3UI_Options.uiScale*0.156)- (1-column) + (wc3UI_Options.theme == "undead" and 1/inventoryActionSlot:GetWidth() or 0),  
				(column* (offset_slot)) - (1-column) + (extra_offset_x * column) + extra_offset_nightelf_x - (column == 1 and wc3UI_Options.theme == "nightelf" and wc3UI_Options.uiScale < 250 and wc3UI_Options.uiScale*(1/260) or 0),
				row*(wc3UI_Options.uiScale*0.148076) - extra_offset_y - (row == 2 and wc3UI_Options.theme == "undead" and -wc3UI_Options.uiScale*(1/250) or 0 )
			)

			if( math.mod(inventoryNumber, 2) == 1 )then
			
				column = 0
				if(inventoryNumber == 1)then
					column = 1
				end
			else
				column = 1
				row = row + 1
			end
		end

		local bg_right_point = Wc3_UI_extensionBackground:GetRight()
		local ui_left = rightPart_middle:GetLeft()

		Wc3_UI_extensionBackground:SetWidth(Wc3_UI_extensionBackground:GetWidth() - (bg_right_point - ui_left))
		
		right_point = rightPart_middle:GetRight()
		rightPart_middle.centerSlimDone = true
	end

	local left_point = nil
	local layout_width
	local target_left
	local target_frame = leftFrame or minimapFrame

	if(leftFrame and leftFrame.GetLeft)then
		left_point = leftFrame:GetLeft()
	elseif(minimapFrame and minimapFrame.GetLeft)then
		left_point = minimapFrame:GetLeft()
	end

	if(not UIParent_left or not UIParent_right or not target_frame or not left_point or not right_point or right_point <= left_point)then
		return
	end

	layout_width = right_point - left_point
	target_left = UIParent_left + ((UIParent_right - UIParent_left) - layout_width)/2

	target_frame:ClearAllPoints()
	target_frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", target_left - UIParent_left, 0)

end

-- WIIIUI_rightpartBackground

