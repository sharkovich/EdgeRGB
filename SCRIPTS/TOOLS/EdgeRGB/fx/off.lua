-- Effect: Off
return function(cfg)
  local function run()
    for i = 0, LED_STRIP_LENGTH - 1 do
      setRGBLedColor(i, 0, 0, 0)
    end
    applyRGBLedColors()
  end

  return { init = function() end, run = run, background = function() end }
end
