-- Effect: Throttle bar + stick indicator + bar fade
return function(cfg)
  local LED_ARRAY = {25, 26, 27, 28, 29, 30, 31, 16, 17, 18, 19, 20, 21, 22, 23, 24}
  local DEADZONE = 50
  local NUM_LEDS = 16
  local ANGLE_OFFSET = math.pi / 16

  local displayValue = 0
  local lastRunTime = 0

  local function fillNormal(ledValue, inactiveR, inactiveG, inactiveB)
    local numLedsTotal = #LED_ARRAY
    local segmentSize = 255 / numLedsTotal

    local numLeds = math.floor(ledValue / segmentSize) + 1
    numLeds = math.max(1, math.min(numLedsTotal, numLeds))

    local segment = (ledValue % segmentSize) / segmentSize
    local brightness = math.floor(5 + (segment * 250))

    if ledValue == 255 then
      numLeds = numLedsTotal
      brightness = 255
    end

    for ledIndex, i in ipairs(LED_ARRAY) do
      if ledIndex < numLeds - 1 then
        setRGBLedColor(i, cfg.barR, cfg.barG, cfg.barB)
      elseif ledIndex == numLeds - 1 then
        local s = brightness / 255
        setRGBLedColor(i, math.floor(cfg.barR * s), math.floor(cfg.barG * s), math.floor(cfg.barB * s))
      else
        setRGBLedColor(i, inactiveR, inactiveG, inactiveB)
      end
    end
  end

  local function fillStickCircle(ail, ele, inactiveR, inactiveG, inactiveB)
    local magnitude = math.sqrt(ail * ail + ele * ele)

    if magnitude < DEADZONE then
      for i = 0, NUM_LEDS - 1 do
        setRGBLedColor(i, inactiveR, inactiveG, inactiveB)
      end
      return
    end

    local brightness = math.min(255, math.floor(magnitude * 255 / 1024))
    local s = brightness / 255

    local angle = math.atan2(ele, -ail)
    local ledIndex = math.floor(((angle + math.pi / 2 + ANGLE_OFFSET + 2 * math.pi) % (2 * math.pi)) / (math.pi / 8))

    for i = 0, NUM_LEDS - 1 do
      local dist = math.min(math.abs(i - ledIndex), NUM_LEDS - math.abs(i - ledIndex))
      if dist == 0 then
        setRGBLedColor(i, math.floor(cfg.stickR * s), math.floor(cfg.stickG * s), math.floor(cfg.stickB * s))
      elseif dist == 1 then
        setRGBLedColor(i, math.floor(cfg.stickR * s * 0.5), math.floor(cfg.stickG * s * 0.5), math.floor(cfg.stickB * s * 0.5))
      else
        setRGBLedColor(i, inactiveR, inactiveG, inactiveB)
      end
    end
  end

  local function init()
    displayValue = 0
    lastRunTime = getTime()
  end

  local function run()
    local bright = cfg.getBrightness(cfg.bgBright)
    local scale = bright / 100
    local inactiveR = math.floor(cfg.bgR * scale)
    local inactiveG = math.floor(cfg.bgG * scale)
    local inactiveB = math.floor(cfg.bgB * scale)

    local throttle = getOutputValue(2)
    local ail = getOutputValue(0)
    local ele = getOutputValue(1)

    local ledValue = math.floor((throttle + 1024) * 255 / 2048)
    ledValue = math.max(0, math.min(255, ledValue))

    -- Peak-hold-with-decay
    local now = getTime()
    local dt = now - lastRunTime
    lastRunTime = now
    if ledValue >= displayValue then
      displayValue = ledValue
    else
      local decay = dt * 8
      displayValue = math.max(ledValue, displayValue - decay)
    end

    fillNormal(displayValue, inactiveR, inactiveG, inactiveB)
    fillStickCircle(ail, ele, inactiveR, inactiveG, inactiveB)

    applyRGBLedColors()
  end

  return { init = init, run = run, background = function() end }
end
