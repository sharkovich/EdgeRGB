-- EdgeRGB LED preview module

local S

local function update()
  local r, g, b
  if S.page == 1 then
    r, g, b = S.getR(), S.getG(), S.getB()
  elseif S.tab == 0 then
    r, g, b = S.solidR, S.solidG, S.solidB
    local s = S.getBrightScale(S.solidBright)
    r, g, b = math.floor(r * s), math.floor(g * s), math.floor(b * s)
  else
    r, g, b = S.bgR, S.bgG, S.bgB
    local s = S.getBrightScale(S.bgBright)
    r, g, b = math.floor(r * s), math.floor(g * s), math.floor(b * s)
  end
  for i = 0, LED_STRIP_LENGTH - 1 do
    setRGBLedColor(i, r, g, b)
  end
  applyRGBLedColors()
end

return function(state)
  S = state
  return { update = update }
end
