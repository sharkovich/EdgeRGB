# EdgeRGB

RGB LED configuration tool and effects for EdgeTX radios.

## Project Structure

```
EdgeRGB/SCRIPTS/          ← mirrors SD card layout, copy to radio root to install
├── RGBLED/               — Generic loader scripts (assigned to Special Functions)
│   ├── arm.lua           — armed state loader (reads FX_ARM from config)
│   └── idle.lua          — idle/disarmed state loader (reads FX_IDLE from config)
├── TOOLS/                — Tool scripts (launched from EdgeTX Tools menu)
│   ├── EdgeRGB.lua       — tool entry point
│   └── EdgeRGB/          — modules
│       ├── config.lua    — color state + config file I/O
│       ├── editor.lua    — color editor page (R/G/B bars)
│       ├── engine.lua    — effect engine: config parsing, effect dispatch, arm flash
│       ├── fx/           — effect modules (loaded dynamically by engine)
│       │   ├── off.lua, solid.lua, throttle.lua, police.lua
│       │   ├── rainbow.lua, flow.lua, rgbloop.lua, runner.lua
│       ├── menu.lua      — tab menu page (Idle/Armed + effect selector)
│       ├── preview.lua   — live LED preview
│       └── ui.lua        — main loop, page dispatch, popup menu
└── DATA/
    └── rgb.txt           — config file (created by tool on first save)
```

## Constraints

- **NEVER modify files in `../SD/`** — that directory is a read-only reference backup
- **All new/modified files go in `EdgeRGB/SCRIPTS/`**
- Target hardware: HelloRadio V14, 128x64 monochrome LCD, no touch
- EdgeTX Lua memory is very limited — keep scripts lean, avoid large tables
- `getTime()` returns time in **10ms units** (centiseconds), not milliseconds

## Config Format (`/SCRIPTS/DATA/rgb.txt`)

```
R=255,G=0,B=168,BRIGHT=s1
THR_BG=255,255,0,BRIGHT=s1
THR_BAR=255,0,0
THR_STICK=178,0,255
```

- Line 1: Solid color + brightness (read by vrgb.lua, backward compatible)
- Line 2: Throttle inactive/background color + brightness
- Line 3: Throttle bar color
- Line 4: Stick indicator color
- BRIGHT can be a number (0-100) or a pot name ("s1", "s2")

## EdgeTX Lua API (key functions)

- `setRGBLedColor(index, r, g, b)` — set LED color (0-255 per channel)
- `applyRGBLedColors()` — flush color buffer to LEDs
- `LED_STRIP_LENGTH` — global, total LED count
- `getTime()` — system time in 10ms units
- `getValue(source)` — read input/channel value (-1024 to 1024)
- `getOutputValue(index)` — read output channel (0=ail, 1=ele, 2=thr)
- `loadScript(path)` — load a Lua module (returns chunk function)

## Script Patterns

- RGBLED scripts: `return { run=run, background=background, init=init }`
  - `init()` runs once at script load (NOT on each switch toggle)
  - `run()` runs while the Special Function switch is ON
  - `background()` runs while the switch is OFF
- Tool scripts: `return { init=init, run=run }` where `run(event)` receives input events

## Deployment

Copy `EdgeRGB/SCRIPTS/` to the radio's SD card root — it merges with existing folders.
