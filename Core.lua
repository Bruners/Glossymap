local addonName, ns = ...
local L = ns.L

local CURRENT_SCHEMA = 8
local MEDIA_PATH = "Interface\\AddOns\\Glossymap\\Media\\"

ns.MEDIA_PATH = MEDIA_PATH
ns.BORDER_ROUND = MEDIA_PATH .. "Border-Gloss-Round.tga"
ns.BORDER_SQUARE = MEDIA_PATH .. "Border-Gloss-Square.tga"
ns.BORDER_THIN_ROUND = MEDIA_PATH .. "Border-Thin-Round.tga"
ns.BORDER_THIN_SQUARE = MEDIA_PATH .. "Border-Thin-Square.tga"

ns.MINIMAP_SIZE_MIN = 120
ns.MINIMAP_SIZE_MAX = 320
ns.MINIMAP_SIZE_STEP = 2

ns.DEFAULTS = {
	shape = "SQUARE",
	borderStyle = "GLOSS",
	minimapSize = 198,
	showCompass = true,
	cleanZoneText = true,
	zoneTextPosition = "TOP",
	clockPosition = "BOTTOMRIGHT",
	clockFormat = "24H",
	cleanTrackingButton = true,
	trackingPosition = "TOPLEFT",
	mailPosition = "TOPRIGHT",
	cleanDiel = true,
	dielPosition = "HIDDEN",
	hideZoomButtons = true,
	hideCalendar = true,
	minimapButtons = "COMPARTMENT",
	compartmentPosition = "OUTSIDE_TOPLEFT",
}

ns.SHAPE_ORDER = {
	"SQUARE",
	"ROUND",
	"CORNER-TOPLEFT",
	"CORNER-TOPRIGHT",
	"CORNER-BOTTOMLEFT",
	"CORNER-BOTTOMRIGHT",
}

-- Shape IDs follow the LibDBIcon-1.0 GetMinimapShape() convention so third-party minimap buttons snap accurately.
ns.SHAPES = {
	["SQUARE"] = {
		labelKey = "SHAPE_SQUARE",
		mask = MEDIA_PATH .. "Mask-Square.tga",
		quadrants = { TL = "SQUARE", TR = "SQUARE", BL = "SQUARE", BR = "SQUARE" },
	},
	["ROUND"] = {
		labelKey = "SHAPE_ROUND",
		mask = MEDIA_PATH .. "Mask-Round.tga",
		quadrants = { TL = "ROUND", TR = "ROUND", BL = "ROUND", BR = "ROUND" },
	},
	["CORNER-TOPLEFT"] = {
		labelKey = "SHAPE_CORNER_TOPLEFT",
		mask = MEDIA_PATH .. "Mask-Corner-TopLeft.tga",
		quadrants = { TL = "ROUND", TR = "SQUARE", BL = "SQUARE", BR = "SQUARE" },
	},
	["CORNER-TOPRIGHT"] = {
		labelKey = "SHAPE_CORNER_TOPRIGHT",
		mask = MEDIA_PATH .. "Mask-Corner-TopRight.tga",
		quadrants = { TL = "SQUARE", TR = "ROUND", BL = "SQUARE", BR = "SQUARE" },
	},
	["CORNER-BOTTOMLEFT"] = {
		labelKey = "SHAPE_CORNER_BOTTOMLEFT",
		mask = MEDIA_PATH .. "Mask-Corner-BottomLeft.tga",
		quadrants = { TL = "SQUARE", TR = "SQUARE", BL = "ROUND", BR = "SQUARE" },
	},
	["CORNER-BOTTOMRIGHT"] = {
		labelKey = "SHAPE_CORNER_BOTTOMRIGHT",
		mask = MEDIA_PATH .. "Mask-Corner-BottomRight.tga",
		quadrants = { TL = "SQUARE", TR = "SQUARE", BL = "SQUARE", BR = "ROUND" },
	},
}

ns.BORDER_STYLE_ORDER = {
	"GLOSS",
	"THIN",
}

ns.BORDER_STYLES = {
	["GLOSS"] = "BORDER_STYLE_GLOSS",
	["THIN"] = "BORDER_STYLE_THIN",
}

ns.ZONE_POSITION_ORDER = {
	"BOTTOMLEFT",
	"TOP",
	"DEFAULT",
	"HIDDEN",
}

ns.ZONE_POSITIONS = {
	["BOTTOMLEFT"] = "ZONE_POS_BOTTOMLEFT",
	["TOP"] = "ZONE_POS_TOP",
	["DEFAULT"] = "ZONE_POS_DEFAULT",
	["HIDDEN"] = "ZONE_POS_HIDDEN",
}

ns.CLOCK_POSITION_ORDER = {
	"BOTTOMRIGHT",
	"BOTTOMLEFT",
	"TOPRIGHT",
	"TOPLEFT",
	"TOP",
	"BOTTOM",
	"DEFAULT",
	"HIDDEN",
}

ns.CLOCK_POSITIONS = {
	["BOTTOMRIGHT"] = "CLOCK_POS_BOTTOMRIGHT",
	["BOTTOMLEFT"] = "CLOCK_POS_BOTTOMLEFT",
	["TOPRIGHT"] = "CLOCK_POS_TOPRIGHT",
	["TOPLEFT"] = "CLOCK_POS_TOPLEFT",
	["TOP"] = "CLOCK_POS_TOP",
	["BOTTOM"] = "CLOCK_POS_BOTTOM",
	["DEFAULT"] = "CLOCK_POS_DEFAULT",
	["HIDDEN"] = "CLOCK_POS_HIDDEN",
}

ns.CLOCK_FORMAT_ORDER = {
	"24H",
	"12H",
}

ns.CLOCK_FORMATS = {
	["24H"] = "CLOCK_FORMAT_24H",
	["12H"] = "CLOCK_FORMAT_12H",
}

ns.DIEL_POSITION_ORDER = {
	"TOPRIGHT",
	"TOPLEFT",
	"BOTTOMRIGHT",
	"BOTTOMLEFT",
	"OUTSIDE_TOPRIGHT",
	"DEFAULT",
	"HIDDEN",
}

ns.DIEL_POSITIONS = {
	["TOPRIGHT"] = "DIEL_POS_TOPRIGHT",
	["TOPLEFT"] = "DIEL_POS_TOPLEFT",
	["BOTTOMRIGHT"] = "DIEL_POS_BOTTOMRIGHT",
	["BOTTOMLEFT"] = "DIEL_POS_BOTTOMLEFT",
	["OUTSIDE_TOPRIGHT"] = "DIEL_POS_OUTSIDE_TOPRIGHT",
	["DEFAULT"] = "DIEL_POS_DEFAULT",
	["HIDDEN"] = "DIEL_POS_HIDDEN",
}

ns.TRACKING_POSITION_ORDER = {
	"TOPLEFT",
	"TOPRIGHT",
	"BOTTOMLEFT",
	"BOTTOMRIGHT",
	"OUTSIDE_TOPLEFT",
	"DEFAULT",
	"HIDDEN",
}

ns.TRACKING_POSITIONS = {
	["TOPLEFT"] = "TRACKING_POS_TOPLEFT",
	["TOPRIGHT"] = "TRACKING_POS_TOPRIGHT",
	["BOTTOMLEFT"] = "TRACKING_POS_BOTTOMLEFT",
	["BOTTOMRIGHT"] = "TRACKING_POS_BOTTOMRIGHT",
	["OUTSIDE_TOPLEFT"] = "TRACKING_POS_OUTSIDE_TOPLEFT",
	["DEFAULT"] = "TRACKING_POS_DEFAULT",
	["HIDDEN"] = "TRACKING_POS_HIDDEN",
}

ns.MAIL_POSITION_ORDER = {
	"TOPRIGHT",
	"TOPLEFT",
	"BOTTOMRIGHT",
	"BOTTOMLEFT",
	"DEFAULT",
}

ns.MAIL_POSITIONS = {
	["TOPRIGHT"] = "MAIL_POS_TOPRIGHT",
	["TOPLEFT"] = "MAIL_POS_TOPLEFT",
	["BOTTOMRIGHT"] = "MAIL_POS_BOTTOMRIGHT",
	["BOTTOMLEFT"] = "MAIL_POS_BOTTOMLEFT",
	["DEFAULT"] = "MAIL_POS_DEFAULT",
}

ns.MINIMAP_BUTTON_MODE_ORDER = {
	"SHOW",
	"HIDE",
	"COMPARTMENT",
}

ns.MINIMAP_BUTTON_MODES = {
	["SHOW"] = "MINIMAP_BUTTONS_SHOW",
	["HIDE"] = "MINIMAP_BUTTONS_HIDE",
	["COMPARTMENT"] = "MINIMAP_BUTTONS_COMPARTMENT",
}

ns.COMPARTMENT_POSITION_ORDER = {
	"OUTSIDE_TOPLEFT",
	"OUTSIDE_TOPRIGHT",
	"OUTSIDE_BOTTOMLEFT",
	"OUTSIDE_BOTTOMRIGHT",
	"TOPRIGHT",
	"TOPLEFT",
	"BOTTOMRIGHT",
	"BOTTOMLEFT",
	"DEFAULT",
	"HIDDEN",
}

ns.COMPARTMENT_POSITIONS = {
	["OUTSIDE_TOPRIGHT"] = "COMPARTMENT_POS_OUTSIDE_TOPRIGHT",
	["OUTSIDE_TOPLEFT"] = "COMPARTMENT_POS_OUTSIDE_TOPLEFT",
	["OUTSIDE_BOTTOMRIGHT"] = "COMPARTMENT_POS_OUTSIDE_BOTTOMRIGHT",
	["OUTSIDE_BOTTOMLEFT"] = "COMPARTMENT_POS_OUTSIDE_BOTTOMLEFT",
	["TOPRIGHT"] = "COMPARTMENT_POS_TOPRIGHT",
	["TOPLEFT"] = "COMPARTMENT_POS_TOPLEFT",
	["BOTTOMRIGHT"] = "COMPARTMENT_POS_BOTTOMRIGHT",
	["BOTTOMLEFT"] = "COMPARTMENT_POS_BOTTOMLEFT",
	["DEFAULT"] = "COMPARTMENT_POS_DEFAULT",
	["HIDDEN"] = "COMPARTMENT_POS_HIDDEN",
}

--- Return the active minimap shape ID for LibDBIcon and other button-positioning addons.
function GetMinimapShape()
	local shape = ns.db and ns.db.shape
	if shape and ns.SHAPES[shape] then
		return shape
	end
	return ns.DEFAULTS.shape
end

--- AddOn Compartment click handler declared in Glossymap.toc metadata.
function Glossymap_OnAddonCompartmentClick()
	if ns.OpenOptions then
		ns:OpenOptions()
	end
end

--- AddOn Compartment hover handler declared in Glossymap.toc metadata.
function Glossymap_OnAddonCompartmentEnter(arg1, arg2)
	local owner = (type(arg2) == "table" and arg2.GetObjectType) and arg2
		or (type(arg1) == "table" and arg1.GetObjectType) and arg1
		or AddonCompartmentFrame
	if GameTooltip and owner then
		GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
		GameTooltip:SetText(L.ADDON_NAME, 1, 1, 1)
		GameTooltip:AddLine(L.COMPARTMENT_TOOLTIP, nil, nil, nil, true)
		GameTooltip:Show()
	end
end

--- AddOn Compartment hover-leave handler declared in Glossymap.toc metadata.
function Glossymap_OnAddonCompartmentLeave()
	if GameTooltip then
		GameTooltip:Hide()
	end
end

local function EnsureBoolean(tbl, key, defaultValue)
	if type(tbl[key]) ~= "boolean" then
		tbl[key] = defaultValue
	end
end

local function NormalizeMinimapSize(value)
	if type(value) ~= "number" or value ~= value then
		return nil
	end
	if value < ns.MINIMAP_SIZE_MIN then
		value = ns.MINIMAP_SIZE_MIN
	elseif value > ns.MINIMAP_SIZE_MAX then
		value = ns.MINIMAP_SIZE_MAX
	end
	local step = ns.MINIMAP_SIZE_STEP
	return math.floor((value / step) + 0.5) * step
end

local function InitializeDatabase()
	if type(GlossymapDB) ~= "table" then
		GlossymapDB = {}
	end

	local version = type(GlossymapDB.schemaVersion) == "number" and GlossymapDB.schemaVersion or 0
	if version < 6 then
		if GlossymapDB.dielPosition == nil and type(GlossymapDB.hideDiel) == "boolean" then
			GlossymapDB.dielPosition = GlossymapDB.hideDiel and "HIDDEN" or "DEFAULT"
		end
		GlossymapDB.hideDiel = nil
	end
	if version < 7 then
		if GlossymapDB.compartmentPosition == nil and type(GlossymapDB.hideAddonCompartment) == "boolean" then
			GlossymapDB.compartmentPosition = GlossymapDB.hideAddonCompartment and "HIDDEN" or "OUTSIDE_TOPLEFT"
		end
		GlossymapDB.hideAddonCompartment = nil
	end
	if version < 8 then
		if GlossymapDB.compartmentPosition == "OUTSIDE_TOPRIGHT" then
			GlossymapDB.compartmentPosition = "OUTSIDE_TOPLEFT"
		end
	end

	-- Validate every key uniformly so saved false values are retained across loads.
	if type(GlossymapDB.shape) ~= "string" or not ns.SHAPES[GlossymapDB.shape] then
		GlossymapDB.shape = ns.DEFAULTS.shape
	end
	if type(GlossymapDB.borderStyle) ~= "string" or not ns.BORDER_STYLES[GlossymapDB.borderStyle] then
		GlossymapDB.borderStyle = ns.DEFAULTS.borderStyle
	end
	local normalizedSize = NormalizeMinimapSize(GlossymapDB.minimapSize)
	GlossymapDB.minimapSize = normalizedSize or ns.DEFAULTS.minimapSize
	if type(GlossymapDB.zoneTextPosition) ~= "string" or not ns.ZONE_POSITIONS[GlossymapDB.zoneTextPosition] then
		GlossymapDB.zoneTextPosition = ns.DEFAULTS.zoneTextPosition
	end
	if type(GlossymapDB.clockPosition) ~= "string" or not ns.CLOCK_POSITIONS[GlossymapDB.clockPosition] then
		GlossymapDB.clockPosition = ns.DEFAULTS.clockPosition
	end
	if type(GlossymapDB.clockFormat) ~= "string" or not ns.CLOCK_FORMATS[GlossymapDB.clockFormat] then
		GlossymapDB.clockFormat = ns.DEFAULTS.clockFormat
	end
	if type(GlossymapDB.trackingPosition) ~= "string" or not ns.TRACKING_POSITIONS[GlossymapDB.trackingPosition] then
		GlossymapDB.trackingPosition = ns.DEFAULTS.trackingPosition
	end
	if type(GlossymapDB.mailPosition) ~= "string" or not ns.MAIL_POSITIONS[GlossymapDB.mailPosition] then
		GlossymapDB.mailPosition = ns.DEFAULTS.mailPosition
	end
	if type(GlossymapDB.dielPosition) ~= "string" or not ns.DIEL_POSITIONS[GlossymapDB.dielPosition] then
		GlossymapDB.dielPosition = ns.DEFAULTS.dielPosition
	end
	if type(GlossymapDB.minimapButtons) ~= "string" or not ns.MINIMAP_BUTTON_MODES[GlossymapDB.minimapButtons] then
		GlossymapDB.minimapButtons = ns.DEFAULTS.minimapButtons
	end
	if type(GlossymapDB.compartmentPosition) ~= "string" or not ns.COMPARTMENT_POSITIONS[GlossymapDB.compartmentPosition] then
		GlossymapDB.compartmentPosition = ns.DEFAULTS.compartmentPosition
	end
	EnsureBoolean(GlossymapDB, "showCompass", ns.DEFAULTS.showCompass)
	EnsureBoolean(GlossymapDB, "cleanZoneText", ns.DEFAULTS.cleanZoneText)
	EnsureBoolean(GlossymapDB, "cleanTrackingButton", ns.DEFAULTS.cleanTrackingButton)
	EnsureBoolean(GlossymapDB, "cleanDiel", ns.DEFAULTS.cleanDiel)
	EnsureBoolean(GlossymapDB, "hideZoomButtons", ns.DEFAULTS.hideZoomButtons)
	EnsureBoolean(GlossymapDB, "hideCalendar", ns.DEFAULTS.hideCalendar)

	GlossymapDB.schemaVersion = CURRENT_SCHEMA
	ns.db = GlossymapDB
end

--- Apply all configured minimap border, compass, zone text, and clutter rules.
function ns:ApplyAll(skipButtonScan)
	if not self.db then
		return
	end
	if self.ApplyMinimap then
		self:ApplyMinimap(skipButtonScan)
	end
end

--- Change the active minimap border shape, syncing the Settings panel when registered.
function ns:SetShape(shapeId)
	if not shapeId or not self.SHAPES[shapeId] then
		return false
	end
	if not self.db then
		return false
	end
	self.db.shape = shapeId
	if self.SyncOptionValue then
		self:SyncOptionValue("shape", shapeId)
	end
	if self.ApplyShape then
		self:ApplyShape()
	else
		self:ApplyAll()
	end
	return true
end

--- Change the active minimap border style (GLOSS or THIN), syncing the Settings panel when registered.
function ns:SetBorderStyle(styleId)
	if not styleId or not self.BORDER_STYLES[styleId] then
		return false
	end
	if not self.db then
		return false
	end
	self.db.borderStyle = styleId
	if self.SyncOptionValue then
		self:SyncOptionValue("borderStyle", styleId)
	end
	if self.ApplyBorderStyleSetting then
		self:ApplyBorderStyleSetting()
	else
		self:ApplyAll()
	end
	return true
end

--- Change the minimap width/height in pixels, clamped and rounded to the supported step.
function ns:SetMinimapSize(size)
	if not self.db then
		return nil
	end
	local normalized = NormalizeMinimapSize(size)
	if not normalized then
		return nil
	end
	self.db.minimapSize = normalized
	if self.SyncOptionValue then
		self:SyncOptionValue("minimapSize", normalized)
	end
	if self.ApplySize then
		self:ApplySize()
	else
		self:ApplyAll()
	end
	return normalized
end

--- Change where Blizzard's minimap clock (TimeManagerClockButton) is anchored, or hide it.
function ns:SetClockPosition(posId)
	if not posId or not self.CLOCK_POSITIONS[posId] then
		return false
	end
	if not self.db then
		return false
	end
	self.db.clockPosition = posId
	if self.SyncOptionValue then
		self:SyncOptionValue("clockPosition", posId)
	end
	if self.ApplyClockSetting then
		self:ApplyClockSetting()
	else
		self:ApplyAll()
	end
	return true
end

--- Change the minimap clock display format (24H or 12H) without mutating user CVars.
function ns:SetClockFormat(formatId)
	if not formatId or not self.CLOCK_FORMATS[formatId] then
		return false
	end
	if not self.db then
		return false
	end
	self.db.clockFormat = formatId
	if self.SyncOptionValue then
		self:SyncOptionValue("clockFormat", formatId)
	end
	if self.ApplyClockSetting then
		self:ApplyClockSetting()
	else
		self:ApplyAll()
	end
	return true
end

--- Change where Blizzard's day/night cycle indicator (DielFrame) is anchored, or hide it.
function ns:SetDielPosition(posId)
	if not posId or not self.DIEL_POSITIONS[posId] then
		return false
	end
	if not self.db then
		return false
	end
	self.db.dielPosition = posId
	if self.SyncOptionValue then
		self:SyncOptionValue("dielPosition", posId)
	end
	if self.ApplyDielSetting then
		self:ApplyDielSetting()
	else
		self:ApplyAll()
	end
	return true
end

--- Change where Blizzard's minimap tracking magnifying glass is anchored, or hide it.
function ns:SetTrackingPosition(posId)
	if not posId or not self.TRACKING_POSITIONS[posId] then
		return false
	end
	if not self.db then
		return false
	end
	self.db.trackingPosition = posId
	if self.SyncOptionValue then
		self:SyncOptionValue("trackingPosition", posId)
	end
	if self.ApplyTrackingSetting then
		self:ApplyTrackingSetting()
	else
		self:ApplyAll()
	end
	return true
end

--- Change how extra third-party minimap buttons are handled (SHOW, HIDE, or COMPARTMENT).
function ns:SetMinimapButtonsMode(modeId)
	if not modeId or not self.MINIMAP_BUTTON_MODES[modeId] then
		return false
	end
	if not self.db then
		return false
	end
	self.db.minimapButtons = modeId
	-- Ensure Blizzard's AddOn Compartment is visible when moving buttons into it.
	if modeId == "COMPARTMENT" and self.db.compartmentPosition == "HIDDEN" then
		self.db.compartmentPosition = self.DEFAULTS.compartmentPosition
		if self.SyncOptionValue then
			self:SyncOptionValue("compartmentPosition", self.DEFAULTS.compartmentPosition)
		end
	end
	if self.SyncOptionValue then
		self:SyncOptionValue("minimapButtons", modeId)
	end
	if self.ApplyMinimapButtonsSetting then
		self:ApplyMinimapButtonsSetting()
	else
		self:ApplyAll()
	end
	return true
end

--- Change where Blizzard's AddOn Compartment button is anchored around the minimap, or hide it.
function ns:SetCompartmentPosition(posId)
	if not posId or not self.COMPARTMENT_POSITIONS[posId] then
		return false
	end
	if not self.db then
		return false
	end
	self.db.compartmentPosition = posId
	if self.SyncOptionValue then
		self:SyncOptionValue("compartmentPosition", posId)
	end
	if self.ApplyCompartmentSetting then
		self:ApplyCompartmentSetting()
	else
		self:ApplyAll()
	end
	return true
end

--- Reset all saved preferences in place so Blizzard Settings stays bound to GlossymapDB.
function ns:ResetDefaults()
	if type(GlossymapDB) ~= "table" then
		GlossymapDB = {}
	end
	for key, defaultValue in pairs(self.DEFAULTS) do
		GlossymapDB[key] = defaultValue
	end
	GlossymapDB.schemaVersion = CURRENT_SCHEMA
	self.db = GlossymapDB

	if self.SyncAllOptionValues then
		self:SyncAllOptionValues()
	end
	self:ApplyAll()
	print(L.RESET_DONE)
end

local initialized = false
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
	if event == "ADDON_LOADED" then
		if arg1 == addonName then
			if initialized then
				return
			end
			initialized = true
			InitializeDatabase()
			if ns.InitOptions then
				ns:InitOptions()
			end
			-- Defer third-party button scanning until PLAYER_ENTERING_WORLD so later addons have loaded.
			ns:ApplyAll(true)
		elseif initialized then
			if arg1 == "Blizzard_TimeManager" then
				if ns.ApplyClockSetting then
					ns:ApplyClockSetting()
				else
					ns:ApplyAll()
				end
			end
			if ns.ScheduleMinimapButtonScan then
				-- Pick up minimap buttons created by load-on-demand addons after Glossymap initializes.
				ns:ScheduleMinimapButtonScan()
			end
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		local isInitialLogin, isReloadingUi = arg1, arg2
		if isInitialLogin or isReloadingUi then
			ns:ApplyAll()
			-- Defer button scanning and LibDBIcon refresh by one frame so later-initialized addons snap cleanly.
			if C_Timer and C_Timer.After then
				C_Timer.After(0, function()
					if ns.ApplyMinimapButtons then
						ns:ApplyMinimapButtons()
					end
					if ns.RefreshMinimapButtons then
						ns:RefreshMinimapButtons()
					end
				end)
				-- One delayed sweep catches addons that defer minimap button creation past the first frame.
				C_Timer.After(1.5, function()
					if ns.ApplyMinimapButtons and ns.db and ns.db.minimapButtons ~= "SHOW" then
						ns:ApplyMinimapButtons()
					end
				end)
			end
		elseif initialized and ns.db and ns.db.showCompass and ns.ApplyCompassSetting then
			ns:ApplyCompassSetting()
		end
	elseif event == "PLAYER_REGEN_ENABLED" then
		if ns.pendingCombatRefresh then
			ns.pendingCombatRefresh = false
			ns:ApplyAll()
		end
	elseif event == "ZONE_CHANGED_NEW_AREA" then
		if initialized and ns.db and ns.db.showCompass and ns.ApplyCompassSetting then
			ns:ApplyCompassSetting()
		end
	end
end)
