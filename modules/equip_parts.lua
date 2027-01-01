local EQUIP_PRESETS = {
  {name = "★ ALL PARTS", exclude = {}},
  {
    name = "★ GOOD PARTS",
    exclude = {
      heavyweight = true,
      aircontrol = true,
      startboost = true,
      thrusters = true,
      spoiler = true,
      afterburner = true,
      rollcage = true
    }
  },
  {name = "★ KANGAROO", only = {"wings", "jumpshock", "landingboost"}},
  {name = "★ KANGA + ECHO", only = {"wings", "jumpshock", "landingboost", "echo"}},
  {name = "★ KANGA + AMPLIFIER", only = {"wings", "jumpshock", "landingboost", "amplifier"}},
  {
    name = "★ KANGA + DOUBLE MYTHIC",
    only = {"wings", "jumpshock", "landingboost", "amplifier", "echo"}
  }
}

local ECHO_INCOMPATIBLE = {
  magnet = true,
  heavyweight = true,
  rollcage = true,
  aircontrol = true,
  wintertires = true,
  jumpshock = true,
  spoiler = true,
  amplifier = true
}

local EQUIP_RESERVED = {}

local function adz_readQ(addr)
  if type(readQ) == "function" then return readQ(addr) end
  if not addr or addr == 0 then return nil end
  local ok, v = pcall(gg.getValues, {{address = addr, flags = gg.TYPE_QWORD}})
  return (ok and v and v[1]) and v[1].value or nil
end

local function adz_readD(addr)
  if type(readD) == "function" then return readD(addr) end
  if not addr or addr == 0 then return nil end
  local ok, v = pcall(gg.getValues, {{address = addr, flags = gg.TYPE_DWORD}})
  return (ok and v and v[1]) and v[1].value or nil
end

local function adz_getVehicleStatus()
  if type(getVehicleStatus) == "function" then
    return getVehicleStatus()
  end
  if not BaseGameStatus or BaseGameStatus == 0 then
    return nil
  end
  local listPtr = adz_readQ(BaseGameStatus + 0xB8)
  local count = adz_readD(BaseGameStatus + 0xC0) or 0
  if not listPtr or listPtr == 0 or count <= 0 or count > 200 then
    return nil
  end
  local reads = {}
  for i = 0, count - 1 do
    reads[#reads + 1] = {address = listPtr + i * 8, flags = gg.TYPE_QWORD}
  end
  local ptrs = gg.getValues(reads)
  local out = {}
  for i, p in ipairs(ptrs) do
    if p.value and p.value ~= 0 then
      local namePtr = adz_readQ(p.value + 0x18)
      local rawName = (namePtr and namePtr ~= 0) and readStringAt(namePtr + 1, 64) or ("Vehicle #" .. i)
      local cleanId = tostring(rawName):lower():gsub("[%s%-]+", "_")
      out[#out + 1] = {
        id = cleanId,
        name = rawName ~= "" and rawName or ("Vehicle #" .. i),
        vehicleAddress = p.value
      }
    end
  end
  return out
end

local function normKey(s)
  return tostring(s or ""):lower():gsub("[%s_%-]", "")
end

local function isEchoPart(part)
  return normKey(part.name) == "echo" or tostring(part.id or ""):match("_echo$") ~= nil
end

local function findVehicleData(id)
  if type(vehicles) ~= "table" then
    return nil
  end
  for _, v in ipairs(vehicles) do
    if type(v) == "table" and v.id == id then
      return v
    end
  end
  return nil
end

local function getPartName(vehId, partId)
  local v = findVehicleData(vehId)
  if not v or not v.parts then
    return nil
  end
  for _, list in pairs(v.parts) do
    for _, p in ipairs(list) do
      if p.id == partId then
        return p.name
      end
    end
  end
  return nil
end

local function isBadRange(r)
  local t = r.type or ""
  if t ~= "" and t ~= "rw-p" then
    return true
  end
  local tag = (r.name or "") .. "|" .. (r.internalName or "")
  if tag:match("%.bss") or tag:match(":bss") or tag:match("%.data") or tag:match(":data")
      or tag:match("%[stack%]") or tag:match("stack_and_tls") or tag:match("signal stack")
      or tag:match("%[heap%]") then
    return true
  end
  return false
end

local function isZeroSlice(addr, len)
  local words = len // 8
  if words <= 0 then
    return true
  end
  local probes = {}
  for i = 0, words - 1, 32 do
    probes[#probes + 1] = {address = addr + i * 8, flags = gg.TYPE_QWORD}
  end
  local ok, res = pcall(gg.getValues, probes)
  if not (ok and res) then
    return false
  end
  for _, item in ipairs(res) do
    if item.value ~= 0 then
      return false
    end
  end
  local pos = 0
  while pos < words do
    local batch = {}
    for j = pos, math.min(pos + 2047, words - 1) do
      batch[#batch + 1] = {address = addr + j * 8, flags = gg.TYPE_QWORD}
    end
    local ok2, res2 = pcall(gg.getValues, batch)
    if not (ok2 and res2) then
      return false
    end
    for _, item in ipairs(res2) do
      if item.value ~= 0 then
        return false
      end
    end
    pos = pos + 2048
  end
  return true
end

local function allocZeroRegion(bytes)
  if not bytes or bytes <= 0 then
    return nil
  end
  local aligned = math.ceil(bytes / 8) * 8
  local sizes = {aligned}
  local half = aligned
  while half > 256 do
    half = math.floor(half / 2)
    sizes[#sizes + 1] = half
  end
  local ranges = gg.getRangesList()
  for _, sz in ipairs(sizes) do
    local size = math.ceil(sz / 8) * 8
    for _, r in ipairs(ranges) do
      if r.state == "O" and not isBadRange(r) then
        local lo = r.start + 8192
        local hi = r["end"] - 8192
        if size + 2048 <= hi - lo then
          local mid = lo + math.floor((hi - lo - size) / 2)
          local base0 = mid - (mid % 4096)
          for k = 0, 15 do
            local dirs = (k == 0) and {1} or {1, -1}
            for _, d in ipairs(dirs) do
              local cand = base0 + d * k * 4096
              if lo + 1024 <= cand and cand + size + 1024 <= hi then
                local conflict = false
                for addr, info in pairs(EQUIP_RESERVED) do
                  if cand < addr + info.size + 1024 and addr < cand + size + 1024 then
                    conflict = true
                    break
                  end
                end
                if not conflict and isZeroSlice(cand - 1024, size + 2048) then
                  EQUIP_RESERVED[cand] = {size = size}
                  return cand, size
                end
              end
            end
          end
        end
      end
    end
  end
  return nil
end

local function readStdString(addr)
  local head = adz_readQ(addr)
  if not head or head == 0 then
    return nil
  end
  if (head % 2) ~= 1 then
    local len = (head & 255) // 2
    if len == 0 or len > 32 then
      return nil
    end
    local q = {}
    for i = 0, len - 1 do
      q[#q + 1] = {address = addr + 1 + i, flags = gg.TYPE_BYTE}
    end
    local out = {}
    for _, it in ipairs(gg.getValues(q)) do
      if it.value == 0 then
        break
      end
      out[#out + 1] = string.char(it.value & 255)
    end
    return table.concat(out)
  end
  local len = adz_readQ(addr + 8)
  local ptr = adz_readQ(addr + 16)
  if not ptr or ptr == 0 or not len or len == 0 or len > 128 then
    return nil
  end
  local q = {}
  for i = 0, len - 1 do
    q[#q + 1] = {address = ptr + i, flags = gg.TYPE_BYTE}
  end
  local out = {}
  for _, it in ipairs(gg.getValues(q)) do
    if it.value == 0 then
      break
    end
    out[#out + 1] = string.char(it.value & 255)
  end
  return table.concat(out)
end

local function readEquippedParts(vehAddr)
  local arr = adz_readQ(vehAddr + 112)
  local cnt = adz_readD(vehAddr + 120)
  if not arr or arr == 0 or not cnt or cnt <= 0 or cnt > 500 then
    return {}
  end
  local q = {}
  for i = 0, cnt - 1 do
    q[#q + 1] = {address = arr + i * 8, flags = gg.TYPE_QWORD}
  end
  local vals = gg.getValues(q)
  if not vals then
    return nil, "array read failed"
  end
  local out = {}
  for _, it in ipairs(vals) do
    if it.value ~= 0 then
      out[#out + 1] = readStdString(it.value) or "?"
    else
      out[#out + 1] = "?"
    end
  end
  return out
end

local function writeEquippedParts(vehAddr, partIds)
  local n = #partIds
  if n == 0 then
    return false, "empty array"
  end
  local base = allocZeroRegion(n * 8 + n * 24 + n * 65 + 256)
  if not base then
    return false, "no zero region found"
  end
  local writes = {}
  local ptrs = {}
  local structBase = base + n * 8
  local strCursor = structBase + n * 24

  for i, id in ipairs(partIds) do
    local entry = structBase + (i - 1) * 24
    local sAddr = strCursor
    strCursor = strCursor + 65
    for j = 1, #id do
      writes[#writes + 1] = {address = sAddr + j - 1, flags = gg.TYPE_BYTE, value = string.byte(id, j)}
    end
    writes[#writes + 1] = {address = sAddr + #id, flags = gg.TYPE_BYTE, value = 0}
    writes[#writes + 1] = {address = entry + 0, flags = gg.TYPE_QWORD, value = 65}
    writes[#writes + 1] = {address = entry + 8, flags = gg.TYPE_QWORD, value = #id}
    writes[#writes + 1] = {address = entry + 16, flags = gg.TYPE_QWORD, value = sAddr}
    ptrs[i] = entry
  end

  for i = 1, n do
    writes[#writes + 1] = {address = base + (i - 1) * 8, flags = gg.TYPE_QWORD, value = ptrs[i]}
  end

  gg.setValues(writes)
  gg.setValues({
    {address = vehAddr + 112, flags = gg.TYPE_QWORD, value = base},
    {address = vehAddr + 120, flags = gg.TYPE_DWORD, value = n},
    {address = vehAddr + 124, flags = gg.TYPE_DWORD, value = n}
  })
  return true
end

function equipTuningPartsMenu()
  if not checkGameStatus() then
    return MainMenu()
  end
  local status = adz_getVehicleStatus()
  if not status or #status == 0 then
    gg.alert("No vehicles found.\nTry entering Garage or restarting the game.")
    return MainMenu()
  end

  local vehLabels = {}
  for i, v in ipairs(status) do
    vehLabels[i] = v.name
  end
  local vIdx = gg.choice(vehLabels, 0, "Select Vehicle (Equip Parts)")
  if not vIdx then
    return MainMenu()
  end

  local veh = status[vIdx]
  local vehData = findVehicleData(veh.id)
  if not vehData or not vehData.parts then
    gg.alert("Vehicle parts not found in data (" .. veh.name .. ").\nCần bảng `vehicles` có danh sách parts.")
    return MainMenu()
  end

  local current = readEquippedParts(veh.vehicleAddress)
  local curText = (current and #current > 0) and ("Currently: " .. #current) or "Currently: (none)"

  local catalog = {}
  for _, rarity in ipairs({"common", "rare", "epic", "legendary", "mythic"}) do
    for _, p in ipairs(vehData.parts[rarity] or {}) do
      catalog[#catalog + 1] = {id = p.id, name = p.name, rarity = rarity}
    end
  end

  local selectedMap = {}
  local amounts = {}
  local amountTexts = {}

  while true do
    local chosenList = {}
    while true do
      local opts = {}
      local defs = {}
      for _, pr in ipairs(EQUIP_PRESETS) do
        opts[#opts + 1] = pr.name
        defs[#defs + 1] = false
      end
      local offset = #EQUIP_PRESETS
      for _, p in ipairs(catalog) do
        opts[#opts + 1] = p.name
        defs[#defs + 1] = selectedMap[p.id] or false
      end

      local count = 0
      for _ in pairs(selectedMap) do
        count = count + 1
      end

      local choices = gg.multiChoice(
        opts,
        defs,
        "Equip Parts - " .. veh.name .. "\n\n" .. curText .. "\nSelected: " .. count
      )
      if choices == nil then
        return MainMenu()
      end

      for i, p in ipairs(catalog) do
        selectedMap[p.id] = choices[offset + i] and true or nil
      end

      local pickedPreset
      for i, pr in ipairs(EQUIP_PRESETS) do
        if choices[i] then
          pickedPreset = pr
          break
        end
      end

      if pickedPreset then
        for _, p in ipairs(catalog) do
          local key = normKey(p.name)
          local match = false
          if pickedPreset.only then
            for _, allow in ipairs(pickedPreset.only) do
              if key == allow then
                match = true
                break
              end
            end
          else
            match = not (pickedPreset.exclude and pickedPreset.exclude[key])
          end
          if match then
            selectedMap[p.id] = true
          end
        end
        local totalSel = 0
        for _ in pairs(selectedMap) do
          totalSel = totalSel + 1
        end
        gg.toast("Preset: " .. pickedPreset.name .. " = " .. totalSel .. " selected", true)
      end

      chosenList = {}
      for _, p in ipairs(catalog) do
        if selectedMap[p.id] then
          chosenList[#chosenList + 1] = p
        end
      end
      if #chosenList > 0 then
        break
      end
      gg.alert("No parts selected!\nTap Cancel/Back to exit.")
    end

    local equippedQueue
    local confirmed = false
    while #chosenList > 0 do
      local fields, defaults, types = {}, {}, {}
      for i, p in ipairs(chosenList) do
        fields[i] = p.name .. " ×? (1-500, blank = remove):"
        defaults[i] = amountTexts[p.id] or "1"
        types[i] = "number"
      end

      local input = gg.prompt(fields, defaults, types)
      if input == nil then
        break
      end

      local toRemove = {}
      local parsed = {}
      local total = 0
      local invalid = false

      for i, p in ipairs(chosenList) do
        local raw = tostring(input[i] or ""):match("^%s*(.-)%s*$")
        if raw == "" then
          toRemove[#toRemove + 1] = p
        else
          local num = tonumber(raw)
          if num and num >= 1 and num <= 500 and num % 1 == 0 then
            amountTexts[p.id] = raw
            parsed[p.id] = math.floor(num)
            total = total + parsed[p.id]
          else
            invalid = true
          end
        end
      end

      if invalid then
        gg.toast("Invalid input! Whole numbers 1-500 only.")
      elseif total > 500 then
        gg.alert("Total " .. total .. " exceeds 500!\nReduce some amounts.")
      else
        if #toRemove > 0 then
          local remSet = {}
          for _, r in ipairs(toRemove) do
            remSet[r.id] = true
            selectedMap[r.id] = nil
            amountTexts[r.id] = nil
          end
          local kept = {}
          for _, p in ipairs(chosenList) do
            if not remSet[p.id] then
              kept[#kept + 1] = p
            end
          end
          chosenList = kept
        else
          for _, p in ipairs(chosenList) do
            amounts[p.id] = parsed[p.id]
          end

          equippedQueue = {}
          local hasEcho = false
          for _, p in ipairs(chosenList) do
            if isEchoPart(p) then
              hasEcho = true
            end
            for _ = 1, amounts[p.id] do
              equippedQueue[#equippedQueue + 1] = p.id
            end
          end

          if hasEcho then
            local compat = {}
            for _, p in ipairs(chosenList) do
              if not isEchoPart(p) and not ECHO_INCOMPATIBLE[normKey(p.name)] then
                compat[#compat + 1] = p
              end
            end
            if #compat == 0 then
              gg.toast("ALL chosen parts are echo-incompatible", true)
            else
              local slot1
              if #compat == 1 then
                slot1 = compat[1]
              else
                local cNames = {}
                for i, p in ipairs(compat) do
                  cNames[i] = p.name
                end
                local cIdx = gg.choice(cNames, nil, "Echo selected!\nChoose the part for SLOT 1")
                if not cIdx then
                  equippedQueue = nil
                else
                  slot1 = compat[cIdx]
                end
              end
              if slot1 and equippedQueue then
                for i, id in ipairs(equippedQueue) do
                  if id == slot1.id then
                    table.remove(equippedQueue, i)
                    break
                  end
                end
                table.insert(equippedQueue, 1, slot1.id)
                gg.toast("Slot 1: " .. slot1.name .. " (echo compatible)", true)
              end
            end
          end

          if equippedQueue then
            local msg = "Car: " .. veh.name .. "\n\nTotal parts: " .. #equippedQueue
              .. " (Slot 1: " .. (getPartName(veh.id, equippedQueue[1]) or equippedQueue[1]) .. ")\n\n"
            for _, p in ipairs(chosenList) do
              msg = msg .. p.name .. " × " .. amounts[p.id] .. "\n"
            end
            if gg.alert(msg, "EQUIP NOW", "BACK") == 1 then
              confirmed = true
              break
            end
          end
        end
      end
    end

    if confirmed and equippedQueue then
      local ok, err = writeEquippedParts(veh.vehicleAddress, equippedQueue)
      if ok then
        local verify = readEquippedParts(veh.vehicleAddress)
        if verify then
          gg.toast("Equipped " .. #verify .. " part(s) on " .. veh.name .. "!", false)
        else
          gg.alert("Write ok, but verify read failed.")
        end
        return MainMenu()
      end
      gg.alert("Write failed: " .. tostring(err))
    end
  end
end

