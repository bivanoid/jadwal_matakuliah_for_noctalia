local KEYS = { "sun", "mon", "tue", "wed", "thu", "fri", "sat" }

local STOP = { dan = true, di = true, ke = true, yang = true }

local function toMin(hhmm)
  local h, m = string.match(hhmm or "", "(%d+):(%d+)")
  if not h then return nil end
  return tonumber(h) * 60 + tonumber(m)
end

local function abbrOf(c)
  if c.abbr and c.abbr ~= "" then return c.abbr end
  local out = ""
  for w in string.gmatch(c.name or "", "%S+") do
    if not STOP[string.lower(w)] then
      out = out .. string.upper(string.sub(w, 1, 1))
    end
  end
  return out ~= "" and out or "-"
end

local function loadSchedule()
  local dir = noctalia.pluginDir()
  if not dir then return {} end
  local raw = noctalia.readFile(dir .. "/schedule.json")
  if not raw then
    noctalia.log("jadwal: schedule.json tidak bisa dibaca")
    return {}
  end
  local data, err = noctalia.json.decode(raw)
  if type(data) ~= "table" then
    noctalia.log("jadwal: schedule.json tidak valid: " .. tostring(err))
    return {}
  end
  return data
end

function update()
  noctalia.setUpdateInterval(30000)

  local now = os.date("*t")
  local nowMin = now.hour * 60 + now.min
  local list = loadSchedule()[KEYS[now.wday]] or {}

  local text
  local tip = {}

  if #list == 0 then
    text = "Tidak ada kuliah"
    tip[1] = "Hari ini libur 🎉"
  else
    local current, nextClass
    for _, c in ipairs(list) do
      local s, e = toMin(c.start), toMin(c["end"])
      if s and e then
        if nowMin >= s and nowMin < e then
          current = c
        elseif nowMin < s and not nextClass then
          nextClass = c
        end
      end
      table.insert(tip, (c.start or "?") .. "–" .. (c["end"] or "?") .. "  "
        .. (c.name or "-") .. " (" .. (c.room or "-") .. ")")
    end

    if current then
      text = "Sekarang: " .. abbrOf(current)
    elseif nextClass then
      text = nextClass.start .. " " .. abbrOf(nextClass)
    else
      text = "Kuliah selesai"
    end
  end

  barWidget.setGlyph("calendar")
  barWidget.setText(text)
  barWidget.setTooltip(table.concat(tip, "\n"))
end

function onClick()
  noctalia.togglePanel("namamu/jadwal-kuliah:panel")
end