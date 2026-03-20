-- Effect: Solid color from config
return function(cfg)
  local function run()
    local bright = cfg.getBrightness(cfg.solidBright)
    local scale = bright / 100
    local r = math.min(255, math.max(0, math.floor(cfg.solidR * scale)))
    local g = math.min(255, math.max(0, math.floor(cfg.solidG * scale)))
    local b = math.min(255, math.max(0, math.floor(cfg.solidB * scale)))

    for i = 0, LED_STRIP_LENGTH - 1 do
      setRGBLedColor(i, r, g, b)
    end
    applyRGBLedColors()
  end

  return { init = function() end, run = run, background = function() end }
end
