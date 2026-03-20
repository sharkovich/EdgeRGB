-- Effect: Police lights (alternating red/blue strobe)
return function(cfg)
  local oldTime = 0
  local cycle = 0

  local function init()
    oldTime = getTime()
    cycle = 0
  end

  local function run()
    if (getTime() - oldTime) > 8 then
      oldTime = getTime()
      cycle = 1 - cycle
    end

    for i = 0, LED_STRIP_LENGTH - 1 do
      if i % 2 == cycle then
        setRGBLedColor(i, 0, 0, 50)
      else
        setRGBLedColor(i, 50, 0, 0)
      end
    end
    applyRGBLedColors()
  end

  return { init = init, run = run, background = function() end }
end
