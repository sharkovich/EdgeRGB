-- EdgeRGB Engine
-- Shared config parsing, effect loading, and arm flash

local CFG_PATH = "/SCRIPTS/DATA/rgb.txt"
local FX_PATH  = "/SCRIPTS/RGBLED/EdgeRGB/fx/"

local FX_MAP = {
  solid = "solid", throttle = "throttle", police = "police",
  rainbow = "rainbow", flow = "flow", rgbloop = "rgbloop",
  runner = "runner", off = "off",
}

local DEFAULTS = { arm = "throttle", idle = "solid" }

local function create(role)
  local cfg = {
    -- Solid color defaults
    solidR = 255, solidG = 255, solidB = 255, solidBright = "s1",
    -- Throttle BG defaults
    bgR = 255, bgG = 255, bgB = 0, bgBright = "s1",
    -- Throttle bar defaults
    barR = 255, barG = 0, barB = 0,
    -- Throttle stick defaults
    stickR = 178, stickG = 0, stickB = 255,
    -- Effect selection
    fxArm = "throttle", fxIdle = "solid",
    -- Arm flash
    armFlash = true,
  }

  -- Brightness helper with pot jitter quantization
  cfg.getBrightness = function(brStr)
    if string.match(brStr, "^%d+$") then
      return tonumber(brStr)
    else
      local raw = getValue(brStr)
      local b = math.floor((raw + 1024) / 2048 * 100)
      b = math.min(100, math.max(0, b))
      return math.floor(b / 5 + 0.5) * 5
    end
  end

  local fx = nil
  local armed = false
  local inFlash = false
  local flashStart = 0

  local function parseConfig()
    local file = io.open(CFG_PATH, "r")
    if not file then return end
    local content = io.read(file, 400)
    io.close(file)
    if not content then return end

    -- Line 1: solid color
    local r, g, b, br = string.match(content, "R=(%d+),G=(%d+),B=(%d+),BRIGHT=(%w+)")
    if r then
      cfg.solidR, cfg.solidG, cfg.solidB = tonumber(r), tonumber(g), tonumber(b)
      cfg.solidBright = br
    end

    -- Line 2: throttle background
    local tr, tg, tb, tbr = string.match(content, "THR_BG=(%d+),(%d+),(%d+),BRIGHT=(%w+)")
    if tr then
      cfg.bgR, cfg.bgG, cfg.bgB = tonumber(tr), tonumber(tg), tonumber(tb)
      cfg.bgBright = tbr
    else
      cfg.bgR, cfg.bgG, cfg.bgB = cfg.solidR, cfg.solidG, cfg.solidB
      cfg.bgBright = cfg.solidBright
    end

    -- Line 3: throttle bar
    local br2, bg2, bb2 = string.match(content, "THR_BAR=(%d+),(%d+),(%d+)")
    if br2 then
      cfg.barR, cfg.barG, cfg.barB = tonumber(br2), tonumber(bg2), tonumber(bb2)
    end

    -- Line 4: throttle stick
    local sr, sg, sb = string.match(content, "THR_STICK=(%d+),(%d+),(%d+)")
    if sr then
      cfg.stickR, cfg.stickG, cfg.stickB = tonumber(sr), tonumber(sg), tonumber(sb)
    end

    -- Effect selection
    local fa = string.match(content, "FX_ARM=(%w+)")
    if fa then cfg.fxArm = fa end
    local fi = string.match(content, "FX_IDLE=(%w+)")
    if fi then cfg.fxIdle = fi end

    -- Arm flash toggle
    local af = string.match(content, "ARM_FLASH=(%d)")
    if af then cfg.armFlash = (af == "1") else cfg.armFlash = true end
  end

  local function loadEffect()
    local fxName = (role == "arm") and cfg.fxArm or cfg.fxIdle
    local fname = FX_MAP[fxName] or FX_MAP[DEFAULTS[role]]
    local chunk = loadScript(FX_PATH .. fname .. ".lua")
    if chunk then
      fx = chunk()(cfg)
    end
  end

  local function init()
    parseConfig()
    loadEffect()
    if fx and fx.init then fx.init() end
  end

  local function run()
    -- Arm flash (only for armed role)
    if role == "arm" then
      if not armed then
        armed = true
        if cfg.armFlash then
          inFlash = true
          flashStart = getTime()
        end
      end

      if inFlash then
        local elapsed = getTime() - flashStart
        local phase = math.floor(elapsed / 10)
        if phase >= 6 then
          inFlash = false
        else
          if phase % 2 == 0 then
            for i = 0, LED_STRIP_LENGTH - 1 do
              setRGBLedColor(i, cfg.barR, cfg.barG, cfg.barB)
            end
          else
            for i = 0, LED_STRIP_LENGTH - 1 do
              setRGBLedColor(i, 0, 0, 0)
            end
          end
          applyRGBLedColors()
          return
        end
      end
    end

    if fx and fx.run then fx.run() end
  end

  local function background()
    if role == "arm" then
      armed = false
    end
    if fx and fx.background then fx.background() end
  end

  return { init = init, run = run, background = background }
end

return { create = create }
