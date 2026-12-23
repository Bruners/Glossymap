local _, ns = ...
local L = ns.L

local math_abs = math.abs
local math_sin = math.sin
local math_cos = math.cos
local math_max = math.max

-- Crop out the 15px transparent padding baked into Chinchilla's 256x256 Gloss textures
-- so the outer black hairline sits cleanly along the minimap edge.
local UV_MIN = 15 / 256
local UV_MID = 0.5
local UV_MAX = 241 / 256

local QUADRANT_KEYS = { "TL", "TR", "BL", "BR" }

local CARDINALS = {
	{ key = "N", labelKey = "COMPASS_N", cwBase = 0, point = "TOP", ox = 0, oy = 1 },
	{ key = "E", labelKey = "COMPASS_E", cwBase = math.pi * 0.5, point = "RIGHT", ox = 1, oy = 0 },
	{ key = "S", labelKey = "COMPASS_S", cwBase = math.pi, point = "BOTTOM", ox = 0, oy = -1 },
	{ key = "W", labelKey = "COMPASS_W", cwBase = -math.pi * 0.5, point = "LEFT", ox = -1, oy = 0 },
}

local FACING_EPSILON = 0.005
local DIAG_UNIT = 0.7071

local MAIL_CORNERS = {
	TOPRIGHT = { quadrant = "TR", sx = 1, sy = 1 },
	TOPLEFT = { quadrant = "TL", sx = -1, sy = 1 },
	BOTTOMRIGHT = { quadrant = "BR", sx = 1, sy = -1 },
	BOTTOMLEFT = { quadrant = "BL", sx = -1, sy = -1 },
}

local borderFrame
local quadrantTextures
local compassTexts
local compassMode
local lastFacing
local lastAppliedSize
local compassRx
local compassRy
local originalZoneState
local originalClockState
local originalDielState
local originalTrackingState
local originalMailState
local originalCompartmentState
local trackingAtlasResolved = false
local hasCleanTrackingAtlas = false
local croppedTrackingFile
local croppedTrackingU1
local croppedTrackingU2
local croppedTrackingV1
local croppedTrackingV2
local hooksInstalled = false
local clockHooksInstalled = false
local isHidingZone = false
local isHidingDiel = false
local isHidingCalendar = false
local isHidingCompartment = false
local isUpdatingZoom = false
local isHidingClock = false
local isHidingTracking = false
local isUpdatingMailPosition = false

local function IsRotateMinimapEnabled()
	if C_CVar and C_CVar.GetCVarBool then
		return C_CVar.GetCVarBool("rotateMinimap") == true
	end
	if GetCVarBool then
		return GetCVarBool("rotateMinimap") == true
	end
	return false
end

local function SetTextureHidden(tex, hidden)
	if not tex then
		return
	end
	if hidden then
		tex:SetAlpha(0)
		tex:Hide()
	else
		tex:SetAlpha(1)
	end
end

local function HideBlizzardMinimapChrome()
	-- Camelot/Minimap.lua swaps atlases and re-shows these textures inside UpdateMinimapConfig.
	SetTextureHidden(MinimapCompassTexture, true)
	SetTextureHidden(MinimapCompassTextureUnderlay, true)
end

local function ApplyCompassFixed()
	if not borderFrame or not compassTexts then
		return
	end
	for i = 1, #CARDINALS do
		local c = CARDINALS[i]
		local fs = compassTexts[c.key]
		fs:ClearAllPoints()
		fs:SetPoint("CENTER", borderFrame, c.point, c.ox, c.oy)
	end
	compassMode = "FIXED"
	lastFacing = nil
end

local function UpdateCompassRadii()
	if not borderFrame then
		return
	end
	compassRx = (borderFrame:GetWidth() or 200) * 0.5
	compassRy = (borderFrame:GetHeight() or 200) * 0.5
end

local function UpdateRotatedCompass()
	if not borderFrame or not compassTexts or not ns.db then
		return
	end
	local facing = GetPlayerFacing and GetPlayerFacing() or nil
	if not facing then
		-- GetPlayerFacing returns nil inside instances; fall back to fixed cardinals.
		if compassMode ~= "FIXED" then
			ApplyCompassFixed()
		end
		return
	end
	if compassMode == "ROTATED" and lastFacing and math_abs(facing - lastFacing) <= FACING_EPSILON then
		return
	end

	if not compassRx or compassRx <= 0 or not compassRy or compassRy <= 0 then
		UpdateCompassRadii()
	end
	local shapeDef = ns.SHAPES[ns.db.shape] or ns.SHAPES[ns.DEFAULTS.shape]
	local quadrants = shapeDef.quadrants
	local rx = compassRx or 100
	local ry = compassRy or 100

	for i = 1, #CARDINALS do
		local c = CARDINALS[i]
		local theta = facing + c.cwBase
		local dx = math_sin(theta)
		local dy = math_cos(theta)
		local qKey
		if dx < 0 then
			qKey = dy >= 0 and "TL" or "BL"
		else
			qKey = dy >= 0 and "TR" or "BR"
		end

		local px, py
		if quadrants[qKey] == "ROUND" then
			px = dx * rx
			py = dy * ry
		else
			local m = math_max(math_abs(dx), math_abs(dy))
			if m > 0 then
				px = (dx / m) * rx
				py = (dy / m) * ry
			else
				px = 0
				py = 0
			end
		end

		local fs = compassTexts[c.key]
		fs:ClearAllPoints()
		fs:SetPoint("CENTER", borderFrame, "CENTER", px, py)
	end

	compassMode = "ROTATED"
	lastFacing = facing
end

local function OnCompassUpdate()
	UpdateRotatedCompass()
end

local function ApplyCompass()
	if not borderFrame or not compassTexts or not ns.db then
		return
	end
	if not ns.db.showCompass then
		for i = 1, #CARDINALS do
			compassTexts[CARDINALS[i].key]:Hide()
		end
		borderFrame:SetScript("OnUpdate", nil)
		compassMode = nil
		lastFacing = nil
		return
	end

	for i = 1, #CARDINALS do
		compassTexts[CARDINALS[i].key]:Show()
	end

	if IsRotateMinimapEnabled() then
		lastFacing = nil
		compassMode = nil
		UpdateRotatedCompass()
		-- Attach OnUpdate only while rotating minimap is active to keep idle CPU at zero.
		borderFrame:SetScript("OnUpdate", OnCompassUpdate)
	else
		borderFrame:SetScript("OnUpdate", nil)
		ApplyCompassFixed()
	end
end

local function EnsureBorderFrame()
	if borderFrame or not Minimap then
		return borderFrame
	end

	borderFrame = CreateFrame("Frame", "GlossymapBorderFrame", Minimap)
	ns.borderFrame = borderFrame
	borderFrame:EnableMouse(false)
	-- Keep the decorative border outside Forever SmartNavigation and MinimapCluster layout bounds.
	borderFrame.smartNavigationIgnored = true
	borderFrame.ignoreInLayout = true
	borderFrame:ClearAllPoints()
	borderFrame:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -1, 1)
	borderFrame:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMRIGHT", 1, -1)

	local level = (MinimapBackdrop and MinimapBackdrop:GetFrameLevel()) or (Minimap:GetFrameLevel() + 1)
	borderFrame:SetFrameLevel(level)

	quadrantTextures = {}
	for i = 1, #QUADRANT_KEYS do
		local qKey = QUADRANT_KEYS[i]
		local tex = borderFrame:CreateTexture(nil, "OVERLAY", nil, 3)
		quadrantTextures[qKey] = tex
	end

	quadrantTextures.TL:SetPoint("TOPLEFT", borderFrame, "TOPLEFT")
	quadrantTextures.TL:SetPoint("BOTTOMRIGHT", borderFrame, "CENTER")
	quadrantTextures.TL:SetTexCoord(UV_MIN, UV_MID, UV_MIN, UV_MID)

	quadrantTextures.TR:SetPoint("TOPLEFT", borderFrame, "TOP")
	quadrantTextures.TR:SetPoint("BOTTOMRIGHT", borderFrame, "RIGHT")
	quadrantTextures.TR:SetTexCoord(UV_MID, UV_MAX, UV_MIN, UV_MID)

	quadrantTextures.BL:SetPoint("TOPLEFT", borderFrame, "LEFT")
	quadrantTextures.BL:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOM")
	quadrantTextures.BL:SetTexCoord(UV_MIN, UV_MID, UV_MID, UV_MAX)

	quadrantTextures.BR:SetPoint("TOPLEFT", borderFrame, "CENTER")
	quadrantTextures.BR:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOMRIGHT")
	quadrantTextures.BR:SetTexCoord(UV_MID, UV_MAX, UV_MID, UV_MAX)

	compassTexts = {}
	for i = 1, #CARDINALS do
		local c = CARDINALS[i]
		local fs = borderFrame:CreateFontString(nil, "OVERLAY")
		fs:SetDrawLayer("OVERLAY", 5)
		fs:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
		fs:SetTextColor(1, 1, 1, 1)
		fs:SetShadowOffset(1, -1)
		fs:SetShadowColor(0, 0, 0, 0.85)
		fs:SetText(L[c.labelKey])
		compassTexts[c.key] = fs
	end

	UpdateCompassRadii()
	borderFrame:SetScript("OnSizeChanged", function()
		UpdateCompassRadii()
		if compassMode == "ROTATED" then
			lastFacing = nil
			UpdateRotatedCompass()
		end
	end)

	return borderFrame
end

--- Ask LibDBIcon-1.0 to recalculate minimap button positions for the active shape and size.
function ns:RefreshMinimapButtons()
	if self.db and self.db.minimapButtons ~= "SHOW" then
		return
	end
	local libStub = _G.LibStub
	local ldbi = libStub and libStub("LibDBIcon-1.0", true)
	if not (ldbi and ldbi.Refresh) then
		return
	end

	-- Pass only the button name so each addon's own saved button db remains untouched.
	if ldbi.GetButtonList then
		local buttons = ldbi:GetButtonList()
		if type(buttons) == "table" then
			for i = 1, #buttons do
				pcall(ldbi.Refresh, ldbi, buttons[i])
			end
		end
	elseif type(ldbi.objects) == "table" then
		for name in pairs(ldbi.objects) do
			pcall(ldbi.Refresh, ldbi, name)
		end
	end
end

local function ApplyMinimapSize()
	if not Minimap or not ns.db then
		return
	end
	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end

	local size = ns.db.minimapSize or ns.DEFAULTS.minimapSize
	Minimap:SetSize(size, size)
	UpdateCompassRadii()

	if MinimapCluster and MinimapCluster.MinimapContainer then
		MinimapCluster.MinimapContainer:SetSize(size + 16, size + 24)
	end
	if MinimapBackdrop then
		MinimapBackdrop:SetSize(size + 16, size + 24)
	end
	if MinimapCluster and MinimapCluster.Layout then
		MinimapCluster:Layout()
	end

	-- Nudge zoom once per size change so WoW redraws minimap tiles at the new dimensions.
	if lastAppliedSize ~= size then
		lastAppliedSize = size
		if Minimap.GetZoom and Minimap.SetZoom and Minimap.GetZoomLevels then
			local zoom = Minimap:GetZoom()
			local levels = Minimap:GetZoomLevels() or 0
			if zoom and zoom > 0 then
				Minimap:SetZoom(zoom - 1)
				Minimap:SetZoom(zoom)
			elseif levels > 1 then
				Minimap:SetZoom(1)
				Minimap:SetZoom(0)
			end
		end
	end
end

local function CaptureOriginalMailState()
	if originalMailState then
		return
	end
	local indicator = MinimapCluster and MinimapCluster.IndicatorFrame
	if not indicator then
		return
	end
	local state = {
		frameLevel = indicator:GetFrameLevel(),
		points = {},
	}
	for i = 1, indicator:GetNumPoints() do
		local point, relativeTo, relativePoint, ox, oy = indicator:GetPoint(i)
		state.points[i] = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, ox = ox, oy = oy }
	end
	originalMailState = state
end

local function ApplyMailPosition()
	local indicator = MinimapCluster and MinimapCluster.IndicatorFrame
	if not indicator or not Minimap or not ns.db then
		return
	end
	CaptureOriginalMailState()

	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end
	if isUpdatingMailPosition then
		return
	end

	isUpdatingMailPosition = true
	local pos = ns.db.mailPosition or ns.DEFAULTS.mailPosition
	if pos == "DEFAULT" then
		if originalMailState then
			if originalMailState.frameLevel then
				indicator:SetFrameLevel(originalMailState.frameLevel)
			end
			indicator:ClearAllPoints()
			for i = 1, #originalMailState.points do
				local pt = originalMailState.points[i]
				indicator:SetPoint(pt.point, pt.relativeTo, pt.relativePoint, pt.ox, pt.oy)
			end
		end
		if _G.MiniMapIndicatorFrame_UpdatePosition then
			_G.MiniMapIndicatorFrame_UpdatePosition()
		end
		isUpdatingMailPosition = false
		return
	end

	local corner = MAIL_CORNERS[pos] or MAIL_CORNERS.TOPRIGHT
	local shapeDef = ns.SHAPES[ns.db.shape] or ns.SHAPES[ns.DEFAULTS.shape]
	indicator:ClearAllPoints()
	if shapeDef.quadrants[corner.quadrant] == "ROUND" then
		local r = (Minimap:GetWidth() or ns.DEFAULTS.minimapSize) * 0.5
		local diag = r * DIAG_UNIT
		indicator:SetPoint("CENTER", Minimap, "CENTER", corner.sx * diag, corner.sy * diag)
	else
		indicator:SetPoint(pos, Minimap, pos, -corner.sx * 6, -corner.sy * 6)
	end

	local baseLevel = (borderFrame and borderFrame:GetFrameLevel()) or Minimap:GetFrameLevel()
	indicator:SetFrameLevel(baseLevel + 2)
	isUpdatingMailPosition = false
end

local function ApplyBorderAndMask()
	if not Minimap or not ns.db then
		return
	end
	EnsureBorderFrame()

	local shapeDef = ns.SHAPES[ns.db.shape] or ns.SHAPES[ns.DEFAULTS.shape]
	if shapeDef.mask and Minimap.SetMaskTexture then
		Minimap:SetMaskTexture(shapeDef.mask)
	end

	for i = 1, #QUADRANT_KEYS do
		local qKey = QUADRANT_KEYS[i]
		local qType = shapeDef.quadrants[qKey]
		local texturePath = (qType == "ROUND") and ns.BORDER_ROUND or ns.BORDER_SQUARE
		quadrantTextures[qKey]:SetTexture(texturePath)
	end

	local level = (MinimapBackdrop and MinimapBackdrop:GetFrameLevel()) or (Minimap:GetFrameLevel() + 1)
	borderFrame:SetFrameLevel(level)

	HideBlizzardMinimapChrome()
	ApplyCompass()
end

local function CaptureOriginalZoneState()
	if originalZoneState then
		return
	end
	local zoneBtn = MinimapCluster and MinimapCluster.ZoneTextButton
	if not zoneBtn then
		return
	end
	local state = {
		btnWidth = zoneBtn:GetWidth(),
		btnHeight = zoneBtn:GetHeight(),
		textPoints = {},
	}
	if MinimapZoneText then
		local font, size, flags = MinimapZoneText:GetFont()
		state.font = font
		state.fontSize = size
		state.fontFlags = flags
		state.justifyH = MinimapZoneText:GetJustifyH()
		state.textWidth = MinimapZoneText:GetWidth()
		state.textHeight = MinimapZoneText:GetHeight()
		state.shadowX, state.shadowY = MinimapZoneText:GetShadowOffset()
		state.shadowR, state.shadowG, state.shadowB, state.shadowA = MinimapZoneText:GetShadowColor()
		for i = 1, MinimapZoneText:GetNumPoints() do
			local point, relativeTo, relativePoint, ox, oy = MinimapZoneText:GetPoint(i)
			state.textPoints[i] = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, ox = ox, oy = oy }
		end
	end
	originalZoneState = state
end

local function ApplyZoneTextStyle()
	local zoneBtn = MinimapCluster and MinimapCluster.ZoneTextButton
	if not zoneBtn or not ns.db then
		return
	end
	CaptureOriginalZoneState()

	if ns.db.cleanZoneText then
		SetTextureHidden(zoneBtn.StateTexture, true)
		SetTextureHidden(zoneBtn.AddTexture, true)
		if MinimapZoneText then
			MinimapZoneText:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
			MinimapZoneText:SetShadowOffset(1, -1)
			MinimapZoneText:SetShadowColor(0, 0, 0, 0.85)
		end
	else
		if zoneBtn.StateTexture then
			zoneBtn.StateTexture:SetAlpha(1)
			zoneBtn.StateTexture:Show()
		end
		if zoneBtn.AddTexture then
			zoneBtn.AddTexture:SetAlpha(0)
		end
		if MinimapZoneText and originalZoneState and originalZoneState.font then
			MinimapZoneText:SetFont(originalZoneState.font, originalZoneState.fontSize or 11, originalZoneState.fontFlags or "")
			if originalZoneState.shadowX then
				MinimapZoneText:SetShadowOffset(originalZoneState.shadowX, originalZoneState.shadowY)
			end
			if originalZoneState.shadowR then
				MinimapZoneText:SetShadowColor(originalZoneState.shadowR, originalZoneState.shadowG, originalZoneState.shadowB, originalZoneState.shadowA)
			end
		end
	end
end

local function RestoreZoneTextPoints()
	if not MinimapZoneText or not originalZoneState then
		return
	end
	MinimapZoneText:ClearAllPoints()
	for i = 1, #originalZoneState.textPoints do
		local pt = originalZoneState.textPoints[i]
		MinimapZoneText:SetPoint(pt.point, pt.relativeTo, pt.relativePoint, pt.ox, pt.oy)
	end
	if originalZoneState.textWidth and originalZoneState.textWidth > 0 then
		MinimapZoneText:SetWidth(originalZoneState.textWidth)
	end
	if originalZoneState.textHeight and originalZoneState.textHeight > 0 then
		MinimapZoneText:SetHeight(originalZoneState.textHeight)
	end
	if originalZoneState.justifyH then
		MinimapZoneText:SetJustifyH(originalZoneState.justifyH)
	end
end

local function ApplyZoneTextPosition()
	local zoneBtn = MinimapCluster and MinimapCluster.ZoneTextButton
	if not zoneBtn or not ns.db then
		return
	end
	CaptureOriginalZoneState()
	ApplyZoneTextStyle()

	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end

	local pos = ns.db.zoneTextPosition
	local clockPos = ns.db.clockPosition or ns.DEFAULTS.clockPosition
	local clockReserve = (ns.db.clockFormat == "12H") and -66 or -44
	if pos == "HIDDEN" then
		zoneBtn:Hide()
		return
	end

	zoneBtn:Show()
	if pos == "BOTTOMLEFT" then
		zoneBtn:ClearAllPoints()
		zoneBtn:SetPoint("TOPLEFT", Minimap, "BOTTOMLEFT", 2, -6)
		zoneBtn:SetSize(math.max(120, (Minimap:GetWidth() or 198) - 4), 18)
		if MinimapZoneText then
			MinimapZoneText:ClearAllPoints()
			if clockPos == "BOTTOMRIGHT" or clockPos == "DEFAULT" then
				-- Reserve space on the right so long zone names truncate cleanly before the clock.
				MinimapZoneText:SetPoint("TOPLEFT", zoneBtn, "TOPLEFT", 0, 0)
				MinimapZoneText:SetPoint("BOTTOMRIGHT", zoneBtn, "BOTTOMRIGHT", clockReserve, 0)
			else
				MinimapZoneText:SetAllPoints(zoneBtn)
			end
			MinimapZoneText:SetJustifyH("LEFT")
		end
	elseif pos == "TOP" then
		zoneBtn:ClearAllPoints()
		zoneBtn:SetPoint("BOTTOM", Minimap, "TOP", 0, 8)
		zoneBtn:SetSize(math.max(120, Minimap:GetWidth() or 198), 18)
		if MinimapZoneText then
			MinimapZoneText:ClearAllPoints()
			if clockPos == "DEFAULT" then
				MinimapZoneText:SetPoint("TOPLEFT", zoneBtn, "TOPLEFT", 0, 0)
				MinimapZoneText:SetPoint("BOTTOMRIGHT", zoneBtn, "BOTTOMRIGHT", clockReserve, 0)
			else
				MinimapZoneText:SetAllPoints(zoneBtn)
			end
			MinimapZoneText:SetJustifyH("CENTER")
		end
	else
		-- DEFAULT: restore Blizzard's cached anchor points and original label layout.
		if originalZoneState and originalZoneState.btnWidth then
			zoneBtn:SetSize(originalZoneState.btnWidth, originalZoneState.btnHeight)
		end
		if MinimapCluster.ResetFramePoints and zoneBtn.defaultFramePoints then
			MinimapCluster:ResetFramePoints(zoneBtn)
		end
		RestoreZoneTextPoints()
	end
end

local function IsUseLocalTime()
	if C_CVar and C_CVar.GetCVarBool then
		return C_CVar.GetCVarBool("timeMgrUseLocalTime") == true
	end
	if GetCVarBool then
		return GetCVarBool("timeMgrUseLocalTime") == true
	end
	return false
end

local function FormatClockTime()
	local hour, minute
	if IsUseLocalTime() and date then
		local t = date("*t")
		hour, minute = t and t.hour, t and t.min
	elseif GetGameTime then
		hour, minute = GetGameTime()
	end
	if not hour or not minute then
		return nil
	end
	if ns.db and ns.db.clockFormat == "12H" then
		local suffix = (hour >= 12) and (_G.TIMEMANAGER_PM or "PM") or (_G.TIMEMANAGER_AM or "AM")
		local h12 = hour % 12
		if h12 == 0 then
			h12 = 12
		end
		return string.format("%d:%02d %s", h12, minute, suffix)
	end
	return string.format("%02d:%02d", hour, minute)
end

local function ApplyClockFormat()
	if not (TimeManagerClockTicker and ns.db) then
		return
	end
	local formatted = FormatClockTime()
	if formatted then
		TimeManagerClockTicker:SetText(formatted)
	end
	if TimeManagerClockButton and not InCombatLockdown() then
		local baseWidth = (originalClockState and originalClockState.width) or 40
		local baseHeight = (originalClockState and originalClockState.height) or 16
		if ns.db.clockFormat == "12H" then
			TimeManagerClockButton:SetSize(math_max(baseWidth, 62), baseHeight)
		else
			TimeManagerClockButton:SetSize(baseWidth, baseHeight)
		end
	end
end

local function CaptureOriginalClockState()
	if originalClockState or not TimeManagerClockButton then
		return
	end
	local state = {
		frameLevel = TimeManagerClockButton:GetFrameLevel(),
		width = TimeManagerClockButton:GetWidth(),
		height = TimeManagerClockButton:GetHeight(),
		points = {},
		tickerPoints = {},
	}
	for i = 1, TimeManagerClockButton:GetNumPoints() do
		local point, relativeTo, relativePoint, ox, oy = TimeManagerClockButton:GetPoint(i)
		state.points[i] = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, ox = ox, oy = oy }
	end
	if TimeManagerClockTicker then
		for i = 1, TimeManagerClockTicker:GetNumPoints() do
			local point, relativeTo, relativePoint, ox, oy = TimeManagerClockTicker:GetPoint(i)
			state.tickerPoints[i] = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, ox = ox, oy = oy }
		end
		if TimeManagerClockTicker.GetShadowOffset then
			state.shadowX, state.shadowY = TimeManagerClockTicker:GetShadowOffset()
		end
		if TimeManagerClockTicker.GetShadowColor then
			state.shadowR, state.shadowG, state.shadowB, state.shadowA = TimeManagerClockTicker:GetShadowColor()
		end
	end
	originalClockState = state
end

local function InstallClockHooks()
	if clockHooksInstalled or not TimeManagerClockButton then
		return
	end
	clockHooksInstalled = true
	local function HandleClockShow(self)
		if ns.db and ns.db.clockPosition == "HIDDEN" and not isHidingClock and not InCombatLockdown() then
			isHidingClock = true
			self:Hide()
			isHidingClock = false
		end
	end
	if TimeManagerClockButton.HookScript then
		TimeManagerClockButton:HookScript("OnShow", HandleClockShow)
	else
		hooksecurefunc(TimeManagerClockButton, "Show", HandleClockShow)
	end
	if _G.TimeManagerClockButton_Update then
		hooksecurefunc("TimeManagerClockButton_Update", ApplyClockFormat)
	end
end

local function ApplyClockPosition()
	if not TimeManagerClockButton or not Minimap or not ns.db then
		return
	end
	CaptureOriginalClockState()
	InstallClockHooks()

	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end

	local pos = ns.db.clockPosition or ns.DEFAULTS.clockPosition
	if pos == "HIDDEN" then
		if not isHidingClock then
			isHidingClock = true
			TimeManagerClockButton:Hide()
			isHidingClock = false
		end
		return
	end

	TimeManagerClockButton:Show()
	ApplyClockFormat()
	if pos == "DEFAULT" then
		if originalClockState then
			if originalClockState.frameLevel then
				TimeManagerClockButton:SetFrameLevel(originalClockState.frameLevel)
			end
			TimeManagerClockButton:ClearAllPoints()
			for i = 1, #originalClockState.points do
				local pt = originalClockState.points[i]
				TimeManagerClockButton:SetPoint(pt.point, pt.relativeTo, pt.relativePoint, pt.ox, pt.oy)
			end
			if TimeManagerClockTicker then
				TimeManagerClockTicker:ClearAllPoints()
				for i = 1, #originalClockState.tickerPoints do
					local pt = originalClockState.tickerPoints[i]
					TimeManagerClockTicker:SetPoint(pt.point, pt.relativeTo, pt.relativePoint, pt.ox, pt.oy)
				end
				if originalClockState.shadowX and TimeManagerClockTicker.SetShadowOffset then
					TimeManagerClockTicker:SetShadowOffset(originalClockState.shadowX, originalClockState.shadowY)
				end
				if originalClockState.shadowR and TimeManagerClockTicker.SetShadowColor then
					TimeManagerClockTicker:SetShadowColor(originalClockState.shadowR, originalClockState.shadowG, originalClockState.shadowB, originalClockState.shadowA)
				end
			end
		end
		return
	end

	if TimeManagerClockTicker then
		TimeManagerClockTicker:ClearAllPoints()
		TimeManagerClockTicker:SetPoint("CENTER", 0, 0)
		if TimeManagerClockTicker.SetShadowOffset then
			TimeManagerClockTicker:SetShadowOffset(1, -1)
		end
		if TimeManagerClockTicker.SetShadowColor then
			TimeManagerClockTicker:SetShadowColor(0, 0, 0, 0.85)
		end
	end

	local baseLevel = (borderFrame and borderFrame:GetFrameLevel()) or Minimap:GetFrameLevel()
	TimeManagerClockButton:SetFrameLevel(math.max(11, baseLevel + 2))
	TimeManagerClockButton:ClearAllPoints()

	if pos == "BOTTOMRIGHT" then
		TimeManagerClockButton:SetPoint("TOPRIGHT", Minimap, "BOTTOMRIGHT", -2, -6)
	elseif pos == "BOTTOMLEFT" then
		TimeManagerClockButton:SetPoint("TOPLEFT", Minimap, "BOTTOMLEFT", 2, -6)
	elseif pos == "TOPRIGHT" then
		TimeManagerClockButton:SetPoint("BOTTOMRIGHT", Minimap, "TOPRIGHT", -2, 6)
	elseif pos == "TOPLEFT" then
		TimeManagerClockButton:SetPoint("BOTTOMLEFT", Minimap, "TOPLEFT", 2, 6)
	elseif pos == "TOP" then
		TimeManagerClockButton:SetPoint("BOTTOM", Minimap, "TOP", 0, 8)
	elseif pos == "BOTTOM" then
		local playerCoords = MinimapCluster and MinimapCluster.MinimapContainer and MinimapCluster.MinimapContainer.PlayerCoords
		if playerCoords and playerCoords.IsShown and playerCoords:IsShown() then
			TimeManagerClockButton:SetPoint("TOP", playerCoords, "BOTTOM", 0, -2)
		else
			TimeManagerClockButton:SetPoint("TOP", Minimap, "BOTTOM", 0, -8)
		end
	end
end

local function FindDielBorderInRegions(bg, customBg, ...)
	local fallback
	local count = select("#", ...)
	for i = 1, count do
		local region = select(i, ...)
		if region and region ~= bg and region ~= customBg and region.IsObjectType and region:IsObjectType("Texture") then
			if region.GetAtlas and region:GetAtlas() == "UI-HUD-Minimap-Frame-Cycle" then
				return region
			end
			if not fallback then
				fallback = region
			end
		end
	end
	return fallback
end

local function FindDielBorderTexture(diel)
	if not (diel and diel.GetRegions) then
		return nil
	end
	return FindDielBorderInRegions(diel.Background, diel._glossymapBg, diel:GetRegions())
end

local function CaptureOriginalDielState()
	if originalDielState then
		return
	end
	local diel = MinimapCluster and MinimapCluster.DielFrame
	if not diel then
		return
	end
	local state = {
		width = diel:GetWidth(),
		height = diel:GetHeight(),
		frameLevel = diel:GetFrameLevel(),
		scale = diel.GetScale and diel:GetScale() or 1,
		borderTexture = FindDielBorderTexture(diel),
		points = {},
	}
	for i = 1, diel:GetNumPoints() do
		local point, relativeTo, relativePoint, ox, oy = diel:GetPoint(i)
		state.points[i] = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, ox = ox, oy = oy }
	end
	if diel.Background then
		state.bgWidth = diel.Background:GetWidth()
		state.bgHeight = diel.Background:GetHeight()
	end
	originalDielState = state
end

local function ApplyDielStyle()
	local diel = MinimapCluster and MinimapCluster.DielFrame
	if not (diel and ns.db) then
		return
	end
	CaptureOriginalDielState()

	local borderTex = (originalDielState and originalDielState.borderTexture) or FindDielBorderTexture(diel)
	if ns.db.cleanDiel then
		SetTextureHidden(borderTex, true)
		if not diel._glossymapBg then
			local bg = diel:CreateTexture(nil, "BACKGROUND", nil, -1)
			bg:SetColorTexture(0.05, 0.05, 0.07, 0.45)
			bg:SetPoint("CENTER", diel, "CENTER", 0, 0)
			bg:SetSize(20, 20)
			if diel.CreateMaskTexture and bg.AddMaskTexture then
				local mask = diel:CreateMaskTexture()
				mask:SetTexture(ns.MEDIA_PATH .. "Mask-Round.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
				mask:SetAllPoints(bg)
				bg:AddMaskTexture(mask)
				diel._glossymapBgMask = mask
			end
			diel._glossymapBg = bg
		end
		diel._glossymapBg:Show()
		diel:SetSize(20, 20)
		if diel.Background then
			diel.Background:ClearAllPoints()
			diel.Background:SetPoint("CENTER", diel, "CENTER", 0, 0)
			diel.Background:SetSize(16, 16)
		end
	else
		if borderTex then
			borderTex:SetAlpha(1)
			borderTex:Show()
		end
		if diel._glossymapBg then
			diel._glossymapBg:Hide()
		end
		local w = (originalDielState and originalDielState.width) or 24
		local h = (originalDielState and originalDielState.height) or 24
		diel:SetSize(w, h)
		if diel.Background then
			local atlas = diel.Background.GetAtlas and diel.Background:GetAtlas() or nil
			local atlasInfo = atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) or nil
			local bw = (atlasInfo and atlasInfo.width) or (originalDielState and originalDielState.bgWidth) or w
			local bh = (atlasInfo and atlasInfo.height) or (originalDielState and originalDielState.bgHeight) or h
			diel.Background:ClearAllPoints()
			diel.Background:SetPoint("CENTER", diel, "CENTER", 0, 0)
			diel.Background:SetSize(bw, bh)
		end
	end
end

local function ApplyDielPosition()
	local diel = MinimapCluster and MinimapCluster.DielFrame
	if not (diel and Minimap and ns.db) then
		return
	end
	CaptureOriginalDielState()
	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end

	ApplyDielStyle()

	local pos = ns.db.dielPosition or ns.DEFAULTS.dielPosition
	if pos == "HIDDEN" then
		if not isHidingDiel then
			isHidingDiel = true
			diel:Hide()
			isHidingDiel = false
		end
		return
	end

	diel:Show()
	local baseLevel = (borderFrame and borderFrame:GetFrameLevel()) or Minimap:GetFrameLevel()
	if pos == "DEFAULT" then
		if originalDielState then
			diel:SetScale(originalDielState.scale or 1)
			diel:ClearAllPoints()
			for i = 1, #originalDielState.points do
				local pt = originalDielState.points[i]
				diel:SetPoint(pt.point, pt.relativeTo, pt.relativePoint, pt.ox, pt.oy)
			end
			local defaultLevel = originalDielState.frameLevel or 5
			diel:SetFrameLevel(ns.db.cleanDiel and math_max(defaultLevel, baseLevel + 2) or defaultLevel)
		end
		return
	end

	diel:SetScale(1)
	diel:SetFrameLevel(math_max(10, baseLevel + 2))
	diel:ClearAllPoints()
	if pos == "OUTSIDE_TOPRIGHT" then
		diel:SetPoint("BOTTOMRIGHT", Minimap, "TOPRIGHT", -2, 5)
	else
		local corner = MAIL_CORNERS[pos] or MAIL_CORNERS.TOPRIGHT
		local shapeDef = ns.SHAPES[ns.db.shape] or ns.SHAPES[ns.DEFAULTS.shape]
		if shapeDef.quadrants[corner.quadrant] == "ROUND" then
			local r = (Minimap:GetWidth() or ns.DEFAULTS.minimapSize) * 0.5
			local diag = r * DIAG_UNIT
			diel:SetPoint("CENTER", Minimap, "CENTER", corner.sx * diag, corner.sy * diag)
		else
			diel:SetPoint(pos, Minimap, pos, -corner.sx * 6, -corner.sy * 6)
		end
	end
end

local function CaptureOriginalTrackingState()
	if originalTrackingState then
		return
	end
	local tracking = MinimapCluster and MinimapCluster.Tracking
	if not tracking then
		return
	end
	local state = {
		frameLevel = tracking:GetFrameLevel(),
		width = tracking:GetWidth(),
		height = tracking:GetHeight(),
		points = {},
	}
	for i = 1, tracking:GetNumPoints() do
		local point, relativeTo, relativePoint, ox, oy = tracking:GetPoint(i)
		state.points[i] = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, ox = ox, oy = oy }
	end
	if tracking.Button then
		state.btnWidth = tracking.Button:GetWidth()
		state.btnHeight = tracking.Button:GetHeight()
	end
	originalTrackingState = state
end

local function ResolveTrackingAtlasInfo()
	if trackingAtlasResolved then
		return
	end
	trackingAtlasResolved = true
	if not (C_Texture and C_Texture.GetAtlasInfo) then
		return
	end
	if C_Texture.GetAtlasInfo("ui-hud-minimap-tracking-up") ~= nil then
		hasCleanTrackingAtlas = true
		return
	end
	-- Trim 20% from each edge of Forever's framed atlas so only the magnifying glass remains.
	local info = C_Texture.GetAtlasInfo("ui-hud-minimap-tracking-button")
	if info and info.file then
		local du = (info.rightTexCoord - info.leftTexCoord) * 0.20
		local dv = (info.bottomTexCoord - info.topTexCoord) * 0.20
		croppedTrackingFile = info.file
		croppedTrackingU1 = info.leftTexCoord + du
		croppedTrackingU2 = info.rightTexCoord - du
		croppedTrackingV1 = info.topTexCoord + dv
		croppedTrackingV2 = info.bottomTexCoord - dv
	end
end

local function ApplyTrackingStyle()
	local tracking = MinimapCluster and MinimapCluster.Tracking
	local btn = tracking and tracking.Button
	if not (tracking and btn and ns.db) then
		return
	end
	CaptureOriginalTrackingState()

	if ns.db.cleanTrackingButton then
		SetTextureHidden(tracking.Background, true)
		if btn.AddTexture then
			btn.AddTexture:SetAlpha(0)
			btn.AddTexture:Hide()
		end
		if not btn._glossymapBg then
			local bg = btn:CreateTexture(nil, "BACKGROUND", nil, -1)
			bg:SetColorTexture(0.05, 0.05, 0.07, 0.45)
			bg:SetPoint("CENTER", btn, "CENTER", 0, 0)
			bg:SetSize(20, 20)
			btn._glossymapBg = bg
		end
		btn._glossymapBg:Show()
		btn:SetSize(20, 20)

		if btn.StateTexture then
			ResolveTrackingAtlasInfo()
			local isDown = (btn.IsDownOver and btn:IsDownOver()) or (btn.IsDown and btn:IsDown())
			local isOver = (btn.IsOver and btn:IsOver()) or (btn.IsMenuOpen and btn:IsMenuOpen())
			if hasCleanTrackingAtlas then
				local atlas = "ui-hud-minimap-tracking-up"
				if isDown then
					atlas = "ui-hud-minimap-tracking-down"
				elseif isOver then
					atlas = "ui-hud-minimap-tracking-mouseover"
				end
				btn.StateTexture:SetTexCoord(0, 1, 0, 1)
				btn.StateTexture:SetAtlas(atlas, false)
				btn.StateTexture:ClearAllPoints()
				btn.StateTexture:SetPoint("CENTER", 0, 0)
				btn.StateTexture:SetSize(15, 16)
				btn.StateTexture:SetVertexColor(1, 1, 1, 1)
				btn.StateTexture:SetAlpha(1)
				btn.StateTexture:Show()
			elseif croppedTrackingFile then
				btn.StateTexture:SetTexture(croppedTrackingFile)
				btn.StateTexture:SetTexCoord(
					croppedTrackingU1,
					croppedTrackingU2,
					croppedTrackingV1,
					croppedTrackingV2
				)
				btn.StateTexture:ClearAllPoints()
				btn.StateTexture:SetPoint("CENTER", 0, 0)
				btn.StateTexture:SetSize(16, 16)
				if isDown then
					btn.StateTexture:SetVertexColor(0.8, 0.8, 0.8, 1)
				elseif isOver then
					btn.StateTexture:SetVertexColor(1, 1, 1, 1)
				else
					btn.StateTexture:SetVertexColor(0.9, 0.9, 0.9, 0.92)
				end
				btn.StateTexture:SetAlpha(1)
				btn.StateTexture:Show()
			end
		end
	else
		if tracking.Background then
			tracking.Background:SetAlpha(1)
			tracking.Background:Show()
		end
		if btn._glossymapBg then
			btn._glossymapBg:Hide()
		end
		local w = (originalTrackingState and originalTrackingState.btnWidth) or 23
		local h = (originalTrackingState and originalTrackingState.btnHeight) or 23
		btn:SetSize(w, h)
		if btn.StateTexture then
			-- Reset TexCoord before restoring the atlas so a previous UV crop does not leak.
			btn.StateTexture:SetTexCoord(0, 1, 0, 1)
			btn.StateTexture:ClearAllPoints()
			btn.StateTexture:SetPoint("CENTER", 0, 0)
			btn.StateTexture:SetVertexColor(1, 1, 1, 1)
			btn.StateTexture:SetAlpha(1)
			btn.StateTexture:SetAtlas("ui-hud-minimap-tracking-button", (TextureKitConstants and TextureKitConstants.UseAtlasSize) or true)
			btn.StateTexture:Show()
		end
	end
end

local function ApplyTrackingPosition()
	local tracking = MinimapCluster and MinimapCluster.Tracking
	if not (tracking and Minimap and ns.db) then
		return
	end
	CaptureOriginalTrackingState()

	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end

	ApplyTrackingStyle()

	local pos = ns.db.trackingPosition or ns.DEFAULTS.trackingPosition
	if pos == "HIDDEN" then
		if not isHidingTracking then
			isHidingTracking = true
			tracking:Hide()
			isHidingTracking = false
		end
		return
	end

	tracking:Show()
	if pos == "DEFAULT" then
		if originalTrackingState then
			if originalTrackingState.frameLevel then
				tracking:SetFrameLevel(originalTrackingState.frameLevel)
			end
			tracking:ClearAllPoints()
			for i = 1, #originalTrackingState.points do
				local pt = originalTrackingState.points[i]
				tracking:SetPoint(pt.point, pt.relativeTo, pt.relativePoint, pt.ox, pt.oy)
			end
		end
		return
	end

	local baseLevel = (borderFrame and borderFrame:GetFrameLevel()) or Minimap:GetFrameLevel()
	tracking:SetFrameLevel(math.max(10, baseLevel + 2))
	tracking:ClearAllPoints()

	if pos == "OUTSIDE_TOPLEFT" then
		tracking:SetPoint("BOTTOMLEFT", Minimap, "TOPLEFT", 2, 5)
	else
		local corner = MAIL_CORNERS[pos] or MAIL_CORNERS.TOPLEFT
		local shapeDef = ns.SHAPES[ns.db.shape] or ns.SHAPES[ns.DEFAULTS.shape]
		if shapeDef.quadrants[corner.quadrant] == "ROUND" then
			local r = (Minimap:GetWidth() or ns.DEFAULTS.minimapSize) * 0.5
			local diag = r * DIAG_UNIT
			tracking:SetPoint("CENTER", Minimap, "CENTER", corner.sx * diag, corner.sy * diag)
		else
			tracking:SetPoint(pos, Minimap, pos, -corner.sx * 6, -corner.sy * 6)
		end
	end
end

local function EnsureZoomButtonFallback(btn, atlasName, glyph)
	if not btn or btn._glossymapFallbackChecked then
		return
	end
	btn._glossymapFallbackChecked = true
	local hasAtlas = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlasName) ~= nil
	if hasAtlas or btn._glossymapFallback then
		return
	end
	btn._glossymapFallback = true
	btn:SetSize(18, 18)

	local border = btn:CreateTexture(nil, "BORDER")
	border:SetColorTexture(0, 0, 0, 0.9)
	border:SetAllPoints()

	local fill = btn:CreateTexture(nil, "BACKGROUND")
	fill:SetColorTexture(0.06, 0.06, 0.08, 0.78)
	fill:SetPoint("TOPLEFT", 1, -1)
	fill:SetPoint("BOTTOMRIGHT", -1, 1)

	local label = btn:CreateFontString(nil, "OVERLAY")
	label:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
	label:SetTextColor(1, 1, 1, 1)
	label:SetPoint("CENTER", 0, 0)
	label:SetText(glyph)
	btn._glossymapLabel = label

	local hl = btn:CreateTexture(nil, "HIGHLIGHT")
	hl:SetColorTexture(1, 1, 1, 0.18)
	hl:SetBlendMode("ADD")
	hl:SetPoint("TOPLEFT", 1, -1)
	hl:SetPoint("BOTTOMRIGHT", -1, 1)
	if btn.SetHighlightTexture then
		btn:SetHighlightTexture(hl)
	end
end

local function ApplyZoomVisibility()
	if not Minimap or not ns.db then
		return
	end
	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end

	local hide = ns.db.hideZoomButtons
	if Minimap.ZoomHitArea then
		Minimap.ZoomHitArea:EnableMouse(not hide)
	end

	if hide then
		isUpdatingZoom = true
		if Minimap.ZoomIn then
			Minimap.ZoomIn:Hide()
		end
		if Minimap.ZoomOut then
			Minimap.ZoomOut:Hide()
		end
		isUpdatingZoom = false
		return
	end

	local shapeDef = ns.SHAPES[ns.db.shape] or ns.SHAPES[ns.DEFAULTS.shape]
	local baseLevel = (borderFrame and borderFrame:GetFrameLevel()) or Minimap:GetFrameLevel()
	local isRoundBR = shapeDef.quadrants.BR == "ROUND"

	isUpdatingZoom = true
	if Minimap.ZoomOut then
		EnsureZoomButtonFallback(Minimap.ZoomOut, "ui-hud-minimap-zoom-out", "-")
		Minimap.ZoomOut:ClearAllPoints()
		if isRoundBR then
			local r = (Minimap:GetWidth() or ns.DEFAULTS.minimapSize) * 0.5
			Minimap.ZoomOut:SetPoint("CENTER", Minimap, "CENTER", r * 0.68, -r * 0.78)
		else
			Minimap.ZoomOut:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMRIGHT", -4, 4)
		end
		Minimap.ZoomOut:SetFrameLevel(baseLevel + 3)
		Minimap.ZoomOut:Show()
	end
	if Minimap.ZoomIn then
		EnsureZoomButtonFallback(Minimap.ZoomIn, "ui-hud-minimap-zoom-in", "+")
		Minimap.ZoomIn:ClearAllPoints()
		if isRoundBR then
			local r = (Minimap:GetWidth() or ns.DEFAULTS.minimapSize) * 0.5
			Minimap.ZoomIn:SetPoint("CENTER", Minimap, "CENTER", r * 0.88, -r * 0.56)
		elseif Minimap.ZoomOut then
			Minimap.ZoomIn:SetPoint("BOTTOM", Minimap.ZoomOut, "TOP", 0, 2)
		else
			Minimap.ZoomIn:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMRIGHT", -4, 24)
		end
		Minimap.ZoomIn:SetFrameLevel(baseLevel + 3)
		Minimap.ZoomIn:Show()
	end
	isUpdatingZoom = false
end

local function ApplyCalendarVisibility()
	if not GameTimeFrame or not ns.db then
		return
	end
	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end
	if ns.db.hideCalendar then
		if not isHidingCalendar then
			isHidingCalendar = true
			GameTimeFrame:Hide()
			isHidingCalendar = false
		end
	else
		GameTimeFrame:Show()
	end
end

local function CaptureOriginalCompartmentState()
	if originalCompartmentState or not AddonCompartmentFrame then
		return
	end
	local state = {
		frameLevel = AddonCompartmentFrame:GetFrameLevel(),
		points = {},
	}
	for i = 1, AddonCompartmentFrame:GetNumPoints() do
		local point, relativeTo, relativePoint, ox, oy = AddonCompartmentFrame:GetPoint(i)
		state.points[i] = { point = point, relativeTo = relativeTo, relativePoint = relativePoint, ox = ox, oy = oy }
	end
	originalCompartmentState = state
end

local function ApplyCompartmentPosition()
	if not AddonCompartmentFrame or not Minimap or not ns.db then
		return
	end
	CaptureOriginalCompartmentState()
	if InCombatLockdown() then
		ns.pendingCombatRefresh = true
		return
	end
	local pos = ns.db.compartmentPosition or ns.DEFAULTS.compartmentPosition
	if pos == "HIDDEN" then
		if not isHidingCompartment then
			isHidingCompartment = true
			AddonCompartmentFrame:Hide()
			isHidingCompartment = false
		end
		return
	end

	if AddonCompartmentFrame.UpdateDisplay then
		AddonCompartmentFrame:UpdateDisplay()
	else
		AddonCompartmentFrame:Show()
	end

	if pos == "DEFAULT" then
		if originalCompartmentState then
			if originalCompartmentState.frameLevel then
				AddonCompartmentFrame:SetFrameLevel(originalCompartmentState.frameLevel)
			end
			AddonCompartmentFrame:ClearAllPoints()
			if #originalCompartmentState.points > 0 then
				for i = 1, #originalCompartmentState.points do
					local pt = originalCompartmentState.points[i]
					AddonCompartmentFrame:SetPoint(pt.point, pt.relativeTo, pt.relativePoint, pt.ox, pt.oy)
				end
			elseif GameTimeFrame then
				AddonCompartmentFrame:SetPoint("TOP", GameTimeFrame, "BOTTOM", 0, 1)
			end
		end
		return
	end

	local baseLevel = (borderFrame and borderFrame:GetFrameLevel()) or Minimap:GetFrameLevel()
	AddonCompartmentFrame:SetFrameLevel(math_max(10, baseLevel + 2))
	AddonCompartmentFrame:ClearAllPoints()

	if pos == "OUTSIDE_TOPRIGHT" then
		AddonCompartmentFrame:SetPoint("TOPLEFT", Minimap, "TOPRIGHT", 4, 0)
	elseif pos == "OUTSIDE_TOPLEFT" then
		AddonCompartmentFrame:SetPoint("TOPRIGHT", Minimap, "TOPLEFT", -4, 0)
	elseif pos == "OUTSIDE_BOTTOMRIGHT" then
		AddonCompartmentFrame:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMRIGHT", 4, 0)
	elseif pos == "OUTSIDE_BOTTOMLEFT" then
		AddonCompartmentFrame:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMLEFT", -4, 0)
	else
		local corner = MAIL_CORNERS[pos] or MAIL_CORNERS.TOPRIGHT
		local shapeDef = ns.SHAPES[ns.db.shape] or ns.SHAPES[ns.DEFAULTS.shape]
		if shapeDef.quadrants[corner.quadrant] == "ROUND" then
			local r = (Minimap:GetWidth() or ns.DEFAULTS.minimapSize) * 0.5
			local diag = r * DIAG_UNIT
			AddonCompartmentFrame:SetPoint("CENTER", Minimap, "CENTER", corner.sx * diag, corner.sy * diag)
		else
			AddonCompartmentFrame:SetPoint(pos, Minimap, pos, -corner.sx * 6, -corner.sy * 6)
		end
	end
end

ns.ApplyCompartmentVisibility = ApplyCompartmentPosition

local function HookShow(frame, handler)
	-- OnShow catches both :Show() and :SetShown(true), which bypass Lua method hooks.
	if frame.HookScript then
		frame:HookScript("OnShow", handler)
	else
		hooksecurefunc(frame, "Show", handler)
	end
end

local function HookHide(frame, handler)
	if frame.HookScript then
		frame:HookScript("OnHide", handler)
	else
		hooksecurefunc(frame, "Hide", handler)
	end
end

local function InstallHooks()
	if hooksInstalled then
		return
	end
	hooksInstalled = true

	if MinimapCluster and MinimapCluster.UpdateMinimapConfig then
		hooksecurefunc(MinimapCluster, "UpdateMinimapConfig", function()
			if not ns.db then
				return
			end
			ApplyMinimapSize()
			ApplyBorderAndMask()
			ApplyClockPosition()
			ApplyDielPosition()
			ApplyTrackingPosition()
			ApplyZoomVisibility()
			ApplyMailPosition()
			ApplyCompartmentPosition()
			ns:RefreshMinimapButtons()
		end)
	end

	if MinimapCluster and MinimapCluster.SetEditModeScale then
		hooksecurefunc(MinimapCluster, "SetEditModeScale", function()
			if ns.db then
				ApplyDielPosition()
			end
		end)
	end

	if MinimapCluster and MinimapCluster.SetHeaderUnderneath then
		hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", function()
			if not ns.db then
				return
			end
			ApplyZoneTextPosition()
			ApplyClockPosition()
			ApplyTrackingPosition()
			ApplyMailPosition()
			ApplyCompartmentPosition()
		end)
	end

	if _G.MiniMapIndicatorFrame_UpdatePosition then
		hooksecurefunc("MiniMapIndicatorFrame_UpdatePosition", function()
			if ns.db and not isUpdatingMailPosition then
				ApplyMailPosition()
			end
		end)
	end

	local zoneBtn = MinimapCluster and MinimapCluster.ZoneTextButton
	if zoneBtn then
		if zoneBtn.OnButtonStateChanged then
			hooksecurefunc(zoneBtn, "OnButtonStateChanged", function(self)
				if ns.db and ns.db.cleanZoneText then
					SetTextureHidden(self.StateTexture, true)
					SetTextureHidden(self.AddTexture, true)
				end
			end)
		end
		HookShow(zoneBtn, function(self)
			if ns.db and ns.db.zoneTextPosition == "HIDDEN" and not isHidingZone then
				if InCombatLockdown() then
					ns.pendingCombatRefresh = true
					return
				end
				isHidingZone = true
				self:Hide()
				isHidingZone = false
			end
		end)
	end

	if Minimap then
		local function HandleZoomShow(self)
			if ns.db and ns.db.hideZoomButtons and not isUpdatingZoom and not InCombatLockdown() then
				isUpdatingZoom = true
				self:Hide()
				isUpdatingZoom = false
			end
		end
		local function HandleZoomHide(self)
			if ns.db and not ns.db.hideZoomButtons and not isUpdatingZoom and not InCombatLockdown() then
				isUpdatingZoom = true
				self:Show()
				isUpdatingZoom = false
			end
		end
		Minimap:HookScript("OnEnter", function(self)
			if ns.db and ns.db.hideZoomButtons and not isUpdatingZoom and not InCombatLockdown() then
				isUpdatingZoom = true
				if self.ZoomIn then
					self.ZoomIn:Hide()
				end
				if self.ZoomOut then
					self.ZoomOut:Hide()
				end
				isUpdatingZoom = false
			end
		end)
		if Minimap.ZoomIn then
			HookShow(Minimap.ZoomIn, HandleZoomShow)
			HookHide(Minimap.ZoomIn, HandleZoomHide)
		end
		if Minimap.ZoomOut then
			HookShow(Minimap.ZoomOut, HandleZoomShow)
			HookHide(Minimap.ZoomOut, HandleZoomHide)
		end
	end

	local tracking = MinimapCluster and MinimapCluster.Tracking
	if tracking then
		if tracking.Button and tracking.Button.OnButtonStateChanged then
			hooksecurefunc(tracking.Button, "OnButtonStateChanged", function()
				if ns.db and ns.db.cleanTrackingButton and not InCombatLockdown() then
					ApplyTrackingStyle()
				end
			end)
		end
		HookShow(tracking, function(self)
			if ns.db and ns.db.trackingPosition == "HIDDEN" and not isHidingTracking and not InCombatLockdown() then
				isHidingTracking = true
				self:Hide()
				isHidingTracking = false
			end
		end)
	end

	if MinimapCluster and MinimapCluster.DielFrame then
		local diel = MinimapCluster.DielFrame
		HookShow(diel, function(self)
			if ns.db and ns.db.dielPosition == "HIDDEN" and not isHidingDiel then
				if InCombatLockdown() then
					ns.pendingCombatRefresh = true
					return
				end
				isHidingDiel = true
				self:Hide()
				isHidingDiel = false
			end
		end)
		if diel.HookScript then
			diel:HookScript("OnEvent", function(_, event)
				if event == "DIEL_CYCLE_CHANGED" and ns.db and ns.db.cleanDiel then
					ApplyDielStyle()
				end
			end)
		end
	end

	if GameTimeFrame then
		HookShow(GameTimeFrame, function(self)
			if ns.db and ns.db.hideCalendar and not isHidingCalendar then
				if InCombatLockdown() then
					ns.pendingCombatRefresh = true
					return
				end
				isHidingCalendar = true
				self:Hide()
				isHidingCalendar = false
			end
		end)
	end

	if AddonCompartmentFrame then
		HookShow(AddonCompartmentFrame, function(self)
			if ns.db and ns.db.compartmentPosition == "HIDDEN" and not isHidingCompartment then
				if InCombatLockdown() then
					ns.pendingCombatRefresh = true
					return
				end
				isHidingCompartment = true
				self:Hide()
				isHidingCompartment = false
			end
		end)
	end

	if CVarCallbackRegistry and CVarCallbackRegistry.RegisterCallback then
		CVarCallbackRegistry:RegisterCallback("rotateMinimap", function()
			if ns.db then
				ApplyCompass()
			end
		end)
	end
end

--- Apply only border shape, mask, and shape-dependent corner placements.
function ns:ApplyShape()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyBorderAndMask()
	ApplyDielPosition()
	ApplyTrackingPosition()
	ApplyMailPosition()
	ApplyZoomVisibility()
	ApplyCompartmentPosition()
	self:RefreshMinimapButtons()
end

--- Apply minimap dimensions and reposition anchored widgets without re-scanning third-party buttons.
function ns:ApplySize()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyMinimapSize()
	ApplyCompass()
	ApplyZoneTextPosition()
	ApplyDielPosition()
	ApplyTrackingPosition()
	ApplyMailPosition()
	ApplyZoomVisibility()
	ApplyCompartmentPosition()
	self:RefreshMinimapButtons()
end

--- Apply compass visibility and rotation mode.
function ns:ApplyCompassSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyCompass()
end

--- Apply clean vs default zone text styling.
function ns:ApplyZoneTextStyleSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyZoneTextStyle()
end

--- Apply zone text position and visibility.
function ns:ApplyZoneTextSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyZoneTextPosition()
end

--- Apply clock placement and refresh zone text width reservation when sharing an edge.
function ns:ApplyClockSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyClockPosition()
	ApplyZoneTextPosition()
end

--- Apply clean vs framed tracking button styling.
function ns:ApplyTrackingStyleSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyTrackingStyle()
end

--- Apply tracking button placement, style, and visibility.
function ns:ApplyTrackingSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyTrackingPosition()
end

--- Apply mail indicator corner anchor.
function ns:ApplyMailSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyMailPosition()
end

--- Apply clean vs default day/night indicator styling.
function ns:ApplyDielStyleSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyDielStyle()
end

--- Apply day/night indicator placement, style, and visibility.
function ns:ApplyDielSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyDielPosition()
end

--- Apply zoom button visibility and placement.
function ns:ApplyZoomSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyZoomVisibility()
end

--- Apply calendar button visibility.
function ns:ApplyCalendarSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyCalendarVisibility()
end

--- Apply third-party minimap button mode and sync AddOn Compartment visibility.
function ns:ApplyMinimapButtonsSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	if self.ApplyMinimapButtons then
		self:ApplyMinimapButtons()
	end
	ApplyCompartmentPosition()
	self:RefreshMinimapButtons()
end

--- Apply AddOn Compartment placement and visibility.
function ns:ApplyCompartmentSetting()
	if not self.db or not Minimap then
		return
	end
	InstallHooks()
	ApplyCompartmentPosition()
end

--- Apply size, border, mask, compass, zone text, mail icon, clutter settings, and button positions.
function ns:ApplyMinimap()
	if not self.db or not Minimap or not MinimapCluster then
		return
	end
	InstallHooks()
	ApplyMinimapSize()
	ApplyBorderAndMask()
	ApplyZoneTextPosition()
	ApplyClockPosition()
	ApplyTrackingPosition()
	ApplyMailPosition()
	ApplyDielPosition()
	ApplyZoomVisibility()
	ApplyCalendarVisibility()
	if self.ApplyMinimapButtons then
		self:ApplyMinimapButtons()
	end
	ApplyCompartmentPosition()
	self:RefreshMinimapButtons()
end
