local Vehiclespeedchangeoffset = nil
local Vehiclegearshiftvalue = nil
local function VehicleSpeedSet(value)
    yj.CsetValuesoffset(Vehiclespeedchangeoffset + 0x8, 16, value)
    gg.toast("✅ Đã đặt tốc độ: " .. value)
end
local function VehicleSpeedCustom()
    local inp = gg.prompt({"Nhập tốc độ [-1.3 đến -0.6]:"}, {tostring(Vehiclegearshiftvalue)}, {"number"})
    if not inp then return false end
    local v = tonumber(inp[1])
    if not v or v < -1.3 or v > -0.6 then
        gg.alert("❌ Tốc độ phải nằm trong khoảng -1.3 đến -0.6")
        return false
    end
    VehicleSpeedSet(v)
    return true
end
local function VehicleSpeedMenu()
    Vehiclespeedchangeoffset = Vehiclespeedchangeoffset or yj.Csearchcalculatestheoffset("h 11 11 91 3F 00 00 00 20", 8)
    if not Vehiclespeedchangeoffset then
        gg.alert("❌ Không tìm thấy địa chỉ bộ nhớ\n💡 Vào garage bấm 1 xe rồi thử lại.")
        return MainMenu()
    end
    gg.clearResults()
    Vehiclegearshiftvalue = gg.getValues({{address = Vehiclespeedchangeoffset + 0x8, flags = 16}})[1].value
    local items = {
        "✏️ Tự đặt tốc độ xe","🚗 Đặt tốc độ: -1.05","🚗 Đặt tốc độ: -1.00","🚗 Đặt tốc độ: -0.95",
        "🚗 Đặt tốc độ: -0.90","🚗 Đặt tốc độ: -0.85","🚗 Đặt tốc độ: -0.80","🔴 Tắt chỉnh tốc độ xe","⬅️ Quay lại"
    }
    local c = gg.choice(items, nil, "🚗 Tốc độ hiện tại: " .. tostring(Vehiclegearshiftvalue))
    if not c or c == 9 then return MainMenu() end
    if c == 1 then VehicleSpeedCustom()
    elseif c >= 2 and c <= 7 then VehicleSpeedSet(0.05 * c - 1.15)
    elseif c == 8 then VehicleSpeedSet(-1.13333332539) end
    return VehicleSpeedMenu()
end

-- ═══════════════════════════════════════════════════════════════
--  GLOBAL VISION
-- ═══════════════════════════════════════════════════════════════
local Globalvisionoffset = nil
local Globalvisionoffsetvalue = nil
local function GlobalVisionSet(value)
    yj.CsetValuesoffset(Globalvisionoffset + 0x1C, 16, value)
    yj.CsetValuesoffset(Globalvisionoffset + 0x20, 16, value)
    gg.toast("✅ Đã đặt tầm nhìn: " .. value)
end
local function GlobalVisionCustom()
    local inp = gg.prompt({"Nhập tầm nhìn:"}, {tostring(Globalvisionoffsetvalue)}, {"number"})
    if not inp then return end
    local v = tonumber(inp[1]); if not v then return end
    GlobalVisionSet(v)
end
local function GlobalVisionMenu()
    Globalvisionoffset = Globalvisionoffset or yj.Csearchcalculatestheoffset("h 0A D7 A3 3D 00 00 A0 41", 16)
    if not Globalvisionoffset then gg.alert("❌ Không tìm thấy địa chỉ bộ nhớ"); return MainMenu() end
    gg.clearResults()
    Globalvisionoffsetvalue = gg.getValues({{address = Globalvisionoffset + 0x1C, flags = 16}})[1].value
    local items = {
        "✏️ Tự đặt tầm nhìn","Tầm nhìn 20","Tầm nhìn 40","Tầm nhìn 60","Tầm nhìn 80",
        "Tầm nhìn 100","Tầm nhìn 120","Tầm nhìn 140","Tầm nhìn 160","Tầm nhìn 180",
        "Tầm nhìn 200","Tầm nhìn 220","Tầm nhìn 240","Tầm nhìn 260","Tầm nhìn 280",
        "Tầm nhìn 300","🔴 Tắt tầm nhìn toàn cục","⬅️ Quay lại"
    }
    local c = gg.choice(items, nil, "👁️ Tầm nhìn hiện tại: " .. tostring(Globalvisionoffsetvalue))
    if not c or c == 18 then return MainMenu() end
    if c == 1 then GlobalVisionCustom()
    elseif c >= 2 and c <= 16 then GlobalVisionSet(c * 20 - 20)
    elseif c == 17 then
        yj.CsetValuesoffset(Globalvisionoffset + 0x1C, 16, 20)
        yj.CsetValuesoffset(Globalvisionoffset + 0x20, 16, 50)
        gg.toast("🔴 Đã tắt tầm nhìn toàn cục")
    end
    return GlobalVisionMenu()
end

-- ═══════════════════════════════════════════════════════════════
--  UPGRADE WITHOUT SCRAP
-- ═══════════════════════════════════════════════════════════════
local noScrapState = false
local function upgradeWithoutScrap()
    local choice = gg.choice({
        "🟢 Bật Upgrade Without Scrap","🔴 Tắt Upgrade Without Scrap","⬅️ Quay lại"
    }, nil, "Trạng thái: " .. (noScrapState and "🟢 ON" or "🔴 OFF"))
    if not choice or choice == 3 then return MainMenu() end
    if choice == 1 then
        gg.clearResults(); gg.setRanges(RANGE_VALUE)
        gg.searchNumber("2139095039D;-0.6F::17", gg.TYPE_FLOAT)
        gg.refineNumber("-0.6", gg.TYPE_FLOAT)
        local res = gg.getResults(gg.getResultsCount())
        if #res == 0 then gg.alert("❌ Không tìm thấy! Vào garage trước."); return end
        gg.editAll("-999", gg.TYPE_FLOAT)
        gg.clearResults(); noScrapState = true; gg.alert("✅")
    elseif choice == 2 then
        if not noScrapState then gg.alert("❌ Chưa bật!"); return end
        gg.clearResults(); gg.setRanges(RANGE_VALUE)
        gg.searchNumber("2139095039D;-999F::17", gg.TYPE_FLOAT)
        gg.refineNumber("-999", gg.TYPE_FLOAT)
        if gg.getResultsCount() > 0 then
            gg.editAll("-0.60000002384", gg.TYPE_FLOAT)
            noScrapState = false; gg.alert("❌ Đã tắt!")
        end
    end
end

-- ═══════════════════════════════════════════════════════════════
--  FLY HACK
-- ═══════════════════════════════════════════════════════════════
local flyState = false
local function flyHack()
    local choice = gg.choice({
        "🟢 Bật Fly Hack","🔴 Tắt Fly Hack","⬅️ Quay lại"
    }, nil, "Trạng thái: " .. (flyState and "🟢 ON" or "🔴 OFF"))
    if not choice or choice == 3 then return MainMenu() end
    if choice == 1 then
        gg.clearResults(); gg.setRanges(gg.REGION_C_BSS)
        for _, v in ipairs({"-0.75", "-0.55", "-0.25", "-0.15"}) do
            gg.searchNumber(v, gg.TYPE_FLOAT); gg.getResults(2)
            gg.editAll("0.08", gg.TYPE_FLOAT); gg.clearResults()
        end
        gg.searchNumber("0.08", gg.TYPE_FLOAT)
        local res = gg.getResults(2)
        if #res > 0 then
            gg.editAll("-1.2", gg.TYPE_FLOAT); flyState = true; gg.alert("✅")
        else gg.alert("❌ Không tìm thấy!") end
        gg.setRanges(RANGE_VALUE)
    elseif choice == 2 then
        if not flyState then gg.alert("❌ Chưa bật!"); return end
        gg.clearResults(); gg.setRanges(gg.REGION_C_BSS)
        gg.searchNumber("-1.2", gg.TYPE_FLOAT)
        if gg.getResultsCount() > 0 then
            gg.editAll("0.08", gg.TYPE_FLOAT); flyState = false; gg.alert("❌ Đã tắt!")
        end
        gg.setRanges(RANGE_VALUE)
    end
end

-- ═══════════════════════════════════════════════════════════════
--  UNLOCK ANY VEHICLE
-- ═══════════════════════════════════════════════════════════════
local VEHICLES = {
    "SLED","DOUGHNUT","SNOWBOARD","HILL CLIMBER","HILL CLIMBER Mk2","SPORTS CAR","DUNE BUGGY","SUPER DIESEL","SUPERBIKE","SUPERCAR","RALLY CAR","LOWRIDER","BEAST","HOT ROD","RACING TRUCK","FORMULA","MUSCLE CAR","MONSTER TRUCK","ROTATOR","CHOPPER","TANK","CC-EV","STOCKER","HAVOC","BUS","MOONLANDER","HOVERBIKE","ROCK BOUNCER","RAIDER","BOLT","ATV","OFFROADER","SCOOTER","MOTOCROSS","TRACTOR","SNOWMOBILE","MONOWHEEL","GLIDER","D-FORCER"
}
local function unlockVehicleByName(name)
    if not name or name == "" then return false end
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber(":" .. name, gg.TYPE_BYTE)
    local getRes = gg.getResults(gg.getResultsCount())
    if #getRes == 0 then return false end
    local tbl = {}
    for _, v in ipairs(getRes) do table.insert(tbl, {address = v.address + 0xEF, flags = gg.TYPE_DWORD}) end
    gg.clearResults(); gg.loadResults(tbl)
    gg.refineNumber("1~5", gg.TYPE_DWORD)
    local unlocked = gg.getResults(gg.getResultsCount())
    if #unlocked == 0 then return false end
    gg.editAll("1", gg.TYPE_DWORD)
    local edits = {}
    for _, v in ipairs(unlocked) do
        table.insert(edits, {address = v.address + 0x38, flags = gg.TYPE_DWORD, value = 0})
        for i = 1, 13 do
            table.insert(edits, {address = v.address + (i * 4), flags = gg.TYPE_DWORD, value = 0})
        end
    end
    gg.setValues(edits); gg.clearResults()
    return true
end
local function unlockAnyVehicle()
    local menu = {}
    for _, v in ipairs(VEHICLES) do table.insert(menu, "🚗 " .. v) end
    table.insert(menu, "⬅️ Quay lại")
    local pick = gg.multiChoice(menu, nil, "☑️ Chọn nhiều xe để mở khóa")
    if not pick then return MainMenu() end
    local count = 0
    for i, sel in pairs(pick) do
        if sel and i <= #VEHICLES then
            if unlockVehicleByName(VEHICLES[i]) then count = count + 1 end
        end
    end
    if count > 0 then gg.alert("✅ Đã mở khóa " .. count .. " xe!")
    else gg.alert("❌ Không mở khóa được xe nào!") end
end

-- ═══════════════════════════════════════════════════════════════
--  TRACKS EDITOR
-- ═══════════════════════════════════════════════════════════════
local function tracksEditor()
    local input = gg.prompt({
        "🗺️ Tên Map (VD: Countryside):","📏 Độ dài hiện tại (m):","📐 Độ dài mới (m):","✅"
    }, {"", "", "", true}, {"text", "number", "number", "checkbox"})
    if not input then return MainMenu() end
    local mapName = input[1]; local curLength = tonumber(input[2])
    local newLength = tonumber(input[3]); local doVerify = input[4]
    if not mapName or mapName == "" or not curLength or not newLength then
        gg.alert("❌ Nhập thiếu thông tin!"); return
    end
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber(":" .. mapName, gg.TYPE_BYTE)
    if gg.getResultsCount() == 0 then gg.alert("❌ Không tìm thấy map: " .. mapName); return end
    gg.refineNumber(string.byte(mapName:sub(1, 1)), gg.TYPE_BYTE)
    local results = gg.getResults(30)
    if #results == 0 then gg.alert("⚠️ Refine thất bại!"); return end
    local patched = 0
    for _, r in ipairs(results) do
        gg.clearResults(); gg.searchNumber(r.address - 1, 32)
        local ptrs = gg.getResults(100)
        for _, p in ipairs(ptrs) do
            local lengthAddr = p.address + 0x20
            local verifyAddr = p.address + 0x34
            local curVal = gg.getValues({{address = lengthAddr, flags = gg.TYPE_DWORD}})[1].value
            if curVal == curLength then
                gg.setValues({{address = lengthAddr, flags = gg.TYPE_DWORD, value = newLength}})
                if doVerify then gg.setValues({{address = verifyAddr, flags = gg.TYPE_DWORD, value = 1}}) end
                patched = patched + 1
            end
        end
    end
    if patched > 0 then gg.alert("✅ " .. patched .. " entries!")
    else gg.alert("❌ Không match!") end
end

-- ═══════════════════════════════════════════════════════════════
--  VEHICLE HACKS
-- ═══════════════════════════════════════════════════════════════
local VehicleHacks = {
    f1  = { name = "Lowrider - Super Jumpshocks", search = 'Q 00 00 A0 "A" 00 80 40 66 66 06 41', replace = 'Q 00 00 A0 "A" 00 80 "@" 00 C8 41', state = false, results = nil },
    f2  = { name = "Hot Rod - Boost Hack", search = "4620693218774745088", replace = "4620693218877722624", state = false, results = nil },
    f3  = { name = "CC-EV - Super Boost", search = 'Q 00 00 A0 "A" 00 08 "A" 00 48 41', replace = 'Q 00 00 A0 "A" 00 08 "A" 00 C8 42', state = false, results = nil },
    f4  = { name = "Glider - Infinite Propeller", search = 'Q 00 00 A0 "A" 00 C0 "?" 00 40 40', replace = 'Q 00 00 A0 "A" 00 C0 3F 28 6B EE 4E', state = false, results = nil },
    f5  = { name = "Muscle Car - Engine Hack", search = '20f;34f;44f:9', refine = '44', replace = '220', state = false, results = nil },
    f6  = { name = "Glider - Infinite Wing", search = 'Q 00 00 A0 "A" 00 A0 "@" 00 20 41', replace = 'Q 00 00 A0 "A" 00 A0 40 66 7F E2 4E', state = false, results = nil },
    f7  = { name = "Muscle Car - Super Burn-Out", search = 'Q 00 00 A0 "A" 00 60 "@" 00 D0 40', replace = 'Q 00 00 A0 "A" 00 60 "@" 00 FA 43', state = false, results = nil },
    f8  = { name = "Rally Car - Grip Hack", search = '0.8;1.2:5', refine = '1.2', replace = '999', state = false, results = nil },
    f9  = { name = "Formula - Super Grip", search = 'Q 00 00 A0 41 CD CC CC ">" 00 C0 3F', replace = 'Q 00 00 A0 41 CD CC CC ">" 00 70 41', state = false, results = nil },
    f10 = { name = "Supercar - Super Air Brake", search = 'Q 00 00 A0 "A" 00 A0 C0 00 00 A0 C1', replace = 'Q 00 00 A0 "A" 00 A0 C0 00 00 C8 C2', state = false, results = nil },
    f11 = { name = "Supercar - Reverse Air Brake", search = 'Q 00 00 A0 "A" 00 A0 C0 00 00 A0 C1', replace = 'Q 00 00 A0 "A" 00 A0 C0 00 00 8C 42', state = false, results = nil },
    f12 = { name = "Rally Car - Engine Hack", search = '10;25:5', refine = '25', replace = '999', state = false, results = nil },
    f13 = { name = "Muscle Car - Downforce + Fuel", search = '43.0;1.27999997139;2.0;0.69999998808;25.0:49', refine = '43', replace = '1000', state = false, results = nil }
}
local function toggleVehicleHack(key)
    local data = VehicleHacks[key]
    if not data then return end
    local choice = gg.choice({"🟢 BẬT","🔴 TẮT","⬅️ Quay lại"}, nil,
        "🔧 " .. data.name .. "\nTrạng thái: " .. (data.state and "🟢 ON" or "🔴 OFF"))
    if not choice or choice == 3 then return end
    local vType = gg.TYPE_FLOAT
    local s = tostring(data.search)
    if s:sub(1,2) == "Q " then vType = gg.TYPE_BYTE
    elseif s:find(";") then vType = gg.TYPE_FLOAT
    elseif not s:find("%.") then
        if #s > 10 then vType = gg.TYPE_QWORD else vType = gg.TYPE_DWORD end
    end
    if choice == 1 then
        gg.clearResults(); gg.setRanges(RANGE_VALUE)
        gg.searchNumber(data.search, vType)
        if data.refine and gg.getResultsCount() > 0 then gg.refineNumber(data.refine, vType) end
        local count = gg.getResultsCount()
        if count == 0 then gg.alert("❌ Không tìm thấy! Vào xe này trước.")
        else
            local results = gg.getResults(count)
            data.results = gg.getValues(results)
            gg.editAll(data.replace, vType)
            data.state = true; gg.clearResults()
            gg.toast("✅ Đã bật: " .. data.name)
        end
    elseif choice == 2 then
        if data.results then
            gg.setValues(data.results)
            data.state = false
            gg.toast("❌ Đã tắt: " .. data.name)
        else gg.alert("❌ Chưa bật!") end
    end
end
local function vehicleHacksMenu()
    local keys = {}
    for k in pairs(VehicleHacks) do table.insert(keys, k) end
    table.sort(keys, function(a, b) return tonumber(a:match("%d+")) < tonumber(b:match("%d+")) end)
    local labels = {}
    local n = 1
    for _, k in ipairs(keys) do
        local v = VehicleHacks[k]
        table.insert(labels, (v.state and "🟢" or "⚫") .. " " .. n .. ". " .. v.name)
        n = n + 1
    end
    table.insert(labels, "⬅️ Quay lại")
    local pick = gg.choice(labels, nil, nil)
    if not pick or pick == #labels then return MainMenu() end
    toggleVehicleHack(keys[pick])
    return vehicleHacksMenu()
end

-- ═══════════════════════════════════════════════════════════════
--  AUTO WIN / FAKE UNLOCK / FREE UPGRADE
-- ═══════════════════════════════════════════════════════════════
local autoWinState, autoWinBackup = false, nil
local fakeUnlockState, fakeUnlockBackup = false, nil
local freeUpgradeState, freeUpgradeBackup = false, nil

local function autoWin()
    if archType == 3 or archType == 4 then gg.alert("❗ Chỉ ARM (ARMV8)!"); return end
    local archKey = getArchKey()
    if not archKey or not libOffsets[archKey] then gg.alert("❌ Không có offset cho arch!"); return end
    local entry = libOffsets[archKey][1]
    if not entry then gg.alert("❌ Entry trống!"); return end
    local choice = gg.choice({"🟢 Bật Auto Win","🔴 Tắt Auto Win","⬅️ Quay lại"}, nil,
        "🔥 " .. entry.name .. "\n📦 " .. #entry.edits .. " patches | " .. archKey ..
        "\nTrạng thái: " .. (autoWinState and "🟢 ON" or "🔴 OFF"))
    if not choice or choice == 3 then return MainMenu() end
    if choice == 1 then
        if autoWinState then gg.toast("✅"); return end
        autoWinBackup = {}
        if applyLibEdits(entry, autoWinBackup, true) then autoWinState = true; gg.toast("✅")
        else autoWinBackup = nil; gg.alert("❌") end
    elseif choice == 2 then
        if not autoWinState then gg.alert("❌ Chưa bật!"); return end
        if applyLibEdits(entry, autoWinBackup, false) then autoWinState = false; autoWinBackup = nil; gg.toast("❌ Auto Win TẮT")
        else gg.alert("❌ Tắt thất bại!") end
    end
end

local function fakeUnlock()
    if archType == 3 or archType == 4 then gg.alert("❗ Chỉ ARM!"); return end
    local archKey = getArchKey()
    if not archKey or not libOffsets[archKey] then gg.alert("❌ Không có offset!"); return end
    local entry = libOffsets[archKey][2]
    if not entry then gg.alert("❌ Entry trống!"); return end
    local choice = gg.choice({"🟢 Bật Fake Unlock","🔴 Tắt Fake Unlock","⬅️ Quay lại"}, nil,
        "🎭 " .. entry.name .. "\n📦 " .. #entry.edits .. " patches\n⚠️ KHÔNG mở khóa thật!")
    if not choice or choice == 3 then return MainMenu() end
    if choice == 1 then
        if fakeUnlockState then gg.toast("✅"); return end
        fakeUnlockBackup = {}
        if applyLibEdits(entry, fakeUnlockBackup, true) then fakeUnlockState = true; gg.toast("✅")
        else fakeUnlockBackup = nil; gg.alert("❌") end
    elseif choice == 2 then
        if not fakeUnlockState then gg.alert("❌"); return end
        if applyLibEdits(entry, fakeUnlockBackup, false) then fakeUnlockState = false; fakeUnlockBackup = nil; gg.toast("❌ TẮT")
        else gg.alert("❌ Tắt thất bại!") end
    end
end

local function freeUpgrade()
    if archType == 3 or archType == 4 then gg.alert("❗ Chỉ ARM!"); return end
    local archKey = getArchKey()
    if not archKey or not libOffsets[archKey] then gg.alert("❌ Không có offset!"); return end
    local entry = libOffsets[archKey][3]
    if not entry then gg.alert("❌ Entry trống!"); return end
    local choice = gg.choice({"🟢 Bật Free Upgrade","🔴 Tắt Free Upgrade","⬅️ Quay lại"}, nil,
        "🔧 " .. entry.name .. "\n📦 " .. #entry.edits .. " patches")
    if not choice or choice == 3 then return MainMenu() end
    if choice == 1 then
        if freeUpgradeState then gg.toast("✅ Đã bật rồi!"); return end
        freeUpgradeBackup = {}
        if applyLibEdits(entry, freeUpgradeBackup, true) then freeUpgradeState = true; gg.toast("✅ Free Upgrade BẬT")
        else freeUpgradeBackup = nil; gg.alert("❌ Bật thất bại!") end
    elseif choice == 2 then
        if not freeUpgradeState then gg.alert("❌ Chưa bật!"); return end
        if applyLibEdits(entry, freeUpgradeBackup, false) then freeUpgradeState = false; freeUpgradeBackup = nil; gg.toast("❌ TẮT")
        else gg.alert("❌ Tắt thất bại!") end
    end
end

-- ═══════════════════════════════════════════════════════════════
--  FORCE BOSS
-- ═══════════════════════════════════════════════════════════════
local forceBossState, forceBossBackup, forceBossOrigValue = false, nil, nil

local function forceBoss()
    if archType == 3 or archType == 4 then gg.alert("❗ Chỉ ARM (ARMV8)!"); return end
    local archKey = getArchKey()
    if not archKey or not libOffsets[archKey] or not libOffsets[archKey][4] then
        gg.alert("❌ Không có offset Force Boss!"); return
    end
    local entry = libOffsets[archKey][4]
    local choice = gg.choice({"🟢 Bật Force Boss","🔴 Tắt Force Boss","⬅️ Quay lại"}, nil,
        "👹 Force Boss\n📦 " .. #entry.edits .. " patches | " .. archKey ..
        "\n⚠️ 1.76.1!\nTrạng thái: " .. (forceBossState and "🟢 ON" or "🔴 OFF"))
    if not choice or choice == 3 then return MainMenu() end

    if choice == 1 then
        if forceBossState then gg.toast("✅ Đã bật rồi!"); return end
        if not checkGameStatus() then return end
        forceBossBackup = {}
        if not applyLibEdits(entry, forceBossBackup, true) then
            forceBossBackup = nil
            gg.alert("❌ Patch lib thất bại! Version không khớp?")
            return
        end
        local targetAddr = BaseGameStatus - 0x4
        local cur = gg.getValues({{address = targetAddr, flags = gg.TYPE_FLOAT}})
        if cur and cur[1] then
            forceBossOrigValue = cur[1].value
            gg.setValues({{address = targetAddr, flags = gg.TYPE_FLOAT, value = 99.9}})
        end
        forceBossState = true
        gg.toast("✅")
    elseif choice == 2 then
        if not forceBossState then gg.alert("❌ Chưa bật!"); return end
        applyLibEdits(entry, forceBossBackup, false)
        if forceBossOrigValue ~= nil and BaseGameStatus and BaseGameStatus ~= 0 then
            gg.setValues({{address = BaseGameStatus - 0x4, flags = gg.TYPE_FLOAT, value = forceBossOrigValue}})
        end
        forceBossBackup, forceBossOrigValue = nil, nil
        forceBossState = false
        gg.toast("❌ Force Boss TẮT")
    end
end

-- ═══════════════════════════════════════════════════════════════
--  DEBUG MODE
-- ═══════════════════════════════════════════════════════════════
local function debugMode()
    local choice = gg.choice({"🟢 Bật Debug Mode","🔴 Tắt Debug Mode","⬅️ Quay lại"}, nil, "💎 Play Hidden Maps")
    if not choice or choice == 3 then return MainMenu() end
    gg.clearResults(); gg.setRanges(gg.REGION_C_ALLOC | gg.REGION_C_DATA)
    gg.searchNumber("h 24 64 65 62 75 67 5F 6D 6F 64 65 5F 65 6E 61 62 6C 65 64", gg.TYPE_BYTE)
    if gg.getResultsCount() == 0 then gg.alert("❌ Không tìm thấy!"); gg.setRanges(RANGE_VALUE); return end
    local res = gg.getResults(1)
    local ptrData = gg.getValues({{address = res[1].address + 0x20, flags = gg.TYPE_QWORD}})
    if not ptrData[1] or ptrData[1].value == 0 then gg.alert("❌ Không tìm thấy pointer!"); gg.setRanges(RANGE_VALUE); return end
    local flagAddr = ptrData[1].value
    if choice == 1 then gg.setValues({{address = flagAddr, flags = gg.TYPE_BYTE, value = 1}}); gg.alert("✅")
    elseif choice == 2 then gg.setValues({{address = flagAddr, flags = gg.TYPE_BYTE, value = 0}}); gg.alert("❌ Đã tắt!") end
    gg.setRanges(RANGE_VALUE)
end

-- ═══════════════════════════════════════════════════════════════
--  FAKE VIP (Lib patch)
-- ═══════════════════════════════════════════════════════════════
local fakeVIPState, fakeVIPBackup = false, nil

local function FakeVIPMenu()
    if archType == 3 or archType == 4 then
        gg.alert("❗ Fake VIP chỉ hỗ trợ ARM (ARMV8)!")
        return MainMenu()
    end
    local archKey = getArchKey()
    if not archKey or not libOffsets[archKey] or not libOffsets[archKey][5] then
        gg.alert("❌ Không có offset Fake VIP cho arch này!")
        return MainMenu()
    end
    local entry = libOffsets[archKey][5]
    local c = gg.choice({
        "🟢 Bật Fake VIP",
        "🔴 Tắt Fake VIP",
        "⬅️ Quay lại"
    }, nil,
        "🎭 Fake VIP (Lib patch)\n📦 " .. #entry.edits .. " patch | " .. archKey ..
        "\n⚠️ Offset 1.76.1\nTrạng thái: " .. (fakeVIPState and "🟢 ON" or "🔴 OFF"))
    if not c or c == 3 then return MainMenu() end
    if c == 1 then
        if fakeVIPState then gg.toast("✅"); return FakeVIPMenu() end
        fakeVIPBackup = {}
        if applyLibEdits(entry, fakeVIPBackup, true) then
            fakeVIPState = true
            gg.toast("✅")
            gg.alert("✅ Đã bật Fake VIP!")
        else
            fakeVIPBackup = nil
            gg.alert("❌ Patch lib thất bại!\nVersion không khớp 1.76.1?")
        end
    elseif c == 2 then
        if not fakeVIPState then gg.alert("❌ Chưa bật!"); return FakeVIPMenu() end
        if applyLibEdits(entry, fakeVIPBackup, false) then
            fakeVIPState = false; fakeVIPBackup = nil
            gg.toast("❌ Fake VIP TẮT")
        else
            gg.alert("❌ Tắt thất bại!")
        end
    end
    return FakeVIPMenu()
end

-- ═══════════════════════════════════════════════════════════════
--  FUEL & COINS & UNLIMITED IN-GAME FUEL
-- ═══════════════════════════════════════════════════════════════
local FandResults, FandFound = {}, false
local function ApplyFand(val)
    if not FandFound then
        gg.clearResults(); gg.setRanges(RANGE_VALUE)
        gg.searchNumber("-1082130432~-1054867456;1~1500F;1~5;1~1500F::21", gg.TYPE_DWORD)
        gg.refineNumber("1~1500", gg.TYPE_FLOAT)
        local c = gg.getResultsCount()
        if c == 0 then gg.alert("❌ Không tìm thấy!"); return end
        FandResults = gg.getResults(c); FandFound = true
    end
    local nv = {}
    for i, r in ipairs(FandResults) do
        nv[i] = {address = r.address, flags = gg.TYPE_FLOAT, value = val}
    end
    gg.setValues(nv); gg.alert("✅ Đã áp dụng: " .. tostring(val))
end
local function SetFuelCoins()
    local presets = {
        [1]         = "⚡ Default Radius",
        [10]        = "⚡ Short Radius (10m)",
        [500]       = "⚡ Big Radius (500m)",
        [100000000] = "⚡ Remove Fuel & Coins"
    }
    local keys = {}
    for k in pairs(presets) do keys[#keys+1] = k end
    table.sort(keys)
    local labels = {}
    for _, k in ipairs(keys) do labels[#labels+1] = presets[k] end
    labels[#labels+1] = "✏️ Custom Radius"
    labels[#labels+1] = "⬅️ Quay lại"
    local choice = gg.choice(labels, nil, nil)
    if choice == nil or choice == #labels then return end
    if choice == #labels - 1 then
        local inp = gg.prompt({"Radius (m):"}, {67}, {"number"})
        if not inp then return SetFuelCoins() end
        ApplyFand(tonumber(inp[1]))
        return SetFuelCoins()
    end
    ApplyFand(keys[choice])
    return SetFuelCoins()
end

-- Tích hợp Vô hạn nhiên liệu (In-game)
function UnlimitedInGameFueladdress()
    gg.clearResults()
    gg.setRanges(RANGE_VALUE)
    gg.searchNumber("h 12 50 6C 61 79 65 72 43 61 72 00", 1)
    gg.refineNumber("18", 1)
    local results = gg.getResults(gg.getResultsCount())
    gg.clearResults()
    if #results == 0 then
        gg.alert("❗ Vui lòng vào màn chơi (in-game) trước khi bật!")
        return nil
    end
    local UnlimitedInGameFueladd = nil
    for i, pointer in ipairs(results) do
        if (pointer.address & 0xF) == 0x8 then
            UnlimitedInGameFueladd = pointer.address - 0xC0
            break
        end
    end
    if not UnlimitedInGameFueladd then
        gg.alert("❌ Không tìm thấy địa chỉ mục tiêu trong trận đấu!")
        return nil
    end
    return UnlimitedInGameFueladd
end

function UnlimitedInGameFuel()
    gg.clearList()
    gg.clearResults()
    local fuelAdd = UnlimitedInGameFueladdress()
    if not fuelAdd then
        return
    end
    local input = gg.prompt({"Nhập giá trị khóa nhiên liệu:"}, {100}, {"text"})
    if not input then
        return
    else
        local fuelAdd1 = gg.getValues({{address = fuelAdd, flags = 32}})[1].value
        local fuelAdd2 = gg.getValues({{address = fuelAdd1 + 0x10, flags = 32}})[1].value
        gg.addListItems({{
            address = fuelAdd2,
            flags = 16,
            freeze = true,
            value = input[1]
        }})
        gg.toast("✅ Đã bật vô hạn nhiên liệu: " .. input[1])
    end
end

-- ═══════════════════════════════════════════════════════════════
--  PLAYER DATA (39 fields)
-- ═══════════════════════════════════════════════════════════════
local ADZ_PI = {}
local P_OFF = {
    id=0x30, name=0x38, flag=0x40, coins=0x48, neck=0x50, back=0x54,
    front=0x58, dist=0x64, gems=0x120, matches=0x1F0, wins=0x1F4,
    legend=0x200, hit=0x238, challengeID=0x240, teamID=0x2A0, guid=0x2C8,
    winLink=0x304, winGame=0x310, eventTk=0x320, evPoints=0x2C, evTk=0x48,
    evJoin=0x3B4, evScore=0x3B8, evDone=0x3BC, device=0x3C8, android=0x3D0,
    month=0x430, king=0x438, shard=0x45C, blueTk1=0x5F8, blueTk2=0x8,
    shard1=0x460, shard2=0x20, special=0x4AC, garage=0x4F4, advRank=0x52C,
    cloud=0x540, advTk1=0x5F8, advTk2=0x0, comm1=0x660, comm2=0x48,
    fleet1=0x4A0, fleet2=0x48, taskRefresh=0x5BC,
}
local function ADZ_ReadStr(p, maxLen)
    if not p or p == 0 then return "" end
    return readStringAt(p + 1, maxLen or 64)
end
local function ADZ_WriteStr(ptr, s, withLenPrefix)
    if not ptr or ptr == 0 then return end
    for i = 0, 0x14 do gg.setValues({{address = ptr + i, flags = gg.TYPE_BYTE, value = 0}}) end
    local start = withLenPrefix and 1 or 0
    if withLenPrefix then gg.setValues({{address = ptr, flags = gg.TYPE_BYTE, value = #s * 2}}) end
    for i = 1, #s do
        gg.setValues({{address = ptr + start + i - 1, flags = gg.TYPE_BYTE, value = string.byte(s, i)}})
    end
end
local function ADZ_ReadPlayer()
    if not BaseGameStatus or BaseGameStatus == 0 then return false end
    local FP = BaseGameStatus; local O = P_OFF
    local rQ = function(a) return gg.getValues({{address=a,flags=gg.TYPE_QWORD}})[1].value end
    local rD = function(a) return gg.getValues({{address=a,flags=gg.TYPE_DWORD}})[1].value end
    local rF = function(a) return gg.getValues({{address=a,flags=gg.TYPE_FLOAT}})[1].value end
    local p = {FP=FP}
    p.id    = ADZ_ReadStr(rQ(FP+O.id), 64)
    p.name  = ADZ_ReadStr(rQ(FP+O.name), 64)
    p.flag  = ADZ_ReadStr(rQ(FP+O.flag), 8)
    p.coins = rD(FP+O.coins); p.neck = rD(FP+O.neck)
    p.back  = rD(FP+O.back);  p.front = rD(FP+O.front)
    p.dist  = rF(FP+O.dist);  p.gems = rD(FP+O.gems)
    p.matches = rD(FP+O.matches); p.wins = rD(FP+O.wins)
    p.legend  = rF(FP+O.legend)*1000; p.clicks = rD(FP+O.hit)
    local cp = rQ(FP+O.challengeID); p.chal = cp~=0 and ADZ_ReadStr(rQ(cp),64) or ""
    local tp = rQ(FP+O.teamID); p.team = tp~=0 and ADZ_ReadStr(rQ(tp+0x10),64) or ""
    local gp = rQ(FP+O.guid);   p.guid = gp~=0 and ADZ_ReadStr(rQ(gp+0x10),64) or ""
    p.winLink = rD(FP+O.winLink); p.winGame = rD(FP+O.winGame)
    local ev = rQ(FP+O.eventTk)
    p.evPoints = ev~=0 and rD(ev+O.evPoints) or 0
    p.evTk     = ev~=0 and rD(ev+O.evTk) or 0
    p.evJoin = rD(FP+O.evJoin); p.evScore = rD(FP+O.evScore); p.evDone = rD(FP+O.evDone)
    p.device  = ADZ_ReadStr(rQ(FP+O.device),64)
    p.android = ADZ_ReadStr(rQ(FP+O.android),64)
    p.month   = ADZ_ReadStr(rQ(FP+O.month),64)
    p.king = rF(FP+O.king)*1000; p.shard = rD(FP+O.shard)
    local vb1 = rQ(FP+O.blueTk1); local vb2 = vb1~=0 and rQ(vb1+O.blueTk2) or 0
    p.blueTk = vb2~=0 and rD(vb2+0x20) or 0; p.blueRaw = vb2
    p.special = rD(FP+O.special); p.garage = rD(FP+O.garage); p.advRank = rF(FP+O.advRank)
    local cpp = rQ(FP+O.cloud); p.cloud = cpp~=0 and ADZ_ReadStr(rQ(cpp+0x10),64) or ""
    local at1 = rQ(FP+O.advTk1); local at2 = at1~=0 and rQ(at1+O.advTk2) or 0
    p.advTk = at2~=0 and rD(at2+0x20) or 0; p.advRaw = at2
    local cm = rQ(FP+O.comm1); p.comm = cm~=0 and rD(cm+O.comm2) or 0; p.commRaw = cm
    local fl = rQ(FP+O.fleet1); p.fleet = fl~=0 and rD(fl+O.fleet2) or 0; p.fleetRaw = fl
    p.task = rD(FP+O.taskRefresh)
    ADZ_PI = p; return true
end
local function ADZ_PlayerEdit(i)
    local p = ADZ_PI; local FP = p.FP; local O = P_OFF
    local sD = function(a,v) gg.setValues({{address=a,flags=gg.TYPE_DWORD,value=v}}) end
    local sF = function(a,v) gg.setValues({{address=a,flags=gg.TYPE_FLOAT,value=v}}) end
    local rQ = function(a) return gg.getValues({{address=a,flags=gg.TYPE_QWORD}})[1].value end
    if i==1 then local x=gg.prompt({"ID mới:"},{p.id},{"text"})
        if x and x[1]~=p.id then
            gg.clearResults(); gg.setRanges(RANGE_VALUE)
            gg.searchNumber(":"..p.id, gg.TYPE_BYTE)
            gg.getResults(10000); gg.editAll(":"..x[1], gg.TYPE_BYTE); gg.clearResults()
        end
    elseif i==2 then local x=gg.prompt({"Tên mới:"},{p.name},{"text"}); if x then ADZ_WriteStr(rQ(FP+O.name),x[1],true) end
    elseif i==3 then local x=gg.prompt({"Flag (2 chữ cái):"},{p.flag},{"text"}); if x then ADZ_WriteStr(rQ(FP+O.flag),x[1]:sub(1,2),false) end
    elseif i==4 then local x=gg.prompt({"Coins:"},{p.coins},{"number"}); if x then sD(FP+O.coins,tonumber(x[1])) end
    elseif i==5 then local x=gg.prompt({"Neck:"},{p.neck},{"number"}); if x then sD(FP+O.neck,tonumber(x[1])) end
    elseif i==6 then local x=gg.prompt({"Backflip:"},{p.back},{"number"}); if x then sD(FP+O.back,tonumber(x[1])) end
    elseif i==7 then local x=gg.prompt({"Frontflip:"},{p.front},{"number"}); if x then sD(FP+O.front,tonumber(x[1])) end
    elseif i==8 then local x=gg.prompt({"Distance:"},{string.format("%.0f",p.dist)},{"number"}); if x then sF(FP+O.dist,tonumber(x[1])) end
    elseif i==9 then local x=gg.prompt({"Gems:"},{p.gems},{"number"}); if x then sD(FP+O.gems,tonumber(x[1])) end
    elseif i==10 then local x=gg.prompt({"Matches:"},{p.matches},{"number"}); if x then sD(FP+O.matches,tonumber(x[1])) end
    elseif i==11 then local x=gg.prompt({"Wins:"},{p.wins},{"number"}); if x then sD(FP+O.wins,tonumber(x[1])) end
    elseif i==12 then local x=gg.prompt({"Legend (x1000):"},{string.format("%.0f",p.legend)},{"number"}); if x then sF(FP+O.legend,tonumber(x[1])*0.001) end
    elseif i==13 then local x=gg.prompt({"Clicks:"},{p.clicks},{"number"}); if x then sD(FP+O.hit,tonumber(x[1])) end
    elseif i==14 then gg.copyText(p.chal); gg.alert("Copied ChalID: "..p.chal)
    elseif i==15 then gg.copyText(p.team); gg.alert("Copied TeamID: "..p.team)
    elseif i==16 then gg.copyText(p.guid); gg.alert("Copied GUID: "..p.guid)
    elseif i==17 then local x=gg.prompt({"WinLink:"},{p.winLink},{"number"}); if x then sD(FP+O.winLink,tonumber(x[1])) end
    elseif i==18 then local x=gg.prompt({"WinGame:"},{p.winGame},{"number"}); if x then sD(FP+O.winGame,tonumber(x[1])) end
    elseif i==19 then local ev=rQ(FP+O.eventTk); if ev~=0 then local x=gg.prompt({"EvPoints:"},{p.evPoints},{"number"}); if x then sD(ev+O.evPoints,tonumber(x[1])) end end
    elseif i==20 then local ev=rQ(FP+O.eventTk); if ev~=0 then local x=gg.prompt({"EvTickets:"},{p.evTk},{"number"}); if x then sD(ev+O.evTk,tonumber(x[1])) end end
    elseif i==21 then local x=gg.prompt({"EvJoin:"},{p.evJoin},{"number"}); if x then sD(FP+O.evJoin,tonumber(x[1])) end
    elseif i==22 then local x=gg.prompt({"EvScore:"},{p.evScore},{"number"}); if x then sD(FP+O.evScore,tonumber(x[1])) end
    elseif i==23 then local x=gg.prompt({"EvDone:"},{p.evDone},{"number"}); if x then sD(FP+O.evDone,tonumber(x[1])) end
    elseif i==24 then gg.copyText(p.device); gg.alert("Copied Device: "..p.device)
    elseif i==25 then gg.copyText(p.android); gg.alert("Copied Android: "..p.android)
    elseif i==26 then gg.copyText(p.month); gg.alert("Copied Month: "..p.month)
    elseif i==27 then local x=gg.prompt({"King (x1000):"},{string.format("%.0f",p.king)},{"number"}); if x then sF(FP+O.king,tonumber(x[1])*0.001) end
    elseif i==28 then local x=gg.prompt({"Shard value:"},{p.shard},{"number"})
        if x then local dd=rQ(FP+O.shard1)
            if dd~=0 then gg.addListItems({
                {address=dd+O.shard2-0x4, flags=gg.TYPE_DWORD, value=520, freeze=true},
                {address=dd+O.shard2, flags=gg.TYPE_DWORD, value=tonumber(x[1]), freeze=true}}) end
        end
    elseif i==29 then local x=gg.prompt({"Blue tickets:"},{p.blueTk},{"number"}); if x and p.blueRaw~=0 then sD(p.blueRaw+0x20,tonumber(x[1])+1) end
    elseif i==30 then local x=gg.prompt({"Special tickets:"},{p.special},{"number"}); if x then sD(FP+O.special,tonumber(x[1])+1) end
    elseif i==31 then local x=gg.prompt({"Garage level:"},{p.garage},{"number"}); if x then sD(FP+O.garage,tonumber(x[1])) end
    elseif i==32 then local x=gg.prompt({"Adv rank:"},{string.format("%.2f",p.advRank)},{"number"}); if x then sF(FP+O.advRank,tonumber(x[1])) end
    elseif i==33 then gg.copyText(p.cloud); gg.alert("Copied CloudID: "..p.cloud)
    elseif i==34 then local x=gg.prompt({"Adv tokens:"},{p.advTk},{"number"}); if x and p.advRaw~=0 then sD(p.advRaw+0x20,tonumber(x[1])+1) end
    elseif i==35 then local x=gg.prompt({"Comm tickets:"},{p.comm},{"number"}); if x and p.commRaw~=0 then sD(p.commRaw+O.comm2,tonumber(x[1])) end
    elseif i==36 then local x=gg.prompt({"Fleet tickets:"},{p.fleet},{"number"}); if x and p.fleetRaw~=0 then sD(p.fleetRaw+O.fleet2,tonumber(x[1])) end
    elseif i==37 then
        local x=gg.prompt({"Fake Legend (x1000):","Fake King (x1000):"},{"9999","9999"},{"number","number"})
        if x then
            gg.clearResults(); gg.setRanges(gg.REGION_C_ALLOC)
            gg.searchNumber("-1119761152;335544322;788587520::9", gg.TYPE_DWORD)
            gg.refineNumber("-1119761152", gg.TYPE_DWORD)
            gg.getResults(100); gg.editAll("-1134575360", gg.TYPE_DWORD); gg.clearResults()
            sF(FP-0x4, tonumber(x[1])*0.001)
            if tonumber(x[2]) then sF(FP+O.king, tonumber(x[2])*0.001) end
        end
    elseif i==38 then local x=gg.prompt({"Task Refresh:"},{p.task},{"number"}); if x then sD(FP+O.taskRefresh,tonumber(x[1])) end
    end
end
function ADZ_PlayerMenu()
    if not ADZ_ReadPlayer() then
        gg.alert("❌ Chưa scan được GameStatus!\n\n💡 Vào Garage (bấm 1 xe) rồi thử lại.")
        return MainMenu()
    end
    local p = ADZ_PI
    local items = {
        "🆔 ID: "..(p.id~="" and p.id or "?"),
        "📝 Name: "..(p.name~="" and p.name or "?"),
        "🏳️ Flag: "..(p.flag~="" and p.flag or "?"),
        "💰 Coins: "..p.coins, "🔄 Neck: "..p.neck,
        "⬇️ Backflip: "..p.back, "⬆️ Frontflip: "..p.front,
        string.format("📏 Distance: %.0f", p.dist),
        "💎 Gems: "..p.gems, "🏁 Matches: "..p.matches, "🏆 Wins: "..p.wins,
        string.format("⭐ Legend: %.0f", p.legend), "👆 Clicks: "..p.clicks,
        "🎯 ChalID: "..(p.chal~="" and p.chal or "?"),
        "👥 TeamID: "..(p.team~="" and p.team or "?"),
        "🆔 GUID: "..(p.guid~="" and p.guid or "?"),
        "🔗 WinLink: "..p.winLink, "🎮 WinGame: "..p.winGame,
        "🎉 EvPoints: "..p.evPoints, "🎫 EvTickets: "..p.evTk,
        "🎯 EvJoin: "..p.evJoin, "📊 EvScore: "..p.evScore, "✅ EvDone: "..p.evDone,
        "📱 Device: "..(p.device~="" and p.device or "?"),
        "🤖 Android: "..(p.android~="" and p.android or "?"),
        "📅 Month: "..(p.month~="" and p.month or "?"),
        string.format("👑 King: %.0f", p.king), "💠 Shard: "..p.shard,
        "🎟️ BlueTicket: "..p.blueTk, "🎟️ Special: "..p.special,
        "🏠 GarageLv: "..p.garage, string.format("🏔️ AdvRank: %.2f", p.advRank),
        "☁️ CloudID: "..(p.cloud~="" and p.cloud or "?"),
        "🪙 AdvToken: "..p.advTk, "🎟️ CommTicket: "..p.comm,
        "🚗 FleetTicket: "..p.fleet, "🎭 Fake Legend + Fake King",
        "🔄 TaskRefresh: "..p.task, "🔁 Reload Data", "⬅️ Quay lại"
    }
    local c = gg.choice(items, nil, "👤 PLAYER DATA")
    if not c or c == 40 then return MainMenu() end
    if c == 39 then ADZ_ReadPlayer(); return ADZ_PlayerMenu() end
    ADZ_PlayerEdit(c); ADZ_PlayerMenu()
end

-- ═══════════════════════════════════════════════════════════════
--  SUPER PARTS CUSTOM
-- ═══════════════════════════════════════════════════════════════
local P_NAMES = {
    "Afterburner Burst","Afterburner TopSpeed","Afterburner Accel","Afterburner Max","Afterburner Fuel",
    "AirCtrl Power","AirCtrl Aero","AirCtrl Curve","AirCtrl AngVel",
    "CoinBoost TopSpeed","CoinBoost Dur","CoinBoost EffDur","CoinBoost Impulse","CoinBoost Max",
    "CoinMagnet Force","CoinMagnet Radius",
    "FlipBoost Burst","FlipBoost Dur","FlipBoost EffDur","FlipBoost Accel",
    "FuelBoost Burst","FuelBoost Dur","FuelBoost EffDur","FuelBoost Impulse","FuelBoost Accel",
    "FuelMagnet Force","FuelMagnet Radius",
    "FumeBoost Burst","FumeBoost Accel",
    "Glide Burst","Glide Dur","Glide EffDur","Glide Accel",
    "HvyW Weight","HvyW AttachHP","HvyW AccelOff","HvyW COM","HvyW PartMass","HvyW CollMass","HvyW Damage",
    "Jump Burst","Jump EffDur","Jump Impulse",
    "Magnet Radius","Magnet Force",
    "Nitro Impulse","Nitro TopSpeed","Nitro EffDur","Nitro Max",
    "PerfLanding Impulse","PerfLanding Dur",
    "PerfStart Burst","PerfStart Dur","PerfStart EffDur","PerfStart Accel",
    "Rollcage HP","Rollcage AttachHP",
    "Airbrake Downforce","Airbrake AttachHP",
    "Thrusters Burst","Thrusters Fuel","Thrusters Power",
    "Turbo TopSpeed","Turbo Impulse","Turbo EffDur","Turbo Max",
    "Wheelie Burst","Wheelie Dur","Wheelie EffDur","Wheelie Accel","Wheelie Hold",
    "Winter SnowGrip","Winter Grip","Winter Fric1","Winter Fric2"
}
local P_VALS = {
    {42.5,75},{2.5,3.5},{42.5,75},{2.5,3.5},{3,3},
    {13,20},{1,1},{0,0.25},{1.3,2},
    {8,20},{0.5,1},{0.5,1},{2,3},{7.5,10},
    {20,35},{5,15},
    {250,400},{0.5,1},{0.5,1},{250,400},
    {400,400},{0.5,1},{0.5,1},{8,8},{400,400},
    {200,200},{20,35},
    {250,450},{250,450},
    {100,200},{1.5,2.5},{1.5,2.5},{50,150},
    {81,160},{0.164,0.2},{0.039,0.075},{-0.186,-0.4},{1.214,3},{35,100},{171,350},
    {500,1000},{0.5,0.5},{0.45,0.65},
    {20,35},{5,15},
    {700,800},{0.5,1.5},{1,1.5},{700,800},
    {300,400},{0.5,1.5},
    {45,70},{2.5,2.5},{2.5,2.5},{45,70},
    {300,400},{0.5,1},
    {83,350},{0.5,1},
    {50,75},{4,10},{2.5,2.5},
    {50,75},{2,2},{2,2},{2.1,2.1},
    {50,150},{0.5,1.5},{1,1.5},{50,400},{15,100},
    {0.5,4},{0.15,1},{0.5,1.5},{0.5,1.5}
}
local _spData = nil
local function ADZ_ScanParts()
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("h 14 46 55 45 4C 20 42 4F 4F 53 54 00", gg.TYPE_BYTE)
    gg.refineNumber("20", gg.TYPE_BYTE)
    local rs = gg.getResults(gg.getResultsCount()); local fb
    for _, v in ipairs(rs) do
        if gg.getValues({{address=v.address-0x30,flags=gg.TYPE_DWORD}})[1].value == 1702192680 then
            fb = v.address; break
        end
    end
    gg.clearResults()
    if not fb then return nil end
    local p1 = gg.getValues({{address=fb+0xB0,flags=gg.TYPE_QWORD}})[1].value
    local cdp = gg.getValues({{address=p1,flags=gg.TYPE_QWORD}})[1].value
    gg.searchNumber(cdp, gg.TYPE_QWORD)
    local all = gg.getResults(gg.getResultsCount()); gg.clearResults()
    local out = {}
    for _, r in ipairs(all) do
        if gg.getValues({{address=r.address+0x8,flags=gg.TYPE_DWORD}})[1].value ~= 1101004800 then
            out[#out+1] = {address=r.address,
                minL=gg.getValues({{address=r.address+0xC,flags=gg.TYPE_DWORD}})[1].value,
                maxL=gg.getValues({{address=r.address+0x10,flags=gg.TYPE_DWORD}})[1].value}
        end
    end
    return out
end
local function ADZ_ApplyPart(idx, val)
    _spData = _spData or ADZ_ScanParts()
    if not _spData then gg.alert("❌ Scan parts fail!"); return end
    local pair = P_VALS[idx]; if not pair then return end
    local mul = (pair[2]-pair[1])/(val-pair[1])+1.0
    local s1 = tonumber(yj.floatToDec(pair[1]) or 0)
    local s2 = tonumber(yj.floatToDec(pair[2]) or 0)
    local n = 0
    for _, d in ipairs(_spData) do
        if d.minL==s1 and d.maxL==s2 then
            gg.setValues({{address=d.address+0x8,flags=gg.TYPE_FLOAT,value=mul}})
            n = n+1
        end
    end
    gg.toast("✅ "..P_NAMES[idx].." = "..val.." ("..n..")")
end
function ADZ_SuperPartsMenu()
    local items = {}
    for i, n in ipairs(P_NAMES) do
        items[i] = string.format("%2d. %s [%s→%s]", i, n, P_VALS[i][1], P_VALS[i][2])
    end
    items[#items+1] = "♾️ Infinite Nitro (in-game)"
    items[#items+1] = "🔄 Reload parts"
    items[#items+1] = "⬅️ Quay lại"
    local c = gg.choice(items, nil, "🔩 SUPER PARTS — chọn thông số")
    if not c or c == #items then return MainMenu() end
    if c == #items - 2 then
        gg.clearResults(); gg.setRanges(RANGE_VALUE)
        gg.searchNumber("h 00 00 80 BF 00 00 80 BF CD CC CC 3D", gg.TYPE_BYTE)
        local r = gg.getResults(1)
        if #r == 0 then gg.alert("❌ Nitro not found!"); return ADZ_SuperPartsMenu() end
        local a = r[1].address
        local x = gg.prompt({"Nitro value:"},{"5"},{"number"})
        if x then
            gg.addListItems({
                {address=a+0x3C,flags=gg.TYPE_FLOAT,value=tonumber(x[1]),freeze=true},
                {address=a+0x40,flags=gg.TYPE_FLOAT,value=tonumber(x[1]),freeze=true}})
            gg.clearResults()
        end
        return ADZ_SuperPartsMenu()
    elseif c == #items - 1 then
        _spData = nil; gg.toast("🔄 Reloaded"); return ADZ_SuperPartsMenu()
    end
    local x = gg.prompt({P_NAMES[c].."\nGiá trị mới:"},{tostring(P_VALS[c][2])},{"number"})
    if x then ADZ_ApplyPart(c, tonumber(x[1])) end
    ADZ_SuperPartsMenu()
end

-- ═══════════════════════════════════════════════════════════════
--  DOWNFORCE
-- ═══════════════════════════════════════════════════════════════
local function ADZ_ApplyDownforce(value)
    value = tonumber(value)
    if not value or value < -100 or value > 100 then
        gg.alert("❌ Giá trị downforce phải nằm trong khoảng -100 đến 100.")
        return false
    end
    gg.clearResults()
    gg.setRanges(gg.REGION_C_ALLOC)
    gg.searchNumber("Q 00 00 00 00 00 00 C8 42 00 00 20 41 00 00 00 00", gg.TYPE_BYTE)
    if gg.getResultsCount() > 0 then
        gg.refineNumber("-56", gg.TYPE_BYTE)
    end
    local count = gg.getResultsCount()
    if count == 0 then
        gg.clearResults()
        gg.toast("❌ Không tìm thấy downforce! Vào Garage, chọn một xe rồi thử lại.")
        return false
    end
    local res = gg.getResults(count)
    local mods = {}
    for _, v in ipairs(res) do
        mods[#mods + 1] = {
            address = v.address - 0x46,
            flags = gg.TYPE_FLOAT,
            value = value
        }
    end
    local ok = pcall(gg.setValues, mods)
    gg.clearResults()
    if not ok then
        gg.alert("❌ Không thể ghi giá trị downforce. Hãy thử lại trong Garage.")
        return false
    end
    gg.toast("✅ Downforce = " .. tostring(value))
    return true
end
local function ADZ_DownforceMenu()
    local items = {
        "✏️ Tự đặt downforce",
        "-20", "-30", "-40", "-50", "-60", "-70",
        "-80", "-90", "-100", "-110", "-120",
        "♻️ Khôi phục mặc định (-10)",
        "⬅️ Quay lại"
    }
    local c = gg.choice(items, nil, "🛞 Chỉnh lực ép xuống (Downforce)")
    if not c or c == 14 then return MainMenu() end
    if c == 1 then
        local inp = gg.prompt({"Downforce [-100;100]:"}, {"-10"}, {"number"})
        if inp then ADZ_ApplyDownforce(tonumber(inp[1])) end
    elseif c >= 2 and c <= 12 then
        ADZ_ApplyDownforce(-(20 + (c - 2) * 10))
    elseif c == 13 then
        ADZ_ApplyDownforce(-10)
    end
    return ADZ_DownforceMenu()
end

-- ═══════════════════════════════════════════════════════════════
--  HIDDEN GARAGE BACKGROUND
-- ═══════════════════════════════════════════════════════════════
local function ADZ_UnlockHiddenGarageBg()
    local function patchGroup(searchPattern, refinePattern, replaceValues)
        gg.clearResults()
        gg.setRanges(gg.REGION_C_ALLOC)
        gg.searchNumber(searchPattern, gg.TYPE_DWORD)
        if gg.getResultsCount() == 0 then return 0 end
        if refinePattern then gg.refineNumber(refinePattern, gg.TYPE_DWORD) end
        local n = gg.getResultsCount()
        if n == 0 then return 0 end
        gg.getResults(math.min(n, 1000))
        local edited = gg.editAll(replaceValues, gg.TYPE_DWORD)
        gg.clearResults()
        return tonumber(edited) or n
    end
    local total = 0
    total = total + patchGroup("0;0;4;0;9::17", "0;0;4;0;9", "1;0;1;0;9")
    total = total + patchGroup(
        "0;0;4;0;17;0;1836016152",
        "0;0;4;0;17::17",
        "1;0;1;0;17"
    )
    total = total + patchGroup("0;0;4;0;33::17", "0;0;4;0;33::17", "1;0;1;0;33")
    gg.clearResults()
    if total > 0 then
        gg.toast("✅ Đã áp dụng mở khóa background gara ẩn")
    else
        gg.alert("❌ Không tìm thấy dữ liệu background.\n💡 Hãy vào Garage rồi thử lại; mẫu nhớ có thể khác theo phiên bản game.")
    end
    return MainMenu()
end

