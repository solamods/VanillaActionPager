# VanillaActionPager - Development Guide

## Architecture

Pure Lua WoW addon. No external tools, no build step. All files load via the TOC manifest.

## Tech Stack

- **Lua**: WoW addon API (Midnight 12.0.1, Interface 120001)
- **SavedVariables**: `VanillaActionPagerDB` for persistent settings

## File Structure

```
VanillaActionPager.toc    # Addon manifest, load order
Data.lua                  # SavedVariables schema, defaults, accessors
Debug.lua                 # Structured logging with ring buffer
Core.lua                  # Event dispatcher, slash commands, initialization
PageManager.lua           # Modifier detection, action bar page switching
UI/SettingsPanel.lua      # Configuration GUI
```

**Load order matters.** Data.lua must load first (schema), Debug.lua second (logging), Core.lua third (event system), then modules that depend on them.

## Lua Conventions

- Namespace pattern: `local addonName, ns = ...` at top of every file
- Modules register on namespace: `ns.ModuleName = {}`
- All variables declared `local` unless intentionally global
- WoW API calls used directly (no wrappers unless needed for testability)
- Chat output prefix: `|cff00ccff[VanillaActionPager]|r`

## Key WoW APIs

- `MODIFIER_STATE_CHANGED` event: `(key, state)` — key is LSHIFT/RSHIFT/LCTRL/RCTRL/LALT/RALT, state is 1 (down) or 0 (up)
- `ChangeActionBarPage(page)` — switch main action bar (pages 1-6)
- `GetActionBarPage()` — current page number
- `GetAddOnMetadata(addon, field)` — read TOC fields at runtime

## SavedVariables Schema

```lua
VanillaActionPagerDB = {
    schemaVersion = 1,
    enabled = true,
    debug = false,
    restorePage = 1,
    mappings = {
        SHIFT = 2,  -- page number or 0 for disabled
        CTRL = 0,
        ALT = 0,
    },
}
```

## Testing

No automated test framework. Test manually in-game:
1. Verify modifier key press pages the action bar
2. Verify release restores the default page
3. Test with multiple modifiers held simultaneously
4. Test enable/disable via `/vap toggle`
5. Test persistence across `/reload`
6. Test with class stance/form bars (druid, warrior, rogue)

## Git Workflow

- Branch naming: `agent/<agent-name>/task-<N>-<description>`
- Focused commits with clear messages
- PR to main for review

## Known Considerations

- Classes with stance/form-based bar paging (Druid, Warrior, Rogue) may conflict with this addon's paging. The `ACTIONBAR_PAGE_CHANGED` event can help detect external page changes.
- Action bar paging is restricted during certain vehicle/override bar states.
- As of March 2026, Blizzard's latest API changes affect cooldown frame secrets and combat-restricted APIs, but do not impact `MODIFIER_STATE_CHANGED` or `ChangeActionBarPage()`.
