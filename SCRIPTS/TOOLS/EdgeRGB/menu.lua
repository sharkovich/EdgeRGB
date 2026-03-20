-- EdgeRGB menu page module

local S

local SOLID_ITEMS = {"Color", ""}
local THROT_ITEMS = {"BG Color", "", "Bar Color", "Stick Color"}

local function draw()
  -- Tab bar
  if S.cursor == 0 then
    -- Tab selection mode: show cursor brackets
    if S.tab == 0 then
      lcd.drawText(0, 0, ">Solid<", INVERS)
      lcd.drawText(48, 0, " Throttle ", 0)
    else
      lcd.drawText(0, 0, " Solid ", 0)
      lcd.drawText(44, 0, ">Throttle<", INVERS)
    end
  else
    -- Normal mode: just show active tab
    if S.tab == 0 then
      lcd.drawText(0, 0, "[Solid]", INVERS)
      lcd.drawText(48, 0, " Throttle ", 0)
    else
      lcd.drawText(0, 0, " Solid ", 0)
      lcd.drawText(44, 0, "[Throttle]", INVERS)
    end
  end
  if S.dirty then
    lcd.drawText(120, 0, "*", 0)
  end

  -- Update dynamic labels
  local items
  if S.tab == 0 then
    SOLID_ITEMS[2] = "Bright: " .. S.solidBright
    items = SOLID_ITEMS
  else
    THROT_ITEMS[2] = "BG Bright: " .. S.bgBright
    items = THROT_ITEMS
  end

  for i = 1, #items do
    local y = 11 + (i - 1) * 10
    if S.cursor == i then
      lcd.drawText(0, y, ">" .. items[i], INVERS)
    else
      lcd.drawText(6, y, items[i], 0)
    end
  end

  -- Status bar
  local r, g, b
  if S.tab == 0 then
    r, g, b = S.solidR, S.solidG, S.solidB
  else
    r, g, b = S.bgR, S.bgG, S.bgB
  end
  lcd.drawText(0, 57, "R:" .. r .. " G:" .. g .. " B:" .. b, SMLSIZE)
end

local function getMenuCount()
  if S.tab == 0 then return #SOLID_ITEMS else return #THROT_ITEMS end
end

local function handle(event)
  local itemCount = getMenuCount()

  if event == EVT_VIRTUAL_NEXT or event == EVT_VIRTUAL_INC then
    if S.cursor == 0 then
      S.tab = 1 - S.tab
    else
      S.cursor = S.cursor + 1
      if S.cursor > itemCount then S.cursor = itemCount end
    end
  elseif event == EVT_VIRTUAL_PREV or event == EVT_VIRTUAL_DEC then
    if S.cursor == 0 then
      S.tab = 1 - S.tab
    else
      S.cursor = S.cursor - 1
      if S.cursor < 1 then S.cursor = 1 end
    end
  elseif event == EVT_VIRTUAL_ENTER then
    if S.cursor == 0 then
      S.cursor = 1
    elseif S.tab == 0 then
      if S.cursor == 1 then
        S.editTarget = 0
        S.colorCh = 0
        S.page = 1
      elseif S.cursor == 2 then
        S.solidBrIdx = (S.solidBrIdx % #S.BRIGHT_OPTS) + 1
        S.solidBright = S.BRIGHT_OPTS[S.solidBrIdx]
        S.dirty = true
      end
    else
      if S.cursor == 1 then
        S.editTarget = 1
        S.colorCh = 0
        S.page = 1
      elseif S.cursor == 2 then
        S.bgBrIdx = (S.bgBrIdx % #S.BRIGHT_OPTS) + 1
        S.bgBright = S.BRIGHT_OPTS[S.bgBrIdx]
        S.dirty = true
      elseif S.cursor == 3 then
        S.editTarget = 2
        S.colorCh = 0
        S.page = 1
      elseif S.cursor == 4 then
        S.editTarget = 3
        S.colorCh = 0
        S.page = 1
      end
    end
  elseif event == EVT_VIRTUAL_EXIT then
    if S.cursor > 0 then
      S.cursor = 0
    else
      return 1
    end
  end
  return 0
end

local function init(state)
  S = state
end

return function(state)
  init(state)
  return { draw = draw, handle = handle }
end
