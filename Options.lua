local _, ns = ...
local L = ns.L

local category
local settingsByKey = {}
local isSyncingOptions = false

local SHAPE_ALIASES = {
	square = "SQUARE",
	round = "ROUND",
	tl = "CORNER-TOPLEFT",
	topleft = "CORNER-TOPLEFT",
	["corner-topleft"] = "CORNER-TOPLEFT",
	tr = "CORNER-TOPRIGHT",
	topright = "CORNER-TOPRIGHT",
	["corner-topright"] = "CORNER-TOPRIGHT",
	bl = "CORNER-BOTTOMLEFT",
	bottomleft = "CORNER-BOTTOMLEFT",
	["corner-bottomleft"] = "CORNER-BOTTOMLEFT",
	br = "CORNER-BOTTOMRIGHT",
	bottomright = "CORNER-BOTTOMRIGHT",
	["corner-bottomright"] = "CORNER-BOTTOMRIGHT",
}

local MINIMAP_BUTTON_MODE_ALIASES = {
	show = "SHOW",
	normal = "SHOW",
	default = "SHOW",
	hide = "HIDE",
	hidden = "HIDE",
	off = "HIDE",
	compartment = "COMPARTMENT",
	comp = "COMPARTMENT",
	addon = "COMPARTMENT",
	addons = "COMPARTMENT",
}

local CLOCK_POSITION_ALIASES = {
	br = "BOTTOMRIGHT",
	bottomright = "BOTTOMRIGHT",
	["bottom-right"] = "BOTTOMRIGHT",
	bl = "BOTTOMLEFT",
	bottomleft = "BOTTOMLEFT",
	["bottom-left"] = "BOTTOMLEFT",
	tr = "TOPRIGHT",
	topright = "TOPRIGHT",
	["top-right"] = "TOPRIGHT",
	tl = "TOPLEFT",
	topleft = "TOPLEFT",
	["top-left"] = "TOPLEFT",
	top = "TOP",
	bottom = "BOTTOM",
	default = "DEFAULT",
	hide = "HIDDEN",
	hidden = "HIDDEN",
	off = "HIDDEN",
}

local CLOCK_FORMAT_ALIASES = {
	["24"] = "24H",
	["24h"] = "24H",
	["24hour"] = "24H",
	["24-hour"] = "24H",
	military = "24H",
	["12"] = "12H",
	["12h"] = "12H",
	["12hour"] = "12H",
	["12-hour"] = "12H",
	ampm = "12H",
}

local DIEL_POSITION_ALIASES = {
	tr = "TOPRIGHT",
	topright = "TOPRIGHT",
	["top-right"] = "TOPRIGHT",
	tl = "TOPLEFT",
	topleft = "TOPLEFT",
	["top-left"] = "TOPLEFT",
	br = "BOTTOMRIGHT",
	bottomright = "BOTTOMRIGHT",
	["bottom-right"] = "BOTTOMRIGHT",
	bl = "BOTTOMLEFT",
	bottomleft = "BOTTOMLEFT",
	["bottom-left"] = "BOTTOMLEFT",
	outside = "OUTSIDE_TOPRIGHT",
	["outside-topright"] = "OUTSIDE_TOPRIGHT",
	outsidetopright = "OUTSIDE_TOPRIGHT",
	default = "DEFAULT",
	hide = "HIDDEN",
	hidden = "HIDDEN",
	off = "HIDDEN",
}

local TRACKING_POSITION_ALIASES = {
	tl = "TOPLEFT",
	topleft = "TOPLEFT",
	["top-left"] = "TOPLEFT",
	tr = "TOPRIGHT",
	topright = "TOPRIGHT",
	["top-right"] = "TOPRIGHT",
	bl = "BOTTOMLEFT",
	bottomleft = "BOTTOMLEFT",
	["bottom-left"] = "BOTTOMLEFT",
	br = "BOTTOMRIGHT",
	bottomright = "BOTTOMRIGHT",
	["bottom-right"] = "BOTTOMRIGHT",
	outside = "OUTSIDE_TOPLEFT",
	["outside-topleft"] = "OUTSIDE_TOPLEFT",
	outsidetopleft = "OUTSIDE_TOPLEFT",
	default = "DEFAULT",
	hide = "HIDDEN",
	hidden = "HIDDEN",
	off = "HIDDEN",
}

local COMPARTMENT_POSITION_ALIASES = {
	otr = "OUTSIDE_TOPRIGHT",
	outside = "OUTSIDE_TOPRIGHT",
	["outside-topright"] = "OUTSIDE_TOPRIGHT",
	outsidetopright = "OUTSIDE_TOPRIGHT",
	otl = "OUTSIDE_TOPLEFT",
	["outside-topleft"] = "OUTSIDE_TOPLEFT",
	outsidetopleft = "OUTSIDE_TOPLEFT",
	obr = "OUTSIDE_BOTTOMRIGHT",
	["outside-bottomright"] = "OUTSIDE_BOTTOMRIGHT",
	outsidebottomright = "OUTSIDE_BOTTOMRIGHT",
	obl = "OUTSIDE_BOTTOMLEFT",
	["outside-bottomleft"] = "OUTSIDE_BOTTOMLEFT",
	outsidebottomleft = "OUTSIDE_BOTTOMLEFT",
	tr = "TOPRIGHT",
	topright = "TOPRIGHT",
	["top-right"] = "TOPRIGHT",
	tl = "TOPLEFT",
	topleft = "TOPLEFT",
	["top-left"] = "TOPLEFT",
	br = "BOTTOMRIGHT",
	bottomright = "BOTTOMRIGHT",
	["bottom-right"] = "BOTTOMRIGHT",
	bl = "BOTTOMLEFT",
	bottomleft = "BOTTOMLEFT",
	["bottom-left"] = "BOTTOMLEFT",
	default = "DEFAULT",
	hide = "HIDDEN",
	hidden = "HIDDEN",
	off = "HIDDEN",
}

local function BindSetting(key, variable, varType, label, defaultValue, onChange)
	local setting = Settings.RegisterAddOnSetting(
		category,
		variable,
		key,
		ns.db,
		varType,
		label,
		defaultValue
	)
	setting:SetValueChangedCallback(function(changedSetting, value)
		if isSyncingOptions then
			return
		end
		if onChange then
			onChange(changedSetting, value)
		else
			ns:ApplyAll()
		end
	end)
	settingsByKey[key] = setting
	return setting
end

local function GetShapeOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.SHAPE_ORDER do
		local shapeId = ns.SHAPE_ORDER[i]
		local shapeDef = ns.SHAPES[shapeId]
		container:Add(shapeId, L[shapeDef.labelKey])
	end
	return container:GetData()
end

local function GetZonePositionOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.ZONE_POSITION_ORDER do
		local posId = ns.ZONE_POSITION_ORDER[i]
		container:Add(posId, L[ns.ZONE_POSITIONS[posId]])
	end
	return container:GetData()
end

local function GetClockPositionOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.CLOCK_POSITION_ORDER do
		local posId = ns.CLOCK_POSITION_ORDER[i]
		container:Add(posId, L[ns.CLOCK_POSITIONS[posId]])
	end
	return container:GetData()
end

local function GetClockFormatOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.CLOCK_FORMAT_ORDER do
		local formatId = ns.CLOCK_FORMAT_ORDER[i]
		container:Add(formatId, L[ns.CLOCK_FORMATS[formatId]])
	end
	return container:GetData()
end

local function GetDielPositionOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.DIEL_POSITION_ORDER do
		local posId = ns.DIEL_POSITION_ORDER[i]
		container:Add(posId, L[ns.DIEL_POSITIONS[posId]])
	end
	return container:GetData()
end

local function GetTrackingPositionOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.TRACKING_POSITION_ORDER do
		local posId = ns.TRACKING_POSITION_ORDER[i]
		container:Add(posId, L[ns.TRACKING_POSITIONS[posId]])
	end
	return container:GetData()
end

local function GetMailPositionOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.MAIL_POSITION_ORDER do
		local posId = ns.MAIL_POSITION_ORDER[i]
		container:Add(posId, L[ns.MAIL_POSITIONS[posId]])
	end
	return container:GetData()
end

local function GetMinimapButtonModeOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.MINIMAP_BUTTON_MODE_ORDER do
		local modeId = ns.MINIMAP_BUTTON_MODE_ORDER[i]
		container:Add(modeId, L[ns.MINIMAP_BUTTON_MODES[modeId]])
	end
	return container:GetData()
end

local function GetCompartmentPositionOptions()
	local container = Settings.CreateControlTextContainer()
	for i = 1, #ns.COMPARTMENT_POSITION_ORDER do
		local posId = ns.COMPARTMENT_POSITION_ORDER[i]
		container:Add(posId, L[ns.COMPARTMENT_POSITIONS[posId]])
	end
	return container:GetData()
end

--- Register the Glossymap vertical settings category in Blizzard's built-in AddOn Options menu.
function ns:InitOptions()
	if category then
		return
	end
	if not (
		Settings
		and Settings.RegisterVerticalLayoutCategory
		and Settings.RegisterAddOnSetting
		and Settings.CreateCheckbox
		and Settings.RegisterAddOnCategory
		and Settings.VarType
	) then
		print(L.OPTIONS_UNAVAILABLE)
		return
	end

	category = Settings.RegisterVerticalLayoutCategory(L.ADDON_NAME)

	local shapeSetting = BindSetting(
		"shape",
		"GLOSSYMAP_SHAPE",
		Settings.VarType.String,
		L.OPT_SHAPE,
		ns.DEFAULTS.shape,
		function()
			ns:ApplyShape()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, shapeSetting, GetShapeOptions, L.OPT_SHAPE_TOOLTIP)
	end

	local sizeSetting = BindSetting(
		"minimapSize",
		"GLOSSYMAP_MINIMAP_SIZE",
		Settings.VarType.Number,
		L.OPT_MINIMAP_SIZE,
		ns.DEFAULTS.minimapSize,
		function()
			ns:ApplySize()
		end
	)
	if Settings.CreateSlider and Settings.CreateSliderOptions then
		local sliderOptions = Settings.CreateSliderOptions(ns.MINIMAP_SIZE_MIN, ns.MINIMAP_SIZE_MAX, ns.MINIMAP_SIZE_STEP)
		if sliderOptions.SetLabelFormatter and MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label and MinimalSliderWithSteppersMixin.Label.Right then
			sliderOptions:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
				return string.format(L.SIZE_VALUE_FORMAT, math.floor(value + 0.5))
			end)
		end
		Settings.CreateSlider(category, sizeSetting, sliderOptions, L.OPT_MINIMAP_SIZE_TOOLTIP)
	end

	local compassSetting = BindSetting(
		"showCompass",
		"GLOSSYMAP_SHOW_COMPASS",
		Settings.VarType.Boolean,
		L.OPT_SHOW_COMPASS,
		ns.DEFAULTS.showCompass,
		function()
			ns:ApplyCompassSetting()
		end
	)
	Settings.CreateCheckbox(category, compassSetting, L.OPT_SHOW_COMPASS_TOOLTIP)

	local cleanZoneSetting = BindSetting(
		"cleanZoneText",
		"GLOSSYMAP_CLEAN_ZONE_TEXT",
		Settings.VarType.Boolean,
		L.OPT_CLEAN_ZONE_TEXT,
		ns.DEFAULTS.cleanZoneText,
		function()
			ns:ApplyZoneTextStyleSetting()
		end
	)
	Settings.CreateCheckbox(category, cleanZoneSetting, L.OPT_CLEAN_ZONE_TEXT_TOOLTIP)

	local zonePosSetting = BindSetting(
		"zoneTextPosition",
		"GLOSSYMAP_ZONE_TEXT_POSITION",
		Settings.VarType.String,
		L.OPT_ZONE_TEXT_POSITION,
		ns.DEFAULTS.zoneTextPosition,
		function()
			ns:ApplyZoneTextSetting()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, zonePosSetting, GetZonePositionOptions, L.OPT_ZONE_TEXT_POSITION_TOOLTIP)
	end

	local clockPosSetting = BindSetting(
		"clockPosition",
		"GLOSSYMAP_CLOCK_POSITION",
		Settings.VarType.String,
		L.OPT_CLOCK_POSITION,
		ns.DEFAULTS.clockPosition,
		function()
			ns:ApplyClockSetting()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, clockPosSetting, GetClockPositionOptions, L.OPT_CLOCK_POSITION_TOOLTIP)
	end

	local clockFormatSetting = BindSetting(
		"clockFormat",
		"GLOSSYMAP_CLOCK_FORMAT",
		Settings.VarType.String,
		L.OPT_CLOCK_FORMAT,
		ns.DEFAULTS.clockFormat,
		function()
			ns:ApplyClockSetting()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, clockFormatSetting, GetClockFormatOptions, L.OPT_CLOCK_FORMAT_TOOLTIP)
	end

	local cleanTrackingSetting = BindSetting(
		"cleanTrackingButton",
		"GLOSSYMAP_CLEAN_TRACKING_BUTTON",
		Settings.VarType.Boolean,
		L.OPT_CLEAN_TRACKING,
		ns.DEFAULTS.cleanTrackingButton,
		function()
			ns:ApplyTrackingStyleSetting()
		end
	)
	Settings.CreateCheckbox(category, cleanTrackingSetting, L.OPT_CLEAN_TRACKING_TOOLTIP)

	local trackingPosSetting = BindSetting(
		"trackingPosition",
		"GLOSSYMAP_TRACKING_POSITION",
		Settings.VarType.String,
		L.OPT_TRACKING_POSITION,
		ns.DEFAULTS.trackingPosition,
		function()
			ns:ApplyTrackingSetting()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, trackingPosSetting, GetTrackingPositionOptions, L.OPT_TRACKING_POSITION_TOOLTIP)
	end

	local mailPosSetting = BindSetting(
		"mailPosition",
		"GLOSSYMAP_MAIL_POSITION",
		Settings.VarType.String,
		L.OPT_MAIL_POSITION,
		ns.DEFAULTS.mailPosition,
		function()
			ns:ApplyMailSetting()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, mailPosSetting, GetMailPositionOptions, L.OPT_MAIL_POSITION_TOOLTIP)
	end

	local cleanDielSetting = BindSetting(
		"cleanDiel",
		"GLOSSYMAP_CLEAN_DIEL",
		Settings.VarType.Boolean,
		L.OPT_CLEAN_DIEL,
		ns.DEFAULTS.cleanDiel,
		function()
			ns:ApplyDielStyleSetting()
		end
	)
	Settings.CreateCheckbox(category, cleanDielSetting, L.OPT_CLEAN_DIEL_TOOLTIP)

	local dielPosSetting = BindSetting(
		"dielPosition",
		"GLOSSYMAP_DIEL_POSITION",
		Settings.VarType.String,
		L.OPT_DIEL_POSITION,
		ns.DEFAULTS.dielPosition,
		function()
			ns:ApplyDielSetting()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, dielPosSetting, GetDielPositionOptions, L.OPT_DIEL_POSITION_TOOLTIP)
	end

	local zoomSetting = BindSetting(
		"hideZoomButtons",
		"GLOSSYMAP_HIDE_ZOOM_BUTTONS",
		Settings.VarType.Boolean,
		L.OPT_HIDE_ZOOM,
		ns.DEFAULTS.hideZoomButtons,
		function()
			ns:ApplyZoomSetting()
		end
	)
	Settings.CreateCheckbox(category, zoomSetting, L.OPT_HIDE_ZOOM_TOOLTIP)

	local calendarSetting = BindSetting(
		"hideCalendar",
		"GLOSSYMAP_HIDE_CALENDAR",
		Settings.VarType.Boolean,
		L.OPT_HIDE_CALENDAR,
		ns.DEFAULTS.hideCalendar,
		function()
			ns:ApplyCalendarSetting()
		end
	)
	Settings.CreateCheckbox(category, calendarSetting, L.OPT_HIDE_CALENDAR_TOOLTIP)

	local buttonsSetting = BindSetting(
		"minimapButtons",
		"GLOSSYMAP_MINIMAP_BUTTONS",
		Settings.VarType.String,
		L.OPT_MINIMAP_BUTTONS,
		ns.DEFAULTS.minimapButtons,
		function(_, value)
			if value == "COMPARTMENT" and ns.db and ns.db.compartmentPosition == "HIDDEN" then
				ns.db.compartmentPosition = ns.DEFAULTS.compartmentPosition
				ns:SyncOptionValue("compartmentPosition", ns.DEFAULTS.compartmentPosition)
			end
			ns:ApplyMinimapButtonsSetting()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, buttonsSetting, GetMinimapButtonModeOptions, L.OPT_MINIMAP_BUTTONS_TOOLTIP)
	end

	local compartmentPosSetting = BindSetting(
		"compartmentPosition",
		"GLOSSYMAP_COMPARTMENT_POSITION",
		Settings.VarType.String,
		L.OPT_COMPARTMENT_POSITION,
		ns.DEFAULTS.compartmentPosition,
		function()
			ns:ApplyCompartmentSetting()
		end
	)
	if Settings.CreateDropdown and Settings.CreateControlTextContainer then
		Settings.CreateDropdown(category, compartmentPosSetting, GetCompartmentPositionOptions, L.OPT_COMPARTMENT_POSITION_TOOLTIP)
	end

	Settings.RegisterAddOnCategory(category)
end

--- Sync a single key's registered Blizzard Setting control without creating duplicate categories.
function ns:SyncOptionValue(key, value)
	local setting = settingsByKey[key]
	if setting and setting.SetValue then
		local prev = isSyncingOptions
		isSyncingOptions = true
		pcall(setting.SetValue, setting, value)
		isSyncingOptions = prev
	end
end

--- Sync every registered Blizzard Setting control back to the current GlossymapDB table values.
function ns:SyncAllOptionValues()
	if not self.db then
		return
	end
	local prev = isSyncingOptions
	isSyncingOptions = true
	for key, setting in pairs(settingsByKey) do
		if setting.SetValue and self.db[key] ~= nil then
			pcall(setting.SetValue, setting, self.db[key])
		end
	end
	isSyncingOptions = prev
end

--- Open the Glossymap category in Blizzard's Settings window outside of combat.
function ns:OpenOptions()
	if InCombatLockdown() then
		print(L.CANNOT_OPEN_IN_COMBAT)
		return
	end
	if category and Settings and Settings.OpenToCategory then
		Settings.OpenToCategory(category:GetID())
	else
		print(L.OPTIONS_UNAVAILABLE)
	end
end

local function PrintHelp()
	print(L.HELP_HEADER)
	print(L.HELP_OPEN)
	print(L.HELP_SHAPE)
	print(L.HELP_SIZE)
	print(L.HELP_CLOCK)
	print(L.HELP_DIEL)
	print(L.HELP_TRACKING)
	print(L.HELP_BUTTONS)
	print(L.HELP_COMPARTMENT)
	print(L.HELP_RESET)
end

SLASH_GLOSSYMAP1 = "/glossymap"
SLASH_GLOSSYMAP2 = "/gmap"
SlashCmdList.GLOSSYMAP = function(msg)
	local trimmed = (msg or ""):match("^%s*(.-)%s*$")
	if trimmed == "" then
		ns:OpenOptions()
		return
	end

	local cmd, arg = trimmed:match("^(%S+)%s*(.-)$")
	cmd = string.lower(cmd or "")

	if cmd == "shape" then
		local normalized = string.lower(arg or "")
		local shapeId = SHAPE_ALIASES[normalized]
		if shapeId and ns:SetShape(shapeId) then
			print(string.format(L.SHAPE_CHANGED, L[ns.SHAPES[shapeId].labelKey]))
		else
			print(string.format(L.INVALID_SHAPE, arg or ""))
		end
	elseif cmd == "size" then
		local num = tonumber(arg)
		local applied = num and ns:SetMinimapSize(num)
		if applied then
			print(string.format(L.SIZE_CHANGED, applied))
		else
			print(string.format(L.INVALID_SIZE, ns.MINIMAP_SIZE_MIN, ns.MINIMAP_SIZE_MAX))
		end
	elseif cmd == "clock" then
		local normalized = string.lower(arg or "")
		local formatId = CLOCK_FORMAT_ALIASES[normalized]
		if formatId and ns:SetClockFormat(formatId) then
			print(string.format(L.CLOCK_FORMAT_CHANGED, L[ns.CLOCK_FORMATS[formatId]]))
		else
			local posId = CLOCK_POSITION_ALIASES[normalized]
			if posId and ns:SetClockPosition(posId) then
				print(string.format(L.CLOCK_CHANGED, L[ns.CLOCK_POSITIONS[posId]]))
			else
				print(string.format(L.INVALID_CLOCK, arg or ""))
			end
		end
	elseif cmd == "diel" then
		local normalized = string.lower(arg or "")
		local posId = DIEL_POSITION_ALIASES[normalized]
		if posId and ns:SetDielPosition(posId) then
			print(string.format(L.DIEL_CHANGED, L[ns.DIEL_POSITIONS[posId]]))
		else
			print(string.format(L.INVALID_DIEL, arg or ""))
		end
	elseif cmd == "tracking" then
		local normalized = string.lower(arg or "")
		local posId = TRACKING_POSITION_ALIASES[normalized]
		if posId and ns:SetTrackingPosition(posId) then
			print(string.format(L.TRACKING_CHANGED, L[ns.TRACKING_POSITIONS[posId]]))
		else
			print(string.format(L.INVALID_TRACKING, arg or ""))
		end
	elseif cmd == "buttons" then
		local normalized = string.lower(arg or "")
		local modeId = MINIMAP_BUTTON_MODE_ALIASES[normalized]
		if modeId and ns:SetMinimapButtonsMode(modeId) then
			print(string.format(L.BUTTONS_MODE_CHANGED, L[ns.MINIMAP_BUTTON_MODES[modeId]]))
		else
			print(string.format(L.INVALID_BUTTONS_MODE, arg or ""))
		end
	elseif cmd == "compartment" or cmd == "comp" then
		local normalized = string.lower(arg or "")
		local posId = COMPARTMENT_POSITION_ALIASES[normalized]
		if posId and ns:SetCompartmentPosition(posId) then
			print(string.format(L.COMPARTMENT_CHANGED, L[ns.COMPARTMENT_POSITIONS[posId]]))
		else
			print(string.format(L.INVALID_COMPARTMENT, arg or ""))
		end
	elseif cmd == "reset" then
		ns:ResetDefaults()
	else
		PrintHelp()
	end
end
