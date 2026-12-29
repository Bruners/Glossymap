# Changelog

## Unreleased

- Added **Border Style** option (`Glossy` default, `Thin Black`) and `/glossymap style <gloss|thin>` command to display a clean thin black border without the glossy overlay across all 6 border shapes (`Media/Border-Thin-Square.tga` and `Media/Border-Thin-Round.tga`).
- Fixed `luacheck` warnings in `Options.lua` and `.luacheckrc`.
- Ignored PNG screenshots in `Media/` via `.gitignore` (keeping `Media/Logo.png`).

## v1.0.0

Initial release for **WoW Forever** (`16001`).

- Glossy square, round, and single rounded-corner minimap borders (`Chinchilla: Gloss` Public Domain artwork) with matching anti-aliased masks and `GetMinimapShape()` support.
- Adjustable minimap size (`120–320 px`) with Edit Mode compatibility and combat-safe deferred updates.
- Optional N / E / S / W compass along the active border shape (auto-rotates with `rotateMinimap`).
- Clean zone text with configurable placement (`Top` default, `Bottom-Left`, `Blizzard Default`, `Hidden`).
- Configurable clock position and `24-Hour` (default) / `12-Hour` format without modifying user CVars.
- Clean Day / Night indicator (borderless circular icon) and shape-aware position options (default `Hidden`).
- Clean tracking button (borderless magnifying glass) and shape-aware position options.
- Shape-aware mail indicator positioning plus zoom button and calendar visibility toggles.
- Extra minimap button management (`Move to AddOn Compartment` default, `Show Normally`, `Hide All`) with independent **AddOn Compartment Position** anchoring (default `Outside Top-Left`, decoupled from Zone Text).
- Native Blizzard Settings panel (`Options -> AddOns -> Glossymap`), `/glossymap` / `/gmap` slash commands, AddOn Compartment hover tooltip, and Glossymap `IconTexture` logo.
- Zero external library dependencies and BSD-3-Clause license.
