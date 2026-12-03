local KEYS  = { "sun", "mon", "tue", "wed", "thu", "fri", "sat" }
local NAMES = { sun = "Minggu", mon = "Senin", tue = "Selasa", wed = "Rabu",
                thu = "Kamis", fri = "Jumat", sat = "Sabtu" }
local ORDER = { "mon", "tue", "wed", "thu", "fri", "sat", "sun" }

local lastMinute = -1

local function toMin(hhmm)
  local h, m = string.match(hhmm or "", "(%d+):(%d+)")
  if not h then return nil end
  return tonumber(h) * 60 + tonumber(m)
end

local function loadSchedule()
  local dir = noctalia.pluginDir()
  if not dir then
    noctalia.log("pluginDir() nil")
    return {}
  end

  local raw, rerr = noctalia.readFile(dir .. "/schedule.json")
  if not raw then
    noctalia.log("schedule.json tidak bisa dibaca: " .. tostring(rerr))
    return {}
  end

  local data, err = noctalia.json.decode(raw)
  if type(data) ~= "table" then
    noctalia.log("schedule.json tidak valid: " .. tostring(err))
    return {}
  end
  return data
end

local function classCard(id, c, state, isNext)
  local active = state == "active"
  local textColor = active and "on_primary" or "on_surface"
  local dim = state == "done" and 0.5 or 1

  local badge = nil
  if active then badge = "Berlangsung"
  elseif state == "done" then badge = "Selesai"
  elseif isNext then badge = "Berikutnya" end

  local title = c.name or "-"
  if c.abbr and c.abbr ~= "" then
    title = title .. " (" .. c.abbr .. ")"
  end

  local header = {
    ui.label({
      text = title,
      fontWeight = "bold", fontSize = 14,
      color = textColor, opacity = dim, flexGrow = 1, maxLines = 2,
    }),
  }
  if badge then
    table.insert(header, ui.label({
      text = badge, fontSize = 11, fontWeight = "bold",
      color = active and "on_primary" or "primary", opacity = dim,
    }))
  end

  return ui.column({
    key = id,
    gap = 3, padding = 10, radius = 0,
    fill = active and "primary" or "surface_variant",
      border = active and "primary" or "outline",
  borderWidth = 1,
  }, {
    ui.row({ align = "center", gap = 6 }, header),
    ui.label({ text = (c.start or "?") .. " – " .. (c["end"] or "?"),
               fontSize = 12, color = textColor, opacity = dim }),
    ui.label({ text = (c.room or "-") .. "  •  " .. (c.class or ""),
               fontSize = 12, color = textColor, opacity = dim }),
    ui.label({ text = c.lecturer or "-", fontSize = 11,
               color = textColor, opacity = dim, maxLines = 2 }),
  })
end

local function render()
  local now = os.date("*t")
  local nowMin = now.hour * 60 + now.min
  lastMinute = nowMin

  local todayKey = KEYS[now.wday]
  local schedule = loadSchedule()

  local cards = {}
  local total = 0

  for _, day in ipairs(ORDER) do
    local list = schedule[day] or {}
    local isToday = day == todayKey
    total = total + #list

    table.insert(cards, ui.row({ key = "h" .. day, align = "center", gap = 6 }, {
      ui.label({
        text = NAMES[day],
        fontSize = 15, fontWeight = "bold",
        color = isToday and "primary" or "on_surface",
        flexGrow = 1,
      }),
      ui.label({
        text = isToday and "Hari ini" or (#list .. " matkul"),
        fontSize = 11,
        color = isToday and "primary" or "on_surface",
        opacity = isToday and 1 or 0.6,
      }),
    }))

    if #list == 0 then
      table.insert(cards, ui.label({
        key = "e" .. day, text = "Tidak ada kuliah", fontSize = 12, opacity = 0.5,
      }))
    else
      local nextMarked = false
      for i, c in ipairs(list) do
        local state, isNext = "upcoming", false
        if isToday then
          local s, e = toMin(c.start), toMin(c["end"])
          if s and e then
            if nowMin >= e then state = "done"
            elseif nowMin >= s then state = "active"
            elseif not nextMarked then isNext = true; nextMarked = true end
          end
        end
        table.insert(cards, classCard(day .. i, c, state, isNext))
      end
    end

    table.insert(cards, ui.separator({ key = "s" .. day }))
  end

  panel.render(ui.column({ gap = 10, padding = 14, flexGrow = 1 }, {
    ui.row({ align = "center", justify = "space_between" }, {
      ui.label({ text = "Jadwal Kuliah", fontSize = 18,
                 fontWeight = "bold", color = "primary", flexGrow = 1 }),
      ui.button({ glyph = "close", variant = "ghost", onClick = "onCloseClicked" }),
    }),
    ui.label({ text = total .. " mata kuliah per minggu", fontSize = 12, opacity = 0.7 }),
    ui.separator({}),
    ui.scroll({ gap = 8, flexGrow = 1, height = 480 }, cards),
  }))
end

function onOpen(context)
  render()
end

function update()
  local now = os.date("*t")
  if now.hour * 60 + now.min ~= lastMinute then
    render()
  end
end

function onCloseClicked()
  panel.close()
end