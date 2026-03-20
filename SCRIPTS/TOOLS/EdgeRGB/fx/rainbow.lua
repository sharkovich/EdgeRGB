-- Effect: Traveling rainbow wave
return function(cfg)
  local phase = 0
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
    lastTime = getTime()
  end

  local function run()
    if (getTime() - lastTime) > 2 then
      lastTime = getTime()
      phase = (phase + 1) % 256
    end

    for i = 0, LED_STRIP_LENGTH - 1 do
      local p = (phase + i * 64) % 256
      local r, g, b = getColor(p, 256)
      setRGBLedColor(i, r, g, b)
    end
    applyRGBLedColors()
  end

  return { init = init, run = run, background = function() end }
end
