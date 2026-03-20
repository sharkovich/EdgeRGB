-- Effect: Single LED runner with color cycling
return function(cfg)
  local phase = 0
  local currentLed = 0
  local direction = 1
  local lastTime = 0

  local function getColor(p, len)
    local segment = math.floor(p * 3 / len)
    local pos = (p * 3 % len) * 255 / len
    if segment == 0 then
      return 255 - pos, pos, 0
    elseif segment == 1 then
      return 0, 255 - pos, pos
    else
      return pos, 0, 255 - pos
    end
  end

  local function init()
    phase = 0
    currentLed = 0
    direction = 1
    lastTime = getTime()
  end

  local function run()
    if (getTime() - lastTime) > 4 then
      lastTime = getTime()
      currentLed = currentLed + direction
      if currentLed >= LED_STRIP_LENGTH - 1 then
        direction = -1
      elseif currentLed <= 0 then
        direction = 1
        phase = (phase + 8) % 256
      end
    end

    local r, g, b = getColor(phase, 256)
    local bgR = math.floor(r * 0.1)
    local bgG = math.floor(g * 0.1)
    local bgB = math.floor(b * 0.1)

    for i = 0, LED_STRIP_LENGTH - 1 do
      if i == currentLed then
        setRGBLedColor(i, r, g, b)
      else
        setRGBLedColor(i, bgR, bgG, bgB)
      end
    end
    applyRGBLedColors()
  end

  return { init = init, run = run, background = function() end }
end
