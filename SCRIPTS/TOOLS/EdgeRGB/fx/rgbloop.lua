-- Effect: All LEDs cycle through RGB together
return function(cfg)
  local phase = 0
  local lastTime = 0

  local function getColor(p, len)
    local minB = 5
    local segment = math.floor(p * 3 / len)
    local pos = (p * 3 % len) * 255 / len
    if segment == 0 then
      return math.max(minB, 255 - pos), math.max(minB, pos), minB
    elseif segment == 1 then
      return minB, math.max(minB, 255 - pos), math.max(minB, pos)
    else
      return math.max(minB, pos), minB, math.max(minB, 255 - pos)
    end
  end

  local function init()
    phase = 0
    lastTime = getTime()
  end

  local function run()
    if (getTime() - lastTime) > 2 then
      lastTime = getTime()
      phase = (phase + 1) % 256
    end

    local r, g, b = getColor(phase, 256)
    for i = 0, LED_STRIP_LENGTH - 1 do
      setRGBLedColor(i, r, g, b)
    end
    applyRGBLedColors()
  end

  return { init = init, run = run, background = function() end }
end
