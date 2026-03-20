-- EdgeRGB Idle/Disarmed LED script
-- Loads effect from config (FX_IDLE)
-- Deploy to: /SCRIPTS/RGBLED/idle.lua

local engine = assert(loadScript("/SCRIPTS/RGBLED/EdgeRGB/engine.lua"))()
local E = engine.create("idle")

return { init = E.init, run = E.run, background = E.background }
