![Glossymap Logo](Media/Logo.png)

# Glossymap

Clean, low-memory minimap skin for **WoW Forever** using the Chinchilla Gloss border artwork (`Border-Gloss-Round.tga` and `Border-Gloss-Square.tga`).

## Target & Source Pin

- **Target**: WoW Forever (`forever`)
- **Interface**: `16001`
- **Pinned Blizzard source**: `Gethe/wow-ui-source` commit `734f065329cff4992835b01a84f210a297db91b6` (`1.60.1.71037`)
- **SavedVariables**: `GlossymapDB` (account-wide, schema v8)

## Features

- **Border Style**: choose between `Glossy` (default, Chinchilla Gloss artwork) and `Thin Black` (clean thin black hairline border with no glossy overlay), applied seamlessly across all 6 border shapes.
- **Border shapes & matching masks** (via quadrant border textures and anti-aliased TGA masks, exposing standard `GetMinimapShape()` for LibDBIcon and other button addons):
  - `Square` (`SQUARE`)
  - `Round` (`ROUND`)
  - `Round Top-Left` (`CORNER-TOPLEFT`)
  - `Round Top-Right` (`CORNER-TOPRIGHT`)
  - `Round Bottom-Left` (`CORNER-BOTTOMLEFT`)
  - `Round Bottom-Right` (`CORNER-BOTTOMRIGHT`)
- **Automatic LibDBIcon button refresh**: calls `LibDBIcon-1.0:Refresh(name)` whenever shape or size changes, on `UpdateMinimapConfig`, and once after `PLAYER_ENTERING_WORLD` so third-party minimap buttons snap cleanly to the active border.
- **Minimap Size slider**: adjustable `120–320 px` (step `2`, default `198 px`), updating `Minimap`, `MinimapContainer`, `MinimapBackdrop`, and Edit Mode layout bounds (combat-deferred).
- **Shape-aware Mail Icon Position**: anchor `MinimapCluster.IndicatorFrame` to `Top-Right`, `Top-Left`, `Bottom-Right`, `Bottom-Left`, or `Blizzard Default`. Corner modes hug square corners or sit on the circular arc when the corner is rounded.
- **Zero-library, event/hook-driven design**: no `OnUpdate` loop in fixed-north minimap mode; lightweight `OnUpdate` only runs when `rotateMinimap` and compass are both enabled, skipping updates below `0.005 rad`.
- **Optional N / E / S / W compass** along the active border shape (rotates with `rotateMinimap`; falls back to fixed cardinals when `GetPlayerFacing()` returns `nil` inside instances).
- **Clean Zone Text** with configurable placement (`Top` default, `Bottom-Left`, `Blizzard Default`, `Hidden`) while preserving Blizzard click, tooltip, and controller interaction.
- **Clock Position & Clock Format** (`Bottom-Right`, `Bottom-Left`, `Top-Right`, `Top-Left`, `Top`, `Bottom`, `Blizzard Default`, `Hidden`; `24-Hour` default or `12-Hour`): moves or hides `TimeManagerClockButton` (including LoadOnDemand `Blizzard_TimeManager`), formats `24H` / `12H` cleanly via Blizzard's 1-second update hook without mutating user CVars (respecting Local vs. Server time), centers/shadows the ticker over world backgrounds, avoids overlapping `PlayerCoords` in `Bottom` mode, and dynamically reserves extra width on `MinimapZoneText` in `12H` mode.
- **Clean Day / Night Indicator & Position**: strips Blizzard's bulky `UI-HUD-Minimap-Frame-Cycle` border ring around `MinimapCluster.DielFrame`, places a subtle circular translucent backing behind the sun/moon icon, keeps sizing intact across `DIEL_CYCLE_CHANGED` events and Edit Mode scaling, and anchors to `Top-Right`, `Top-Left`, `Bottom-Right`, `Bottom-Left` (shape-aware), `Outside Top-Right`, `Blizzard Default`, or `Hidden`.
- **Clean Tracking Button & Tracking Button Position**: strips the bulky square frame behind the tracking magnifying glass (using frameless atlases when available or cropping Forever's framed atlas with a soft translucent backdrop) and anchors `MinimapCluster.Tracking` to `Top-Left`, `Top-Right`, `Bottom-Left`, `Bottom-Right` (shape-aware), `Outside Top-Left`, `Blizzard Default`, or `Hidden`.
- **Zoom Buttons toggle**: hides `+` / `-` buttons completely when enabled, or keeps them persistently visible above the Gloss border at the bottom-right corner (with crisp fallback `+`/`-` buttons if the Retail zoom atlases are absent) when disabled.
- **Clutter toggles** for zoom buttons (mouse wheel zoom stays active) and calendar button.
- **Extra Minimap Buttons mode** (`Move to AddOn Compartment` default, `Show Normally`, `Hide All`): manages both `LibDBIcon-1.0` and custom third-party minimap buttons (excluding Blizzard frames, Glossymap's border, protected/forbidden frames, and map pin overlays). Moved buttons forward clicks and tooltips cleanly, deduplicate against existing AddOn Compartment entries, track load-on-demand addons, respect owner hides without mutating foreign `SavedVariables`, and automatically show the AddOn Compartment when switching to compartment mode.
- **AddOn Compartment Position** (`Outside Top-Left` default, `Outside Top-Right`, `Outside Bottom-Left`, `Outside Bottom-Right`, `Top-Right`, `Top-Left`, `Bottom-Right`, `Bottom-Left`, `Blizzard Default`, `Hidden`): anchors `AddonCompartmentFrame` directly to `Minimap` instead of following Blizzard's `ZoneTextButton` → `GameTimeFrame` chain, so moving the Zone Text label never drags the compartment button with it.
- **Edit Mode compatible**: skins `Minimap` in place without replacing `Minimap` or `MinimapCluster` scripts; hooks `MinimapCluster.UpdateMinimapConfig` and `SetHeaderUnderneath` via `hooksecurefunc`.
- **Combat-safe**: frame reposition/show/hide calls defer during `InCombatLockdown()` and flush on `PLAYER_REGEN_ENABLED`.

## Options & Slash Commands

Open **Escape -> Options -> AddOns -> Glossymap** (and its **Widgets & Buttons** subcategory), click Glossymap in the AddOn Compartment (when shown), or use:

- `/glossymap` or `/gmap` — open Glossymap options
- `/glossymap shape <square|round|tl|tr|bl|br>` — change border shape
- `/glossymap style <gloss|thin>` — change border style (`Glossy` or `Thin Black`)
- `/glossymap size <120-320>` — set minimap size in pixels
- `/glossymap clock <br|bl|tr|tl|top|bottom|default|hidden|24h|12h>` — change clock position or 24h/12h format
- `/glossymap diel <tr|tl|br|bl|outside|default|hidden>` — change day/night indicator position
- `/glossymap tracking <tl|tr|bl|br|outside|default|hidden>` — change tracking button position
- `/glossymap buttons <show|hide|compartment>` — control extra third-party minimap buttons
- `/glossymap compartment <otr|otl|obr|obl|tr|tl|br|bl|default|hidden>` — change AddOn Compartment position
- `/glossymap reset` — reset all options to defaults
- `/glossymap help` — print command list

## Localization

- Base catalog: `Locales\enUS.lua` (complete English fallback with missing-key metatable safeguard).
- Shipped non-English translations: none yet (English fallback only).

## Controller Support

- **Decorative overlay (`GlossymapBorderFrame`)**: `EnableMouse(false)`, `smartNavigationIgnored = true`, `ignoreInLayout = true` — does not capture focus or block navigation.
- **Zone text button (`MinimapCluster.ZoneTextButton`)**: native Blizzard button scripts and `buttonContext` are preserved unchanged.
- **Options panel**: registered via native `Settings.RegisterVerticalLayoutCategory` / `Settings.RegisterVerticalLayoutSubcategory` / `Blizzard_Settings_Shared` controls (Blizzard owns focus and navigation).
- **Physical gamepad testing**: **not run**.

## Assets

All TGA textures in `Media\` are uncompressed 32-bit RGBA TGA (`imageType = 2`, power-of-two dimensions):

- `Logo.tga` (`128x128`): addon icon referenced by `## IconTexture` in `Glossymap.toc` (AddOn list and AddOn Compartment).
- `Logo.png` (`256x256`): PNG logo used for documentation and branding.
- `Border-Gloss-Round.tga`, `Border-Gloss-Square.tga` (`256x256`): optimized losslessly from *Chinchilla: Gloss* (by Bruners, Public Domain) by zeroing RGB in fully transparent (`alpha == 0`) pixels to eliminate mipmap fringe artifacts.
- `Border-Thin-Round.tga`, `Border-Thin-Square.tga` (`256x256`): matching thin black border textures (no glossy overlay) aligned to the exact `15..240` pixel geometry.
- `Mask-Square.tga` (`16x16`), `Mask-Round.tga`, `Mask-Corner-TopLeft.tga`, `Mask-Corner-TopRight.tga`, `Mask-Corner-BottomLeft.tga`, `Mask-Corner-BottomRight.tga` (`256x256`): smooth 1px anti-aliased quadrant masks matching the Gloss border radius.

## License

Glossymap is licensed under the **BSD 3-Clause License** (see [LICENSE](LICENSE)). The Gloss border artwork (`Media\Border-Gloss-Round.tga` and `Media\Border-Gloss-Square.tga`) originates from `Chinchilla: Gloss` by Bruners (Public Domain).

## Installation

1. Download the latest release archive (or clone `https://github.com/Bruners/Glossymap.git`).
2. Copy the `Glossymap` folder into your WoW Forever `Interface\AddOns\` directory so `Interface\AddOns\Glossymap\Glossymap.toc` exists.
3. Restart WoW Forever or `/reload`.
