local _, ns = ...

local L = {
	ADDON_NAME = "Glossymap",
	CATEGORY_WIDGETS_BUTTONS = "Widgets & Buttons",
	COMPARTMENT_TOOLTIP = "Click to open Glossymap options.",

	SHAPE_SQUARE = "Square",
	SHAPE_ROUND = "Round",
	SHAPE_CORNER_TOPLEFT = "Round Top-Left",
	SHAPE_CORNER_TOPRIGHT = "Round Top-Right",
	SHAPE_CORNER_BOTTOMLEFT = "Round Bottom-Left",
	SHAPE_CORNER_BOTTOMRIGHT = "Round Bottom-Right",

	BORDER_STYLE_GLOSS = "Glossy",
	BORDER_STYLE_THIN = "Thin Black",

	ZONE_POS_BOTTOMLEFT = "Bottom-Left",
	ZONE_POS_TOP = "Top",
	ZONE_POS_DEFAULT = "Blizzard Default",
	ZONE_POS_HIDDEN = "Hidden",

	CLOCK_POS_BOTTOMRIGHT = "Bottom-Right",
	CLOCK_POS_BOTTOMLEFT = "Bottom-Left",
	CLOCK_POS_TOPRIGHT = "Top-Right",
	CLOCK_POS_TOPLEFT = "Top-Left",
	CLOCK_POS_TOP = "Top",
	CLOCK_POS_BOTTOM = "Bottom",
	CLOCK_POS_DEFAULT = "Blizzard Default",
	CLOCK_POS_HIDDEN = "Hidden",

	CLOCK_FORMAT_24H = "24-Hour (14:30)",
	CLOCK_FORMAT_12H = "12-Hour (2:30 PM)",

	DIEL_POS_TOPRIGHT = "Top-Right",
	DIEL_POS_TOPLEFT = "Top-Left",
	DIEL_POS_BOTTOMRIGHT = "Bottom-Right",
	DIEL_POS_BOTTOMLEFT = "Bottom-Left",
	DIEL_POS_OUTSIDE_TOPRIGHT = "Outside Top-Right",
	DIEL_POS_DEFAULT = "Blizzard Default",
	DIEL_POS_HIDDEN = "Hidden",

	TRACKING_POS_TOPLEFT = "Top-Left",
	TRACKING_POS_TOPRIGHT = "Top-Right",
	TRACKING_POS_BOTTOMLEFT = "Bottom-Left",
	TRACKING_POS_BOTTOMRIGHT = "Bottom-Right",
	TRACKING_POS_OUTSIDE_TOPLEFT = "Outside Top-Left",
	TRACKING_POS_DEFAULT = "Blizzard Default",
	TRACKING_POS_HIDDEN = "Hidden",

	MAIL_POS_TOPRIGHT = "Top-Right",
	MAIL_POS_TOPLEFT = "Top-Left",
	MAIL_POS_BOTTOMRIGHT = "Bottom-Right",
	MAIL_POS_BOTTOMLEFT = "Bottom-Left",
	MAIL_POS_DEFAULT = "Blizzard Default",

	MINIMAP_BUTTONS_SHOW = "Show Normally",
	MINIMAP_BUTTONS_HIDE = "Hide All",
	MINIMAP_BUTTONS_COMPARTMENT = "Move to AddOn Compartment",

	COMPARTMENT_POS_OUTSIDE_TOPRIGHT = "Outside Top-Right",
	COMPARTMENT_POS_OUTSIDE_TOPLEFT = "Outside Top-Left",
	COMPARTMENT_POS_OUTSIDE_BOTTOMRIGHT = "Outside Bottom-Right",
	COMPARTMENT_POS_OUTSIDE_BOTTOMLEFT = "Outside Bottom-Left",
	COMPARTMENT_POS_TOPRIGHT = "Top-Right",
	COMPARTMENT_POS_TOPLEFT = "Top-Left",
	COMPARTMENT_POS_BOTTOMRIGHT = "Bottom-Right",
	COMPARTMENT_POS_BOTTOMLEFT = "Bottom-Left",
	COMPARTMENT_POS_DEFAULT = "Blizzard Default",
	COMPARTMENT_POS_HIDDEN = "Hidden",

	COMPASS_N = "N",
	COMPASS_E = "E",
	COMPASS_S = "S",
	COMPASS_W = "W",

	OPT_SHAPE = "Border Shape",
	OPT_SHAPE_TOOLTIP = "Choose a square, round, or single rounded corner border and matching minimap mask.",

	OPT_BORDER_STYLE = "Border Style",
	OPT_BORDER_STYLE_TOOLTIP = "Choose between the glossy overlay border or a clean thin black border.",

	OPT_MINIMAP_SIZE = "Minimap Size",
	OPT_MINIMAP_SIZE_TOOLTIP = "Adjust the width and height of the minimap in pixels.",
	SIZE_VALUE_FORMAT = "%d px",

	OPT_SHOW_COMPASS = "Show Compass (N / E / S / W)",
	OPT_SHOW_COMPASS_TOOLTIP = "Display cardinal direction labels along the minimap border. Rotates automatically when Rotate Minimap is enabled.",

	OPT_CLEAN_ZONE_TEXT = "Clean Zone Text",
	OPT_CLEAN_ZONE_TEXT_TOOLTIP = "Hide the default zone header bar artwork and render outlined zone text directly over the minimap edge.",

	OPT_ZONE_TEXT_POSITION = "Zone Text Position",
	OPT_ZONE_TEXT_POSITION_TOOLTIP = "Choose where the minimap zone text button is anchored, or hide it.",

	OPT_CLOCK_POSITION = "Clock Position",
	OPT_CLOCK_POSITION_TOOLTIP = "Choose where the minimap clock is anchored, or hide it.",

	OPT_CLOCK_FORMAT = "Clock Format",
	OPT_CLOCK_FORMAT_TOOLTIP = "Display the minimap clock in 24-hour or 12-hour format.",

	OPT_CLEAN_TRACKING = "Clean Tracking Button",
	OPT_CLEAN_TRACKING_TOOLTIP = "Remove the bulky square frame behind the tracking magnifying glass for a cleaner, borderless icon.",

	OPT_TRACKING_POSITION = "Tracking Button Position",
	OPT_TRACKING_POSITION_TOOLTIP = "Choose where the minimap tracking magnifying glass is anchored, or hide it.",

	OPT_MAIL_POSITION = "Mail Icon Position",
	OPT_MAIL_POSITION_TOOLTIP = "Choose which minimap corner anchors the mail indicator, or use Blizzard's default position.",

	OPT_CLEAN_DIEL = "Clean Day / Night Indicator",
	OPT_CLEAN_DIEL_TOOLTIP = "Remove Blizzard's bulky border frame around the day/night cycle icon for a cleaner look.",

	OPT_DIEL_POSITION = "Day / Night Indicator Position",
	OPT_DIEL_POSITION_TOOLTIP = "Choose where the day/night cycle icon is anchored, or hide it.",

	OPT_HIDE_ZOOM = "Hide Zoom Buttons",
	OPT_HIDE_ZOOM_TOOLTIP = "Hide the + and - zoom buttons. Uncheck to keep them visible at the bottom-right corner of the minimap. Mouse wheel zooming remains enabled.",

	OPT_HIDE_CALENDAR = "Hide Calendar Button",
	OPT_HIDE_CALENDAR_TOOLTIP = "Hide the calendar / game time button attached to the minimap cluster.",

	OPT_MINIMAP_BUTTONS = "Extra Minimap Buttons",
	OPT_MINIMAP_BUTTONS_TOOLTIP = "Show third-party minimap buttons around the minimap, hide them completely, or move them into Blizzard's AddOn Compartment menu.",

	OPT_COMPARTMENT_POSITION = "AddOn Compartment Position",
	OPT_COMPARTMENT_POSITION_TOOLTIP = "Choose where the AddOn Compartment button is anchored around the minimap, or hide it.",

	CANNOT_OPEN_IN_COMBAT = "Glossymap: Cannot open options during combat.",
	OPTIONS_UNAVAILABLE = "Glossymap: Built-in Settings panel is unavailable; use /glossymap shape <square|round|tl|tr|bl|br> or /glossymap reset.",
	RESET_DONE = "Glossymap: Settings reset to defaults.",
	SHAPE_CHANGED = "Glossymap: Border shape set to %s.",
	INVALID_SHAPE = "Glossymap: Unknown shape '%s'. Valid options: square, round, tl, tr, bl, br.",
	STYLE_CHANGED = "Glossymap: Border style set to %s.",
	INVALID_STYLE = "Glossymap: Unknown border style '%s'. Valid options: gloss, thin.",
	SIZE_CHANGED = "Glossymap: Minimap size set to %d px.",
	INVALID_SIZE = "Glossymap: Size must be a number between %d and %d.",
	CLOCK_CHANGED = "Glossymap: Clock position set to %s.",
	CLOCK_FORMAT_CHANGED = "Glossymap: Clock format set to %s.",
	INVALID_CLOCK = "Glossymap: Unknown clock setting '%s'. Valid options: br, bl, tr, tl, top, bottom, default, hidden, 24h, 12h.",
	DIEL_CHANGED = "Glossymap: Day / Night indicator position set to %s.",
	INVALID_DIEL = "Glossymap: Unknown day/night position '%s'. Valid options: tr, tl, br, bl, outside, default, hidden.",
	TRACKING_CHANGED = "Glossymap: Tracking button position set to %s.",
	INVALID_TRACKING = "Glossymap: Unknown tracking position '%s'. Valid options: tl, tr, bl, br, outside, default, hidden.",
	BUTTONS_MODE_CHANGED = "Glossymap: Extra minimap buttons set to %s.",
	INVALID_BUTTONS_MODE = "Glossymap: Unknown button mode '%s'. Valid options: show, hide, compartment.",
	COMPARTMENT_CHANGED = "Glossymap: AddOn Compartment position set to %s.",
	INVALID_COMPARTMENT = "Glossymap: Unknown compartment position '%s'. Valid options: otr, otl, obr, obl, tr, tl, br, bl, default, hidden.",
	HELP_HEADER = "Glossymap commands:",
	HELP_OPEN = "  /glossymap - Open addon options",
	HELP_SHAPE = "  /glossymap shape <square|round|tl|tr|bl|br> - Change border shape",
	HELP_STYLE = "  /glossymap style <gloss|thin> - Change border style",
	HELP_SIZE = "  /glossymap size <120-320> - Set minimap size in pixels",
	HELP_CLOCK = "  /glossymap clock <br|bl|tr|tl|top|bottom|default|hidden|24h|12h> - Change clock position or format",
	HELP_DIEL = "  /glossymap diel <tr|tl|br|bl|outside|default|hidden> - Change day/night indicator position",
	HELP_TRACKING = "  /glossymap tracking <tl|tr|bl|br|outside|default|hidden> - Change tracking button position",
	HELP_BUTTONS = "  /glossymap buttons <show|hide|compartment> - Control extra minimap buttons",
	HELP_COMPARTMENT = "  /glossymap compartment <otr|otl|obr|obl|tr|tl|br|bl|default|hidden> - Change AddOn Compartment position",
	HELP_RESET = "  /glossymap reset - Reset settings to defaults",
}

-- Fallback to key name prevents nil strings from reaching FontStrings if a translation omits a key.
setmetatable(L, {
	__index = function(_, key)
		return key
	end,
})

ns.L = L
