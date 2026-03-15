local _G, _ = _G or getfenv()

BINDING_HEADER_WC3HEADER = "Warcraft III - UI"
MAX_LEVEL = MAX_LEVEL or (GetMaxPlayerLevel and GetMaxPlayerLevel() or 70)

getglobal = getglobal or function(name)
	return _G[name]
end

strfind = strfind or string.find
unpack = unpack or table.unpack
math.mod = math.mod or math.fmod

UnitMana = UnitMana or function(unit)
	return UnitPower(unit)
end

UnitManaMax = UnitManaMax or function(unit)
	return UnitPowerMax(unit)
end

if C_Container then
	GetContainerNumSlots = GetContainerNumSlots or C_Container.GetContainerNumSlots
	GetContainerItemLink = GetContainerItemLink or C_Container.GetContainerItemLink
	PickupContainerItem = PickupContainerItem or C_Container.PickupContainerItem
end

local legacyPlayerBuffFilters = {}

GetPlayerBuff = GetPlayerBuff or function(index, auraType)
	local auraIndex = (index or 0) + 1
	local filter = auraType or "HELPFUL"
	local getter = filter == "HARMFUL" and UnitDebuff or UnitBuff

	if getter and getter("player", auraIndex) then
		legacyPlayerBuffFilters[auraIndex] = filter
		return auraIndex
	end

	return -1
end

local function EnsureBackdrop(frame)
	if not frame or frame.WIIIUIBackdropCompat or not BackdropTemplateMixin then
		return
	end

	Mixin(frame, BackdropTemplateMixin)
	if frame.OnBackdropLoaded then
		frame:OnBackdropLoaded()
	end
	if frame.OnBackdropSizeChanged then
		local width, height = frame:GetSize()
		frame:OnBackdropSizeChanged(width, height)
	end
	frame.WIIIUIBackdropCompat = true
end

local function GetFrameTextRegion(frame)
	if not frame then
		return
	end

	local textRegion = frame.Text or frame.text or (frame.GetFontString and frame:GetFontString())
	if not textRegion and type(frame.GetName) == "function" then
		local frameName = frame:GetName()
		if frameName then
			textRegion = _G[frameName.."Text"] or _G[frameName.."TextString"]
		end
	end

	if not textRegion and type(frame.GetRegions) == "function" then
		for _, region in ipairs({frame:GetRegions()}) do
			if region and region.SetText then
				textRegion = region
				break
			end
		end
	end

	return textRegion
end

local ZERO_INSETS = { left = 0, right = 0, top = 0, bottom = 0 }
local TOOLTIP_INSETS = { left = 10, right = 10, top = 10, bottom = 10 }
local WIIIUI_TableContains = _G.tContains or function(list, item)
	if type(list) ~= "table" then
		return false
	end

	for _, value in pairs(list) do
		if item == value then
			return true
		end
	end

	return false
end
local WrapScriptHandler

local function ResolveNamedFrame(frameOrName)
	if type(frameOrName) == "string" then
		return _G[frameOrName]
	end

	return frameOrName
end

function WIIIUI_UseBlizzardEditModeHUD()
	return _G.EditModeManagerFrame ~= nil
end

local function ClearFocusRecursive(frame, visited)
	frame = ResolveNamedFrame(frame)
	if not frame then
		return
	end

	visited = visited or {}
	if visited[frame] then
		return
	end
	visited[frame] = true

	if type(frame.ClearFocus) == "function" then
		pcall(frame.ClearFocus, frame)
	end

	if type(frame.SetAutoFocus) == "function" then
		pcall(frame.SetAutoFocus, frame, false)
	end

	if type(frame.EnableKeyboard) == "function" then
		pcall(frame.EnableKeyboard, frame, false)
	end

	if type(frame.SetPropagateKeyboardInput) == "function" then
		pcall(frame.SetPropagateKeyboardInput, frame, true)
	end

	if type(frame.GetChildren) == "function" then
		for _, child in ipairs({frame:GetChildren()}) do
			ClearFocusRecursive(child, visited)
		end
	end
end

function WIIIUI_ResetFrameInput(frameOrName)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame then
		return
	end

	ClearFocusRecursive(frame)

	if type(frame.SetPropagateKeyboardInput) == "function" then
		frame:SetPropagateKeyboardInput(true)
	end

	if type(frame.EnableKeyboard) == "function" then
		frame:EnableKeyboard(false)
	end
end

function WIIIUI_PrepareMenuInput(frameOrName)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame then
		return
	end

	WIIIUI_RegisterEscapeFrame(frame)
	WIIIUI_ResetFrameInput(frame)
end

function WIIIUI_ReleaseMenuInput(frameOrName)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame then
		return
	end

	WIIIUI_ResetFrameInput(frame)

	if type(frame.StopMovingOrSizing) == "function" then
		frame:StopMovingOrSizing()
	end

	if type(frame.GetName) == "function" and frame:GetName() == "WIIIUI_menu" then
		WIIIUI_ResetFrameInput("WIIIUI_customizedMainFrame")
		if StaticPopup_EscapePressed then
			StaticPopup_EscapePressed()
		end
	end
end

function WIIIUI_RegisterEscapeFrame(frameOrName)
	local frame = ResolveNamedFrame(frameOrName)
	local frameName

	if not frame or type(frame.GetName) ~= "function" or type(UISpecialFrames) ~= "table" then
		return
	end

	frameName = frame:GetName()
	if not frameName then
		return
	end

	for _, specialFrameName in ipairs(UISpecialFrames) do
		if specialFrameName == frameName then
			return
		end
	end

	table.insert(UISpecialFrames, frameName)
end

function WIIIUI_SetFrameText(frame, text)
	local textRegion = GetFrameTextRegion(frame)
	if not textRegion then
		return
	end

	if type(frame.GetName) == "function" then
		local frameName = frame:GetName()
		if frameName and not _G[frameName.."Text"] then
			_G[frameName.."Text"] = textRegion
		end
	end

	textRegion:SetText(text)
end

function WIIIUI_SetScript(frameOrName, scriptType, handler)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame or type(frame.SetScript) ~= "function" then
		return
	end

	return frame:SetScript(scriptType, WrapScriptHandler(scriptType, handler))
end

function WIIIUI_HookScript(frameOrName, scriptType, handler)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame or type(frame.HookScript) ~= "function" then
		return
	end

	return frame:HookScript(scriptType, WrapScriptHandler(scriptType, handler))
end

function WIIIUI_SetParent(frameOrName, parentOrName)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame or type(frame.SetParent) ~= "function" then
		return
	end

	return frame:SetParent(ResolveNamedFrame(parentOrName))
end

function WIIIUI_SetMovable(frameOrName, movable)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame or type(frame.SetMovable) ~= "function" then
		return
	end

	if movable == nil then
		movable = true
	end

	return frame:SetMovable(movable and true or false)
end

function WIIIUI_SetBackdrop(frameOrName, backdropInfo)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame then
		return
	end

	EnsureBackdrop(frame)
	if type(frame.SetBackdrop) ~= "function" then
		return
	end

	return frame:SetBackdrop(backdropInfo)
end

function WIIIUI_GetBackdrop(frameOrName)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame then
		return nil
	end

	EnsureBackdrop(frame)
	if type(frame.GetBackdrop) ~= "function" then
		return nil
	end

	local ok, backdropInfo = pcall(frame.GetBackdrop, frame)
	if not ok or type(backdropInfo) ~= "table" then
		return backdropInfo
	end

	local backdropCopy = {}
	for key, value in pairs(backdropInfo) do
		if type(value) == "table" then
			local nestedCopy = {}
			for nestedKey, nestedValue in pairs(value) do
				nestedCopy[nestedKey] = nestedValue
			end
			backdropCopy[key] = nestedCopy
		else
			backdropCopy[key] = value
		end
	end

	return backdropCopy
end

function WIIIUI_SetBackdropColor(frameOrName, ...)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame then
		return
	end

	EnsureBackdrop(frame)
	if type(frame.SetBackdropColor) ~= "function" then
		return
	end

	return frame:SetBackdropColor(...)
end

function WIIIUI_SetBackdropBorderColor(frameOrName, ...)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame then
		return
	end

	EnsureBackdrop(frame)
	if type(frame.SetBackdropBorderColor) ~= "function" then
		return
	end

	return frame:SetBackdropBorderColor(...)
end

function WIIIUI_SetPlayerBuff(tooltipOrName, index)
	local tooltip = ResolveNamedFrame(tooltipOrName)
	if not tooltip then
		return
	end

	local filter = legacyPlayerBuffFilters[index] or "HELPFUL"
	if filter == "HARMFUL" and type(tooltip.SetUnitDebuff) == "function" then
		return tooltip:SetUnitDebuff("player", index)
	end
	if type(tooltip.SetUnitBuff) == "function" then
		return tooltip:SetUnitBuff("player", index)
	end
	if type(tooltip.SetUnitAura) == "function" then
		return tooltip:SetUnitAura("player", index, filter)
	end
	end

function WIIIUI_ApplyBackdrop(frameOrName, backdropInfo, backdropColor, borderColor)
	local frame = ResolveNamedFrame(frameOrName)
	if not frame then
		return
	end

	WIIIUI_SetBackdrop(frame, backdropInfo)

	if backdropColor then
		WIIIUI_SetBackdropColor(frame, unpack(backdropColor))
	end

	if borderColor then
		WIIIUI_SetBackdropBorderColor(frame, unpack(borderColor))
	end
	end

function WIIIUI_ApplyXMLBackdrops()
	WIIIUI_ApplyBackdrop("WIIIUI_ForceReload", {
		bgFile = "Interface/BUTTONS/UI-QuickslotRed",
		insets = ZERO_INSETS,
	}, { 1, 1, 1, 1 })

	WIIIUI_ApplyBackdrop("WIIIUI_cogwheel", {
		bgFile = "Interface\\AddOns\\WIIIUI\\art\\other\\cogwheel",
		insets = ZERO_INSETS,
	}, { 1, 1, 1, 1 })

	WIIIUI_ApplyBackdrop("WIIIUI_menu", {
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		edgeFile = "Interface/DialogFrame/UI-DialogBox-Border",
		edgeSize = 16,
		insets = TOOLTIP_INSETS,
	}, { 0, 0, 0, 0.75 })

	WIIIUI_ApplyBackdrop("WIIIUI_customizedMainFrame", {
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
	}, { 0, 0, 0, 0 })

	WIIIUI_ApplyBackdrop("WIIIUI_CustomizeInfo", {
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		edgeFile = "Interface/DialogFrame/UI-DialogBox-Border",
		edgeSize = 16,
		insets = TOOLTIP_INSETS,
	}, { 0, 0, 0, 0.85 })

	WIIIUI_ApplyBackdrop("Wc3_UI_weaponIcon_tex_1", {
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		insets = TOOLTIP_INSETS,
	}, { 0, 0, 0, 1 })
	WIIIUI_ApplyBackdrop("Wc3_UI_weaponIcon_frame_1", {
		bgFile = "Interface\\AddOns\\WIIIUI\\art\\other\\golden_frame",
		insets = ZERO_INSETS,
	})

	WIIIUI_ApplyBackdrop("Wc3_UI_weaponIcon_tex_2", {
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		insets = TOOLTIP_INSETS,
	}, { 0, 0, 0, 1 })
	WIIIUI_ApplyBackdrop("Wc3_UI_weaponIcon_frame_2", {
		bgFile = "Interface\\AddOns\\WIIIUI\\art\\other\\golden_frame",
		insets = ZERO_INSETS,
	})

	WIIIUI_ApplyBackdrop("Wc3_UI_weaponIcon_tex_3", {
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		insets = TOOLTIP_INSETS,
	}, { 0, 0, 0, 1 })
	WIIIUI_ApplyBackdrop("Wc3_UI_weaponIcon_frame_3", {
		bgFile = "Interface\\AddOns\\WIIIUI\\art\\other\\golden_frame",
		insets = ZERO_INSETS,
	})

	WIIIUI_ApplyBackdrop("Wc3_UI_armorIcon_tex", {
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		insets = TOOLTIP_INSETS,
	}, { 0, 0, 0, 1 })
	WIIIUI_ApplyBackdrop("Wc3_UI_armorIcon_frame", {
		bgFile = "Interface\\AddOns\\WIIIUI\\art\\other\\golden_frame",
		insets = ZERO_INSETS,
	})
end

local function EnsureLegacyNamedRegions(frame)
	if not frame or type(frame.GetName) ~= "function" then
		return
	end

	local frameName = frame:GetName()
	if not frameName or _G[frameName.."Text"] then
		return
	end

	local textRegion = GetFrameTextRegion(frame)
	if textRegion then
		_G[frameName.."Text"] = textRegion
	end
end

WrapScriptHandler = function(scriptType, handler)
	if type(handler) ~= "function" then
		return handler
	end

	return function(frame, ...)
		local oldThis, oldEvent = _G.this, _G.event
		local oldArg1, oldArg2, oldArg3 = _G.arg1, _G.arg2, _G.arg3

		_G.this = frame
		if scriptType == "OnEvent" then
			_G.event = select(1, ...)
			_G.arg1 = select(2, ...)
			_G.arg2 = select(3, ...)
			_G.arg3 = select(4, ...)
		else
			_G.event = nil
			_G.arg1 = select(1, ...)
			_G.arg2 = select(2, ...)
			_G.arg3 = select(3, ...)
		end

		EnsureLegacyNamedRegions(frame)

		local results = {pcall(handler, frame, ...)}

		_G.this = oldThis
		_G.event = oldEvent
		_G.arg1, _G.arg2, _G.arg3 = oldArg1, oldArg2, oldArg3

		if not results[1] then
			geterrorhandler()(results[2])
			return
		end

		return unpack(results, 2)
	end
end

function SetMainActionBarState(showMainActionBar)
	for i = 1, 12 do
		local mainButton = _G["ActionButton"..i]
		if mainButton then
			if showMainActionBar then
				mainButton:Show()
			else
				mainButton:Hide()
			end
			mainButton:SetAlpha(showMainActionBar and 1 or 0)
		end

		local bonusButton = _G["BonusActionButton"..i]
		if bonusButton then
			bonusButton:SetAlpha(showMainActionBar and 0 or 1)
		end
	end
end

function RestoreManagedActionBarState()
	for i = 1, 12 do
		local mainButton = _G["ActionButton"..i]
		if mainButton then
			mainButton:Show()
			mainButton:SetAlpha(1)
		end

		local bonusButton = _G["BonusActionButton"..i]
		if bonusButton then
			bonusButton:SetAlpha(1)
		end
	end
end

function GetTooltipLeftText(prefix, line)
	local left = _G[prefix .. "TextLeft" .. line]

	if(left and left.GetText)then
		return left:GetText()
	end
end

function GetBlockValue()
	local BV_Prefix = "getExtendedData"
	local BV_Tooltip = _G["getExtendedData"] or CreateFrame("GameTooltip", "getExtendedData", nil, "GameTooltipTemplate")
	BV_Tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	local __, totalStr = UnitStat("player", 1)
	startStrengthRaces = {
		["Human"] = 20,
		["Dwarf"] = 22,
		["Night Elf"] = 17,
		["Gnome"] = 15,
		["High Elf"] = 20,
		["Orc"] = 23,
		["Undead"] = 19,
		["Tauren"] = 25,
		["Troll"] = 21,
		["Goblin"] = 23
	}
	local blockValue = floor((totalStr - startStrengthRaces[UnitRace("player")]) / 20)

	local isShield = false
	local MAX_INVENTORY_SLOTS = 19
	for slot = 0, MAX_INVENTORY_SLOTS do
		local hasItem = BV_Tooltip:SetInventoryItem("player", slot)

		if hasItem then
			for line = 1, 30 do
				local leftText = GetTooltipLeftText(BV_Prefix, line)

				if leftText then
					local _, _, value = strfind(leftText, "Increases the block value of your shield by (%d+).")
					if value then
						blockValue = blockValue + tonumber(value)
					end
				end

				if leftText then
					local _, _, value = strfind(leftText, "(%d+) Block")
					if value then
						isShield = true
						blockValue = blockValue + tonumber(value)
					end
				end
			end
		end
	end

	local blockFromTalents = 0
	local MAX_TABS = GetNumTalentTabs()
	for tab = 1, MAX_TABS do
		local MAX_TALENTS = GetNumTalents(tab)

		for talent = 1, MAX_TALENTS do
			BV_Tooltip:SetTalent(tab, talent)
			local MAX_LINES = BV_Tooltip:NumLines()

			for line = 1, MAX_LINES do
				local leftText = GetTooltipLeftText(BV_Prefix, line)
				if leftText then
					local _, _, value = strfind(leftText, "Increases the amount of damage absorbed by your shield by (%d+)%%.")
					local _, _, valueAlt = strfind(leftText, "and increases the amount blocked by (%d+)%%.")
					local name, iconTexture, tier, column, rank = GetTalentInfo(tab, talent)

					if value and rank > 0 then
						blockFromTalents = (blockValue * value)
						line = MAX_LINES
						talent = MAX_TALENTS
						tab = MAX_TABS
					end

					if valueAlt and rank > 0 then
						blockFromTalents = (blockValue * valueAlt)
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
	local GA_Tooltip = _G["getExtendedDataAura"] or CreateFrame("GameTooltip", "getExtendedDataAura", nil, "GameTooltipTemplate")
	GA_Tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	if not auraType then
		for i = 0, 31 do
			local index = GetPlayerBuff(i, "HELPFUL")
			if index > -1 then
				WIIIUI_SetPlayerBuff(GA_Tooltip, index)
				local MAX_LINES = GA_Tooltip:NumLines()

				for line = 1, MAX_LINES do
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
	elseif auraType == "HARMFUL" then
		for i = 0, 6 do
			local index = GetPlayerBuff(i, auraType)
			if index > -1 then
				WIIIUI_SetPlayerBuff(GA_Tooltip, index)
				local MAX_LINES = GA_Tooltip:NumLines()

				for line = 1, MAX_LINES do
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

function GetSpellpowerValue()
	local SP_Prefix = "getExtendedData"
	local SP_Tooltip = _G["getExtendedData"] or CreateFrame("GameTooltip", "getExtendedData", nil, "GameTooltipTemplate")
	SP_Tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	local spellPower = 0
	local arcanePower = 0
	local firePower = 0
	local frostPower = 0
	local holyPower = 0
	local naturePower = 0
	local shadowPower = 0
	local damagePower = 0
	local MAX_INVENTORY_SLOTS = 19
	local SpellPower_Set_Bonus = {}

	for slot = 0, MAX_INVENTORY_SLOTS do
		local hasItem = SP_Tooltip:SetInventoryItem("player", slot)

		if hasItem then
			local SET_NAME

			for line = 1, SP_Tooltip:NumLines() do
				local leftText = GetTooltipLeftText(SP_Prefix, line)

				if leftText then
					local _, _, value = strfind(leftText, "Equip: Increases damage and healing done by magical spells and effects by up to (%d+).")
					if value then
						spellPower = spellPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "Spell Damage %+(%d+)")
					if value then
						spellPower = spellPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Spell Damage and Healing")
					if value then
						spellPower = spellPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Damage and Healing Spells")
					if value then
						spellPower = spellPower + tonumber(value)
					end

					_, _, value = strfind(leftText, "Equip: Increases damage done by Arcane spells and effects by up to (%d+).")
					if value then
						arcanePower = arcanePower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Arcane Spell Damage")
					if value then
						arcanePower = arcanePower + tonumber(value)
					end

					_, _, value = strfind(leftText, "Equip: Increases damage done by Fire spells and effects by up to (%d+).")
					if value then
						firePower = firePower + tonumber(value)
					end
					_, _, value = strfind(leftText, "Fire Damage %+(%d+)")
					if value then
						firePower = firePower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Fire Spell Damage")
					if value then
						firePower = firePower + tonumber(value)
					end

					_, _, value = strfind(leftText, "Equip: Increases damage done by Frost spells and effects by up to (%d+).")
					if value then
						frostPower = frostPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "Frost Damage %+(%d+)")
					if value then
						frostPower = frostPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Frost Spell Damage")
					if value then
						frostPower = frostPower + tonumber(value)
					end

					_, _, value = strfind(leftText, "Equip: Increases damage done by Holy spells and effects by up to (%d+).")
					if value then
						holyPower = holyPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Holy Spell Damage")
					if value then
						holyPower = holyPower + tonumber(value)
					end

					_, _, value = strfind(leftText, "Equip: Increases damage done by Nature spells and effects by up to (%d+).")
					if value then
						naturePower = naturePower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Nature Spell Damage")
					if value then
						naturePower = naturePower + tonumber(value)
					end

					_, _, value = strfind(leftText, "Equip: Increases damage done by Shadow spells and effects by up to (%d+).")
					if value then
						shadowPower = shadowPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "Shadow Damage %+(%d+)")
					if value then
						shadowPower = shadowPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Shadow Spell Damage")
					if value then
						shadowPower = shadowPower + tonumber(value)
					end

					_, _, value = strfind(leftText, "(.+) %(%d/%d%)")
					if value then
						SET_NAME = value
					end

						_, _, value = strfind(leftText, "^Set: Increases damage and healing done by magical spells and effects by up to (%d+)%.")
						if value and SET_NAME and not WIIIUI_TableContains(SpellPower_Set_Bonus, SET_NAME) then
						tinsert(SpellPower_Set_Bonus, SET_NAME)
						spellPower = spellPower + tonumber(value)
					end
				end
			end
		end
	end

	local MAX_TABS = GetNumTalentTabs()
	for tab = 1, MAX_TABS do
		local MAX_TALENTS = GetNumTalents(tab)

		for talent = 1, MAX_TALENTS do
			SP_Tooltip:SetTalent(tab, talent)
			local MAX_LINES = SP_Tooltip:NumLines()

			for line = 1, MAX_LINES do
				local leftText = GetTooltipLeftText(SP_Prefix, line)
				if leftText then
					local _, _, value = strfind(leftText, "Increases spell damage and healing by up to (%d+)%% of your total Spirit.")
					local name, iconTexture, tier, column, rank = GetTalentInfo(tab, talent)
					if value and rank > 0 then
						local stat, effectiveStat = UnitStat("player", 5)
						spellPower = spellPower + floor(((tonumber(value) / 100) * effectiveStat))
						line = MAX_LINES
						talent = MAX_TALENTS
						tab = MAX_TABS
					end
				end
			end
		end
	end

	local _, _, spellPowerFromAura = GetPlayerAura("Magical damage dealt is increased by up to (%d+).")
	if spellPowerFromAura then
		spellPower = spellPower + tonumber(spellPowerFromAura)
		damagePower = damagePower + tonumber(spellPowerFromAura)
	end

	local _, _, spellPowerFromAuraAlt = GetPlayerAura("Increased damage done by magical spells and effects by (%d+).")
	if spellPowerFromAuraAlt then
		spellPower = spellPower + tonumber(spellPowerFromAuraAlt)
		damagePower = damagePower + tonumber(spellPowerFromAuraAlt)
	end

	local secondaryPower = 0
	local secondaryPowerName = ""
	local storedPowers = {
		arcane = 0,
		fire = 0,
		frost = 0,
		holy = 0,
		nature = 0,
		shadow = 0,
	}

	if arcanePower > secondaryPower then
		storedPowers.arcane = arcanePower
		secondaryPowerName = SPELL_SCHOOL_ARCANE
	end
	if firePower > secondaryPower then
		storedPowers.fire = firePower
		secondaryPowerName = SPELL_SCHOOL_FIRE
	end
	if frostPower > secondaryPower then
		storedPowers.frost = frostPower
		secondaryPowerName = SPELL_SCHOOL_FROST
	end
	if holyPower > secondaryPower then
		storedPowers.holy = holyPower
		secondaryPowerName = SPELL_SCHOOL_HOLY
	end
	if naturePower > secondaryPower then
		storedPowers.nature = naturePower
		secondaryPowerName = SPELL_SCHOOL_NATURE
	end
	if shadowPower > secondaryPower then
		storedPowers.shadow = shadowPower
		secondaryPowerName = SPELL_SCHOOL_SHADOW
	end

	if(wc3UI_Options.VPlus)then
		spellPower = spellPower + tonumber(math.floor(UnitStat("player", 4) * 0.33))
	end

	return spellPower, storedPowers, secondaryPowerName, damagePower
end

function GetHealingpowerValue()
	local HP_Prefix = "getExtendedData"
	local HP_Tooltip = _G["getExtendedData"] or CreateFrame("GameTooltip", "getExtendedData", nil, "GameTooltipTemplate")
	HP_Tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

	local healPower = 0
	local healPower_Set_Bonus = {}
	local MAX_INVENTORY_SLOTS = 19

	for slot = 0, MAX_INVENTORY_SLOTS do
		local hasItem = HP_Tooltip:SetInventoryItem("player", slot)

		if hasItem then
			local SET_NAME

			for line = 1, HP_Tooltip:NumLines() do
				local leftText = GetTooltipLeftText(HP_Prefix, line)

				if leftText then
					local _, _, value = strfind(leftText, "Equip: Increases healing done by spells and effects by up to (%d+).")
					if value then
						healPower = healPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "Healing Spells %+(%d+)")
					if value then
						healPower = healPower + tonumber(value)
					end
					_, _, value = strfind(leftText, "^%+(%d+) Healing Spells")
					if value then
						healPower = healPower + tonumber(value)
					end

					_, _, value = strfind(leftText, "(.+) %(%d/%d%)")
					if value then
						SET_NAME = value
					end
						_, _, value = strfind(leftText, "^Set: Increases healing done by spells and effects by up to (%d+)%.")
						if value and SET_NAME and not WIIIUI_TableContains(healPower_Set_Bonus, SET_NAME) then
						tinsert(healPower_Set_Bonus, SET_NAME)
						healPower = healPower + tonumber(value)
					end
				end
			end
		end
	end

	local _, _, healPowerFromAura = GetPlayerAura("Healing done by magical spells is increased by up to (%d+).")
	if healPowerFromAura then
		healPower = healPower + tonumber(healPowerFromAura)
	end

	return healPower
end
