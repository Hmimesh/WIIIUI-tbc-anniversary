local currentCustomFrameNames = {}
local hideAllFramesEventHooked = false
local customizedFrameInputHooked = false

local UIFramesTable = {
	"ActionButton_Custom1",
	"ActionButton_Custom2",
	"ActionButton_Custom3",
	"WIIIUI_backgroundMain",
	"WIIIUI_leftpart",
	"Warcaft3_UI_xpFrame",
	"WIIIUI_weaponIcon_1",
	"WIIIUI_weaponIcon_2",
	"WIIIUI_weaponIcon_3",
	"WIIIUI_armorIcon",
	"WIIIUI_actionslotGrid",
	"WIIIUI_rightpart",

	"ActionButton_CustomInventory_1",
	"ActionButton_CustomInventory_2",
	"ActionButton_CustomInventory_3",
	"ActionButton_CustomInventory_4",
	"ActionButton_CustomInventory_5",
	"ActionButton_CustomInventory_6",

	"WIIIUI_texts"
}

local editBoxFramesTable = {
	"ParentOf",
	"ParentPosOf",
	"Point",
	"PosX",
	"PosY",
	"RelativePoint",
	"Width",
	"Height",
	"Transparency",
	"FrameStrata",
	"FrameLevel",
	"Backdrop",
	"Texture",
	"SetDrawLayer",
	"TexCoordLeft",
	"TexCoordRight",
	"TexCoordTop",
	"TexCoordBottom",
	"Hide"
}

local middleFillerWidthOffsetMin = -120
local middleFillerWidthOffsetMax = 120

function NormalizeMiddleFillerWidthOffset(number)
	local offset = tonumber(number)

	if(offset == nil)then
		offset = tonumber(wc3UI_Options and wc3UI_Options.middleFillerWidthOffset) or 0
	end

	if(offset >= 0)then
		offset = math.floor(offset + 0.5)
	else
		offset = math.ceil(offset - 0.5)
	end

	if(offset < middleFillerWidthOffsetMin)then
		offset = middleFillerWidthOffsetMin
	elseif(offset > middleFillerWidthOffsetMax)then
		offset = middleFillerWidthOffsetMax
	end

	return offset
end

local function UpdateMiddleFillerWidthSliderValue(slider, value)
	if(not slider or not slider.valueText)then
		return
	end

	slider.valueText:SetText("Offset: "..tostring(NormalizeMiddleFillerWidthOffset(value)))
end

local function EnsureMiddleFillerWidthSlider()
	if(not WIIIUI_menu or not WIIIUI_Config_RightPartWidth)then
		return nil
	end

	local slider = _G['WIIIUI_Config_MiddleFillerWidthSlider']
	if(slider)then
		return slider
	end

	slider = CreateFrame("Slider", "WIIIUI_Config_MiddleFillerWidthSlider", WIIIUI_menu)
	slider:SetWidth(150)
	slider:SetHeight(16)
	slider:SetPoint("TOPLEFT", WIIIUI_Config_RightPartWidth, "BOTTOMLEFT", 8, -28)
	slider:SetOrientation("HORIZONTAL")
	slider:SetMinMaxValues(middleFillerWidthOffsetMin, middleFillerWidthOffsetMax)
	slider:SetValueStep(1)
	slider:EnableMouseWheel(true)

	local background = slider:CreateTexture(nil, "BACKGROUND")
	background:SetTexture("Interface\\Buttons\\UI-SliderBar-Background")
	background:SetPoint("LEFT", slider, "LEFT", 0, 0)
	background:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
	background:SetHeight(8)
	slider.background = background

	slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
	if(slider.GetThumbTexture)then
		local thumbTexture = slider:GetThumbTexture()
		if(thumbTexture)then
			thumbTexture:SetWidth(16)
			thumbTexture:SetHeight(24)
		end
	end

	local label = WIIIUI_menu:CreateFontString("WIIIUI_menuMiddleFillerWidthText", "ARTWORK", "GameFontNormal")
	label:SetText("Middle filler width")
	label:SetPoint("BOTTOMLEFT", slider, "TOPLEFT", -8, 8)
	slider.label = label

	local valueText = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	valueText:SetPoint("TOP", slider, "BOTTOM", 0, -2)
	slider.valueText = valueText

	local lowText = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	lowText:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 0, -2)
	lowText:SetText(tostring(middleFillerWidthOffsetMin))
	slider.lowText = lowText

	local highText = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	highText:SetPoint("TOPRIGHT", slider, "BOTTOMRIGHT", 0, -2)
	highText:SetText(tostring(middleFillerWidthOffsetMax))
	slider.highText = highText

	slider:SetScript("OnValueChanged", function(self, value)
		value = NormalizeMiddleFillerWidthOffset(value)
		UpdateMiddleFillerWidthSliderValue(self, value)

		if(self.syncingValue)then
			return
		end

		wc3UI_Options.middleFillerWidthOffset = value

		if(wc3UI_Options.ultraWide or wc3UI_Options.centerSlim or wc3UI_Options.centerSlimNoInv)then
			RefreshUltraWideLayout()
		else
			AlignUI()
		end
	end)

	slider:SetScript("OnMouseWheel", function(self, delta)
		self:SetValue(NormalizeMiddleFillerWidthOffset(self:GetValue() + delta))
	end)

	return slider
end

local function HasCustomizeThemeData()
	local options = wc3UI_Options
	local theme = options and options.theme and tostring(options.theme)

	if(not theme or not options or not options.base_settings or not options.edit_theme_settings)then
		return false
	end

	return options.base_settings[theme] ~= nil and options.edit_theme_settings[theme] ~= nil
end

local function IsCustomizeSetupPending()
	return WIIIUI_ForceReload and WIIIUI_ForceReload.IsVisible and WIIIUI_ForceReload:IsVisible()
end

local function SetCustomizeEditBoxEscapeHandler(frame)
	if not frame or (type(frame.GetObjectType) == "function" and frame:GetObjectType() == "CheckButton") then
		return
	end

	WIIIUI_SetScript(frame, "OnEscapePressed", function()
		this:ClearFocus()
		WIIIUI_menu:Hide()
	end)
end

local function HookCustomizeEditBoxEscapes(number)
	for _, frameSuffix in ipairs(editBoxFramesTable) do
		SetCustomizeEditBoxEscapeHandler(_G["EditBox_"..number.."_"..frameSuffix])
	end
end

local function HideMenuStandaloneFrames()
	if WIIIUI_generalTab then
		WIIIUI_generalTab:Hide()
	end

	if WIIIUI_customizeTab then
		WIIIUI_customizeTab:Hide()
	end

	WIIIUI_ResetFrameInput(WIIIUI_customizedMainFrame)

	if WIIIUI_customizedMainFrame then
		WIIIUI_customizedMainFrame:Hide()
	end
end

local GENERAL_MENU_EDITBOX_NAMES = {
	"WIIIUI_menuEditboxUIScale",
	"WIIIUI_menuEditboxExtendBottomRight",
	"WIIIUI_menuEditboxPortraitHorizontal",
	"WIIIUI_menuEditboxPortraitVertical",
	"WIIIUI_menuEditboxPortraitScale",
	"WIIIUI_Config_RightPartWidth",
	"WIIIUI_menuEditboxCastbarAlignment",
	"WIIIUI_menuEditboxHPThreshold"
}

local function PrepareGeneralMenuEditBox(editBox)
	if not editBox then
		return
	end

	if(type(editBox.SetAutoFocus) == "function")then
		editBox:SetAutoFocus(false)
	end
	if(type(editBox.EnableMouse) == "function")then
		editBox:EnableMouse(true)
	end
	if(type(editBox.EnableKeyboard) == "function")then
		editBox:EnableKeyboard(true)
	end
	if(type(editBox.SetPropagateKeyboardInput) == "function")then
		editBox:SetPropagateKeyboardInput(false)
	end
	if(type(editBox.EnableMouseWheel) == "function")then
		editBox:EnableMouseWheel(true)
	end

	if(editBox.HookScript and not editBox.WIIIUIGeneralMenuInputHooked)then
		editBox:HookScript("OnMouseDown", function(self)
			if(WIIIUI_menu and WIIIUI_menu.StopMovingOrSizing)then
				WIIIUI_menu:StopMovingOrSizing()
			end
			if(self.SetFocus)then
				self:SetFocus()
			end
			if(self.HighlightText)then
				self:HighlightText()
			end
		end)
		editBox:HookScript("OnEditFocusGained", function(self)
			if(type(self.EnableKeyboard) == "function")then
				self:EnableKeyboard(true)
			end
			if(type(self.SetPropagateKeyboardInput) == "function")then
				self:SetPropagateKeyboardInput(false)
			end
		end)
		editBox:HookScript("OnEditFocusLost", function(self)
			if(self.HighlightText)then
				self:HighlightText(0, 0)
			end
		end)
		editBox.WIIIUIGeneralMenuInputHooked = true
	end
end

local function PrepareGeneralMenuEditBoxes()
	for _, editBoxName in ipairs(GENERAL_MENU_EDITBOX_NAMES) do
		PrepareGeneralMenuEditBox(_G[editBoxName])
	end
end

function WIIIUI_ResetMenuToGeneralTab()
	if type(GeneralTab_Clicked) ~= "function" or not WIIIUI_menu then
		return
	end

	GeneralTab_Clicked()
end

function WIIIUI_HandleMenuHide()
	HideMenuStandaloneFrames()
end

function HideAllFramesEvent()
	if hideAllFramesEventHooked or not WIIIUI_menu or type(WIIIUI_menu.HookScript) ~= "function" then
		return
	end

	hideAllFramesEventHooked = true
	WIIIUI_menu:HookScript("OnHide", WIIIUI_HandleMenuHide)
end

-- Aligns our menu tabs
function AlignTabs()
	WIIIUI_generalTab:SetPoint("TOPLEFT", WIIIUI_menu, "TOPLEFT", 0, 28)
	WIIIUI_generalTab:SetFrameLevel(500)

	WIIIUI_customizeTab:SetPoint("TOPLEFT", WIIIUI_menu, "TOPLEFT", 90, 28)
	WIIIUI_customizeTab:SetFrameLevel(0)
end

-- Create Customized parent frame
function InitiateParentFrame()
	WIIIUI_customizedMainFrame:Hide()
	WIIIUI_customizedMainFrame:SetPoint("TOPLEFT", WIIIUI_menu, "TOPLEFT", 10, -10)

	if customizedFrameInputHooked or not WIIIUI_customizedMainFrame or type(WIIIUI_customizedMainFrame.HookScript) ~= "function" then
		return
	end

	customizedFrameInputHooked = true
	WIIIUI_customizedMainFrame:HookScript("OnShow", function(self)
		WIIIUI_ResetFrameInput(self)
	end)
	WIIIUI_customizedMainFrame:HookScript("OnHide", function(self)
		WIIIUI_ResetFrameInput(self)
	end)
end

function GeneralTab_Clicked()

	WIIIUI_menu:SetWidth(650)
	WIIIUI_menu:SetHeight(600)
	WIIIUI_menuButtonApply:ClearAllPoints()
	WIIIUI_menuButtonApply:SetPoint("BOTTOMRIGHT", WIIIUI_menu, "BOTTOMRIGHT", -20, 21)

	WIIIUI_generalTab:SetFrameLevel(500)
	WIIIUI_customizeTab:SetFrameLevel(0)
	WIIIUI_customizedMainFrame:Hide()

	-- Show frames from General tab
	local children = { WIIIUI_menu:GetChildren() }
	for i, child in ipairs(children) do
		child:Show()
	end

	local children = { WIIIUI_menu:GetRegions() }
	for i, child in ipairs(children) do
		
		if(not child:GetName())then
			break
		end
		child:Show()
	end

	if(wc3UI_Options.EnableCustomize)then
		HideThemeButtons()
		WIIIUI_menuEnableCustomizeDisabledText:Show()
	else
		WIIIUI_menuEnableCustomizeDisabledText:Hide()
	end

	PrepareGeneralMenuEditBoxes()
end

function CustomizeTab_Clicked()

	if(not wc3UI_Options.EnableCustomize)then
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE CHECK THE \"Enable customize settings\" OPTION TO ACCESS THIS TAB.")
		GeneralTab_Clicked()
		return
	end

	if(not HasCustomizeThemeData() or IsCustomizeSetupPending())then
		WIIIUI_menuEnableCustomizeDisabledText:SetText("No customize data detected for this theme. Reload once to set it up.")
		WIIIUI_menuEnableCustomizeDisabledText:Show()
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - NO CUSTOMIZE DATA DETECTED FOR THIS THEME. PLEASE RELOAD UI ONCE TO SET IT UP.")
		GeneralTab_Clicked()
		return
	end

	WIIIUI_menu:SetWidth(680)
	WIIIUI_menu:SetHeight(690)
	WIIIUI_menuButtonApply:ClearAllPoints()
	WIIIUI_menuButtonApply:SetPoint("TOPRIGHT", WIIIUI_menu, "TOPRIGHT", -20, -10)

	WIIIUI_generalTab:SetFrameLevel(0)
	WIIIUI_customizeTab:SetFrameLevel(500)

	WIIIUI_customizedMainFrame:Show()
	-- Hide frames from General tab
	local children = { WIIIUI_menu:GetChildren() }
	for i, child in ipairs(children) do
		if string.find(child:GetName(), "CloseButton") or string.find(child:GetName(), "ButtonApply") then
			child:Show()
		else
			child:Hide()
		end
	end

	local children = { WIIIUI_menu:GetRegions() }
	for i, child in ipairs(children) do
		
		if(not child:GetName())then
			break
		end
		child:Hide()
	end
	CreateCustomizedFrames()
end

function CustomizationInfo()

	local headingColor = "|cffFFFF00" -- yellow
	local descriptionColor = "|cffffffff" -- White

	local text = "Description:"
	.."\n\n"..headingColor.."Parent of: "..descriptionColor.."The frames parent, if parent becomes hidden then this becomes hidden as well. "
	.."\n\n"..headingColor.."Parent Position of: "..descriptionColor.."What frame the frame's position is based of."
	.."\n\n"..headingColor.."Hide: "..descriptionColor.."Check to hide frame, uncheck to show frame"
	.."\n\n"..headingColor.."Point: "..descriptionColor.."Anchor point. Point of the object to adjust based on the anchor.\nOptions: TOPLEFT, TOP, TOPRIGHT, LEFT, CENTER, RIGHT, BOTTOMLEFT, BOTTOM, BOTTOMRIGHT"
	.."\n\n"..headingColor.."Pos X: "..descriptionColor.."Move frame based on parent position in horizontal line.\nExample: -5 or 20"
	.."\n\n"..headingColor.."Pos Y: "..descriptionColor.."Move frame based on parent position in vertical line.\nExample: -5 or 20"
	.."\n\n"..headingColor.."Relative to: "..descriptionColor.."Point of the relativeFrame to attach point of frame to.\nOptions: TOPLEFT, TOP, TOPRIGHT, LEFT, CENTER, RIGHT, BOTTOMLEFT, BOTTOM, BOTTOMRIGHT"
	.."\n\n"..headingColor.."Width: "..descriptionColor.."Width, decimals can also be used"
	.."\n\n"..headingColor.."Height: "..descriptionColor.."Height, decimals can also be used"
	.."\n\n"..headingColor.."Transparency: "..descriptionColor.."From 0-1 where 0 is 100% transparency.\nExample: 0.53"
	.."\n\n"..headingColor.."Frame strata: "..descriptionColor.."In what strata the frame is stacked.\nOptions in order low to high: BACKGROUND, LOW, MEDIUM, HIGH, DIALOG, FULLSCREEN, FULLSCREEN_DIALOG, TOOLTIP"
	.."\n\n"..headingColor.."Frame level: "..descriptionColor.."Where the frame is stacked within the frame strata. Value 0 to 10000"
	.."\n\n"..headingColor.."Backdrop: "..descriptionColor.."What backdrop image to use based on filepath.\nExample: Interface\\Addons\\WIIIUI\\art\\other\\golden_frame"
	.."\n\n"..headingColor.."Texture path: "..descriptionColor.."What image to use for the texture frame based on filepath.\nExample: Interface\\Addons\\WIIIUI\\art\\other\\black_background"
	.."\n\n"..headingColor.."Draw layer: "..descriptionColor.."What draw layer the image will be displayed in the current parent frame's frame strata and frame level.\nOptions: BACKGROUND, BORDER, ARTWORK, OVERLAY, HIGHLIGHT"
	.."\n\n"..headingColor.."Tex coords: "..descriptionColor.."What part of the texture that should be shown. Value 0-1.\nExample: left: 0, right: 0.5, top: 0, bottom: 1, will show left half of the image"

	WIIIUI_CustomizeInfoText:SetText(text)
	WIIIUI_CustomizeInfoText:SetPoint("BOTTOMLEFT", WIIIUI_CustomizeInfo, "BOTTOMLEFT", 20, 0)
	WIIIUI_CustomizeInfoText:SetJustifyV("TOP");
	WIIIUI_CustomizeInfoText:SetJustifyH("LEFT");
end

function CreateCustomizedFrames()

	local type
	local point, relativeTo, relativePoint, xOfs, yOfs, relativeName
	local widht, height, transparency
	local strata, frameLevel
	local backdrop, texture, draw
	local texLeft, texRight, texTop, texBottom
	local heightRow = 0
	local moveX = -5
	local UIObjectsTable = {}

	function CreateOptionFrames(count)
		
		function CreateEditBoxFrames(name, number)

			currentCustomFrameNames[number] = name

			-- Parent of
			if(not _G["EditBox_"..number.."_ParentOf"])then
				currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_ParentOf", WIIIUI_customizedMainFrame, "InputBoxTemplate")
				currentEditBox.title = currentEditBox:CreateFontString("", "OVERLAY");
				currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");

				currentEditBox:SetScript("OnEnterPressed", function()
					UpdateCustomThemeSettings()
					ApplyCustomThemeOptions()
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_ParentOf"]
			end
			currentEditBox:SetHeight(40)
			currentEditBox:SetWidth(250)
			currentEditBox:SetPoint("TOPLEFT", 28 + moveX, -30 + (-heightRow) )
			currentEditBox:SetScript("OnEscapePressed", function()
				this:ClearFocus()
				WIIIUI_menu:Hide()
			end)
			currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['ParentOf'])

			-- Frame name we are editing
			currentEditBox.title:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.title:SetPoint("TOPLEFT", -3 + moveX, 18)	
			currentEditBox.title:SetText("|c00FFFF00"..name)

			currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
			currentEditBox.text:SetText("Parent of")

			currentEditBox:Show()
			currentEditBox.title:Show()
			currentEditBox.text:Show()

			if(true)then
				-- Parent pos of
				if(not _G["EditBox_"..number.."_ParentPosOf"])then
					currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_ParentPosOf", WIIIUI_customizedMainFrame, "InputBoxTemplate")
					currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
					currentEditBox:SetScript("OnEnterPressed", function()
						UpdateCustomThemeSettings()
						ApplyCustomThemeOptions()
					end)
				else
					currentEditBox = _G["EditBox_"..number.."_ParentPosOf"]
				end
				currentEditBox:SetHeight(40)
				currentEditBox:SetWidth(250)
				currentEditBox:SetPoint("TOPLEFT", 298 + moveX, -30 + (-heightRow) )
				currentEditBox:SetScript("OnEscapePressed", function()
					this:ClearFocus()
					WIIIUI_menu:Hide()
				end)
				currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
				currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
				currentEditBox.text:SetText("Parent Position of")

				currentEditBox:Show()
				currentEditBox.text:Show()

				currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['ParentPosOf'])
				
			end

			-- Hide
			if(not _G["EditBox_"..number.."_Hide"])then
				currentEditBox = CreateFrame("CheckButton", "EditBox_"..number.."_Hide", WIIIUI_customizedMainFrame, "WIIIUI_OptionsCheckButtonTemplate")
				_G["EditBox_"..number.."_HideText"]:SetText("Hide")
				currentEditBox:SetScript("OnMouseUp", function()

					currentEditBox:SetScript("OnUpdate", function()

						currentEditBox:SetScript("OnUpdate", nil)
						UpdateCustomThemeSettings()
						ApplyCustomThemeOptions()

					end)
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_Hide"]
			end

			if(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Hide'])then
				currentEditBox:SetChecked(true)
			else
				currentEditBox:SetChecked(false)
			end
			currentEditBox:SetPoint("TOPLEFT", 560 + moveX, -34 + (-heightRow) )
			currentEditBox:Show()

			-- Relative to (Point)
			if(not _G["EditBox_"..number.."_Point"])then
				currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_Point", WIIIUI_customizedMainFrame, "InputBoxTemplate")
				currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
				currentEditBox:SetScript("OnEnterPressed", function()
					UpdateCustomThemeSettings()
					ApplyCustomThemeOptions()
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_Point"]
			end
			currentEditBox:SetHeight(40)
			currentEditBox:SetWidth(110)
			currentEditBox:SetPoint("TOPLEFT", 28 + moveX, -70 + (-heightRow) )
			currentEditBox:SetScript("OnEscapePressed", function()
				this:ClearFocus()
				WIIIUI_menu:Hide()
			end)
			currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
			currentEditBox.text:SetText("Point")
			currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Point'])

			currentEditBox:Show()
			currentEditBox.text:Show()

			-- Pos X
			if(not _G["EditBox_"..number.."_PosX"])then
				currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_PosX", WIIIUI_customizedMainFrame, "InputBoxTemplate")
				currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
				currentEditBox:SetScript("OnEnterPressed", function()
					UpdateCustomThemeSettings()
					ApplyCustomThemeOptions()
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_PosX"]
			end
			currentEditBox:SetHeight(40)
			currentEditBox:SetWidth(55)
			currentEditBox:SetPoint("TOPLEFT", 150 + moveX, -70 + (-heightRow) )
			currentEditBox:SetScript("OnEscapePressed", function()
				this:ClearFocus()
				WIIIUI_menu:Hide()
			end)
			currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
			currentEditBox.text:SetText("Pos X")
			xOfs = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['PosX']
			if(xOfs)then
				xOfs = string.format("%.1f", xOfs)	
				currentEditBox:SetText(xOfs)
			end
			currentEditBox:Show()
			currentEditBox.text:Show()

			-- Pos Y
			if(not _G["EditBox_"..number.."_PosY"])then
				currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_PosY", WIIIUI_customizedMainFrame, "InputBoxTemplate")
				currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
				currentEditBox:SetScript("OnEnterPressed", function()
					UpdateCustomThemeSettings()
					ApplyCustomThemeOptions()
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_PosY"]
			end
			currentEditBox:SetHeight(40)
			currentEditBox:SetWidth(55)
			currentEditBox:SetPoint("TOPLEFT", 220 + moveX, -70 + (-heightRow) )
			currentEditBox:SetScript("OnEscapePressed", function()
				this:ClearFocus()
				WIIIUI_menu:Hide()
			end)
			currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
			currentEditBox.text:SetText("Pos Y")
			yOfs = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['PosY']
			if(yOfs)then
				yOfs = string.format("%.1f", yOfs)	
				currentEditBox:SetText(yOfs)
			end
			currentEditBox:Show()
			currentEditBox.text:Show()

			-- Relative point
			if(not _G["EditBox_"..number.."_RelativePoint"])then
				currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_RelativePoint", WIIIUI_customizedMainFrame, "InputBoxTemplate")
				currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
				currentEditBox:SetScript("OnEnterPressed", function()
					UpdateCustomThemeSettings()
					ApplyCustomThemeOptions()
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_RelativePoint"]
			end
			currentEditBox:SetHeight(40)
			currentEditBox:SetWidth(110)
			currentEditBox:SetPoint("TOPLEFT", 298 + moveX, -70 + (-heightRow) )
			currentEditBox:SetScript("OnEscapePressed", function()
				this:ClearFocus()
				WIIIUI_menu:Hide()
			end)
			currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
			currentEditBox.text:SetText("Relative to")
			currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['RelativePoint'])

			currentEditBox:Show()
			currentEditBox.text:Show()

			-- Width
			if(not _G["EditBox_"..number.."_Width"])then
				currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_Width", WIIIUI_customizedMainFrame, "InputBoxTemplate")
				currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
				currentEditBox:SetScript("OnEnterPressed", function()
					UpdateCustomThemeSettings()
					ApplyCustomThemeOptions()
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_Width"]
			end
			currentEditBox:SetHeight(40)
			currentEditBox:SetWidth(55)
			currentEditBox:SetPoint("TOPLEFT", 28 + moveX, -110 + (-heightRow) )
			currentEditBox:SetScript("OnEscapePressed", function()
				this:ClearFocus()
				WIIIUI_menu:Hide()
			end)
			currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
			currentEditBox.text:SetText("Width")
			width = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Width']
			if(width)then
				width = string.format("%.1f", width)	
				currentEditBox:SetText(width)
			end
			currentEditBox:Show()
			currentEditBox.text:Show()

			-- Height
			if(not _G["EditBox_"..number.."_Height"])then
				currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_Height", WIIIUI_customizedMainFrame, "InputBoxTemplate")
				currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
				currentEditBox:SetScript("OnEnterPressed", function()
					UpdateCustomThemeSettings()
					ApplyCustomThemeOptions()
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_Height"]
			end
			currentEditBox:SetHeight(40)
			currentEditBox:SetWidth(55)
			currentEditBox:SetPoint("TOPLEFT", 106 + moveX, -110 + (-heightRow) )
			currentEditBox:SetScript("OnEscapePressed", function()
				this:ClearFocus()
				WIIIUI_menu:Hide()
			end)
			currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
			currentEditBox.text:SetText("Height")
			height = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Height']
			if(height)then
				height = string.format("%.1f", height)	
				currentEditBox:SetText(height)
			end
			currentEditBox:Show()
			currentEditBox.text:Show()

			-- Transparency
			if(not _G["EditBox_"..number.."_Transparency"])then
				currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_Transparency", WIIIUI_customizedMainFrame, "InputBoxTemplate")
				currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
				currentEditBox:SetScript("OnEnterPressed", function()
					UpdateCustomThemeSettings()
					ApplyCustomThemeOptions()
				end)
			else
				currentEditBox = _G["EditBox_"..number.."_Transparency"]
			end
			currentEditBox:SetHeight(40)
			currentEditBox:SetWidth(80)
			currentEditBox:SetPoint("TOPLEFT", 184 + moveX, -110 + (-heightRow) )
			currentEditBox:SetScript("OnEscapePressed", function()
				this:ClearFocus()
				WIIIUI_menu:Hide()
			end)
			currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
			currentEditBox.text:SetText("Transparency")
			currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Transparency'])

			currentEditBox:Show()
			currentEditBox.text:Show()

			type = _G[name]:GetObjectType()

			if(type)then

				-- Frame
				if(_G["EditBox_"..number.."_FrameStrata"])then
					_G["EditBox_"..number.."_FrameStrata"]:Hide()
				end
				if(_G["EditBox_"..number.."_FrameLevel"])then
					_G["EditBox_"..number.."_FrameLevel"]:Hide()
				end
				if(_G["EditBox_"..number.."_Backdrop"])then
					_G["EditBox_"..number.."_Backdrop"]:Hide()
				end

				-- Texture
				if(_G["EditBox_"..number.."_Texture"])then
					_G["EditBox_"..number.."_Texture"]:Hide()
				end
				if(_G["EditBox_"..number.."_SetDrawLayer"])then
					_G["EditBox_"..number.."_SetDrawLayer"]:Hide()
				end
				if(_G["EditBox_"..number.."_TexCoordLeft"])then
					_G["EditBox_"..number.."_TexCoordLeft"]:Hide()
				end
				if(_G["EditBox_"..number.."_TexCoordRight"])then
					_G["EditBox_"..number.."_TexCoordRight"]:Hide()
				end
				if(_G["EditBox_"..number.."_TexCoordTop"])then
					_G["EditBox_"..number.."_TexCoordTop"]:Hide()
				end
				if(_G["EditBox_"..number.."_TexCoordBottom"])then
					_G["EditBox_"..number.."_TexCoordBottom"]:Hide()
				end
				
				if(type == "Frame" or type == "Minimap")then
					
					-- Frame Strata
					if(not _G["EditBox_"..number.."_FrameStrata"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_FrameStrata", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_FrameStrata"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(150)
					currentEditBox:SetPoint("TOPLEFT", 300 + moveX, -110 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Frame strata")
					currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['FrameStrata'])

					currentEditBox:Show()
					currentEditBox.text:Show()

					-- Frame level
					if(not _G["EditBox_"..number.."_FrameLevel"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_FrameLevel", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_FrameLevel"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(80)
					currentEditBox:SetPoint("TOPLEFT", 460 + moveX, -110 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Frame level")
					currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['FrameLevel'])

					currentEditBox:Show()
					currentEditBox.text:Show()

					-- Backdrop
					if(not _G["EditBox_"..number.."_Backdrop"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_Backdrop", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_Backdrop"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(500)
					currentEditBox:SetPoint("TOPLEFT", 28 + moveX, -150 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Backdrop")
					backdrop = nil
					if(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Backdrop'])then
						backdrop = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Backdrop']['bgFile']
					end
					if(backdrop)then
						currentEditBox:SetText(backdrop)
					end


					currentEditBox:Show()
					currentEditBox.text:Show()
					
				elseif(type == "Texture")then

					-- Texture
					if(not _G["EditBox_"..number.."_Texture"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_Texture", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_Texture"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(500)
					currentEditBox:SetPoint("TOPLEFT", 28 + moveX, -150 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Texture path")
					texture = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Texture']
					if(texture) then
						currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['Texture'])
					end

					currentEditBox:Show()
					currentEditBox.text:Show()

					-- SetDrawLayer
					if(not _G["EditBox_"..number.."_SetDrawLayer"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_SetDrawLayer", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_SetDrawLayer"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(100)
					currentEditBox:SetPoint("TOPLEFT", 28 + moveX, -190 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Draw layer")
					currentEditBox:SetText(wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['SetDrawLayer'])

					currentEditBox:Show()
					currentEditBox.text:Show()

					-- TexCoord left
					if(not _G["EditBox_"..number.."_TexCoordLeft"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_TexCoordLeft", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_TexCoordLeft"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(123)
					currentEditBox:SetPoint("TOPLEFT", 136 + moveX, -190 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Tex coord left")
					texLeft = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['TexCoordLeft']
					if(texLeft)then
						texLeft = string.format("%.15f", texLeft)
						currentEditBox:SetText(texLeft)
					end
					currentEditBox:Show()
					currentEditBox.text:Show()

					-- TexCoord right
					if(not _G["EditBox_"..number.."_TexCoordRight"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_TexCoordRight", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_TexCoordRight"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(123)
					currentEditBox:SetPoint("TOPLEFT", 265 + moveX, -190 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Tex coord right")
					texRight = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['TexCoordRight']
					if(texRight)then
						texRight = string.format("%.15f", texRight)
						currentEditBox:SetText(texRight)
					end
					currentEditBox:Show()
					currentEditBox.text:Show()

					-- TexCoord top
					if(not _G["EditBox_"..number.."_TexCoordTop"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_TexCoordTop", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_TexCoordTop"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(123)
					currentEditBox:SetPoint("TOPLEFT", 395 + moveX, -190 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Tex coord top")
					texTop = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['TexCoordTop']
					if(texTop)then
						texTop = string.format("%.15f", texTop)
						currentEditBox:SetText(texTop)
					end
					currentEditBox:Show()
					currentEditBox.text:Show()

					-- TexCoord bottom
					if(not _G["EditBox_"..number.."_TexCoordBottom"])then
						currentEditBox = CreateFrame("EditBox", "EditBox_"..number.."_TexCoordBottom", WIIIUI_customizedMainFrame, "InputBoxTemplate")
						currentEditBox.text = currentEditBox:CreateFontString("", "OVERLAY");
						currentEditBox:SetScript("OnEnterPressed", function()
							UpdateCustomThemeSettings()
							ApplyCustomThemeOptions()
						end)
					else
						currentEditBox = _G["EditBox_"..number.."_TexCoordBottom"]
					end
					currentEditBox:SetHeight(40)
					currentEditBox:SetWidth(123)
					currentEditBox:SetPoint("TOPLEFT", 525 + moveX, -190 + (-heightRow) )
					currentEditBox:SetScript("OnEscapePressed", function()
						this:ClearFocus()
						WIIIUI_menu:Hide()
					end)
					currentEditBox.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
					currentEditBox.text:SetPoint("TOPLEFT", -3 + moveX, 4)
					currentEditBox.text:SetText("Tex coord bottom")
					texBottom = wc3UI_Options.edit_theme_settings[wc3UI_Options.theme][name]['TexCoordBottom']
					if(texBottom)then
						texBottom = string.format("%.15f", texBottom)
						currentEditBox:SetText(texBottom)
					end
					currentEditBox:Show()
					currentEditBox.text:Show()

				end
			end

			HookCustomizeEditBoxEscapes(number)

			if(type)then
				if(type == "Frame" or type == "Minimap")then
					heightRow = heightRow + 178
				elseif(type == "CheckButton")then
					heightRow = heightRow + 138
				elseif(type == "Texture")then
					heightRow = heightRow + 220
				else
					heightRow = heightRow + 138
				end
			end

		end

		count = 0
		for i, frame in ipairs(UIObjectsTable) do

			CreateEditBoxFrames(frame, count)
			count = count + 1
			if(count == 3)then
				break
			end
		end

	end
	
	if(true)then
		
		local count = 0
		-- Count all frames
		for i, frame in ipairs(UIFramesTable) do

			count = count + 1
			table.insert(UIObjectsTable, frame)

			children = { _G[frame]:GetChildren() }
			if(children)then
				for i, child in ipairs(children) do
					if(child:GetName())then

						if( string.find(child:GetName(), "Wc3_UI_weaponIcon_tex_") or string.find(child:GetName(), "Wc3_UI_armorIcon_tex")) then

						else
							count = count + 1
							table.insert(UIObjectsTable, child:GetName())
						end
						
					end
				end
			end

			children = { _G[frame]:GetRegions() }
			if(children)then
				for i, child in ipairs(children) do
					if(child:GetName())then

						if( string.find(child:GetName(), "ActionButton_Custom1Icon") or string.find(child:GetName(), "ActionButton_Custom1NormalTexture")
							or string.find(child:GetName(), "ActionButton_Custom2Icon") or string.find(child:GetName(), "ActionButton_Custom2NormalTexture") 
							or string.find(child:GetName(), "ActionButton_Custom3Icon") or string.find(child:GetName(), "ActionButton_Custom3NormalTexture")
							or string.find(child:GetName(), "ActionButton_CustomInventory_1Icon") or string.find(child:GetName(), "ActionButton_CustomInventory_1NormalTexture") 
							or string.find(child:GetName(), "ActionButton_CustomInventory_2Icon") or string.find(child:GetName(), "ActionButton_CustomInventory_2NormalTexture") 
							or string.find(child:GetName(), "ActionButton_CustomInventory_3Icon") or string.find(child:GetName(), "ActionButton_CustomInventory_3NormalTexture") 
							or string.find(child:GetName(), "ActionButton_CustomInventory_4Icon") or string.find(child:GetName(), "ActionButton_CustomInventory_4NormalTexture") 
							or string.find(child:GetName(), "ActionButton_CustomInventory_5Icon") or string.find(child:GetName(), "ActionButton_CustomInventory_5NormalTexture") 
							or string.find(child:GetName(), "ActionButton_CustomInventory_6Icon") or string.find(child:GetName(), "ActionButton_CustomInventory_6NormalTexture") 
						) then

						else
							count = count + 1
							table.insert(UIObjectsTable, child:GetName())
						end
					end
				end
			end

		end

		count = count + 4
		table.insert(UIObjectsTable, "Minimap")
		table.insert(UIObjectsTable, "MinimapZoneTextButton")
		table.insert(UIObjectsTable, "GameTimeFrame")
		table.insert(UIObjectsTable, "ShapeshiftButton1")

		if( not wc3UI_Options['base_settings'] )then
			wc3UI_Options['base_settings'] = {}
		end

		if(not wc3UI_Options.base_scale)then
			wc3UI_Options.base_scale = wc3UI_Options.uiScale
		end
		
		if( not wc3UI_Options.edit_theme_settings )then
			wc3UI_Options.edit_theme_settings = {}
		end

		if(not WIIIUI_customizedMainFrame.text)then
			WIIIUI_customizedMainFrame.text = WIIIUI_customizedMainFrame:CreateFontString("", "OVERLAY");
			WIIIUI_customizedMainFrame.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
			WIIIUI_customizedMainFrame.text:SetPoint("TOPRIGHT", -233, -5)
			WIIIUI_customizedMainFrame.text:SetText("|c00FF9922Click 3 times fast to reset")
		end
		

		-- generate tables with data, one with base values and one for editing
		if( not wc3UI_Options['base_settings'][wc3UI_Options.theme] ) then -- only generate once

			local parentName, relToName, frameStrata, frameLevel, backdrop
			local tempTable = {}
			local newTable = {}
			local data

			for i, frame in ipairs(UIObjectsTable) do
				
				local currentObject = _G[frame]
				local point, relTo, relPoint, xOfs, yOfs = currentObject:GetPoint()
				local isHidden

				if(currentObject:GetParent())then
					parentName = currentObject:GetParent():GetName()
				else
					parentName = ""
				end

				if(currentObject:IsVisible())then
					isHidden = false
				else
					isHidden = true
				end

				data = {
					['name'] = frame,
					['ParentOf'] = parentName,
					['ParentPosOf'] = relTo:GetName(),
					['Point'] = point,
					['PosX'] = xOfs,
					['PosY'] = yOfs,
					['RelativePoint'] = relPoint,
					['Width'] = currentObject:GetWidth(),
					['Height'] = currentObject:GetHeight(),
					['Transparency'] = currentObject:GetAlpha(),
					['Hide'] = isHidden
				}
				
				if(currentObject:GetObjectType() == "Frame" or currentObject:GetObjectType() == "Minimap")then

					data['FrameStrata'] = currentObject:GetFrameStrata()
					data['FrameLevel'] = currentObject:GetFrameLevel()
						data['Backdrop'] = WIIIUI_GetBackdrop(currentObject)
					if(not data['Backdrop'] or data['Backdrop'] == "")then
						data['Backdrop'] = {
							['bgFile'] = ""
						}
					end

				elseif(currentObject:GetObjectType() == "Texture")then

					data['Texture'] = currentObject:GetTexture()					
					data['SetDrawLayer'] = currentObject:GetDrawLayer()
										
					local ULx,ULy,LLx,LLy,URx,URy,LRx,LRy = currentObject:GetTexCoord()
					data['TexCoordLeft'] = ULx
					data['TexCoordRight'] = URx
					data['TexCoordTop'] = ULy
					data['TexCoordBottom'] = LRy

				end
				
				table.insert(tempTable, data)
			end

			for i, val in ipairs(tempTable) do
				newTable[val['name']] = val
			end

			wc3UI_Options['base_settings'][tostring(wc3UI_Options.theme)] = newTable
			wc3UI_Options.edit_theme_settings[tostring(wc3UI_Options.theme)] = newTable

			WIIIUI_menu:Hide()
			WIIIUI_ForceReload:Show()
			WIIIUI_ForceReloadButton:SetText("MUST RELOAD TO SET UP THE CUSTOMIZATION FOR CURRENT THEME (ONLY HAPPENS ONCE PER THEME)")
			WIIIUI_ForceReloadButton:SetWidth(700)
		end

		-- Start creating current page and max pages
		WIIIUI_currentPage = 1
		local maxPages = math.ceil(count/3)
		if(not _G['WIIIUI_pagesFrame'])then
			pagesFrame = CreateFrame("Frame", "WIIIUI_pagesFrame", WIIIUI_customizedMainFrame, nil)
			pagesFrame.text = pagesFrame:CreateFontString("", "OVERLAY");
		end
		pagesFrame:SetWidth(60)
		pagesFrame:SetHeight(30)
		pagesFrame:SetPoint("BOTTOM", 0, -30 )
		WIIIUI_ApplyBackdrop(pagesFrame, {
			bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		}, { 0, 0, 0, 1 })

		pagesFrame.text:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
		pagesFrame.text:SetPoint("CENTER", 0, 0)
		pagesFrame.text:SetText("|c00FF9922"..WIIIUI_currentPage.." / "..maxPages)

		WIIIUI_customizedMainFrame:SetFrameLevel(1)
		WIIIUI_customizedMainFrame:EnableMouseWheel(true)
		WIIIUI_SetScript(WIIIUI_customizedMainFrame, "OnMouseWheel", function()
			
			if(arg1 == 1)then
				WIIIUI_currentPage = WIIIUI_currentPage + 1
			elseif(arg1 == -1)then
				WIIIUI_currentPage = WIIIUI_currentPage - 1
			end
			
			if(WIIIUI_currentPage > maxPages)then
				WIIIUI_currentPage = maxPages
			elseif(WIIIUI_currentPage < 1)then
				WIIIUI_currentPage = 1	
			end
			pagesFrame.text:SetText("|c00FF9922"..WIIIUI_currentPage.." / "..maxPages)

			-- hide all inputs etc
			local hideTable = {
				"_ParentOf",
				"_ParentPosOf",
				"_Point",
				"_PosX",
				"_PosY",
				"_RelativePoint",
				"_Width",
				"_Height",
				"_Transparency",
				"_FrameStrata",
				"_FrameLevel",
				"_Backdrop",
				"_Texture",
				"_SetDrawLayer",
				"_TexCoordLeft",
				"_TexCoordRight",
				"_TexCoordTop",
				"_TexCoordBottom",
				"_Hide"
			}

			for i, input in ipairs(hideTable) do

				for j=0, 2, 1 do
					if(_G["EditBox_"..j..input])then

						thisInput = _G["EditBox_"..j..input]
						thisInput:Hide()
						if(thisInput:GetObjectType() ~= "CheckButton")then
							thisInput.text:Hide()
							if(thisInput.title)then
								thisInput.title:Hide()
							end
						end
	
					end
				end
			end

			count = 0
			heightRow = 0
			local skipCount = 0
			local skip = (WIIIUI_currentPage - 1)*3
			-- now we re-apply boxes
			for i, frame in ipairs(UIObjectsTable) do

				if(skipCount == skip)then
					
					CreateEditBoxFrames(frame, count)
					count = count + 1
					if(count == 3)then
						break
					end
				else
					skipCount = skipCount + 1
				end
			end

		end)

		CreateOptionFrames(count)
	end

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

local resetCount = 0
function Reset_CustomSettings()

	resetCount = resetCount + 1
	local timer = 0
	WIIIUI_SetScript(WIIIUI_customizedMainFrameResetButton, "OnUpdate", function()
	
		timer = timer + arg1
		if(timer > 3)then
			resetCount = 0
			WIIIUI_SetScript(WIIIUI_customizedMainFrameResetButton, "OnUpdate", nil)
		end

	end)

	if(resetCount > 2)then
		resetCount = 0
		
		local tempTable = {}
		for frame, elements in pairs(wc3UI_Options['base_settings'][wc3UI_Options.theme]) do
			
			tempTable[frame] = {frame}
			
			for element, value in pairs(elements) do
				tempTable[frame][element] = value
			end
		end
		wc3UI_Options.edit_theme_settings[wc3UI_Options.theme] = {}
		wc3UI_Options.edit_theme_settings[wc3UI_Options.theme] = tempTable

		CreateCustomizedFrames()
		ApplyCustomThemeOptions()
		
		WIIIUI_SetScript(WIIIUI_customizedMainFrameResetButton, "OnUpdate", nil)
	end

end


function InitiateSavedVariables()
	
	if(wc3UI_Options == nil)then
		WIIIUI_ForceReload:Show()

		wc3UI_Options = {}
		wc3UI_Options.hpWarning = 25
		wc3UI_Options.uiScale = 240
		wc3UI_Options.moveChatAreaUp = 10
		wc3UI_Options.xpRestedXpColor = {0, 0, 1, 0.5}
		wc3UI_Options.weaponIconSelected1 = 16
		wc3UI_Options.weaponIconSelected2 = "none"
		wc3UI_Options.weaponIconSelected3 = "none"
		wc3UI_Options.portraitScale = 0
		wc3UI_Options.shapeshiftAuraPos = 2
		wc3UI_Options.castbarAlignmentOption = 190
		wc3UI_Options.PortraitAlignmentX = 100
		wc3UI_Options.PortraitAlignmentY = 100
		wc3UI_Options.HealthPercent = false
		wc3UI_Options.PowerPercent = false
		wc3UI_Options.MultiBarRightHorizontal = false
		wc3UI_Options.MultiBarLeftHorizontal = false

		wc3UI_Options.chatInputAbove = false
		wc3UI_Options.hideGride = false
		wc3UI_Options.hideMicroButtons = true
		wc3UI_Options.hideBagsAboveChatFrame = true
		wc3UI_Options.buffTopRight = true
		wc3UI_Options.HideChatArrows = false
		wc3UI_Options.ZoneTextPos = 1
		wc3UI_Options.StopAnimation = false
		wc3UI_Options.theme = "orc"
	end
	WIIIUI_menuEditboxUIScale:SetText(wc3UI_Options.uiScale)
	WIIIUI_menuEditboxExtendBottomRight:SetText(wc3UI_Options.moveChatAreaUp)
	WIIIUI_menuEditboxPortraitScale:SetText(wc3UI_Options.portraitScale)
	WIIIUI_menuEditboxPortraitHorizontal:SetText(wc3UI_Options.PortraitAlignmentX)
	WIIIUI_menuEditboxPortraitVertical:SetText(wc3UI_Options.PortraitAlignmentY)
	
	xpProgBarMax = wc3UI_Options.uiScale*0.6814

	if wc3UI_Options.ultraWide == nil then
		wc3UI_Options.ultraWide = false
	end

	if wc3UI_Options.rightPartWidth == nil then
		wc3UI_Options.rightPartWidth = GetDefaultRightPartWidth(wc3UI_Options.uiScale)
	end

	wc3UI_Options.rightPartWidth = NormalizeRightPartWidth(wc3UI_Options.rightPartWidth)

	if wc3UI_Options.rightPartWidthLockedToScale == nil then
		wc3UI_Options.rightPartWidthLockedToScale = (wc3UI_Options.rightPartWidth == GetDefaultRightPartWidth(wc3UI_Options.uiScale))
	end

	if wc3UI_Options.middleFillerWidthOffset == nil then
		wc3UI_Options.middleFillerWidthOffset = 0
	end

	wc3UI_Options.middleFillerWidthOffset = NormalizeMiddleFillerWidthOffset(wc3UI_Options.middleFillerWidthOffset)

	CheckMiddleFillerWidth()

		if wc3UI_Options.rightPartOffsetX == nil then
			wc3UI_Options.rightPartOffsetX = 0
		end

		if wc3UI_Options.rightPartOffsetY == nil then
			wc3UI_Options.rightPartOffsetY = 0
		end

		if wc3UI_Options.inventorySlotsOffsetX == nil then
			wc3UI_Options.inventorySlotsOffsetX = 0
		end

		if wc3UI_Options.inventorySlotsOffsetY == nil then
			wc3UI_Options.inventorySlotsOffsetY = 0
		end

			if wc3UI_Options.minimapActionSlotsOffsetX == nil then
				wc3UI_Options.minimapActionSlotsOffsetX = 0
			end

			if wc3UI_Options.minimapActionSlotsOffsetY == nil then
				wc3UI_Options.minimapActionSlotsOffsetY = 0
			end

	if wc3UI_Options.centerSlim == nil then
		wc3UI_Options.centerSlim = false
	end

	if wc3UI_Options.centerSlimNoInv == nil then
		wc3UI_Options.centerSlimNoInv = false
	end


end

function UpdateUI(extendNumber)

	
	if(WIIIUI_customizedMainFrame:IsVisible())then
		UpdateCustomThemeSettings()
		ApplyCustomThemeOptions()
	else
		CheckResizeInput()
		CheckPortraitScaleChange()
		CheckExtendInput(extendNumber)
	end
end

function GetDefaultRightPartWidth(uiScale)
	local scale = tonumber(uiScale) or tonumber(wc3UI_Options and wc3UI_Options.uiScale) or 240
	return math.floor((scale * 2.2) + 0.5)
end

function NormalizeRightPartWidth(number)
	local width = tonumber(number)

	if(width == nil)then
		width = tonumber(wc3UI_Options and wc3UI_Options.rightPartWidth)
	end

	if(width == nil)then
		width = GetDefaultRightPartWidth()
	end

	width = math.floor(width + 0.5)

	if(width < 1)then
		width = 1
	end

	return width
end

function CheckResizeInput()

	local number
	local newUIScale
	local previousDefaultWidth
	local shouldResizeRightPartWithScale

	editbox = _G['WIIIUI_menuEditboxUIScale']
	number = tonumber(editbox:GetText())

	if(number == nil)then
		return
	end

	if(number < 240)then
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - Size not supported below 240")
	elseif(number > 270) then
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - Size not supported above 270")
	end

	previousDefaultWidth = GetDefaultRightPartWidth(wc3UI_Options.uiScale)
	shouldResizeRightPartWithScale = wc3UI_Options.rightPartWidthLockedToScale
	if(shouldResizeRightPartWithScale == nil)then
		shouldResizeRightPartWithScale = NormalizeRightPartWidth(wc3UI_Options.rightPartWidth) == previousDefaultWidth
	end

	newUIScale = number
	wc3UI_Options.uiScale = newUIScale

	editbox = _G['WIIIUI_menuEditboxPortraitHorizontal']
	number = tonumber(editbox:GetText())
	wc3UI_Options.PortraitAlignmentX = number
	
	editbox = _G['WIIIUI_menuEditboxPortraitVertical']
	number = tonumber(editbox:GetText())
	wc3UI_Options.PortraitAlignmentY = number

	if(shouldResizeRightPartWithScale)then
		wc3UI_Options.rightPartWidth = GetDefaultRightPartWidth(newUIScale)
		wc3UI_Options.rightPartWidthLockedToScale = true
		CheckRightBlackChatPart()
	end

	AlignUI()

end

function CheckExtendInput(number)
	
	local number
	local minExtend, maxExtend

	minExtend = -20
	maxExtend = 150

	editbox = _G['WIIIUI_menuEditboxExtendBottomRight']
	number = tonumber(editbox:GetText())

	if(number == nil)then
		return
	end
	if(number < minExtend)then
		editbox:SetText(minExtend)
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - ERROR: can not go below "..minExtend)
		return
	elseif(number > maxExtend) then
		editbox:SetText(maxExtend)
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - ERROR: can not go above "..maxExtend)
		return
	end
	
	wc3UI_Options.moveChatAreaUp = number
	AlignUI()
end

function CheckHideGride()
	if(wc3UI_Options.hideGride)then
		WIIIUI_menuCheckButton:SetChecked(true)
	else
		WIIIUI_menuCheckButton:SetChecked(false)
	end
end

function CheckPortraitScaleChange()

	local number

	editbox = _G['WIIIUI_menuEditboxPortraitScale']
	number = tonumber(editbox:GetText())

	if(number == nil)then
		return
	end

	if(number < 0)then
		editbox:SetText(0)
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - ERROR: can not go below 0")
		return
	elseif(number > 35) then
		editbox:SetText(35)
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - ERROR: can not go above 35")
		return
	end

	wc3UI_Options.portraitScale = number
	AlignUI()
end

function ChangeHideGride()
	if(WIIIUI_menuCheckButton:GetChecked())then
		wc3UI_Options.hideGride = false
		AlignActionBarUIGrid()
	else
		wc3UI_Options.hideGride = true
		AlignActionBarUIGrid()
	end
end

function CheckHideMicro()
	if(wc3UI_Options.hideMicroButtons)then
		WIIIUI_menuCheckButtonMicro:SetChecked(true)
	else
		WIIIUI_menuCheckButtonMicro:SetChecked(false)
	end
end

function ChangeHideMicro()
	if(WIIIUI_menuCheckButtonMicro:GetChecked())then
		wc3UI_Options.hideMicroButtons = false
	else
		wc3UI_Options.hideMicroButtons = true
	end
	AlignMicroButtons()
end

function ChangeUltrawide()
	if(WIIIUI_Config_UltraWide:GetChecked())then
		wc3UI_Options.ultraWide = false
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO APPLY CHANGE")
	else
		wc3UI_Options.ultraWide = true
	end
end

function CheckUltrawide()
	if(wc3UI_Options.ultraWide)then
		WIIIUI_Config_UltraWide:SetChecked(true)
	else
		WIIIUI_Config_UltraWide:SetChecked(false)
	end
end

function ChangeCenterSlim()
	if(WIIIUI_Config_CenterSlim:GetChecked())then
		wc3UI_Options.centerSlim = false
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO APPLY CHANGE")
	else
		wc3UI_Options.centerSlim = true
	end
end

function CheckCenterSlim()
	if(wc3UI_Options.centerSlim)then
		WIIIUI_Config_CenterSlim:SetChecked(true)
	else
		WIIIUI_Config_CenterSlim:SetChecked(false)
	end
end

function ChangeCenterSlimNoInv()
	if(WIIIUI_Config_CenterSlimNoInv:GetChecked())then
		wc3UI_Options.centerSlimNoInv = false
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO APPLY CHANGE")
	else
		wc3UI_Options.centerSlimNoInv = true
	end
end

function CheckCenterSlimNoInv()
	if(wc3UI_Options.centerSlimNoInv)then
		WIIIUI_Config_CenterSlimNoInv:SetChecked(true)
	else
		WIIIUI_Config_CenterSlimNoInv:SetChecked(false)
	end
end


function ChangeHideBags()
	if(WIIIUI_menuCheckButtonBags:GetChecked())then
		wc3UI_Options.hideBagsAboveChatFrame = false
	else
		wc3UI_Options.hideBagsAboveChatFrame = true
	end
	AlignBags()
end

function CheckHideBags()	
	if(wc3UI_Options.hideBagsAboveChatFrame)then
		WIIIUI_menuCheckButtonBags:SetChecked(true)
	else
		WIIIUI_menuCheckButtonBags:SetChecked(false)
	end
end

function ChangeChatTop()
	if(WIIIUI_menuChatAtTop:GetChecked())then
		wc3UI_Options.chatInputAbove = false
	else
		wc3UI_Options.chatInputAbove = true
	end
	AlignChatFrames()
end

function CheckChatTop()	
	if(wc3UI_Options.chatInputAbove)then
		WIIIUI_menuChatAtTop:SetChecked(true)
	else
		WIIIUI_menuChatAtTop:SetChecked(false)
	end
end

function ChangeShapeshiftButtonsPos()

	if(wc3UI_Options.shapeshiftAuraPos ~= 5)then
		wc3UI_Options.shapeshiftAuraPos = wc3UI_Options.shapeshiftAuraPos + 1
	else
		wc3UI_Options.shapeshiftAuraPos = 1
	end
	AlignShapeshiftButtons()
end

function ChangeCastbarAlignment()

	local number

	editbox = _G['WIIIUI_menuEditboxCastbarAlignment']
	number = tonumber(editbox:GetText()) or wc3UI_Options.castbarAlignmentOption or 190

	wc3UI_Options.castbarAlignmentOption = number
	AlignCastBar()
end

function CheckCastbarOption()

	local editbox = _G['WIIIUI_menuEditboxCastbarAlignment']
	editbox:SetText(wc3UI_Options.castbarAlignmentOption)
end

function ChangeHPThreshold()
	local editbox = _G['WIIIUI_menuEditboxHPThreshold']
	local number = tonumber(editbox:GetText())
	wc3UI_Options.hpWarning= number
	LowHPWarning()
end

function CheckHPThreshold()
	local editbox = _G['WIIIUI_menuEditboxHPThreshold']
	editbox:SetText(wc3UI_Options.hpWarning)
end

function ChangeBuffPos()

	if(WIIIUI_menuCheckButtonBuff:GetChecked())then
		wc3UI_Options.buffTopRight = false
	else
		wc3UI_Options.buffTopRight = true
	end
	ReAlignBuffFrame()

end

function CheckBuffPos()	

	if(wc3UI_Options.buffTopRight)then
		WIIIUI_menuCheckButtonBuff:SetChecked(true)
	else
		WIIIUI_menuCheckButtonBuff:SetChecked(false)
	end
end

function ChangeHideChatArrows()

	if(wc3UI_Options.HideChatArrows == nil)then
		wc3UI_Options.HideChatArrows = true
	elseif(wc3UI_Options.HideChatArrows)then
		wc3UI_Options.HideChatArrows = false
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO DISPLAY CHAT ICONS")
	else
		wc3UI_Options.HideChatArrows = true
	end
	VisibilityChatArrows()
end

function CheckChatArrows()	

	if(wc3UI_Options.HideChatArrows)then
		WIIIUI_menuCheckChatArrows:SetChecked(true)
	else
		WIIIUI_menuCheckChatArrows:SetChecked(false)
	end
end

function ChangeZoneTextButtonsPos()

	if(wc3UI_Options.ZoneTextPos == nil)then
		wc3UI_Options.ZoneTextPos = 1
	else
		wc3UI_Options.ZoneTextPos = wc3UI_Options.ZoneTextPos + 1

		if(wc3UI_Options.ZoneTextPos > 3)then
			wc3UI_Options.ZoneTextPos = 1
		end

	end
	AlignZoneText()
end

function ChangePortraitAnimationStop()

	if(wc3UI_Options.StopAnimation == nil)then
		wc3UI_Options.StopAnimation = false
	else
		
		if(wc3UI_Options.StopAnimation)then
			wc3UI_Options.StopAnimation = false
		else
			wc3UI_Options.StopAnimation = true
		end

	end
	ModifyPlayerPortrait()
end

function CheckPortraitAnimationStop()	

	if(wc3UI_Options.StopAnimation)then
		WIIIUI_menuCheckButtonPortraitStop:SetChecked(true)
	else
		WIIIUI_menuCheckButtonPortraitStop:SetChecked(false)
	end
end

function ChangeHPPercent()

	if(wc3UI_Options.HealthPercent == nil)then
		wc3UI_Options.HealthPercent = false
	else
		
		if(wc3UI_Options.HealthPercent)then
			wc3UI_Options.HealthPercent = false
		else
			wc3UI_Options.HealthPercent = true
		end

	end
	AlignHealthMana()
end

function CheckHPPercent()

	if(wc3UI_Options.HealthPercent)then
		WIIIUI_menuCheckHPPercent:SetChecked(true)
	else
		WIIIUI_menuCheckHPPercent:SetChecked(false)
	end
end

function ChangePowerPercent()

	if(wc3UI_Options.PowerPercent == nil)then
		wc3UI_Options.PowerPercent = false
	else
		
		if(wc3UI_Options.PowerPercent)then
			wc3UI_Options.PowerPercent = false
		else
			wc3UI_Options.PowerPercent = true
		end

	end
	AlignHealthMana()
end

function CheckPowerPercent()

	if(wc3UI_Options.PowerPercent)then
		WIIIUI_menuCheckPowerPercent:SetChecked(true)
	else
		WIIIUI_menuCheckPowerPercent:SetChecked(false)
	end
end


function ChangeEnableCustomize()

	if(wc3UI_Options.EnableCustomize)then
		wc3UI_Options.EnableCustomize = false
		WIIIUI_menuEnableCustomizeDisabledText:SetText("You have to reload UI to enable change of theme.")
		ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO COMPLETE THE CHANGES")
	else
		wc3UI_Options.EnableCustomize = true
		WIIIUI_menuEnableCustomizeDisabledText:Show()
		HideThemeButtons()

		if(HasCustomizeThemeData())then
			CreateCustomizedFrames()
			ApplyCustomThemeOptions()
		else
			WIIIUI_menuEnableCustomizeDisabledText:SetText("No customize data detected for this theme. Reload once to set it up.")
			ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - NO CUSTOMIZE DATA DETECTED FOR THIS THEME. PLEASE RELOAD UI ONCE TO SET IT UP.")
			CreateCustomizedFrames()
		end
	end
end

function CheckEnableCustomize()

	if(wc3UI_Options.EnableCustomize == nil)then
		wc3UI_Options.EnableCustomize = false
	end

	if(wc3UI_Options.EnableCustomize)then
		WIIIUI_menuCheckButtonEnableCustomize:SetChecked(true)
		WIIIUI_menuEnableCustomizeDisabledText:Show()
		HideThemeButtons()
	else
		WIIIUI_menuCheckButtonEnableCustomize:SetChecked(false)
		WIIIUI_menuEnableCustomizeDisabledText:Hide()
	end
end

function ChangeMultiBarAxis(multibar)

	if(wc3UI_Options.MultiBarLeftHorizontal == nil)then
		wc3UI_Options.MultiBarLeftHorizontal = false
	end

	if(wc3UI_Options.MultiBarRightHorizontal == nil)then
		wc3UI_Options.MultiBarRightHorizontal = false
	end

	if(multibar == "left")then

		if(wc3UI_Options.MultiBarLeftHorizontal)then
			wc3UI_Options.MultiBarLeftHorizontal = false
			ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO APPLY CHANGE")
		else
			wc3UI_Options.MultiBarLeftHorizontal = true
		end

	elseif(multibar == "right")then
		
		if(wc3UI_Options.MultiBarRightHorizontal)then
			wc3UI_Options.MultiBarRightHorizontal = false
			ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO APPLY CHANGE")
		else
			wc3UI_Options.MultiBarRightHorizontal = true
		end
	end
	
	MultiBarAxis()
end

function CheckMultiBarAxis()
	if(wc3UI_Options.MultiBarLeftHorizontal)then
		WIIIUI_menuCheckMultibarLeftHorizontal:SetChecked(true)
	else
		WIIIUI_menuCheckMultibarLeftHorizontal:SetChecked(false)
	end

	if(wc3UI_Options.MultiBarRightHorizontal)then
		WIIIUI_menuCheckMultibarRightHorizontal:SetChecked(true)
	else
		WIIIUI_menuCheckMultibarRightHorizontal:SetChecked(false)
	end
end

function ChangeVPlus()

	if(wc3UI_Options.VPlus == nil)then
		wc3UI_Options.VPlus = false
	else
		
		if(wc3UI_Options.VPlus)then
			wc3UI_Options.VPlus = false
		else
			wc3UI_Options.VPlus = true
			ChatFrame1:AddMessage("|cffff0000WIIIUI WARNING - PLEASE RELOAD UI TO UPDATE SPELLPOWER SCALING")
		end

	end
end

function CheckVPlus()	

	if(wc3UI_Options.VPlus == nil)then
		wc3UI_Options.VPlus = false
	end

	if(wc3UI_Options.VPlus)then
		WIIIUI_menuCheckButtonVPlus:SetChecked(true)
	else
		WIIIUI_menuCheckButtonVPlus:SetChecked(false)
	end
end

function ChangeRightBlackChatPart()

	local number

	editbox = _G['WIIIUI_Config_RightPartWidth']
	number = NormalizeRightPartWidth(editbox:GetText())

	wc3UI_Options.rightPartWidth  = number
	wc3UI_Options.rightPartWidthLockedToScale = false
	editbox:SetText(number)

	if(wc3UI_Options.ultraWide or wc3UI_Options.centerSlim or wc3UI_Options.centerSlimNoInv)then
		RefreshUltraWideLayout()
	else
		AlignUI()
	end

end

function CheckRightBlackChatPart()

	local editbox = _G['WIIIUI_Config_RightPartWidth']
	editbox:SetText(NormalizeRightPartWidth(wc3UI_Options.rightPartWidth))
end

function CheckMiddleFillerWidth()
	local slider = EnsureMiddleFillerWidthSlider()
	local number

	if(not slider)then
		return
	end

	number = NormalizeMiddleFillerWidthOffset(wc3UI_Options.middleFillerWidthOffset)
	wc3UI_Options.middleFillerWidthOffset = number
	slider.syncingValue = true
	slider:SetMinMaxValues(middleFillerWidthOffsetMin, middleFillerWidthOffsetMax)
	slider:SetValue(number)
	slider.syncingValue = nil
	UpdateMiddleFillerWidthSliderValue(slider, number)
end
