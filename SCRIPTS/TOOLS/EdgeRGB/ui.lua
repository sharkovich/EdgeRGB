-- EdgeRGB main UI module
-- Coordinates pages, popup menu, and LED preview

local S = assert(loadScript("EdgeRGB/config.lua"))()
local menu = assert(loadScript("EdgeRGB/menu.lua"))()(S)
local editor = assert(loadScript("EdgeRGB/editor.lua"))()(S)
local preview = assert(loadScript("EdgeRGB/preview.lua"))()(S)

-- Popup state
local popupMenu = nil
local popupActive = 1
local killEnterBreak = 0

local function createPopupMenu()
  popupActive = 1
  killEnterBreak = 1
  popupMenu = {
    { t = "Save" },
    { t = "Reset" },
    { t = "Exit" },
  }
end

local function drawPopupMenu()
  local x = 30
  local y = 10
  local w = 68
  local h_line = 10
  local h_offset = 12
  local h = #popupMenu * h_line + h_offset + 4

  lcd.drawFilledRectangle(x, y, w, h, ERASE)
  lcd.drawRectangle(x, y, w, h, SOLID)
  lcd.drawText(x + 4, y + 2, "Menu:", SMLSIZE)

  for i = 1, #popupMenu do
    local flags = (popupActive == i) and INVERS or 0
    lcd.drawText(x + 8, y + h_offset + (i - 1) * h_line, popupMenu[i].t, flags)
  end
end

local function handlePopupEvent(event)
  if event == EVT_VIRTUAL_EXIT then
    popupMenu = nil
  elseif event == EVT_VIRTUAL_PREV or event == EVT_VIRTUAL_DEC then
    popupActive = popupActive - 1
    if popupActive < 1 then popupActive = #popupMenu end
  elseif event == EVT_VIRTUAL_NEXT or event == EVT_VIRTUAL_INC then
    popupActive = popupActive + 1
    if popupActive > #popupMenu then popupActive = 1 end
  elseif event == EVT_VIRTUAL_ENTER then
    if killEnterBreak == 1 then
      killEnterBreak = 0
    else
      local sel = popupActive
      popupMenu = nil
      if sel == 1 then
        S.save()
      elseif sel == 2 then
        S.load()
        S.msgText = "Reset!"
        S.msgTime = getTime()
      elseif sel == 3 then
        return 1  -- exit tool
      end
    end
  end
  return 0
end

-- Main functions

local function init()
  S.load()
end

local function run(event)
  lcd.clear()
  local result = 0

  -- Popup takes priority
  if popupMenu then
    -- Draw the page underneath first
    if S.page == 0 then
      menu.draw()
    elseif S.page == 1 then
      editor.draw()
    end
    result = handlePopupEvent(event)
    if popupMenu then
      drawPopupMenu()
    end
  elseif event == EVT_VIRTUAL_ENTER_LONG then
    createPopupMenu()
    if S.page == 0 then
      menu.draw()
    elseif S.page == 1 then
      editor.draw()
    end
    drawPopupMenu()
  else
    -- Normal page handling
    if S.page == 0 then
      result = menu.handle(event)
      menu.draw()
    elseif S.page == 1 then
      result = editor.handle(event)
      editor.draw()
    end
  end

  -- Flash message overlay
  if S.msgText then
    if (getTime() - S.msgTime) < 100 then
      lcd.drawText(30, 25, S.msgText, DBLSIZE + INVERS)
    else
      S.msgText = nil
    end
  end

  preview.update()

  return result
end

return { init = init, run = run }
