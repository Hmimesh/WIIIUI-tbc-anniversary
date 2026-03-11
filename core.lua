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


function ApplyOnDragFunction()

	MiniMapBattlefieldFrame:RegisterForDrag("LeftButton")
	WIIIUI_SetMovable(MiniMapBattlefieldFrame, true)
	WIIIUI_SetScript(MiniMapBattlefieldFrame, "OnDragStart", function()
		MiniMapBattlefieldFrame:StartMoving()
	end)

	WIIIUI_SetScript(MiniMapBattlefieldFrame, "OnDragStop", function()
		MiniMapBattlefieldFrame:StopMovingOrSizing()
		MiniMapBattlefieldFrame:SetUserPlaced();
		__, __, __, wc3UI_Options.MiniMapBattlefieldFrameX, wc3UI_Options.MiniMapBattlefieldFrameY = MiniMapBattlefieldFrame:GetPoint()
	end)
end

function PlaceMiniMapBattleFrame()

	if(wc3UI_Options.MiniMapBattlefieldFrameX ~= nil)then
		local x, y = wc3UI_Options.MiniMapBattlefieldFrameX, wc3UI_Options.MiniMapBattlefieldFrameY
		MiniMapBattlefieldFrame:SetPoint("BOTTOMLEFT", nil, "TOPLEFT", x, y - 33)	
	end
	MiniMapBattlefieldFrame:SetFrameStrata("HIGH")

end

function PutHearthstoneInActionBar()

	local actionBarID = 115

	if(HasAction(actionBarID) == nil)then

		local hearthstoneFound
		local numberOfSlots
		local itemLink, itemString, itemName
		
		hearthstoneFound = false

		for bag = 0, 4, 1 do
			numberOfSlots = GetContainerNumSlots(bag)
			
			for inventorySlot = 1, numberOfSlots, 1 do 
				itemLink = GetContainerItemLink(bag,inventorySlot)
				if(itemLink ~= nil) then
					itemString, stringEnd = string.find(itemLink, "item[%-?%d:]+")
					itemLink = string.sub(itemLink, itemString, stringEnd)
					itemName = GetItemInfo(itemLink)
					if(itemName == "Hearthstone")then
						hearthstoneFound = true
						PickupContainerItem(bag, inventorySlot)
						PlaceAction(actionBarID)
						break
					end
				end
			end
			if(hearthstoneFound)then
				break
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

	customActionButton:ClearAllPoints()
	customActionButton:SetWidth(wc3UI_Options.uiScale*0.08518 - resizeIcon)
	customActionButton:SetHeight(wc3UI_Options.uiScale*0.08518 - resizeIcon)
	customActionButton:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", anchorX, anchorY)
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
	local powerBar = _G['PlayerFrameManaBar']
	if(not powerBar or not powerBar.SetStatusBarColor)then
		return
	end

	local powerType = UnitPowerType("player");

	if(powerType == 0)then		-- Mana
		powerBar:SetStatusBarColor(0, 0, 1, 1)	
	elseif(powerType == 1)then	-- Rage
		powerBar:SetStatusBarColor(1, 0, 0, 1)
	elseif(powerType == 3)then	-- Energy
		powerBar:SetStatusBarColor(1, 1, 0, 1)
	end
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

	local healthPercent
	local r, g, b

	if( not _G['WIIIUI_hpBarDamageGradiant'] ) then
		hpBarGradiant = CreateFrame("Frame", "WIIIUI_hpBarDamageGradiant", UIParent, nil)
	end
	
	hpBarGradiant:RegisterEvent("UNIT_HEALTH");
	hpBarGradiant:RegisterEvent("UNIT_MAXHEALTH");
	WIIIUI_SetScript(hpBarGradiant, "OnEvent", function()
		local healthBar = _G['PlayerFrameHealthBar']

		if(arg1 == "player" and healthBar and healthBar.SetStatusBarColor) then
			healthPercent = UnitHealth("player") / UnitHealthMax("player");	
			if(healthPercent < 0.5)then
				r = 1
				g = 2*healthPercent
				b = 0
			else
				r = 2*(1 - healthPercent)
				g = 1
				b = 0
			end
				healthBar:SetStatusBarColor(r, g, b, 1)
		end

	end)
end

local function SetMainActionBarState(showMainActionBar)
	for i = 1, 12 do
		local mainButton = _G['ActionButton'..i]
		if mainButton then
			if showMainActionBar then
				mainButton:Show()
			else
				mainButton:Hide()
			end
			mainButton:SetAlpha(showMainActionBar and 1 or 0)
		end

		local bonusButton = _G['BonusActionButton'..i]
		if bonusButton then
			bonusButton:SetAlpha(showMainActionBar and 0 or 1)
		end
	end
end

local function RestoreManagedActionBarState()
	for i = 1, 12 do
		local mainButton = _G['ActionButton'..i]
		if mainButton then
			mainButton:Show()
			mainButton:SetAlpha(1)
		end

		local bonusButton = _G['BonusActionButton'..i]
		if bonusButton then
			bonusButton:SetAlpha(1)
		end
	end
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

local function GetTooltipLeftText(prefix, line)
	local left = _G[prefix .. "TextLeft" .. line]

	if(left and left.GetText)then
		return left:GetText()
	end
end

-- Calculates total block value and returns it
function GetBlockValue()

	local BV_Prefix = "getExtendedData"
	local BV_Tooltip = _G['getExtendedData'] or CreateFrame("GameTooltip", 'getExtendedData', nil, "GameTooltipTemplate")
	BV_Tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	local __, totalStr, posStr, negStr = UnitStat("player", 1)
	startStrengthRaces = {
		['Human'] = 20,
		['Dwarf'] = 22,
		['Night Elf'] = 17,
		['Gnome'] = 15,
		['High Elf'] = 20,
		['Orc'] = 23,
		['Undead'] = 19,
		['Tauren'] = 25,
		['Troll'] = 21,
		['Goblin'] = 23	
	}
	local blockValue = floor((totalStr - startStrengthRaces[UnitRace("player")])/20); -- Calculates the block value we get from Strength. (Base strength does not add block value)
	
	-- loop through all character slots and add the block value to blockValue
	local isShield = false
	local MAX_INVENTORY_SLOTS = 19
	for slot=0, MAX_INVENTORY_SLOTS do
		local hasItem = BV_Tooltip:SetInventoryItem("player", slot)
		
		if hasItem then
			for line=1, 30 do
					local leftText = GetTooltipLeftText(BV_Prefix, line)
				
					if leftText then
						local _,_, value = strfind(leftText, "Increases the block value of your shield by (%d+).")
					if value then
						blockValue = blockValue + tonumber(value)
					end
				end
					if leftText then
						local _,_, value = strfind(leftText, "(%d+) Block")
					if value then
						isShield = true
						blockValue = blockValue + tonumber(value)
					end
				end
			end
		end
		
	end

	-- Check for talents
	local blockFromTalents = 0
	local MAX_TABS = GetNumTalentTabs()
	for tab=1, MAX_TABS do
		local MAX_TALENTS = GetNumTalents(tab)
		
		for talent=1, MAX_TALENTS do
			BV_Tooltip:SetTalent(tab, talent)
			local MAX_LINES = BV_Tooltip:NumLines()
			
			for line=1, MAX_LINES do
					local leftText = GetTooltipLeftText(BV_Prefix, line)
					if leftText then
					-- Paladin
					-- Shield Specialization
						local _,_, value = strfind(leftText, "Increases the amount of damage absorbed by your shield by (%d+)%%.")
					local name, iconTexture, tier, column, rank, maxRank, isExceptional, meetsPrereq = GetTalentInfo(tab, talent)
					if value and rank > 0 then
						
						blockFromTalents = (blockValue * value) 

						-- nothing more is currenlty supported, break out of the loops
						line = MAX_LINES
						talent = MAX_TALENTS
						tab = MAX_TABS
					end

					-- Shaman
					-- Shield Specialization
						local _,_, value = strfind(leftText, "and increases the amount blocked by (%d+)%%.")
					local name, iconTexture, tier, column, rank, maxRank, isExceptional, meetsPrereq = GetTalentInfo(tab, talent)
					if value and rank > 0 then
						
						blockFromTalents = (blockValue * value) 
						
						-- nothing more is currenlty supported, break out of the loops
						line = MAX_LINES
						talent = MAX_TALENTS
						tab = MAX_TABS
					end

				end	
			end
			
		end
	end

	blockValue = blockValue + blockFromTalents
	return blockValue, isShield

end

function GetPlayerAura(searchText, auraType)

	local GA_Prefix = "getExtendedDataAura"
	local GA_Tooltip = _G['getExtendedDataAura'] or CreateFrame("GameTooltip", 'getExtendedDataAura', nil, "GameTooltipTemplate")
	GA_Tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	if not auraType then
		-- buffs
		-- http://blue.cardplace.com/cache/wow-dungeons/624230.htm
		-- 32 buffs max
		for i=0, 31 do
			local index = GetPlayerBuff(i, 'HELPFUL')
			if index > -1 then
					WIIIUI_SetPlayerBuff(GA_Tooltip, index)
				local MAX_LINES = GA_Tooltip:NumLines()
					
				for line=1, MAX_LINES do
						local leftText = GetTooltipLeftText(GA_Prefix, line)
						if leftText then
							local value = {strfind(leftText, searchText)}
						if value[1] then
							return unpack(value)
						end
					end
				end
			end
		end
	elseif auraType == 'HARMFUL' then
		for i=0, 6 do
			local index = GetPlayerBuff(i, auraType)
			if index > -1 then
					WIIIUI_SetPlayerBuff(GA_Tooltip, index)
				local MAX_LINES = GA_Tooltip:NumLines()
					
				for line=1, MAX_LINES do
						local leftText = GetTooltipLeftText(GA_Prefix, line)
						if leftText then
							local value = {strfind(leftText, searchText)}
						if value[1] then
							return unpack(value)
						end
					end
				end
			end
		end
	end
end
local function tContains(table, item)
	local index = 1
	while table[index] do
		if ( item == table[index] ) then
			return 1
		end
		index = index + 1
	end
	return nil
end
-- Calculates Spell power
function GetSpellpowerValue()

	local SP_Prefix = "getExtendedData"
	local SP_Tooltip = _G['getExtendedData'] or CreateFrame("GameTooltip", 'getExtendedData', nil, "GameTooltipTemplate")
	SP_Tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	local spellPower = 0;
	local arcanePower = 0;
	local firePower = 0;
	local frostPower = 0;
	local holyPower = 0;
	local naturePower = 0;
	local shadowPower = 0;
	local damagePower = 0;
	local MAX_INVENTORY_SLOTS = 19
	
	local SpellPower_Set_Bonus = {}
	
	-- scan gear
	for slot=0, MAX_INVENTORY_SLOTS do
		local hasItem = SP_Tooltip:SetInventoryItem("player", slot)
		
		if hasItem then
			local SET_NAME
			
			for line=1, SP_Tooltip:NumLines() do
					local leftText = GetTooltipLeftText(SP_Prefix, line)
				
					if leftText then
						local _,_, value = strfind(leftText, "Equip: Increases damage and healing done by magical spells and effects by up to (%d+).")
					if value then
						spellPower = spellPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "Spell Damage %+(%d+)")
					if value then
						spellPower = spellPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Spell Damage and Healing")
					if value then
						spellPower = spellPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Damage and Healing Spells")
					if value then
						spellPower = spellPower + tonumber(value)
					end
					
						_,_, value = strfind(leftText, "Equip: Increases damage done by Arcane spells and effects by up to (%d+).")
					if value then
						arcanePower = arcanePower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Arcane Spell Damage")
					if value then
						arcanePower = arcanePower + tonumber(value)
					end
					
						_,_, value = strfind(leftText, "Equip: Increases damage done by Fire spells and effects by up to (%d+).")
					if value then
						firePower = firePower + tonumber(value)
					end
						_,_, value = strfind(leftText, "Fire Damage %+(%d+)")
					if value then
						firePower = firePower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Fire Spell Damage")
					if value then
						firePower = firePower + tonumber(value)
					end
					
						_,_, value = strfind(leftText, "Equip: Increases damage done by Frost spells and effects by up to (%d+).")
					if value then
						frostPower = frostPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "Frost Damage %+(%d+)")
					if value then
						frostPower = frostPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Frost Spell Damage")
					if value then
						frostPower = frostPower + tonumber(value)
					end
					
						_,_, value = strfind(leftText, "Equip: Increases damage done by Holy spells and effects by up to (%d+).")
					if value then
						holyPower = holyPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Holy Spell Damage")
					if value then
						holyPower = holyPower + tonumber(value)
					end
					
						_,_, value = strfind(leftText, "Equip: Increases damage done by Nature spells and effects by up to (%d+).")
					if value then
						naturePower = naturePower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Nature Spell Damage")
					if value then
						naturePower = naturePower + tonumber(value)
					end
					
						_,_, value = strfind(leftText, "Equip: Increases damage done by Shadow spells and effects by up to (%d+).")
					if value then
						shadowPower = shadowPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "Shadow Damage %+(%d+)")
					if value then
						shadowPower = shadowPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Shadow Spell Damage")
					if value then
						shadowPower = shadowPower + tonumber(value)
					end
					
						_,_, value = strfind(leftText, "(.+) %(%d/%d%)")
					if value then
						SET_NAME = value
					end

					
						_, _, value = strfind(leftText, "^Set: Increases damage and healing done by magical spells and effects by up to (%d+)%.")
					if value and SET_NAME and not tContains(SpellPower_Set_Bonus, SET_NAME) then
						tinsert(SpellPower_Set_Bonus, SET_NAME)
						spellPower = spellPower + tonumber(value)
					end
					
				end
			end
		end
		
	end
	
	-- scan talents
	local MAX_TABS = GetNumTalentTabs()
	
	for tab=1, MAX_TABS do
		local MAX_TALENTS = GetNumTalents(tab)
		
		for talent=1, MAX_TALENTS do
			SP_Tooltip:SetTalent(tab, talent)
			local MAX_LINES = SP_Tooltip:NumLines()
			
			for line=1, MAX_LINES do
					local leftText = GetTooltipLeftText(SP_Prefix, line)
					if leftText then
					-- Priest
					-- Spiritual Guidance
						local _,_, value = strfind(leftText, "Increases spell damage and healing by up to (%d+)%% of your total Spirit.")
					local name, iconTexture, tier, column, rank, maxRank, isExceptional, meetsPrereq = GetTalentInfo(tab, talent)
					if value and rank > 0 then
						local stat, effectiveStat = UnitStat("player", 5)
						spellPower = spellPower + floor(((tonumber(value) / 100) * effectiveStat))
						
						-- nothing more is currenlty supported, break out of the loops
						line = MAX_LINES
						talent = MAX_TALENTS
						tab = MAX_TABS
					end
				end	
			end
			
		end
	end
	
	-- buffs
	local _, _, spellPowerFromAura = GetPlayerAura("Magical damage dealt is increased by up to (%d+).")
	if spellPowerFromAura then
		spellPower = spellPower + tonumber(spellPowerFromAura)
		damagePower = damagePower + tonumber(spellPowerFromAura)
	end

	-- buffs
	local _, _, spellPowerFromAura = GetPlayerAura("Increased damage done by magical spells and effects by (%d+).")
	if spellPowerFromAura then
		spellPower = spellPower + tonumber(spellPowerFromAura)
		damagePower = damagePower + tonumber(spellPowerFromAura)
	end
	
	local secondaryPower = 0
	local secondaryPowerName = ""
	local storedPowers = {}
	storedPowers['arcane']  = 0
	storedPowers['fire']  = 0
	storedPowers['frost'] = 0
	storedPowers['holy']  = 0
	storedPowers['nature']  = 0
	storedPowers['shadow'] = 0

	if arcanePower > secondaryPower then
		storedPowers['arcane']  = arcanePower
		secondaryPowerName = SPELL_SCHOOL_ARCANE
	end
	if firePower > secondaryPower then
		storedPowers['fire']  = firePower
		secondaryPowerName = SPELL_SCHOOL_FIRE
	end
	if frostPower > secondaryPower then
		storedPowers['frost'] = frostPower
		secondaryPowerName = SPELL_SCHOOL_FROST
	end
	if holyPower > secondaryPower then
		storedPowers['holy']  = holyPower
		secondaryPowerName = SPELL_SCHOOL_HOLY
	end
	if naturePower > secondaryPower then
		storedPowers['nature']  = naturePower
		secondaryPowerName = SPELL_SCHOOL_NATURE
	end
	if shadowPower > secondaryPower then
		storedPowers['shadow'] = shadowPower
		secondaryPowerName = SPELL_SCHOOL_SHADOW
	end
	
	if(wc3UI_Options.VPlus)then
		spellPower = spellPower + tonumber(math.floor(UnitStat("player",4)*0.33))
	end

	return spellPower, storedPowers, secondaryPowerName, damagePower
end

-- Calculates Healing power
function GetHealingpowerValue()

	local HP_Prefix = "getExtendedData"
	local HP_Tooltip = _G['getExtendedData'] or CreateFrame("GameTooltip", 'getExtendedData', nil, "GameTooltipTemplate")
	HP_Tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	local healPower = 0;
	local healPower_Set_Bonus = {}
	local MAX_INVENTORY_SLOTS = 19
	
	for slot=0, MAX_INVENTORY_SLOTS do
		local hasItem = HP_Tooltip:SetInventoryItem("player", slot)
		
		if hasItem then
			local SET_NAME
			
			for line=1, HP_Tooltip:NumLines() do
					local leftText = GetTooltipLeftText(HP_Prefix, line)
				
					if leftText then
						local _,_, value = strfind(leftText, "Equip: Increases healing done by spells and effects by up to (%d+).")
					if value then
						healPower = healPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "Healing Spells %+(%d+)")
					if value then
						healPower = healPower + tonumber(value)
					end
						_,_, value = strfind(leftText, "^%+(%d+) Healing Spells")
					if value then
						healPower = healPower + tonumber(value)
					end
					
						_,_, value = strfind(leftText, "(.+) %(%d/%d%)")
					if value then
						SET_NAME = value
					end
						_, _, value = strfind(leftText, "^Set: Increases healing done by spells and effects by up to (%d+)%.")
					if value and SET_NAME and not tContains(healPower_Set_Bonus, SET_NAME) then
						tinsert(healPower_Set_Bonus, SET_NAME)
						healPower = healPower + tonumber(value)
					end
				end
			end
		end
		
	end
	
	-- buffs
	local _, _, healPowerFromAura = GetPlayerAura("Healing done by magical spells is increased by up to (%d+).")
	if healPowerFromAura then
		healPower = healPower + tonumber(healPowerFromAura)
	end
	
	return healPower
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
