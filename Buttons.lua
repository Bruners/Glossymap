local _, ns = ...

local IGNORED_NAME_PREFIXES = {
	"^Minimap",
	"^MiniMap",
	"^GameTime",
	"^TimeManager",
	"^AddonCompartment",
	"^QueueStatus",
	"^ExpansionLandingPage",
	"^GarrisonLandingPage",
	"^Glossymap",
	"^FeedbackUI",
	"^HelpOpenWebTicket",
	"^HandyNotes",
	"^HereBeDragons",
	"^HBD",
	"^GatherMate",
	"^Gatherer",
	"^Questie",
	"^TomTom",
	"^Routes",
	"^FarmHud",
	"^Spy",
	"^SilverDragon",
	"^RareScanner",
	"^NPCScan",
	"^Zygor",
	"^RXP",
	"^SexyMap",
	"^Chinchilla",
	"^ElvUI",
	"^Carbonite",
	"^Archy",
}

local IGNORED_NAME_SUFFIXES = {
	"Pin%d*$",
	"Node%d*$",
	"Blip%d*$",
}

local GENERIC_ICON_PATTERNS = {
	"TrackingBorder",
	"Minimap%-Background",
	"ZoomButton%-Highlight",
}

local managedButtons = {}
local internalVisibilityChange = {}
local callbackOwner = {}
local ignoredFrames = {}
local ignoredFramesInitialized = false
local hookedLibDBIcon = nil
local compartmentHookInstalled = false
local scanScheduled = false
local compartmentSyncScheduled = false

local KNOWN_GLOBAL_BUTTONS = {
	{ globalKey = "Enchantrix", field = "MiniIcon", label = "Enchantrix" },
	{ globalKey = "Informant", field = "MiniIcon", label = "Informant" },
	{ globalKey = "BeanCounter", field = "MiniIcon", label = "BeanCounter" },
	{ globalKey = "AucAdvanced", field = "MiniIcon", label = "Auctioneer" },
}

local function GetLibDBIcon()
	local libStub = _G.LibStub
	return libStub and libStub("LibDBIcon-1.0", true) or nil
end

local function IsFrameForbiddenOrProtected(frame)
	if not frame then
		return true
	end
	if frame.IsForbidden and frame:IsForbidden() then
		return true
	end
	if frame.IsProtected and frame:IsProtected() then
		return true
	end
	return false
end

local function IsMapPinFrame(frame, hbdPins)
	if not frame then
		return false
	end
	if hbdPins == nil then
		local libStub = _G.LibStub
		local hbd = libStub and libStub("HereBeDragons-Pins-2.0", true) or nil
		hbdPins = (hbd and type(hbd.minimapPins) == "table") and hbd.minimapPins or false
	end
	if hbdPins and hbdPins[frame] then
		return true
	end
	if frame.uiMapID ~= nil
		or frame.coord ~= nil
		or frame.hbdPin ~= nil
		or frame.pluginName ~= nil
		or frame.miniMapIcon ~= nil
		or frame.nodeType ~= nil
	then
		return true
	end
	return false
end

local function AddIgnoredFrame(frame)
	if frame then
		ignoredFrames[frame] = true
	end
end

local function RefreshDynamicIgnoredFrames()
	AddIgnoredFrame(ns.borderFrame)
	AddIgnoredFrame(TimeManagerClockButton)
end

local function RefreshIgnoredFrames()
	AddIgnoredFrame(Minimap)
	AddIgnoredFrame(MinimapBackdrop)
	if Minimap then
		AddIgnoredFrame(Minimap.ZoomIn)
		AddIgnoredFrame(Minimap.ZoomOut)
		AddIgnoredFrame(Minimap.ZoomHitArea)
	end
	AddIgnoredFrame(ExpansionLandingPageMinimapButton)
	if MinimapBackdrop then
		AddIgnoredFrame(MinimapBackdrop.ExternalEventURLButton)
	end
	AddIgnoredFrame(GameTimeFrame)
	AddIgnoredFrame(AddonCompartmentFrame)
	AddIgnoredFrame(TimeManagerClockButton)
	AddIgnoredFrame(QueueStatusButton)
	AddIgnoredFrame(QueueStatusMinimapButton)
	AddIgnoredFrame(MiniMapTracking)
	AddIgnoredFrame(MiniMapTrackingButton)
	AddIgnoredFrame(MiniMapTrackingFrame)
	AddIgnoredFrame(MiniMapMailFrame)
	AddIgnoredFrame(MiniMapBattlefieldFrame)
	AddIgnoredFrame(MiniMapLFGFrame)
	AddIgnoredFrame(MiniMapInstanceDifficulty)
	AddIgnoredFrame(GuildInstanceDifficulty)
	AddIgnoredFrame(MiniMapChallengeMode)
	AddIgnoredFrame(MiniMapWorldMapButton)
	AddIgnoredFrame(MiniMapVoiceChatFrame)
	AddIgnoredFrame(MiniMapRecordingButton)
	AddIgnoredFrame(FeedbackUIButton)
	AddIgnoredFrame(HelpOpenWebTicketButton)
	AddIgnoredFrame(GarrisonLandingPageMinimapButton)
	AddIgnoredFrame(MinimapZoneTextButton)
	AddIgnoredFrame(MinimapCluster)
	if MinimapCluster then
		AddIgnoredFrame(MinimapCluster.GamepadHudBackground)
		AddIgnoredFrame(MinimapCluster.ZoneTextButton)
		AddIgnoredFrame(MinimapCluster.Tracking)
		if MinimapCluster.Tracking then
			AddIgnoredFrame(MinimapCluster.Tracking.Button)
		end
		AddIgnoredFrame(MinimapCluster.IndicatorFrame)
		if MinimapCluster.IndicatorFrame then
			AddIgnoredFrame(MinimapCluster.IndicatorFrame.MailFrame)
		end
		AddIgnoredFrame(MinimapCluster.MinimapContainer)
		if MinimapCluster.MinimapContainer then
			AddIgnoredFrame(MinimapCluster.MinimapContainer.PlayerCoords)
		end
		AddIgnoredFrame(MinimapCluster.DielFrame)
		AddIgnoredFrame(MinimapCluster.InstanceDifficulty)
		AddIgnoredFrame(MinimapCluster.GamepadButtons)
	end
	AddIgnoredFrame(ns.borderFrame)
	ignoredFramesInitialized = true
end

local function IsIgnoredFrame(frame)
	if not frame or frame == ns.borderFrame then
		return true
	end
	if not ignoredFramesInitialized then
		RefreshIgnoredFrames()
	end
	return ignoredFrames[frame] == true
end

local function IsIgnoredName(name)
	for i = 1, #IGNORED_NAME_PREFIXES do
		if string.find(name, IGNORED_NAME_PREFIXES[i]) then
			return true
		end
	end
	for i = 1, #IGNORED_NAME_SUFFIXES do
		if string.find(name, IGNORED_NAME_SUFFIXES[i]) then
			return true
		end
	end
	return false
end

local function NormalizeKey(text)
	if type(text) ~= "string" or text == "" then
		return ""
	end
	local stripped = text
	if C_StringUtil and C_StringUtil.StripHyperlinks then
		local ok, result = pcall(C_StringUtil.StripHyperlinks, text)
		if ok and type(result) == "string" then
			stripped = result
		end
	end
	-- Pattern fallback strips color escapes, inline textures, and atlases if StripHyperlinks is unavailable.
	stripped = string.gsub(stripped, "|c%x%x%x%x%x%x%x%x", "")
	stripped = string.gsub(stripped, "|r", "")
	stripped = string.gsub(stripped, "|T.-|t", "")
	stripped = string.gsub(stripped, "|A.-|a", "")
	stripped = string.match(stripped, "^%s*(.-)%s*$") or ""
	return string.lower(stripped)
end

local function GetAddOnTitle(addonName)
	if type(addonName) ~= "string" or addonName == "" then
		return nil
	end
	if C_AddOns and C_AddOns.GetAddOnMetadata then
		local ok, title = pcall(C_AddOns.GetAddOnMetadata, addonName, "Title")
		if ok and type(title) == "string" and title ~= "" then
			return title
		end
	end
	if C_AddOns and C_AddOns.GetAddOnInfo then
		local ok, _, title = pcall(C_AddOns.GetAddOnInfo, addonName)
		if ok and type(title) == "string" and title ~= "" then
			return title
		end
	end
	return nil
end

local function IsValidIcon(icon)
	if type(icon) == "number" then
		return icon > 0
	end
	if type(icon) == "string" then
		return icon ~= ""
	end
	return false
end

local function IsGenericIconTexture(texture)
	if type(texture) ~= "string" then
		return false
	end
	for i = 1, #GENERIC_ICON_PATTERNS do
		if string.find(texture, GENERIC_ICON_PATTERNS[i]) then
			return true
		end
	end
	return false
end

local function GetRegionTextureAsset(region)
	if not region then
		return nil
	end
	if region.GetAtlas then
		local atlas = region:GetAtlas()
		if IsValidIcon(atlas) then
			return atlas
		end
	end
	if region.GetTexture then
		local tex = region:GetTexture()
		if IsValidIcon(tex) then
			return tex
		end
	end
	return nil
end

local function TryCandidateIcon(region)
	local asset = GetRegionTextureAsset(region)
	if IsValidIcon(asset) and not IsGenericIconTexture(asset) then
		return asset
	end
	return nil
end

local function FindIconInRegions(...)
	local numRegions = select("#", ...)
	for i = 1, numRegions do
		local region = select(i, ...)
		if region and region.IsObjectType and region:IsObjectType("Texture") then
			local layer = region.GetDrawLayer and region:GetDrawLayer() or nil
			if layer == "ARTWORK" or layer == "BACKGROUND" then
				local asset = TryCandidateIcon(region)
				if asset then
					return asset
				end
			end
		end
	end
	return nil
end

local function ResolveButtonIcon(state)
	local button = state.button
	if state.isLibDBIcon then
		local dataObject = button.dataObject
		if dataObject and IsValidIcon(dataObject.icon) then
			return dataObject.icon
		end
		local iconAsset = GetRegionTextureAsset(button.icon)
		if IsValidIcon(iconAsset) then
			return iconAsset
		end
	end

	local asset = TryCandidateIcon(button.icon)
		or TryCandidateIcon(button.Icon)
		or TryCandidateIcon(button.texture)
		or TryCandidateIcon(button.Texture)
	if asset then
		return asset
	end

	local name = button.GetName and button:GetName() or nil
	if type(name) == "string" and name ~= "" then
		asset = TryCandidateIcon(_G[name .. "Icon"])
		if asset then
			return asset
		end
	end

	if button.GetNormalTexture then
		asset = TryCandidateIcon(button:GetNormalTexture())
		if asset then
			return asset
		end
	end

	if button.GetRegions then
		return FindIconInRegions(button:GetRegions())
	end

	return nil
end

local function ExtractAddOnFolderFromTexture(asset)
	if type(asset) ~= "string" or asset == "" then
		return nil
	end
	local folder = string.match(asset, "[/\\][Aa][Dd][Dd][Oo][Nn][Ss][/\\]([^/\\]+)[/\\]")
	if folder and folder ~= "" then
		return GetAddOnTitle(folder) or folder
	end
	return nil
end

local function FindAddOnLabelInRegions(...)
	local numRegions = select("#", ...)
	for i = 1, numRegions do
		local region = select(i, ...)
		if region and region.IsObjectType and region:IsObjectType("Texture") then
			local folderLabel = ExtractAddOnFolderFromTexture(GetRegionTextureAsset(region))
			if folderLabel then
				return folderLabel
			end
		end
	end
	return nil
end

local function ResolveTextureAddOnLabel(state)
	local iconLabel = ExtractAddOnFolderFromTexture(ResolveButtonIcon(state))
	if iconLabel then
		return iconLabel
	end
	local button = state.button
	if button and button.GetRegions then
		return FindAddOnLabelInRegions(button:GetRegions())
	end
	return nil
end

local function ProbeTooltipLabel(state)
	if state.tooltipProbed then
		return state.probedLabel
	end
	state.tooltipProbed = true
	if not GameTooltip or (GameTooltip.IsShown and GameTooltip:IsShown()) then
		return nil
	end
	local button = state.button
	local onEnter = button.GetScript and button:GetScript("OnEnter") or nil
	if not onEnter then
		return nil
	end
	pcall(onEnter, button)
	local line1 = _G.GameTooltipTextLeft1 and _G.GameTooltipTextLeft1.GetText and _G.GameTooltipTextLeft1:GetText() or nil
	local onLeave = button.GetScript and button:GetScript("OnLeave") or nil
	if onLeave then
		pcall(onLeave, button)
	end
	GameTooltip:Hide()
	if type(line1) == "string" then
		local trimmed = string.match(line1, "^%s*(.-)%s*$")
		if trimmed and trimmed ~= "" then
			state.probedLabel = trimmed
			return trimmed
		end
	end
	return nil
end

local function FirstNonEmptyString(a, b, c, d)
	if type(a) == "string" and a ~= "" then
		return a
	end
	if type(b) == "string" and b ~= "" then
		return b
	end
	if type(c) == "string" and c ~= "" then
		return c
	end
	if type(d) == "string" and d ~= "" then
		return d
	end
	return nil
end

local function ResolveButtonLabel(state)
	local button = state.button
	local dataObject = state.isLibDBIcon and button.dataObject or nil
	if dataObject then
		if type(dataObject.label) == "string" and dataObject.label ~= "" then
			return dataObject.label
		end
		local tocTitle = GetAddOnTitle(dataObject.tocname)
		if tocTitle then
			return tocTitle
		end
	end
	if state.libDBIconName and state.libDBIconName ~= "" then
		return state.libDBIconName
	end
	if type(state.knownLabel) == "string" and state.knownLabel ~= "" then
		return state.knownLabel
	end

	local fieldLabel = FirstNonEmptyString(button.label, button.title, button.addonName, button.tooltipTitle)
	if fieldLabel then
		return fieldLabel
	end

	local name = button.GetName and button:GetName() or nil
	if type(name) == "string" and name ~= "" then
		local cleaned = name
		cleaned = string.gsub(cleaned, "_?MinimapButton$", "")
		cleaned = string.gsub(cleaned, "_?MinimapIcon$", "")
		cleaned = string.gsub(cleaned, "_?MinimapFrame$", "")
		cleaned = string.gsub(cleaned, "_?Minimap$", "")
		cleaned = string.gsub(cleaned, "_?Button$", "")
		cleaned = string.gsub(cleaned, "_", " ")
		cleaned = string.match(cleaned, "^%s*(.-)%s*$") or ""
		if cleaned ~= "" then
			return cleaned
		end
		return name
	end

	local textureLabel = ResolveTextureAddOnLabel(state)
	if textureLabel then
		return textureLabel
	end

	local tooltipLabel = ProbeTooltipLabel(state)
	if tooltipLabel then
		return tooltipLabel
	end

	return "Addon"
end

local function ResolveCandidateKeys(state, label)
	local keys = {}
	local function AddKey(raw)
		local norm = NormalizeKey(raw)
		if norm ~= "" then
			keys[#keys + 1] = norm
		end
	end

	AddKey(label)
	AddKey(state.libDBIconName)
	local dataObject = state.isLibDBIcon and state.button.dataObject or nil
	if dataObject and type(dataObject.tocname) == "string" and dataObject.tocname ~= "" then
		AddKey(dataObject.tocname)
		AddKey(GetAddOnTitle(dataObject.tocname))
	end
	return keys
end

local function SafeHideButton(button)
	if not button or IsFrameForbiddenOrProtected(button) then
		return false
	end
	internalVisibilityChange[button] = true
	local ok = pcall(button.Hide, button)
	internalVisibilityChange[button] = nil
	return ok
end

local function SafeShowButton(button)
	if not button or IsFrameForbiddenOrProtected(button) then
		return false
	end
	internalVisibilityChange[button] = true
	local ok = pcall(button.Show, button)
	internalVisibilityChange[button] = nil
	return ok
end

local function GetOrCreateCompartmentEntry(state, label)
	local entry = state.cachedEntry
	if not entry then
		local button = state.button
		entry = {
			_glossymapManaged = true,
			text = label,
			icon = ResolveButtonIcon(state),
			func = function(_, menuInputData)
				local mouseButton = (type(menuInputData) == "table" and menuInputData.buttonName) or "LeftButton"
				local onClick = button.GetScript and button:GetScript("OnClick") or nil
				if onClick then
					pcall(onClick, button, mouseButton, false)
					return
				end
				local dataObject = state.isLibDBIcon and button.dataObject or nil
				if dataObject and type(dataObject.OnClick) == "function" then
					pcall(dataObject.OnClick, button, mouseButton)
					return
				end
				local onMouseUp = button.GetScript and button:GetScript("OnMouseUp") or nil
				if onMouseUp then
					pcall(onMouseUp, button, mouseButton, true)
					return
				end
				local onMouseDown = button.GetScript and button:GetScript("OnMouseDown") or nil
				if onMouseDown then
					pcall(onMouseDown, button, mouseButton)
				end
			end,
			funcOnEnter = function(menuButton)
				local dataObject = state.isLibDBIcon and button.dataObject or nil
				if dataObject and type(dataObject.OnTooltipShow) == "function" and GameTooltip then
					GameTooltip:SetOwner(menuButton, "ANCHOR_LEFT")
					pcall(dataObject.OnTooltipShow, GameTooltip)
					GameTooltip:Show()
					return
				end
				if dataObject and type(dataObject.OnEnter) == "function" then
					pcall(dataObject.OnEnter, menuButton)
					return
				end
				local onEnter = button.GetScript and button:GetScript("OnEnter") or nil
				if onEnter then
					pcall(onEnter, button)
					if GameTooltip and GameTooltip:IsShown() and GameTooltip:GetOwner() == button then
						GameTooltip:ClearAllPoints()
						GameTooltip:SetPoint("TOPRIGHT", menuButton, "TOPLEFT", -4, 0)
					end
				end
				if GameTooltip and not GameTooltip:IsShown() then
					GameTooltip:SetOwner(menuButton, "ANCHOR_LEFT")
					GameTooltip:SetText(entry.text, 1, 1, 1)
					GameTooltip:Show()
				end
			end,
			funcOnLeave = function(menuButton)
				local dataObject = state.isLibDBIcon and button.dataObject or nil
				if dataObject and type(dataObject.OnLeave) == "function" then
					pcall(dataObject.OnLeave, menuButton)
				else
					local onLeave = button.GetScript and button:GetScript("OnLeave") or nil
					if onLeave then
						pcall(onLeave, button)
					end
				end
				if GameTooltip then
					GameTooltip:Hide()
				end
			end,
		}
		state.cachedEntry = entry
		return entry, true
	end

	local nextIcon = ResolveButtonIcon(state)
	local metaChanged = (entry.text ~= label) or (entry.icon ~= nextIcon)
	entry.text = label
	entry.icon = nextIcon
	return entry, metaChanged
end

local function CompareCompartmentEntries(a, b)
	local ta = string.lower(type(a.text) == "string" and a.text or "")
	local tb = string.lower(type(b.text) == "string" and b.text or "")
	if ta ~= tb then
		return ta < tb
	end
	return tostring(a) < tostring(b)
end

local function SyncCompartmentEntries(skipVisibilityApply)
	if not (AddonCompartmentFrame and type(AddonCompartmentFrame.registeredAddons) == "table") then
		return
	end

	local registered = AddonCompartmentFrame.registeredAddons
	local currentEntries = {}
	local existingKeys = {}
	local wantEntries = ns.db and ns.db.minimapButtons == "COMPARTMENT"

	for i = 1, #registered do
		local entry = registered[i]
		if type(entry) == "table" then
			if entry._glossymapManaged then
				currentEntries[#currentEntries + 1] = entry
			elseif wantEntries and type(entry.text) == "string" then
				local key = NormalizeKey(entry.text)
				if key ~= "" then
					existingKeys[key] = true
				end
			end
		end
	end

	local desiredEntries = {}
	local desiredStates = {}
	local entryMetaChanged = false

	if wantEntries then
		local ldbi = GetLibDBIcon()
		for _, state in pairs(managedButtons) do
			if state.wasHiddenByUs then
				local alreadyInLDBI = false
				if state.isLibDBIcon and ldbi and ldbi.IsButtonInCompartment and state.libDBIconName then
					local ok, inCompartment = pcall(ldbi.IsButtonInCompartment, ldbi, state.libDBIconName)
					alreadyInLDBI = ok and inCompartment == true
				end

				if not alreadyInLDBI then
					local label = ResolveButtonLabel(state)
					local candidateKeys = ResolveCandidateKeys(state, label)
					local duplicate = false
					for i = 1, #candidateKeys do
						if existingKeys[candidateKeys[i]] then
							duplicate = true
							break
						end
					end

					if not duplicate then
						local entry, metaChanged = GetOrCreateCompartmentEntry(state, label)
						if metaChanged then
							entryMetaChanged = true
						end
						local labelKey = NormalizeKey(label)
						if labelKey ~= "" then
							existingKeys[labelKey] = true
						end
						desiredEntries[#desiredEntries + 1] = entry
						desiredStates[state] = entry
					end
				end
			end
		end
	end

	if #desiredEntries > 1 then
		table.sort(desiredEntries, CompareCompartmentEntries)
	end

	local changed = entryMetaChanged or (#currentEntries ~= #desiredEntries)
	if not changed then
		for i = 1, #currentEntries do
			if currentEntries[i] ~= desiredEntries[i] then
				changed = true
				break
			end
		end
	end

	if changed then
		for i = #registered, 1, -1 do
			local entry = registered[i]
			if type(entry) == "table" and entry._glossymapManaged then
				table.remove(registered, i)
			end
		end
		for _, state in pairs(managedButtons) do
			state.compartmentEntry = desiredStates[state]
		end
		for i = 1, #desiredEntries do
			table.insert(registered, desiredEntries[i])
		end
	end

	if skipVisibilityApply then
		return
	end
	if InCombatLockdown() then
		if changed then
			ns.pendingCombatRefresh = true
		end
		return
	end
	if not changed then
		return
	end
	if ns.db and ns.ApplyCompartmentVisibility then
		ns.ApplyCompartmentVisibility()
	elseif AddonCompartmentFrame.UpdateDisplay then
		AddonCompartmentFrame:UpdateDisplay()
	end
end

local function RunScheduledCompartmentSync()
	compartmentSyncScheduled = false
	if ns.db then
		SyncCompartmentEntries()
	end
end

local function ScheduleCompartmentSync()
	if compartmentSyncScheduled then
		return
	end
	if not (C_Timer and C_Timer.After) then
		SyncCompartmentEntries()
		return
	end
	compartmentSyncScheduled = true
	C_Timer.After(0, RunScheduledCompartmentSync)
end

local function InstallVisibilityHooks(state)
	if state.hooksInstalled then
		return
	end
	state.hooksInstalled = true
	local button = state.button

	local function HandleExternalShow()
		if internalVisibilityChange[button] or not ns.db or ns.db.minimapButtons == "SHOW" then
			return
		end
		if button.IsShown and not button:IsShown() then
			return
		end
		if InCombatLockdown() then
			ns.pendingCombatRefresh = true
			return
		end
		state.wasHiddenByUs = true
		SafeHideButton(button)
		if ns.db.minimapButtons == "COMPARTMENT" then
			ScheduleCompartmentSync()
		end
	end

	local function HandleExternalHide()
		if internalVisibilityChange[button] then
			return
		end
		-- Respect intentional hides from the owning addon instead of forcing the button back or keeping a stale entry.
		state.wasHiddenByUs = false
		if state.compartmentEntry then
			ScheduleCompartmentSync()
		end
	end

	if button.HookScript then
		-- OnShow catches both :Show() and :SetShown(true), which bypass Lua method hooks in WoW's widget engine.
		button:HookScript("OnShow", HandleExternalShow)
	end
	hooksecurefunc(button, "Hide", HandleExternalHide)
	if button.SetShown then
		hooksecurefunc(button, "SetShown", function(_, shown)
			if shown == false then
				HandleExternalHide()
			end
		end)
	end
end

local function RegisterManagedButton(button, isLibDBIcon, libDBIconName)
	if IsFrameForbiddenOrProtected(button) or IsIgnoredFrame(button) then
		return nil
	end
	local state = managedButtons[button]
	if not state then
		state = {
			button = button,
			isLibDBIcon = isLibDBIcon == true,
			libDBIconName = libDBIconName,
			hooksInstalled = false,
			wasHiddenByUs = false,
			compartmentEntry = nil,
		}
		managedButtons[button] = state
	else
		if isLibDBIcon then
			state.isLibDBIcon = true
		end
		if libDBIconName and libDBIconName ~= "" then
			state.libDBIconName = libDBIconName
		end
	end
	InstallVisibilityHooks(state)
	return state
end

local function ClassifyTextureAsset(asset)
	if not IsValidIcon(asset) then
		return false, false
	end
	if type(asset) == "string" then
		local lower = string.lower(asset)
		if string.find(lower, "interface[/\\]addons[/\\]")
			or string.find(asset, "TrackingBorder")
			or string.find(asset, "Minimap")
			or string.find(asset, "ZoomButton")
		then
			return true, true
		end
	end
	return true, false
end

local function CheckRegionList(hasAsset, hasHint, ...)
	local numRegions = select("#", ...)
	for i = 1, numRegions do
		local region = select(i, ...)
		if region and region.IsObjectType and region:IsObjectType("Texture") then
			local assetFound, hintFound = ClassifyTextureAsset(GetRegionTextureAsset(region))
			if assetFound then
				hasAsset = true
			end
			if hintFound then
				hasHint = true
			end
			if hasAsset and hasHint then
				return hasAsset, hasHint
			end
		end
	end
	return hasAsset, hasHint
end

local function HasTextureAssetAndHint(frame)
	local hasAsset = false
	local hasHint = false

	local function MergeAsset(asset)
		local assetFound, hintFound = ClassifyTextureAsset(asset)
		if assetFound then
			hasAsset = true
		end
		if hintFound then
			hasHint = true
		end
	end

	MergeAsset(GetRegionTextureAsset(frame.icon))
	MergeAsset(GetRegionTextureAsset(frame.Icon))
	MergeAsset(GetRegionTextureAsset(frame.texture))
	MergeAsset(GetRegionTextureAsset(frame.Texture))
	if frame.GetNormalTexture then
		MergeAsset(GetRegionTextureAsset(frame:GetNormalTexture()))
	end
	if not (hasAsset and hasHint) and frame.GetRegions then
		hasAsset, hasHint = CheckRegionList(hasAsset, hasHint, frame:GetRegions())
	end
	return hasAsset, hasHint
end

local function IsCustomMinimapButton(frame, hbdPins)
	if IsFrameForbiddenOrProtected(frame) or IsIgnoredFrame(frame) then
		return false
	end
	if not (frame.IsObjectType and frame:IsObjectType("Button")) then
		return false
	end
	if IsMapPinFrame(frame, hbdPins) then
		return false
	end
	if not (frame.IsMouseEnabled and frame:IsMouseEnabled()) then
		return false
	end
	local hasClick = frame.GetScript and (
		frame:GetScript("OnClick")
		or frame:GetScript("OnMouseUp")
		or frame:GetScript("OnMouseDown")
	)
	if not hasClick then
		return false
	end
	local w = frame.GetWidth and frame:GetWidth() or 0
	local h = frame.GetHeight and frame:GetHeight() or 0
	if w < 18 or w > 54 or h < 18 or h > 54 then
		return false
	end

	local name = frame.GetName and frame:GetName() or nil
	if type(name) == "string" and name ~= "" then
		if IsIgnoredName(name) then
			return false
		end
		return true
	end

	-- Anonymous buttons (e.g. Enchantrix's CreateFrame("Button", "", Minimap)) require a texture plus a button signal.
	local hasAsset, hasTextureHint = HasTextureAssetAndHint(frame)
	if not hasAsset then
		return false
	end
	if hasTextureHint then
		return true
	end
	if frame.IsMovable and frame:IsMovable() then
		return true
	end
	if frame.GetScript and frame:GetScript("OnDragStart") ~= nil then
		return true
	end
	local fx, fy
	if frame.GetCenter then
		fx, fy = frame:GetCenter()
	end
	if fx and fy and Minimap and Minimap.GetCenter and Minimap.GetWidth then
		local mx, my = Minimap:GetCenter()
		local minRadius = (Minimap:GetWidth() or 0) * 0.5 * 0.75
		if mx and my and minRadius > 0 then
			local dx = fx - mx
			local dy = fy - my
			if (dx * dx + dy * dy) >= (minRadius * minRadius) then
				return true
			end
		end
	end
	return false
end

local function ScanChildrenList(hbdPins, ...)
	local numChildren = select("#", ...)
	for i = 1, numChildren do
		local child = select(i, ...)
		if child and not managedButtons[child] and IsCustomMinimapButton(child, hbdPins) then
			local name = child:GetName()
			local ldbiSuffix = type(name) == "string" and string.match(name, "^LibDBIcon10_(.+)$") or nil
			if ldbiSuffix then
				RegisterManagedButton(child, true, ldbiSuffix)
			else
				RegisterManagedButton(child, false, nil)
			end
		end
	end
end

local function ScanParentChildren(parent, hbdPins)
	if not parent or not parent.GetChildren then
		return
	end
	ScanChildrenList(hbdPins, parent:GetChildren())
end

local function EnsureCompartmentHook()
	if compartmentHookInstalled then
		return
	end
	if AddonCompartmentFrame and AddonCompartmentFrame.RegisterAddons then
		compartmentHookInstalled = true
		hooksecurefunc(AddonCompartmentFrame, "RegisterAddons", function()
			if ns.db then
				SyncCompartmentEntries()
			end
		end)
	end
end

local function EnsureLibDBIconCallback()
	local ldbi = GetLibDBIcon()
	if not ldbi or hookedLibDBIcon == ldbi then
		return
	end
	if ldbi.RegisterCallback then
		hookedLibDBIcon = ldbi
		pcall(ldbi.RegisterCallback, callbackOwner, "LibDBIcon_IconCreated", function(_, button, name)
			if button then
				RegisterManagedButton(button, true, name)
			end
			if ns.db and ns.db.minimapButtons ~= "SHOW" then
				ns:ScheduleMinimapButtonScan()
			end
		end)
	end
end

local function ScanKnownGlobalButtons()
	for i = 1, #KNOWN_GLOBAL_BUTTONS do
		local entry = KNOWN_GLOBAL_BUTTONS[i]
		local owner = _G[entry.globalKey]
		local btn = owner and owner[entry.field] or nil
		if btn and btn.IsObjectType and btn:IsObjectType("Button") and not IsFrameForbiddenOrProtected(btn) then
			local state = RegisterManagedButton(btn, false, nil)
			if state and not state.knownLabel then
				state.knownLabel = entry.label
			end
		end
	end
end

local function ScanAllButtons()
	if not ignoredFramesInitialized then
		RefreshIgnoredFrames()
	else
		RefreshDynamicIgnoredFrames()
	end

	local libStub = _G.LibStub
	local hbd = libStub and libStub("HereBeDragons-Pins-2.0", true) or nil
	local hbdPins = (hbd and type(hbd.minimapPins) == "table") and hbd.minimapPins or false

	local ldbi = GetLibDBIcon()
	if ldbi then
		if ldbi.GetButtonList then
			local ok, list = pcall(ldbi.GetButtonList, ldbi)
			if ok and type(list) == "table" then
				for i = 1, #list do
					local name = list[i]
					local button = ldbi.GetMinimapButton and ldbi:GetMinimapButton(name) or (ldbi.objects and ldbi.objects[name])
					if button then
						RegisterManagedButton(button, true, name)
					end
				end
			end
		elseif type(ldbi.objects) == "table" then
			for name, button in pairs(ldbi.objects) do
				if button then
					RegisterManagedButton(button, true, name)
				end
			end
		end
	end

	ScanKnownGlobalButtons()
	ScanParentChildren(Minimap, hbdPins)
	ScanParentChildren(MinimapBackdrop, hbdPins)
	ScanParentChildren(MinimapCluster, hbdPins)
end

--- Discover third-party minimap buttons and apply the configured SHOW, HIDE, or COMPARTMENT mode.
function ns:ApplyMinimapButtons(skipVisibilityApply)
	if not self.db or not Minimap then
		return
	end
	EnsureCompartmentHook()
	EnsureLibDBIconCallback()

	if InCombatLockdown() then
		self.pendingCombatRefresh = true
		return
	end

	ScanAllButtons()

	local mode = self.db.minimapButtons or self.DEFAULTS.minimapButtons
	if mode == "SHOW" then
		SyncCompartmentEntries(skipVisibilityApply)
		for _, state in pairs(managedButtons) do
			if state.wasHiddenByUs then
				state.wasHiddenByUs = false
				local hiddenByOwner = state.isLibDBIcon and type(state.button.db) == "table" and state.button.db.hide == true
				if not hiddenByOwner then
					SafeShowButton(state.button)
				end
			end
		end
		return
	end

	for _, state in pairs(managedButtons) do
		if state.button and state.button.IsShown and state.button:IsShown() then
			state.wasHiddenByUs = true
			SafeHideButton(state.button)
		end
	end
	SyncCompartmentEntries(skipVisibilityApply)
end

local function RunScheduledMinimapButtonScan()
	scanScheduled = false
	if ns.db and ns.db.minimapButtons ~= "SHOW" then
		ns:ApplyMinimapButtons()
	end
end

--- Schedule a single deferred scan on the next frame for load-on-demand addons when buttons are hidden or moved.
function ns:ScheduleMinimapButtonScan()
	if scanScheduled or not (self.db and self.db.minimapButtons ~= "SHOW") then
		return
	end
	if not (C_Timer and C_Timer.After) then
		self:ApplyMinimapButtons()
		return
	end
	scanScheduled = true
	C_Timer.After(0, RunScheduledMinimapButtonScan)
end
