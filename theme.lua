function SetTheme(selectedTheme)
	wc3UI_Options.theme = selectedTheme
	ChangeTheme()
	AlignUI()
end

function ChangeTheme()
	if(wc3UI_Options.theme == nil)then
		wc3UI_Options.theme = "orc"
	end
	local theme = wc3UI_Options.theme

	Wc3_UI_extensionBackground:SetDrawLayer("BACKGROUND")
	Wc3_UI_right_lid:SetDrawLayer("BORDER", 4)	
	Wc3_UI_bottom_right_top:SetDrawLayer("ARTWORK", 5)
	Wc3_UI_right_right_extendedFillerTop_1:SetDrawLayer("BORDER")
	Wc3_UI_right_right_extendedFillerTop_2:SetDrawLayer("ARTWORK")
	Wc3_UI_right_right_extendedFillerTop_3:SetDrawLayer("ARTWORK")

	WIIIUI_SetParent(Wc3_UI_extension1, "WIIIUI_leftpart")
	WIIIUI_SetParent(Wc3_UI_extension2, "WIIIUI_leftpart")
	WIIIUI_SetParent(Wc3_UI_extension3, "WIIIUI_leftpart")

	if(theme == "human")then
		Wc3_UI_right_right_extendedFillerTop_1:SetDrawLayer("OVERLAY")
		Wc3_UI_right_lid:SetDrawLayer("BORDER", 4)	
		Wc3_UI_bottom_right_top:SetDrawLayer("ARTWORK", 4)	

		Wc3_UI_extension1:SetDrawLayer("OVERLAY")
		Wc3_UI_extension2:SetDrawLayer("ARTWORK")
		Wc3_UI_extension3:SetDrawLayer("BORDER")
		Wc3_UI_right_left:SetDrawLayer("BACKGROUND")
	elseif(theme == "orc")then
		
		Wc3_UI_right_right_extendedFillerTop_1:SetDrawLayer("OVERLAY")
		Wc3_UI_right_lid:SetDrawLayer("BORDER", 4)	
		Wc3_UI_bottom_right_top:SetDrawLayer("ARTWORK", 4)
		Wc3_UI_right_left:SetDrawLayer("ARTWORK")

		Wc3_UI_extension1:SetDrawLayer("ARTWORK")
		Wc3_UI_extension2:SetDrawLayer("OVERLAY")
		Wc3_UI_extension3:SetDrawLayer("BORDER")

	elseif(theme == "undead")then
		Wc3_UI_right_right_extendedFillerTop_1:SetDrawLayer("OVERLAY", 1)
		Wc3_UI_right_right_extendedFillerTop_2:SetDrawLayer("OVERLAY", 1)
		Wc3_UI_right_right_extendedFillerTop_3:SetDrawLayer("OVERLAY", 1)
		Wc3_UI_extension1:SetDrawLayer("OVERLAY")
		Wc3_UI_extension2:SetDrawLayer("ARTWORK")
		Wc3_UI_extension3:SetDrawLayer("BORDER")
	elseif(theme == "nightelf")then
		Wc3_UI_right_right_extendedFillerTop_1:SetDrawLayer("OVERLAY")
		Wc3_UI_right_lid:SetDrawLayer("BORDER", 4)	
		Wc3_UI_bottom_right_top:SetDrawLayer("ARTWORK", 4)	

		Wc3_UI_extension1:SetDrawLayer("OVERLAY")
		Wc3_UI_extension2:SetDrawLayer("ARTWORK")
		Wc3_UI_extension3:SetDrawLayer("BORDER")
		Wc3_UI_extension3:SetDrawLayer("OVERLAY")

			WIIIUI_SetParent(Wc3_UI_extension1, "WIIIUI_actionslotGrid")
			WIIIUI_SetParent(Wc3_UI_extension2, "WIIIUI_actionslotGrid")
			WIIIUI_SetParent(Wc3_UI_extension3, "WIIIUI_actionslotGrid")

		if(wc3UI_Options.hideGride)then

				WIIIUI_SetParent(Wc3_UI_extension1, "WIIIUI_leftpart")
				WIIIUI_SetParent(Wc3_UI_extension2, "WIIIUI_leftpart")
				WIIIUI_SetParent(Wc3_UI_extension3, "WIIIUI_leftpart")

			actionSlotGridMain:Hide()
		else
			actionSlotGridMain:Show()
				WIIIUI_SetParent(Wc3_UI_extension1, "WIIIUI_actionslotGrid")
				WIIIUI_SetParent(Wc3_UI_extension2, "WIIIUI_actionslotGrid")
				WIIIUI_SetParent(Wc3_UI_extension3, "WIIIUI_actionslotGrid")
		end
	end

	-- Left part
	-- Wc3_UI_minimapNoMail		-- Interface\Icons\INV_Letter_15 -- dont change
	Wc3_UI_minimap:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\minimap_portrait\\minimap")
	Wc3_UI_portrait:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\minimap_portrait\\portrait")

	Wc3_UI_extension1:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\actionbar\\ext1")
	Wc3_UI_extension2:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\actionbar\\ext1")
	Wc3_UI_extension3:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\actionbar\\ext2")

	-- Grid
	WIIIUI_actionslotGrid_1:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\actionbar\\actionslots_grid")
	WIIIUI_actionslotGrid_2:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\actionbar\\actionslots_grid")
	WIIIUI_actionslotGrid_3:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\actionbar\\actionslots_grid")
	WIIIUI_actionslotGrid_4:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\actionbar\\actionslots_grid")

	-- Right part
	Wc3_UI_right_middle:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\inventory\\inventory")
	Wc3_UI_right_left:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\inventory\\no_inventory")

	Wc3_UI_right_lid:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\right_part_lid")

	Wc3_UI_bottom_right_top:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRight_Top")
	Wc3_UI_bottom_right_middle:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRight_Middle")
	Wc3_UI_bottom_right_bottom:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRight_Bottom")

	Wc3_UI_right_right_extendedFillerTop_1:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRightFillerTop")
	Wc3_UI_right_right_extendedFillerTop_2:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRightFillerTop")
	Wc3_UI_right_right_extendedFillerTop_3:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRightFillerTop")
	
	Wc3_UI_right_right_extendedFillerBottom_1:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRightFillerBottom")
	Wc3_UI_right_right_extendedFillerBottom_2:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRightFillerBottom")
	Wc3_UI_right_right_extendedFillerBottom_3:SetTexture("Interface\\Addons\\WIIIUI\\art\\"..theme.."\\bottom right\\BottomRightFillerBottom")

end


function UpdateCustomThemeSettings()

	local strataTable = {
		"BACKGROUND",
		"LOW",
		"MEDIUM",
		"HIGH",
		"DIALOG",
		"FULLSCREEN",
		"FULLSCREEN_DIALOG",
		"TOOLTIP"
	}
	local drawLayerTable = {
		"BACKGROUND",
		"BORDER",
		"ARTWORK",
		"OVERLAY",
		"HIGHLIGHT"
	}
	local pointTable = {
		"TOPLEFT",
		"TOP",
		"TOPRIGHT",
		"LEFT",
		"CENTER",
		"RIGHT",
		"BOTTOMLEFT",
		"BOTTOM",
		"BOTTOMRIGHT"
	}

	function CheckLayerValidity(type, input)

		if(type == 1)then

			local match = false
			for k,v in pairs(strataTable) do
				if(v == input) then
					match = true
				end
			end
			return match

		elseif(type == 2)then

			local match = false
			for k,v in pairs(drawLayerTable) do
				if(v == input) then
					match = true
				end
			end
			return match
		end

	end

	function CheckPointValidity(input)

		local match = false
		for k,v in pairs(pointTable) do
			if(v == input) then
				match = true
			end
		end
		return match
	end

	for number=0, 2, 1 do
		
		local frameName = currentCustomFrameNames[number]

		for k, v in ipairs(editBoxFramesTable) do

			local boxName = "EditBox_"..number.."_"..v
			local currentEditBox = _G[boxName]

			if(currentEditBox)then
				if(currentEditBox:IsVisible())then
					if(v == "Backdrop")then
						wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = {['bgFile'] = currentEditBox:GetText()}
					elseif(v == "Hide")then
						local isHidden = currentEditBox:GetChecked()
						if(isHidden)then
							isHidden = true
						else
							isHidden = false
						end
						wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = isHidden
					elseif(v == "ParentOf" or v == "ParentPosOf")then
						if(_G[currentEditBox:GetText()] ~= nil)then
							wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = currentEditBox:GetText()
						else
							wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = "UIParent"
							currentEditBox:SetText("UIParent")
							ChatFrame1:AddMessage("|c00FF0303WIIIUI WARNING - Could not find parent frame, setting parent to UIParent")
						end
					elseif(v == "FrameStrata" or v == "SetDrawLayer")then
						local typeCheck
						if(v == "FrameStrata")then
							typeCheck = 1 --FrameStrata
						else
							typeCheck = 2 --SetDrawLayer
						end

						if( CheckLayerValidity(tonumber(typeCheck), currentEditBox:GetText()) == true )then
							wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = currentEditBox:GetText()
						else
							wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = "BACKGROUND"
							currentEditBox:SetText("BACKGROUND")
							ChatFrame1:AddMessage("|c00FF0303WIIIUI WARNING - Could not find a valid option, setting value to BACKGROUND")
						end
					elseif(v == "Point" or v == "RelativePoint")then
						if( CheckPointValidity(currentEditBox:GetText()) == true)then
							wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = currentEditBox:GetText()
						else
							wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = "CENTER"
							currentEditBox:SetText("CENTER")
							ChatFrame1:AddMessage("|c00FF0303WIIIUI WARNING - Could not find a valid option, setting value to CENTER")
						end
					elseif(v == "PosX" or v == "PosY" or v == "Width" or v == "Height" or v == "Transparency" or v == "FrameLevel" or v == "TexCoordLeft" or v == "TexCoordRight" or v == "TexCoordTop" or v == "TexCoordBottom")then
						if(currentEditBox:GetText() ~= "" and tonumber(currentEditBox:GetText()) ~= nil)then
							wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = currentEditBox:GetText()
						else
							wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = 1
							currentEditBox:SetText(1)
							ChatFrame1:AddMessage("|c00FF0303WIIIUI WARNING - Could not find a valid number, setting number to 1")
						end
					elseif(v == "Texture")then
						wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = currentEditBox:GetText()
					else
						wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][frameName][v] = currentEditBox:GetText()
					end
				end
			end
			
		end
	end

end

function ApplyCustomThemeOptions()

	if(wc3UI_Options.EnableCustomize)then
	
		if(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme])then
			
			local themeSettings = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme]

			for k,v in pairs(themeSettings) do 

				-- ignore these
				if( string.find(_G[k]:GetName(), "Wc3_UI_weaponIcon_tex_") or string.find(_G[k]:GetName(), "Wc3_UI_armorIcon_tex") 
					or string.find(_G[k]:GetName(), "Wc3_UI_weapon") or string.find(_G[k]:GetName(), "WIIIUI_weapon") 
					or string.find(_G[k]:GetName(), "ActionButton_Custom1Icon") or string.find(_G[k]:GetName(), "ActionButton_Custom1NormalTexture")
					or string.find(_G[k]:GetName(), "ActionButton_Custom2Icon") or string.find(_G[k]:GetName(), "ActionButton_Custom2NormalTexture") 
					or string.find(_G[k]:GetName(), "ActionButton_Custom3Icon") or string.find(_G[k]:GetName(), "ActionButton_Custom3NormalTexture")
					or string.find(_G[k]:GetName(), "ActionButton_Custom1Icon") or string.find(_G[k]:GetName(), "ActionButton_Custom1")
					or string.find(_G[k]:GetName(), "ActionButton_Custom2Icon") or string.find(_G[k]:GetName(), "ActionButton_Custom2") 
					or string.find(_G[k]:GetName(), "ActionButton_Custom3Icon") or string.find(_G[k]:GetName(), "ActionButton_Custom3")
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_1Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_1NormalTexture") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_2Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_2NormalTexture") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_3Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_3NormalTexture") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_4Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_4NormalTexture") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_5Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_5NormalTexture") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6NormalTexture")
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_1Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_1") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_2Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_2") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_3Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_3") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_4Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_4") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_5Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_5") 
					or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6Icon") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6")
					or string.find(_G[k]:GetName(), "Wc3_UI_xpProgBarRested") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6")
					or string.find(_G[k]:GetName(), "Wc3_UI_xpProgBar") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6")
					or string.find(_G[k]:GetName(), "WIIIUI_armorValues") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6")
					or string.find(_G[k]:GetName(), "WIIIUI_weaponIcon_1") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6")
					or string.find(_G[k]:GetName(), "WIIIUI_weaponIcon_2") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6")
					or string.find(_G[k]:GetName(), "WIIIUI_weaponIcon_3") or string.find(_G[k]:GetName(), "ActionButton_CustomInventory_6")
				) then

				else

					local currentFrame = _G[k]
					local baseScale = wc3UI_Options.base_scale
					local scale = wc3UI_Options.uiScale
					local isHidden = v["Hide"]

					WIIIUI_SetParent(currentFrame, v['ParentOf'])
					currentFrame:SetAlpha(v['Transparency'])
					currentFrame:SetWidth( (v['Width']/baseScale) * scale )
					currentFrame:SetHeight( (v['Height']/baseScale) * scale)

					if(isHidden)then
						currentFrame:Hide()
					else
						currentFrame:Show()
					end

					if(v['ParentPosOf'] and v['RelativePoint'])then
						currentFrame:SetPoint( v['Point'], v['ParentPosOf'], v['RelativePoint'], (v['PosX']/baseScale) * scale, (v['PosY']/baseScale) * scale)
					elseif(v['ParentPosOf'])then
						currentFrame:SetPoint(v['Point'], v['ParentPosOf'], (v['PosX']/baseScale) * scale, (v['PosY']/baseScale) * scale)
					else
						currentFrame:SetPoint(v['Point'], (v['PosX']/baseScale) * scale, (v['PosY']/baseScale) * scale)
					end

					if(currentFrame:GetObjectType() == "Frame" or currentFrame:GetObjectType() == "Minimap")then

						currentFrame:SetFrameStrata(v['FrameStrata'])
						currentFrame:SetFrameLevel(v['FrameLevel'])
						if(v['Backdrop'] ~= "")then
							WIIIUI_SetBackdrop(currentFrame, {bgFile = v['Backdrop']['bgFile']})
						end
						
					elseif(currentFrame:GetObjectType() == "Texture")then

						currentFrame:SetTexture(v['Texture'])
						currentFrame:SetDrawLayer(v['SetDrawLayer'])
						currentFrame:SetTexCoord(v['TexCoordLeft'], v['TexCoordRight'], v['TexCoordTop'], v['TexCoordBottom'])

					end
				end
			end
		end

		-- Minimap fix
		Minimap:SetZoom(Minimap:GetZoom()+1)
		Minimap:SetZoom(Minimap:GetZoom()-1)
	end
end


function UpdateRestedXPColor(color)

	if(color == "purple") then
		wc3UI_Options.xpRestedXpColor = {0.5, 0, 0.5, 0.5}
		xpProgBarRested:SetVertexColor(wc3UI_Options.xpRestedXpColor[1], wc3UI_Options.xpRestedXpColor[2], wc3UI_Options.xpRestedXpColor[3], wc3UI_Options.xpRestedXpColor[4]) -- purple rested 
	elseif(color == "blue") then
		wc3UI_Options.xpRestedXpColor = {0, 0, 1, 0.5}
		xpProgBarRested:SetVertexColor(wc3UI_Options.xpRestedXpColor[1], wc3UI_Options.xpRestedXpColor[2], wc3UI_Options.xpRestedXpColor[3], wc3UI_Options.xpRestedXpColor[4]) -- blue rested 
	elseif(color == "none") then
		wc3UI_Options.xpRestedXpColor = {0, 0, 0, 0}
		xpProgBarRested:SetVertexColor(wc3UI_Options.xpRestedXpColor[1], wc3UI_Options.xpRestedXpColor[2], wc3UI_Options.xpRestedXpColor[3], wc3UI_Options.xpRestedXpColor[4]) -- No rested 
	elseif(color == "custom") then
		xpProgBarRested:SetVertexColor(wc3UI_Options.xpRestedXpColor[1], wc3UI_Options.xpRestedXpColor[2], wc3UI_Options.xpRestedXpColor[3], wc3UI_Options.xpRestedXpColor[4]) -- No rested 
	end
	AlignXPBar()

end

function CustomColorPicker()

	function ShowColorPicker(r, g, b, a, changedCallback)
		ColorPickerFrame.hasOpacity, ColorPickerFrame.opacity = (a ~= nil), a;
		ColorPickerFrame.previousValues = {r,g,b,a};
		ColorPickerFrame.func, ColorPickerFrame.opacityFunc, ColorPickerFrame.cancelFunc = changedCallback, changedCallback, changedCallback;
		ColorPickerFrame:SetColorRGB(r,g,b,a);
		ColorPickerFrame:Hide(); -- Need to run the OnShow handler.
		ColorPickerFrame:Show();
	end

	ColorPickerFrame:Show()
	ColorPickerFrame:SetFrameStrata("DIALOG")

	local function myColorCallback(restore)
		local newR, newG, newB, newA;
		if restore then
		 -- The user bailed, we extract the old color from the table created by ShowColorPicker.
		 newR, newG, newB, newA = unpack(restore);
		else
		 -- Something changed
		 newA, newR, newG, newB = OpacitySliderFrame:GetValue(), ColorPickerFrame:GetColorRGB();
		end
		
		-- Update our internal storage.
		r, g, b, a = newR, newG, newB, newA;
		
		-- And update any UI elements that use this color...
		xpProgBarRested:SetVertexColor(r, g, b, a) -- No rested 
		wc3UI_Options.xpRestedXpColor = {r, g, b, a}
		UpdateRestedXPColor("custom")
	end
	r, g, b, a = wc3UI_Options.xpRestedXpColor[1], wc3UI_Options.xpRestedXpColor[2], wc3UI_Options.xpRestedXpColor[3], wc3UI_Options.xpRestedXpColor[4]
	ShowColorPicker(r, g, b, a, myColorCallback);
end

function ChangeWeaponIcon(type, iconNumber)

	local icon, weaponIconNumber

	if(type == "main") then
		icon = GetInventoryItemTexture("player", 16)
		weaponIconNumber = 16
	elseif(type == "offhand")then
		icon = GetInventoryItemTexture("player", 17)
		weaponIconNumber = 17
	elseif(type == "ranged")then
		icon = GetInventoryItemTexture("player", 18)
		weaponIconNumber = 18
	elseif(type == "ammo")then
		icon = GetInventoryItemTexture("player", 0)
		weaponIconNumber = 0
	elseif(type == "spell")then
		icon = "Interface\\Icons\\INV_Staff_07"
		weaponIconNumber = 99
	elseif(type == "heal")then
		icon = "Interface\\Icons\\Spell_Holy_Heal"
		weaponIconNumber = 98
	elseif(type == "none")then
		weaponIconNumber = "none"
	end
	weaponIcon = _G['Wc3_UI_weaponIcon_tex_'..iconNumber]
	WIIIUI_SetBackdrop(weaponIcon, {
		bgFile = (icon or "Interface\\AddOns\\WIIIUI\\art\\other\\fist" )
	})
	if(iconNumber == 1)then
		wc3UI_Options.weaponIconSelected1 = weaponIconNumber
	elseif(iconNumber == 2)then
		wc3UI_Options.weaponIconSelected2 = weaponIconNumber
	elseif(iconNumber == 3)then
		wc3UI_Options.weaponIconSelected3 = weaponIconNumber
	end
	AlignWeaponFrame(iconNumber)
end


function HideThemeButtons()

	local themeButtons = {
		"WIIIUI_menuButtonThemeHuman",
		"WIIIUI_menuButtonThemeOrc",
		"WIIIUI_menuButtonThemeUndead",
		"WIIIUI_menuButtonThemeNightElf",
		"WIIIUI_menuButtonThemeCustom1",
		"WIIIUI_menuButtonThemeCustom2",
		"WIIIUI_menuButtonThemeCustom3",
		"WIIIUI_menuButtonThemeCustom4",
		"WIIIUI_menuButtonThemeCustom5",
		"WIIIUI_menuButtonThemeCustom6",
		"WIIIUI_menuButtonThemeCustom7",
		"WIIIUI_menuButtonThemeCustom8"
	}

	for k,v in pairs(themeButtons) do
		_G[v]:Hide()
	end

end

