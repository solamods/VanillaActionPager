# VanillaActionPager Design Document

**Date**: 2026-03-24
**Status**: Initial Release

## Problem Statement

WoW provides 6 action bar pages for the main bar, but switching between them requires clicking small arrows or using keybinds that permanently change the page. There is no built-in "hold to peek" mechanic — players must manually switch back after viewing an alternate bar.

This addon adds hold-to-page behavior: press a modifier key to temporarily view another bar, release to snap back. This gives players instant access to 3 additional bars worth of abilities without losing their primary bar.

## Requirements

### Must Have
- Detect modifier key press/release via `MODIFIER_STATE_CHANGED`
- Page main action bar to configured page on modifier press
- Restore original page on modifier release
- Per-modifier configuration (Shift, Ctrl, Alt each map to a page independently)
- Persist settings across sessions via SavedVariables
- Slash commands for configuration
- Settings GUI panel

### Nice to Have
- Multi-modifier priority (hold Shift+Ctrl, release Shift, stay on Ctrl's page)
- Combat safety (don't page during vehicle/override states)
- Per-character vs account-wide settings toggle

### Out of Scope
- Custom action bar frames (this works with Blizzard's default bars only)
- Macro integration
- Key rebinding (uses modifier keys only, not arbitrary keys)

## Architecture

```
MODIFIER_STATE_CHANGED event
        │
        ▼
   PageManager:OnModifierChanged(key, state)
        │
        ├── state=1 (pressed): Track modifier, page to mapped bar
        │
        └── state=0 (released): Untrack modifier
                │
                ├── Other modifier still held → page to its bar
                └── No modifiers held → restore default page
```

### Module Responsibilities

| Module | Responsibility |
|--------|---------------|
| Data.lua | Schema, defaults, SavedVariables accessors |
| Debug.lua | Structured logging, ring buffer |
| Core.lua | Event registration, slash commands, initialization |
| PageManager.lua | Modifier tracking, bar page switching logic |
| UI/SettingsPanel.lua | Configuration GUI with dropdowns |

### Event Flow

1. `ADDON_LOADED` → `InitDB()` → `PageManager:Init()`
2. `MODIFIER_STATE_CHANGED` → `PageManager:OnModifierChanged()`
3. Key press → `ChangeActionBarPage(targetPage)`
4. Key release → `ChangeActionBarPage(restorePage)` or next priority modifier's page

### Multi-Modifier Priority

When multiple modifiers are held, priority is: **SHIFT > CTRL > ALT** (order defined by `ns.MODIFIERS` table). On release of the highest-priority held modifier, the system falls back to the next held modifier's page.

## WoW API Surface

| API | Usage |
|-----|-------|
| `MODIFIER_STATE_CHANGED` | Core event — fires on every modifier press/release |
| `ChangeActionBarPage(page)` | Switch main bar to page 1-6 |
| `GetActionBarPage()` | Query current page |
| `GetAddOnMetadata(addon, key)` | Read version from TOC |

## Risks & Mitigations

| Risk | Mitigation |
|------|-----------|
| Stance/form bar conflicts | Document known class conflicts; consider future detection |
| Vehicle/override bar interference | `ChangeActionBarPage` is no-op during overrides |
| Rapid modifier toggling | Debounce not needed — `MODIFIER_STATE_CHANGED` is already throttled by WoW |
| SavedVariables corruption | Schema versioning with migration path |
