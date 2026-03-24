# VanillaActionPager

Page your default WoW action bars by holding modifier keys. Press Shift to instantly swap to bar 2, release to snap back. Works with the stock Blizzard action bars — no UI replacement required.

## Features

- **Hold-to-page**: Hold a modifier key to view an alternate action bar, release to return
- **Per-modifier mapping**: Assign Shift, Ctrl, and Alt to different bar pages independently
- **Multi-modifier support**: When multiple modifiers are held, priority order applies (Shift > Ctrl > Alt)
- **Zero dependencies**: Works with the default Blizzard action bar — no ElvUI, Bartender, or other bar addons needed
- **Configurable restore page**: Choose which bar page to return to on key release (default: bar 1)
- **In-game settings panel**: GUI for all configuration, no file editing needed

## Requirements

- World of Warcraft Retail 12.0.1+ (Midnight)

## Installation

1. Download the latest release from [Releases](../../releases)
2. Extract `VanillaActionPager/` into your WoW addons folder:
   - **Windows**: `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns\`
   - **macOS**: `/Applications/World of Warcraft/_retail_/Interface/AddOns/`
3. Restart WoW or type `/reload` in chat

## Usage

### Quick Start

The addon ships with Shift mapped to bar 2. Hold Shift to see bar 2, release to return to bar 1. That's it.

### Slash Commands

| Command | Description |
|---------|-------------|
| `/vap` | Show help |
| `/vap toggle` | Enable or disable the addon |
| `/vap set <shift\|ctrl\|alt> <2-6\|off>` | Map a modifier to a bar page |
| `/vap restore <1-6>` | Set the default bar to return to |
| `/vap config` | Open the settings panel |
| `/vap status` | Show current modifier mappings |
| `/vap debug` | Toggle debug output |
| `/vap log` | Print the debug log buffer |
| `/vap reset` | Reset all settings to defaults |

### Examples

```
/vap set shift 2      -- Shift shows bar 2
/vap set ctrl 3       -- Ctrl shows bar 3
/vap set alt off      -- Disable Alt paging
/vap restore 1        -- Release returns to bar 1
```

## How It Works

VanillaActionPager listens for the `MODIFIER_STATE_CHANGED` event, which fires whenever a modifier key is pressed or released. When a mapped modifier is pressed, the addon calls `ChangeActionBarPage()` to swap to the configured bar. On release, it restores the default page.

When multiple mapped modifiers are held simultaneously, the addon tracks all active modifiers and uses a priority order (Shift > Ctrl > Alt) to determine which page to display. When the highest-priority modifier is released, it falls back to the next active modifier's page, or restores the default if none remain.

## Action Bar Pages

WoW provides 6 action bar pages for the main action bar (the bottom-center bar):

| Page | Default Usage |
|------|--------------|
| 1 | Main bar (your normal abilities) |
| 2-6 | Additional pages (typically unused by default) |

Some classes use pages 2-6 automatically for stances/forms. Check `/vap status` to verify your mappings don't conflict with class-specific paging.

## License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.
