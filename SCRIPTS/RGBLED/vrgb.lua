-- Solid color LED script
-- Reads RGB + brightness from /SCRIPTS/DATA/rgb.txt
-- Deploy to: /SCRIPTS/RGBLED/vrgb.lua

local function getBrightnessFromChannel(channelName)
    local raw = getValue(channelName)
    local brightness = math.floor((raw + 1024) / 2048 * 100)
    brightness = math.min(100, math.max(0, brightness))
    -- Quantize to nearest 5% to eliminate analog pot jitter
    return math.floor(brightness / 5 + 0.5) * 5
end

local function readRGBValues()
    local file = io.open("/SCRIPTS/DATA/rgb.txt", "r")
    if not file then
        return 255, 255, 255, 100
    end

    local content = io.read(file, 100)
    io.close(file)

    local r, g, b, bright = string.match(content, "R=(%d+),G=(%d+),B=(%d+),BRIGHT=(%w+)")
    if not (r and g and b and bright) then
        return 255, 255, 255, 100
    end

    if not string.match(bright, "^%d+$") then
        bright = getBrightnessFromChannel(bright)
    end

    return tonumber(r), tonumber(g), tonumber(b), tonumber(bright)
end

local function init()
end

local function run()
    local r, g, b, bright = readRGBValues()

    if r and g and b and bright then
        local scale = bright / 100
        r = math.min(255, math.max(0, math.floor(r * scale)))
        g = math.min(255, math.max(0, math.floor(g * scale)))
        b = math.min(255, math.max(0, math.floor(b * scale)))

        for i = 0, LED_STRIP_LENGTH - 1 do
            setRGBLedColor(i, r, g, b)
        end
        applyRGBLedColors()
    end

    return 0
end

local function background()
end

return { run=run, background=background, init=init }
