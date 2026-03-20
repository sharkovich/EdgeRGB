-- EdgeRGB menu page module

local S

-- Dynamic menu items per effect
local FX_ITEMS = {
  solid    = {"Color", "Bright"},
  throttle = {"BG Color", "BG Bright", "Bar Color", "Stick Color"},
  police   = {},
  rainbow  = {},
  flow     = {},
  rgbloop  = {},
  runner   = {},
  off      = {},
}

local function getItems()
  local items = {}
  local fxName, fxIdx
  if S.tab == 0 then
    fxName = S.fxIdle
    items[1] = "FX: " .. fxName
  else
    fxName = S.fxArm
    items[1] = "FX: " .. fxName
  end

  -- Add effect-specific items
  local fxItems = FX_ITEMS[fxName] or {}
  for i = 1, #fxItems do
    local label = fxItems[i]
    -- Dynamic labels for brightness
    if label == "Bright" then
      label = "Bright: " .. S.solidBright
    elseif label == "BG Bright" then
      label = "BG Bright: " .. S.bgBright
    end
    items[#items + 1] = label
  end

  -- Arm Flash toggle (armed tab only)
  if S.tab == 1 then
    items[#items + 1] = "Arm Flash: " .. (S.armFlash and "ON" or "OFF")
  end

  return items, fxItems
end

local function draw()
  -- Tab bar
  if S.cursor == 0 then
    if S.tab == 0 then
      lcd.drawText(0, 0, ">Idle<", INVERS)
      lcd.drawText(42, 0, " Armed ", 0)
    else
      lcd.drawText(0, 0, " Idle ", 0)
      lcd.drawText(38, 0, ">Armed<", INVERS)
    end
  else
    if S.tab == 0 then
      lcd.drawText(0, 0, "[Idle]", INVERS)
      lcd.drawText(42, 0, " Armed ", 0)
    else
      lcd.drawText(0, 0, " Idle ", 0)
      lcd.drawText(38, 0, "[Armed]", INVERS)
    end
  end
  if S.dirty then
    lcd.drawText(120, 0, "*", 0)
  end

  local items = getItems()
  local spacing = #items > 5 and 8 or 10
  local startY = #items > 5 and 9 or 11
  for i = 1, #items do
    local y = startY + (i - 1) * spacing
    if S.cursor == i then
      lcd.drawText(0, y, ">" .. items[i], SMLSIZE + INVERS)
    else
      lcd.drawText(5, y, items[i], SMLSIZE)
    end
  end

  lcd.drawText(0, 57, "Hold ENT for menu", SMLSIZE)
end

local function handle(event)
  local items, fxItems = getItems()
  local itemCount = #items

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
    elseif S.cursor == 1 then
      -- Effect selector: cycle through FX_LIST
      if S.tab == 0 then
        S.fxIdleIdx = (S.fxIdleIdx % #S.FX_LIST) + 1
        S.fxIdle = S.FX_LIST[S.fxIdleIdx]
      else
        S.fxArmIdx = (S.fxArmIdx % #S.FX_LIST) + 1
        S.fxArm = S.FX_LIST[S.fxArmIdx]
      end
      S.dirty = true
      -- Reset cursor to 1 since menu items may change
    else
      -- Handle effect-specific items (cursor >= 2)
      local fxItemIdx = S.cursor - 1  -- index into fxItems
      if fxItemIdx >= 1 and fxItemIdx <= #fxItems then
        local label = fxItems[fxItemIdx]
        if label == "Color" then
          S.editTarget = 0
          S.colorCh = 0
          S.page = 1
        elseif label == "Bright" then
          S.solidBrIdx = (S.solidBrIdx % #S.BRIGHT_OPTS) + 1
          S.solidBright = S.BRIGHT_OPTS[S.solidBrIdx]
          S.dirty = true
        elseif label == "BG Color" then
          S.editTarget = 1
          S.colorCh = 0
          S.page = 1
        elseif label == "BG Bright" then
          S.bgBrIdx = (S.bgBrIdx % #S.BRIGHT_OPTS) + 1
          S.bgBright = S.BRIGHT_OPTS[S.bgBrIdx]
          S.dirty = true
        elseif label == "Bar Color" then
          S.editTarget = 2
          S.colorCh = 0
          S.page = 1
        elseif label == "Stick Color" then
          S.editTarget = 3
          S.colorCh = 0
          S.page = 1
        end
      else
        -- Must be the Arm Flash toggle (last item on armed tab)
        if S.tab == 1 then
          S.armFlash = not S.armFlash
          S.dirty = true
        end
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

return function(state)
  S = state
  return { draw = draw, handle = handle }
end
