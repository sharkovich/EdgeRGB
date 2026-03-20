-- EdgeRGB Armed LED script
-- Loads effect from config (FX_ARM)
-- Deploy to: /SCRIPTS/RGBLED/arm.lua

local engine = assert(loadScript("/SCRIPTS/TOOLS/EdgeRGB/engine.lua"))()
local E = engine.create("arm")

return { init = E.init, run = E.run, background = E.background }
