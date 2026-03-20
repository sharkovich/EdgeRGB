-- EdgeRGB color editor page module

local S

local function draw()
  lcd.drawText(0, 0, S.EDIT_TITLES[S.editTarget + 1], INVERS)

  local channels = {"R", "G", "B"}
  local values = {S.getR(), S.getG(), S.getB()}

  for i = 0, 2 do
    local y = 15 + i * 16
    local labelFlags = (S.colorCh == i) and INVERS or 0
    lcd.drawText(0, y, channels[i + 1] .. ":", labelFlags)

    local barX = 14
    local barW = 80
    local barH = 10
    lcd.drawRectangle(barX, y - 1, barW + 2, barH)

    local fillW = math.floor(values[i + 1] * barW / 255)
    if fillW > 0 then
      lcd.drawFilledRectangle(barX + 1, y, fillW, barH - 2)
    end

    lcd.drawNumber(barX + barW + 6, y, values[i + 1], 0)
  end

  lcd.drawText(0, 57, "SCR:adj ENT:next EXIT:back", SMLSIZE)
end

local function handle(event)
  local r, g, b = S.getR(), S.getG(), S.getB()
  local step = 16

  if event == EVT_VIRTUAL_NEXT or event == EVT_VIRTUAL_INC then
    if S.colorCh == 0 then r = math.min(255, r + step)
    elseif S.colorCh == 1 then g = math.min(255, g + step)
    else b = math.min(255, b + step) end
    S.setRGB(r, g, b)
    S.dirty = true
  elseif event == EVT_VIRTUAL_PREV or event == EVT_VIRTUAL_DEC then
    if S.colorCh == 0 then r = math.max(0, r - step)
    elseif S.colorCh == 1 then g = math.max(0, g - step)
    else b = math.max(0, b - step) end
    S.setRGB(r, g, b)
    S.dirty = true
  elseif event == EVT_VIRTUAL_ENTER then
    S.colorCh = (S.colorCh + 1) % 3
  elseif event == EVT_VIRTUAL_EXIT then
    S.page = 0
  end
  return 0
end

return function(state)
  S = state
  return { draw = draw, handle = handle }
end
