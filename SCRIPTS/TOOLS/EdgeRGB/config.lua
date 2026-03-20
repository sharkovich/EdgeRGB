-- EdgeRGB config module
-- Manages color state and config file I/O

local CFG_PATH = "/SCRIPTS/DATA/rgb.txt"

local BRIGHT_OPTS = {"s1", "s2", "25", "50", "75", "100"}
local EDIT_TITLES = {"Solid Color", "BG Color", "Bar Color", "Stick Color"}
local FX_LIST = {"solid", "throttle", "police", "rainbow", "flow", "rgbloop", "runner", "off"}

local S = {
  -- Solid color
  solidR = 255, solidG = 255, solidB = 255,
  solidBright = "s1", solidBrIdx = 1,
  -- Throttle background
  bgR = 255, bgG = 255, bgB = 0,
  bgBright = "s1", bgBrIdx = 1,
  -- Throttle bar
  barR = 255, barG = 0, barB = 0,
  -- Throttle stick
  stickR = 178, stickG = 0, stickB = 255,
  -- Effect selection
  fxArm = "throttle", fxArmIdx = 2,
  fxIdle = "solid", fxIdleIdx = 1,
  armFlash = true,
  -- UI state
  page = 0,          -- 0=menu, 1=color editor
  tab = 0,           -- 0=Idle, 1=Armed
  cursor = 0,        -- 0=tab row, 1+=menu items
  colorCh = 0,       -- 0=R, 1=G, 2=B in editor
  editTarget = 0,    -- 0=solid, 1=bg, 2=bar, 3=stick
  dirty = false,
  msgText = nil,
  msgTime = 0,
  -- Constants
  BRIGHT_OPTS = BRIGHT_OPTS,
  EDIT_TITLES = EDIT_TITLES,
  FX_LIST = FX_LIST,
}

local function findBrIdx(br)
  for i = 1, #BRIGHT_OPTS do
    if BRIGHT_OPTS[i] == br then return i end
  end
  return 1
end

local function findFxIdx(name)
  for i = 1, #FX_LIST do
    if FX_LIST[i] == name then return i end
  end
  return 1
end

function S.load()
  local file = io.open(CFG_PATH, "r")
  if not file then return end
  local content = io.read(file, 400)
  io.close(file)
  if not content then return end

  local r, g, b, br = string.match(content, "R=(%d+),G=(%d+),B=(%d+),BRIGHT=(%w+)")
  if r then
    S.solidR, S.solidG, S.solidB = tonumber(r), tonumber(g), tonumber(b)
    S.solidBright = br
    S.solidBrIdx = findBrIdx(br)
  end

  local tr, tg, tb, tbr = string.match(content, "THR_BG=(%d+),(%d+),(%d+),BRIGHT=(%w+)")
  if tr then
    S.bgR, S.bgG, S.bgB = tonumber(tr), tonumber(tg), tonumber(tb)
    S.bgBright = tbr
    S.bgBrIdx = findBrIdx(tbr)
  else
    S.bgR, S.bgG, S.bgB = S.solidR, S.solidG, S.solidB
    S.bgBright = S.solidBright
    S.bgBrIdx = S.solidBrIdx
  end

  local br2, bg2, bb2 = string.match(content, "THR_BAR=(%d+),(%d+),(%d+)")
  if br2 then
    S.barR, S.barG, S.barB = tonumber(br2), tonumber(bg2), tonumber(bb2)
  end

  local sr, sg, sb = string.match(content, "THR_STICK=(%d+),(%d+),(%d+)")
  if sr then
    S.stickR, S.stickG, S.stickB = tonumber(sr), tonumber(sg), tonumber(sb)
  end

  -- Effect selection
  local fa = string.match(content, "FX_ARM=(%w+)")
  if fa then S.fxArm = fa; S.fxArmIdx = findFxIdx(fa) end
  local fi = string.match(content, "FX_IDLE=(%w+)")
  if fi then S.fxIdle = fi; S.fxIdleIdx = findFxIdx(fi) end

  -- Arm flash
  local af = string.match(content, "ARM_FLASH=(%d)")
  if af then S.armFlash = (af == "1") else S.armFlash = true end

  S.dirty = false
end

function S.save()
  local file = io.open(CFG_PATH, "w")
  if not file then
    S.msgText = "Error!"
    S.msgTime = getTime()
    return
  end
  local out = "R=" .. S.solidR .. ",G=" .. S.solidG .. ",B=" .. S.solidB .. ",BRIGHT=" .. S.solidBright .. "\n"
  out = out .. "THR_BG=" .. S.bgR .. "," .. S.bgG .. "," .. S.bgB .. ",BRIGHT=" .. S.bgBright .. "\n"
  out = out .. "THR_BAR=" .. S.barR .. "," .. S.barG .. "," .. S.barB .. "\n"
  out = out .. "THR_STICK=" .. S.stickR .. "," .. S.stickG .. "," .. S.stickB .. "\n"
  out = out .. "FX_ARM=" .. S.fxArm .. "\n"
  out = out .. "FX_IDLE=" .. S.fxIdle .. "\n"
  out = out .. "ARM_FLASH=" .. (S.armFlash and "1" or "0")
  io.write(file, out)
  io.close(file)
  S.dirty = false
  S.msgText = "Saved!"
  S.msgTime = getTime()
end

function S.getR()
  if S.editTarget == 0 then return S.solidR
  elseif S.editTarget == 1 then return S.bgR
  elseif S.editTarget == 2 then return S.barR
  else return S.stickR end
end

function S.getG()
  if S.editTarget == 0 then return S.solidG
  elseif S.editTarget == 1 then return S.bgG
  elseif S.editTarget == 2 then return S.barG
  else return S.stickG end
end

function S.getB()
  if S.editTarget == 0 then return S.solidB
  elseif S.editTarget == 1 then return S.bgB
  elseif S.editTarget == 2 then return S.barB
  else return S.stickB end
end

function S.setRGB(r, g, b)
  if S.editTarget == 0 then S.solidR, S.solidG, S.solidB = r, g, b
  elseif S.editTarget == 1 then S.bgR, S.bgG, S.bgB = r, g, b
  elseif S.editTarget == 2 then S.barR, S.barG, S.barB = r, g, b
  else S.stickR, S.stickG, S.stickB = r, g, b end
end

function S.getBrightScale(br)
  if string.match(br, "^%d+$") then
    return tonumber(br) / 100
  else
    local raw = getValue(br)
    if raw then
      local s = math.floor((raw + 1024) / 2048 * 100)
      s = math.min(100, math.max(0, s))
      s = math.floor(s / 5 + 0.5) * 5
      return s / 100
    end
  end
  return 1
end

return S
