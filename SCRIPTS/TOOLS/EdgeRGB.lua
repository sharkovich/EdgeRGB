-- EdgeRGB - LED Color Configuration Tool
-- Tool script for EdgeTX radios with RGB LEDs
-- https://github.com/...

chdir("/SCRIPTS/TOOLS")

local ui = assert(loadScript("EdgeRGB/ui.lua"))()

return { init = ui.init, run = ui.run }
