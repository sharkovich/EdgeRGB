-- Throttle LED Bar script
-- This script creates a throttle indicator on the LED bar
-- Colors configurable via /SCRIPTS/DATA/rgb.txt
-- Deploy to: /SCRIPTS/RGBLED/throttle.lua
-- by btastic_fpv


local LED_ARRAY = {25, 26, 27, 28, 29, 30, 31, 16, 17, 18, 19, 20, 21, 22, 23, 24}

local DEADZONE = 50
local NUM_LEDS = 16
local ANGLE_OFFSET = math.pi / 16

-- Configurable colors (defaults)
local INACTIVE_R = 255
local INACTIVE_G = 255
local INACTIVE_B = 0
local INACTIVE_BRIGHT = "s1"

local BAR_R = 255
local BAR_G = 0
local BAR_B = 0

local STICK_R = 178
local STICK_G = 0
local STICK_B = 255

-- Arm flash state
local inArmFlash = false
local flashStart = 0
local armed = false

-- Throttle bar fade state
local displayValue = 0
local lastRunTime = 0

local function getBrightnessFromChannel(channelName)
    local raw = getValue(channelName)
    local brightness = math.floor((raw + 1024) / 2048 * 100)
    brightness = math.min(100, math.max(0, brightness))
    -- Quantize to nearest 5% to eliminate analog pot jitter
    return math.floor(brightness / 5 + 0.5) * 5
end

local function readRGBValues()
    local file = io.open("/SCRIPTS/DATA/rgb.txt", "r")
    if not file then return end

    local content = io.read(file, 300)
    io.close(file)
    if not content then return end

    -- Line 2: throttle background (preferred)
    local tr, tg, tb, tbr = string.match(content, "THR_BG=(%d+),(%d+),(%d+),BRIGHT=(%w+)")
    if tr then
        INACTIVE_R, INACTIVE_G, INACTIVE_B = tonumber(tr), tonumber(tg), tonumber(tb)
        INACTIVE_BRIGHT = tbr
    else
        -- Fallback: line 1 (original format)
        local r, g, b, bright = string.match(content, "R=(%d+),G=(%d+),B=(%d+),BRIGHT=(%w+)")
        if r and g and b and bright then
            INACTIVE_R, INACTIVE_G, INACTIVE_B = tonumber(r), tonumber(g), tonumber(b)
            INACTIVE_BRIGHT = bright
        end
    end

    -- Line 3: bar color
    local br, bg, bb = string.match(content, "THR_BAR=(%d+),(%d+),(%d+)")
    if br then
        BAR_R, BAR_G, BAR_B = tonumber(br), tonumber(bg), tonumber(bb)
    end

    -- Line 4: stick color
    local sr, sg, sb = string.match(content, "THR_STICK=(%d+),(%d+),(%d+)")
    if sr then
        STICK_R, STICK_G, STICK_B = tonumber(sr), tonumber(sg), tonumber(sb)
    end
end

local function init()
    readRGBValues()
end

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
      setRGBLedColor(i, BAR_R, BAR_G, BAR_B)
    elseif ledIndex == numLeds - 1 then
      local s = brightness / 255
      setRGBLedColor(i, math.floor(BAR_R * s), math.floor(BAR_G * s), math.floor(BAR_B * s))
    else
      setRGBLedColor(i, inactiveR, inactiveG, inactiveB)
    end
  end
end

local function fillStickCircle(ail, ele, inactiveR, inactiveG, inactiveB)
  local magnitude = math.sqrt(ail*ail + ele*ele)

  if magnitude < DEADZONE then
    for i = 0, NUM_LEDS - 1 do
      setRGBLedColor(i, inactiveR, inactiveG, inactiveB)
    end
    return
  end

  local brightness = math.min(255, math.floor(magnitude * 255 / 1024))
  local s = brightness / 255

  local angle = math.atan2(ele, -ail)
  local ledIndex = math.floor(((angle + math.pi/2 + ANGLE_OFFSET + 2*math.pi) % (2*math.pi)) / (math.pi/8))

  for i = 0, NUM_LEDS - 1 do
    local dist = math.min(math.abs(i - ledIndex), NUM_LEDS - math.abs(i - ledIndex))
    if dist == 0 then
      setRGBLedColor(i, math.floor(STICK_R * s), math.floor(STICK_G * s), math.floor(STICK_B * s))
    elseif dist == 1 then
      setRGBLedColor(i, math.floor(STICK_R * s * 0.5), math.floor(STICK_G * s * 0.5), math.floor(STICK_B * s * 0.5))
    else
      setRGBLedColor(i, inactiveR, inactiveG, inactiveB)
    end
  end
end

local function run()
  -- Detect arm transition (background sets armed=false when switch is off)
  if not armed then
    armed = true
    inArmFlash = true
    flashStart = getTime()
  end

  -- Arm flash animation
  if inArmFlash then
    local elapsed = getTime() - flashStart
    local flashPhase = math.floor(elapsed / 10)  -- 100ms per phase
    if flashPhase >= 6 then
      inArmFlash = false
    else
      if flashPhase % 2 == 0 then
        for i = 0, LED_STRIP_LENGTH - 1 do
          setRGBLedColor(i, BAR_R, BAR_G, BAR_B)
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

  local bright
  if string.match(INACTIVE_BRIGHT, "^%d+$") then
    bright = tonumber(INACTIVE_BRIGHT)
  else
    bright = getBrightnessFromChannel(INACTIVE_BRIGHT)
  end

  local scale = bright / 100
  local inactiveR = math.floor(INACTIVE_R * scale)
  local inactiveG = math.floor(INACTIVE_G * scale)
  local inactiveB = math.floor(INACTIVE_B * scale)

  local throttle = getOutputValue(2)
  local ail = getOutputValue(0)
  local ele = getOutputValue(1)

  local ledValue = math.floor((throttle + 1024) * 255 / 2048)
  ledValue = math.max(0, math.min(255, ledValue))

  -- Peak-hold-with-decay: instant rise, smooth fade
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

local function background()
  armed = false
end

return { run=run, background=background, init=init }
