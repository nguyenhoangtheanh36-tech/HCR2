local freeChestsFound = false
local freeChestsOriginal = {}
local function freeChests()
    local choice = gg.choice({"🟢 Bật Free Chests","🔴 Tắt Free Chests","⬅️ Quay lại"},
        nil, "Trạng thái: " .. (freeChestsFound and "🟢 ON" or "🔴 OFF"))
    if not choice or choice == 3 then return MainMenu() end
    if choice == 1 then
        if not freeChestsFound then
            gg.clearResults(); gg.setRanges(gg.REGION_C_DATA)
            gg.searchNumber("0.1", gg.TYPE_FLOAT)
            local count = gg.getResultsCount()
            if count == 0 then gg.alert("❌ Không tìm thấy!"); gg.setRanges(RANGE_VALUE); return end
            local res = gg.getResults(count)
            freeChestsOriginal = gg.getValues(res)
            local nv = {}
            for i, v in ipairs(res) do nv[i] = {address = v.address, flags = v.flags, value = "0"} end
            gg.setValues(nv); freeChestsFound = true
            gg.setRanges(RANGE_VALUE); gg.alert("✅")
        else gg.toast("✅") end
    elseif choice == 2 then
        if freeChestsFound and #freeChestsOriginal > 0 then
            gg.setValues(freeChestsOriginal); freeChestsFound = false
            gg.setRanges(RANGE_VALUE); gg.alert("❌ Đã tắt!")
        else gg.alert("❌ Chưa bật!") end
    end
end

-- ═══════════════════════════════════════════════════════════════
--  FREE PURCHASES
-- ═══════════════════════════════════════════════════════════════
local function freePurchases()
    local c = gg.choice({"▶️ TIẾP TỤC","⬅️ Quay lại"}, nil, "⚠️ Cần kết nối Google Play!\nĐang ở Shop của game?")
    if c ~= 1 then return MainMenu() end
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("7,234,820", gg.TYPE_DWORD)
    local results = gg.getResults(100)
    if #results == 0 then gg.alert("❌ Không tìm thấy! Vào Shop trước."); return end
    for _, v in ipairs(results) do
        gg.clearResults(); gg.searchNumber(v.address, gg.TYPE_QWORD)
        local ptrs = gg.getResults(100)
        for _, vv in ipairs(ptrs) do
            local val = gg.getValues({{address = vv.address + 0x18, flags = 4}})[1].value
            if val > 0 and val < 100 then
                local edits = {}
                for off = 0x18, 0x2C, 4 do
                    table.insert(edits, {address = vv.address + off, flags = 4, value = 0})
                end
                gg.setValues(edits)
            end
        end
    end
    gg.alert("✅")
end

-- ═══════════════════════════════════════════════════════════════
--  ADVENTURE CHEST HACK V1
-- ═══════════════════════════════════════════════════════════════
local advChestV1Found = false
local advChestV1Original = nil
local function advChestHackV1()
    local choice = gg.choice({"🟢 Bật Rising Chest Levels","🔴 Tắt Rising Chest Levels","⬅️ Quay lại"},
        nil, "Trạng thái: " .. (advChestV1Found and "🟢 ON" or "🔴 OFF"))
    if not choice or choice == 3 then return MainMenu() end
    if choice == 1 then
        if not advChestV1Found then
            gg.clearResults(); gg.setRanges(RANGE_VALUE)
            gg.searchNumber("500;500::5", gg.TYPE_DWORD)
            local count = gg.getResultsCount()
            if count == 0 then gg.alert("❌ Không tìm thấy!"); return end
            local res = gg.getResults(count)
            advChestV1Original = gg.getValues(res)
            local edits = {}
            for i, v in ipairs(res) do edits[i] = {address = v.address, flags = v.flags, value = -1} end
            gg.setValues(edits); advChestV1Found = true; gg.alert("✅")
        else gg.alert("✅ Đã bật rồi!") end
    elseif choice == 2 then
        if advChestV1Found then
            gg.setRanges(RANGE_VALUE); gg.setValues(advChestV1Original)
            advChestV1Found = false; gg.alert("❌ Đã tắt!")
        else gg.alert("❌ Chưa bật!") end
    end
end

-- ═══════════════════════════════════════════════════════════════
--  VIP PASS (REAL)
-- ═══════════════════════════════════════════════════════════════
local VIPM = {}
function VIPM.readPtr(a) local v = gg.getValues({{address = a, flags = gg.TYPE_QWORD}}); return (v and v[1]) and v[1].value or 0 end
VIPM._main = nil
function VIPM.mainStatus()
    if VIPM._main then return VIPM._main end
    gg.setVisible(false); gg.clearResults(); gg.clearList()
    gg.setRanges(gg.REGION_C_ALLOC)
    gg.searchNumber("Q 1A 73 74 61 72 74 75 70 5F 63 6F 75", gg.TYPE_BYTE)
    gg.refineNumber("26", gg.TYPE_BYTE)
    local results = gg.getResults(gg.getResultsCount()); gg.clearResults()
    if not results or #results == 0 then return nil end
    for _, v in ipairs(results) do
        local p20 = VIPM.readPtr(v.address + 0x20)
        if p20 ~= 0 then
            local p80 = VIPM.readPtr(p20 + 0x80)
            if p80 ~= 0 then VIPM._main = p80; return p80 end
        end
    end
    return nil
end
local function vipPassFunc()
    local res = gg.prompt({"⭐ Nhập số ngày VIP [1-30]:"}, {30}, {"number"})
    if not res then return end
    local days = math.max(1, math.min(30, tonumber(res[1]) or 30))
    local base = VIPM.mainStatus()
    if not base then gg.toast("❌ Không tìm thấy Base Status!"); return end
    local vipPtr = VIPM.readPtr(base + 0x3A8)
    if vipPtr == 0 then gg.toast("❌ Lỗi Pointer VIP!"); return end
    local vip = vipPtr + 0x10
    local now = os.time(os.date("!*t"))
    gg.setValues({
        {address = vip, flags = gg.TYPE_DWORD, value = 130559},
        {address = vip + 0x4, flags = gg.TYPE_DWORD, value = 81},
        {address = vip + 0x8, flags = gg.TYPE_DWORD, value = now + 86400 * days},
        {address = vip + 0xC, flags = gg.TYPE_DWORD, value = 6},
        {address = vip + 0x10, flags = gg.TYPE_DWORD, value = now},
        {address = vip + 0x14, flags = gg.TYPE_DWORD, value = now},
        {address = vip + 0x18, flags = gg.TYPE_DWORD, value = now},
        {address = vip + 0x1C, flags = gg.TYPE_DWORD, value = 65793},
    })
    local p = VIPM.readPtr(base + 0x2E0)
    if p ~= 0 then
        local it = {address = p + 0x2C, flags = gg.TYPE_DWORD, value = 0, freeze = true}
        gg.setValues({it}); gg.addListItems({it})
    end
    gg.clearResults(); gg.toast("⭐ VIP " .. days .. " ngày!")
end

-- ═══════════════════════════════════════════════════════════════
--  MASTERY & CUPS
-- ═══════════════════════════════════════════════════════════════
local timeCupsResults = nil
local timeCupsActive  = false
local function RemoveMasteryTime()
    local input = gg.prompt(
        {"Enter exact Vehicle Name (case-sensitive)\nExamples:\nHILL CLIMBER, SCOOTER, BUS, HILL CLIMBER Mk2, TRACTOR,\nMOTOCROSS, DUNE BUGGY, SPORTS CAR, MONSTER TRUCK, PICKUP TRUCK,\nCHOPPER, MINI TANK, LOWRIDER, SNOWMOBILE, MONOWHEEL, BEAST,\nRALLY CAR, FORMULA, MUSCLE CAR, RACING TRUCK, HOT ROD,\nELECTRIC CAR, SUPERBIKE, LAMBORGHINI, MOONLANDER, ROCK BOUNCER,\nHOVERBIKE, RAIDER, GLIDER, TRUSTY, ATV, SUPER OFFROAD, STOCK CAR"},
        {""}, {"text"})
    if not input or not input[1] or input[1] == "" then return end
    local name = input[1]
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber(":" .. name, gg.TYPE_BYTE)
    local allResults = gg.getResults(gg.getResultsCount())
    if #allResults == 0 then gg.alert("❌ No results for: " .. name .. "\nCheck exact capitalization."); return end
    local targetAddresses = {}
    for _, res in ipairs(allResults) do
        table.insert(targetAddresses, { address = res.address + 0xEF, flags = gg.TYPE_DWORD })
    end
    gg.loadResults(targetAddresses)
    gg.refineNumber("1~5", gg.TYPE_DWORD)
    local unlocked = gg.getResults(gg.getResultsCount())
    if #unlocked == 0 then gg.alert("❌ No mastery data found for this vehicle."); return end
    local patch = {}
    for _, r in ipairs(unlocked) do
        table.insert(patch, {address = r.address + 0x150, flags = gg.TYPE_DWORD, value = 1064972046})
        table.insert(patch, {address = r.address + 0x154, flags = gg.TYPE_DWORD, value = 760095363})
        table.insert(patch, {address = r.address + 0x158, flags = gg.TYPE_DWORD, value = -98777962})
        table.insert(patch, {address = r.address + 0x15C, flags = gg.TYPE_DWORD, value = 1263588797})
    end
    gg.setValues(patch); gg.clearResults()
    gg.alert("✅ Mastery time removed for: " .. name .. "\n\nTap the Mastery logo multiple times to complete!")
end
local function SetCupsCountdown()
    local input = gg.prompt({"Set Cups Countdown (seconds)\nAllowed: 0 – 10"}, {"3"}, {"number"})
    if not input then return end
    local val = tonumber(input[1])
    if not val or val < 0 or val > 10 then
        gg.alert("❌ Invalid input! Enter a number between 0 and 10.")
        return SetCupsCountdown()
    end
    if not timeCupsActive or not timeCupsResults then
        gg.clearResults(); gg.setRanges(gg.REGION_C_BSS)
        gg.searchNumber("3", gg.TYPE_FLOAT)
        local count = gg.getResultsCount()
        if count == 0 then gg.alert("❌ No results found in C_BSS."); gg.setRanges(RANGE_VALUE); return end
        timeCupsResults = gg.getResults(count); timeCupsActive  = true
    end
    local newValues = {}
    for i, res in ipairs(timeCupsResults) do
        newValues[i] = { address = res.address, flags = gg.TYPE_FLOAT, value = val }
    end
    gg.setValues(newValues); gg.setRanges(RANGE_VALUE)
    gg.alert("✅ Cups Countdown set to " .. val .. " seconds")
end
local function MasteryCupsMenu()
    while true do
        local c = gg.choice({
            "⏲️ Remove Mastery Time",
            "⏱️ Set Countdown for Cups",
            "⬅️ Quay lại",
        }, nil, "🕹️ Mastery & Cups")
        if not c or c == 3 then return MainMenu() end
        if c == 1 then RemoveMasteryTime()
        elseif c == 2 then SetCupsCountdown() end
    end
end

-- ═══════════════════════════════════════════════════════════════
--  EVENT MENU
-- ═══════════════════════════════════════════════════════════════
local function EventMenu()
    if not checkGameStatus() then return end
    local choice = gg.choice({
        "🛒 Free Purchases (Event)",
        "💎 Add Currency (Coins/Gems)",
        "⬅️ Quay lại"
    }, nil, "🎉 Làm việc trong Event tab của game")
    if not choice or choice == 3 then return end
    if choice == 1 then
        gg.clearResults(); gg.setRanges(gg.REGION_C_ALLOC)
        gg.searchNumber("60;600;150", gg.TYPE_FLOAT)
        if gg.getResultsCount() == 0 then gg.alert("❌"); return end
        gg.editAll(0, gg.TYPE_FLOAT); gg.clearResults()
        gg.alert("✅ Đã bật!\nThoát Event tab rồi vào lại.")
    elseif choice == 2 then
        local cur = gg.prompt({"Chọn (1=Coins, 2=Gems):","Số lượng:"}, {1, 50000}, {"number","number"})
        if not cur then return end
        local ctype = tonumber(cur[1]) or 1
        local amount = tonumber(cur[2]) or 50000
        local addr = BaseGameStatus + 0x4F4
        if ctype == 2 then addr = BaseGameStatus + 0x4F8 end
        gg.setValues({{address = addr, flags = gg.TYPE_DWORD, value = amount}})
        gg.alert("✅ Đã set currency " .. ctype .. " = " .. amount)
    end
end

-- ═══════════════════════════════════════════════════════════════
--  TEAM EVENT
-- ═══════════════════════════════════════════════════════════════
local TE_apiUrl = "https://api.github.com/repos/anhdepzai360/HILL-CLIMB-RACING-2/contents/Gamestartvehicle.lua"
local TE = {
    VerifyRetryCount=0x11F, VerifyMatchmakingReq=0x123, VerifyUnknown3=0x127,
    StartServerTimestamp=0x12B, StartClientTimestamp=0x12F, EndEventTimestamp=0x133,
    VerifyTeamTicketJoin=0x13F, VerifyTicketRefillBase=0x147, VerifyUnknown6=0x14B,
    VerifyRetryLimit=0x14F, VerifyRetryDisableFlag=0x153,
    VerifyTeamDurationStart=0x1FB, VerifyTeamDurationEnd=0x1FF,
    EditMatchmakingReq=0x123, EditTeamTicketJoin=0x13F, EditTicketRefill=0x147,
    EditRetryDisable=0x157, EditTeamDurationStart=0x1FB, EditTeamDurationEnd=0x1FF,
    SetVehicleLimit1=0x437, SetVehicleLimit2=0x43F, SetVehicleLimit3=0x447,
    AllowVehicleList1=0x44F, AllowVehicleList2=0x457, AllowVehicleList3=0x45F,
    AnalyzeGameMode=0x4DF,
    EventScoreCheck1=0x1B0, EventScoreCheck2=0x1C8, EventScoreCheck3=0x1E0,
}
local TE_VerifyPatterns = {
    {offset=TE.VerifyRetryCount, expected=10},{offset=TE.VerifyMatchmakingReq, expected=5},
    {offset=TE.VerifyUnknown3, expected=3},{offset=TE.VerifyTeamTicketJoin, expected=1},
    {offset=TE.VerifyTicketRefillBase, expected=14400},{offset=TE.VerifyUnknown6, expected=2},
    {offset=TE.VerifyRetryLimit, expected=50},{offset=TE.VerifyRetryDisableFlag, expected=1},
    {offset=TE.VerifyTeamDurationStart, expected=172800},{offset=TE.VerifyTeamDurationEnd, expected=172800},
}
local TE_History = {}
local TE_DurationInput = nil
local TE_VehicleCache = { base = nil, limitBase = nil, timestamp = 0 }

local function TE_readOne(addr, flags)
    if not addr or type(addr) ~= "number" then return nil end
    local v = gg.getValues({{address = addr, flags = flags}})
    return (v and v[1]) and v[1].value or nil
end
local function TE_safeAddr(addr)
    if not addr or type(addr) ~= "number" or addr == 0 then return nil end
    return addr
end
local function TE_safeRead(addr, flags)
    addr = TE_safeAddr(addr)
    if not addr then return nil end
    return TE_readOne(addr, flags)
end
local function TE_safeAdd(a, b)
    if not a or not b or type(a) ~= "number" or type(b) ~= "number" then return nil end
    return a + b
end
local function TE_verifyBase(base, editedValues)
    for _, pat in ipairs(TE_VerifyPatterns) do
        local cur = TE_readOne(base + pat.offset, gg.TYPE_DWORD)
        if cur == nil then return false end
        if cur ~= pat.expected then
            if not (editedValues and editedValues[pat.offset] ~= nil and cur == editedValues[pat.offset]) then
                return false
            end
        end
    end
    return true
end
local function TE_ensureVehicleList()
    if type(GameStatusVehicles) == "table" and type(GameStatusVehicles[1]) == "table" and type(GameStatusVehicles[2]) == "table" then
        return true
    end
    gg.toast("Đang tải danh sách xe Team Event...")
    local ok, res = pcall(function() return gg.makeRequest(TE_apiUrl) end)
    if ok and res and res.code == 200 and res.content then
        local block = res.content:match("(GameStatusVehicles%s*=%s*%b{})")
        if block then
            local fn = load(block)
            if fn and pcall(fn) and type(GameStatusVehicles) == "table" then
                gg.toast("✅ Đã tải GameStatusVehicles")
                return true
            end
        end
    end
    gg.alert("❌ Không tải được danh sách xe (GameStatusVehicles)!")
    return false
end
local function TE_getServerTime()
    local sources = {
        { url = "https://timeapi.io/api/Time/current/zone?timeZone=UTC",
          pattern = '"secondsSinceEpoch"%s*:%s*(%d+)' },
        { url = "https://worldtimeapi.org/api/timezone/Etc/UTC",
          pattern = '"unixtime"%s*:%s*(%d+)' },
        { url = "https://currentmillis.com/time/minutes-since-unix-epoch.php",
          pattern = '(%d+)', multiplier = 60 },
    }
    for _, src in ipairs(sources) do
        local ok, res = pcall(function() return gg.makeRequest(src.url) end)
        if ok and res and res.code == 200 and res.content then
            local raw = res.content:match(src.pattern)
            if raw then
                local ts = tonumber(raw)
                if ts then return ts * (src.multiplier or 1) end
            end
        end
    end
    return os.time()
end
local function TE_fmtCountdown(secs)
    secs = math.abs(math.floor(secs))
    local d = math.floor(secs / 86400)
    local h = math.floor((secs % 86400) / 3600)
    local m = math.floor((secs % 3600) / 60)
    local s = secs % 60
    if d > 0 then return string.format("%dd %02dh %02dm %02ds", d, h, m, s) end
    if h > 0 then return string.format("%02dh %02dm %02ds", h, m, s) end
    return string.format("%02dm %02ds", m, s)
end
local function TE_localFmt(ts)
    if not ts or ts == 0 then return "⚫ Not Set" end
    return os.date("%Y-%m-%d  %I:%M:%S %p", ts) .. "  (" .. os.date("%Z") .. ")"
end
local function TE_fmtStatus(ts, now, isEnd)
    if not ts or ts == 0 then return "⚫ Not Set" end
    local diff = ts - now
    if isEnd then
        if diff > 0 then return "⌛ Ends in  " .. TE_fmtCountdown(diff) end
        return "⛔ Already Ended"
    else
        if diff > 0 then return "⏳ Starts Later  →  " .. TE_fmtCountdown(diff) end
        if diff == 0 then return "🔴 Starting Now" end
        return "✅ Started  " .. TE_fmtCountdown(-diff) .. " ago"
    end
end
local function TE_promptTimestampValue(base, readOffset, now, isEnd)
    local cur = TE_readOne(base + readOffset, gg.TYPE_DWORD) or 0
    local t   = os.date("*t", cur > 0 and cur or now)
    local h12 = t.hour % 12
    if h12 == 0 then h12 = 12 end
    local isPM = os.date("*t", now).hour >= 12
    local inp = gg.prompt(
        {
            "Unix Value (0 = remove)",
            "Day [1;31]",
            "Month [1;12]",
            "Year [2020;2030]",
            "Hour [1;12]",
            "Min [1;59]",
            "Sec [1;59]",
            "☑ Check if you want PM",
        },
        {
            tostring(cur),
            tostring(t.day),
            tostring(t.month),
            tostring(t.year),
            tostring(h12),
            tostring(t.min),
            tostring(t.sec),
            isPM,
        },
        {
            "number",
            "number","number","number",
            "number","number","number",
            "checkbox",
        }
    )
    if not inp then gg.toast("Cancelled"); return nil end
    local newTs
    local rawIn = tonumber(inp[1])
    if rawIn ~= nil and rawIn ~= cur then
        newTs = math.floor(rawIn)
    else
        local d   = tonumber(inp[2])
        local mo  = tonumber(inp[3])
        local y   = tonumber(inp[4])
        local h   = tonumber(inp[5])
        local mi  = tonumber(inp[6])
        local se  = tonumber(inp[7])
        local isPM2 = inp[8] or false
        if not (d and mo and y and h and mi and se) then
            gg.toast("⚠️ Invalid input"); return nil
        end
        local h24 = h % 12
        if isPM2 then h24 = h24 + 12 end
        newTs = os.time({ year=y, month=mo, day=d, hour=h24, min=mi, sec=se })
    end
    if newTs == nil or newTs == cur then gg.toast("⚠️ No change"); return nil end
    if newTs == 0 then
        local c = gg.prompt({"⚠️ Set to 0?"}, {false}, {"checkbox"})
        if not c or not c[1] then gg.toast("Cancelled"); return nil end
    end
    if newTs > 0 then
        local diff = newTs - now
        if diff > 0 then
            if isEnd then
                gg.toast("⌛ Event will end in " .. TE_fmtCountdown(diff))
            else
                gg.toast("⏳ Will start later →  " .. TE_fmtCountdown(diff))
            end
        end
    end
    return newTs
end
local function TE_editTimestampBlock(base, offset, label, now, isEnd)
    local newTs = TE_promptTimestampValue(base, offset, now, isEnd)
    if newTs == nil then return end
    local ok = pcall(function()
        gg.setValues({{ address = base + offset, flags = gg.TYPE_DWORD, value = newTs }})
    end)
    gg.toast(ok and "✅ Set" or "❌ Write failed")
end
local function TE_editTimestampDual(base, offsets, label, now, isEnd)
    local newTs = TE_promptTimestampValue(base, offsets[1], now, isEnd)
    if newTs == nil then return end
    local batch = {}
    for _, off in ipairs(offsets) do
        table.insert(batch, { address = base + off, flags = gg.TYPE_DWORD, value = newTs })
    end
    local ok = pcall(function() gg.setValues(batch) end)
    gg.toast(ok and "✅ Set" or "❌ Write failed")
end
local function TE_showTimestampEditor(base)
    gg.toast("Fetching server time...")
    local now    = TE_getServerTime()
    local sStart = TE_readOne(base + TE.StartServerTimestamp, gg.TYPE_DWORD) or 0
    local eEnd   = TE_readOne(base + TE.EndEventTimestamp, gg.TYPE_DWORD) or 0
    local menu = gg.prompt(
        {
            "🌐Current Time Now: " .. TE_localFmt(now) .. "\n🟢 Start: " .. TE_localFmt(sStart) .. "\n" .. TE_fmtStatus(sStart, now, false),
            "🔴 End: " .. TE_localFmt(eEnd) .. "\n" .. TE_fmtStatus(eEnd, now, true),
            "⚫ Remove All 3 Timestamps",
        },
        { false, false, false },
        { "checkbox", "checkbox", "checkbox" }
    )
    if not menu then return end
    if menu[3] then
        local c = gg.prompt({ "⚠️ Remove event from game event list?\nAll 3 timestamps → 0" }, { false }, { "checkbox" })
        if c and c[1] then
            pcall(function()
                gg.setValues({
                    { address = base + TE.StartServerTimestamp, flags = gg.TYPE_DWORD, value = 0 },
                    { address = base + TE.StartClientTimestamp, flags = gg.TYPE_DWORD, value = 0 },
                    { address = base + TE.EndEventTimestamp, flags = gg.TYPE_DWORD, value = 0 },
                })
            end)
            gg.toast("⚫ Event removed from list")
        end
        return
    end
    if menu[1] then
        TE_editTimestampDual(base, { TE.StartServerTimestamp, TE.StartClientTimestamp }, "Start Time", now, false)
    end
    if menu[2] then
        TE_editTimestampBlock(base, TE.EndEventTimestamp, "End Time", now, true)
    end
end
local function TE_runJudge0(sourceCode, label)
    local function jsonEscape(str)
        return str:gsub("\\", "\\\\"):gsub("\n", "\\n"):gsub("\"", "\\\"")
    end
    local body = string.format('{"language_id":64,"source_code":"%s"}', jsonEscape(sourceCode))
    local headers = { ["Content-Type"] = "application/json", ["Accept"] = "application/json" }
    local res = gg.makeRequest("https://ce.judge0.com/submissions?wait=true", headers, body, "POST")
    if res and (res.code == 201 or res.code == 200) then
        local stdout = res.content:match('"stdout"%s*:%s*"([^"]*)"')
        stdout = stdout and stdout:gsub("\\n", "\n") or res.content
        return stdout:gsub("%z", "")
    end
    return nil, "Error or no response for " .. tostring(label)
end
local function TE_searchEvent()
    local input = gg.prompt({"Tên Event (VD: :Hooked on a Wheelin'):"}, {""}, {"text"})
    if not input or input[1] == "" then gg.toast("⚠️ Trống!"); return end
    local label = input[1]; local len = #label
    local word = label:match("^(%S+)") or label
    local firstChar = label:sub(1, 1)
    gg.clearResults(); gg.setVisible(false); gg.setRanges(RANGE_VALUE)
    gg.searchNumber(":" .. label, gg.TYPE_BYTE)
    gg.refineNumber(":" .. word, gg.TYPE_BYTE)
    gg.refineNumber(":" .. firstChar, gg.TYPE_BYTE)
    local cnt = gg.getResultsCount()
    local refineResults = gg.getResults(cnt)
    TE_History[label] = TE_History[label] or {results={}, verified={}, is_enabled=false}
    local added = 0
    if cnt == 0 then gg.toast("❌ Không tìm thấy!"); return end
    if len <= 23 then
        for _, r in ipairs(refineResults) do
            if not TE_History[label].verified[r.address] then
                if TE_verifyBase(r.address, nil) then
                    TE_History[label].verified[r.address] = true
                    TE_History[label].results[#TE_History[label].results+1] = r
                    added = added + 1
                end
            end
        end
        gg.clearResults(); gg.toast("✅ Added " .. added .. " cho: " .. label); return
    end
    for _, rr in ipairs(refineResults) do
        local stringAddress = rr.address
        gg.clearResults(); gg.setRanges(RANGE_VALUE)
        gg.searchNumber(stringAddress, gg.TYPE_QWORD)
        local pCount = gg.getResultsCount()
        if pCount > 0 then
            for _, p in ipairs(gg.getResults(pCount)) do
                local base = p.address - 0xF
                local checkAddr = p.address - 0x10
                local v = gg.getValues({{address = checkAddr, flags = gg.TYPE_DWORD}})
                if v and v[1] and v[1].value >= 0 and v[1].value <= 100 then
                    if not TE_History[label].verified[base] then
                        if TE_verifyBase(base, nil) then
                            TE_History[label].verified[base] = true
                            TE_History[label].results[#TE_History[label].results+1] = {address = base}
                            added = added + 1
                        end
                    end
                end
            end
        end
    end
    gg.toast("✅ Pointer-verified " .. added .. " cho: " .. label)
    gg.clearResults()
end
local function TE_applyEdits(base, selectedEdits, storeOriginal)
    local batch, originals = {}, {}
    for _, idx in ipairs(selectedEdits) do
        if idx == 6 then
            TE_showTimestampEditor(base)
        elseif idx == 1 then
            if storeOriginal then
                local o = TE_readOne(base + TE.EditMatchmakingReq, gg.TYPE_DWORD)
                if o then originals[#originals+1] = {address=base+TE.EditMatchmakingReq, flags=gg.TYPE_DWORD, value=o} end
            end
            batch[#batch+1] = {address=base+TE.EditMatchmakingReq, flags=gg.TYPE_DWORD, value=1}
        elseif idx == 2 then
            if storeOriginal then
                local o = TE_readOne(base + TE.EditTeamTicketJoin, gg.TYPE_DWORD)
                if o then originals[#originals+1] = {address=base+TE.EditTeamTicketJoin, flags=gg.TYPE_DWORD, value=o} end
            end
            batch[#batch+1] = {address=base+TE.EditTeamTicketJoin, flags=gg.TYPE_DWORD, value=0}
        elseif idx == 3 then
            local orig = TE_readOne(base + TE.EditTicketRefill, gg.TYPE_DWORD)
            if orig then
                gg.setValues({{address=base+TE.EditTicketRefill, flags=gg.TYPE_DWORD, value=0}})
                gg.sleep(300)
                gg.setValues({{address=base+TE.EditTicketRefill, flags=gg.TYPE_DWORD, value=orig}})
            end
        elseif idx == 4 then
            if storeOriginal then
                local o = TE_readOne(base + TE.EditRetryDisable, gg.TYPE_DWORD)
                if o then originals[#originals+1] = {address=base+TE.EditRetryDisable, flags=gg.TYPE_DWORD, value=o} end
            end
            batch[#batch+1] = {address=base+TE.EditRetryDisable, flags=gg.TYPE_DWORD, value=-1}
        elseif idx == 5 then
            if not TE_DurationInput then
                local ui = gg.prompt({"Duration (HOURS) [1;48]:"}, {"1"}, {"number"})
                if not ui then return false end
                TE_DurationInput = tonumber(ui[1]) or 1
            end
            local fv = 3600 * TE_DurationInput
            for _, off in ipairs({TE.EditTeamDurationStart, TE.EditTeamDurationEnd}) do
                if storeOriginal then
                    local o = TE_readOne(base + off, gg.TYPE_DWORD)
                    if o then originals[#originals+1] = {address=base+off, flags=gg.TYPE_DWORD, value=o} end
                end
                batch[#batch+1] = {address=base+off, flags=gg.TYPE_DWORD, value=fv}
            end
        end
    end
    if #batch > 0 then if not pcall(function() gg.setValues(batch) end) then return false end end
    return true, originals
end
local function TE_enableEvent()
    if not next(TE_History) then gg.toast("⚠️ Chưa search event!"); return end
    local labels = {}
    for label, _ in pairs(TE_History) do labels[#labels+1] = label end
    local eventPrompt = gg.prompt(labels, {}, (function()
        local t = {}; for _ = 1, #labels do t[#t+1] = "checkbox" end; return t
    end)())
    if not eventPrompt then return end
    local editNames = {
        "Matchmaking (1 player)","Team ticket unlimited","Refill Tickets [T-E]",
        "Retry Disable","Duration [Leaders]","Timestamp Editor"
    }
    local editPrompt = gg.prompt(editNames, {}, {"checkbox","checkbox","checkbox","checkbox","checkbox","checkbox"})
    if not editPrompt then return end
    local sel = {}
    for k, v in pairs(editPrompt) do if v then sel[#sel+1] = k end end
    if #sel == 0 then gg.toast("⚠️ Không chọn edits!"); return end
    local editedTable = {}
    for _, idx in ipairs(sel) do
        if idx == 1 then editedTable[TE.EditMatchmakingReq] = 1
        elseif idx == 2 then editedTable[TE.EditTeamTicketJoin] = 0
        elseif idx == 4 then editedTable[TE.EditRetryDisable] = -1
        elseif idx == 5 then
            local fv = 3600 * (TE_DurationInput or 1)
            editedTable[TE.EditTeamDurationStart] = fv
            editedTable[TE.EditTeamDurationEnd] = fv
        end
    end
    for i, isSelected in ipairs(eventPrompt) do
        if isSelected then
            local label = labels[i]; local hist = TE_History[label]; local cnt = 0
            hist.originalValues = hist.originalValues or {}
            for _, r in ipairs(hist.results) do
                local ok, origs = TE_applyEdits(r.address, sel, true)
                if ok and TE_verifyBase(r.address, editedTable) then
                    cnt = cnt + 1
                    if not hist.originalValues[r.address] then hist.originalValues[r.address] = origs end
                end
            end
            hist.is_enabled = cnt > 0
            gg.toast(string.format("✅ Enabled %d/%d cho \"%s\"", cnt, #hist.results, label))
        end
    end
    gg.clearResults(); gg.clearList()
end
local function TE_disableEvent()
    if not next(TE_History) then gg.toast("⚠️ Chưa search event!"); return end
    local labels = {}
    for label, entry in pairs(TE_History) do if entry.is_enabled then labels[#labels+1] = label end end
    if #labels == 0 then gg.toast("❌ Không có event nào bật!"); return end
    local sel = gg.prompt(labels, {}, (function()
        local t = {}; for _ = 1, #labels do t[#t+1] = "checkbox" end; return t
    end)())
    if not sel then return end
    for i, isSelected in ipairs(sel) do
        if isSelected then
            local label = labels[i]; local hist = TE_History[label]
            if hist.originalValues then
                for _, vals in pairs(hist.originalValues) do
                    if vals and #vals > 0 then pcall(function() gg.setValues(vals) end) end
                end
                hist.originalValues = nil
            else
                for _, r in ipairs(hist.results) do
                    gg.setValues({
                        {address=r.address+TE.EditMatchmakingReq, flags=gg.TYPE_DWORD, value=5},
                        {address=r.address+TE.EditTeamTicketJoin, flags=gg.TYPE_DWORD, value=1},
                        {address=r.address+TE.EditRetryDisable, flags=gg.TYPE_DWORD, value=1},
                        {address=r.address+TE.EditTeamDurationStart, flags=gg.TYPE_DWORD, value=172800},
                        {address=r.address+TE.EditTeamDurationEnd, flags=gg.TYPE_DWORD, value=172800},
                    })
                end
            end
            if hist.vehicleOriginals then
                for _, vals in pairs(hist.vehicleOriginals) do
                    if vals and #vals > 0 then pcall(function() gg.setValues(vals) end) end
                end
                hist.vehicleOriginals = nil
            end
            hist.is_enabled = false
            gg.toast("⚠️ Disabled " .. label)
        end
    end
end
local function TE_showLogs()
    if not next(TE_History) then gg.alert("⚠️ Chưa có history!"); return end
    local lines = {}
    for label, h in pairs(TE_History) do
        lines[#lines+1] = string.format("%s: %d entry [%s]", label, #h.results, h.is_enabled and "✅" or "❌")
    end
    gg.alert(table.concat(lines, "\n"))
end
local function TE_allowVehiclesInExisting()
    if not next(TE_History) then gg.toast("⚠️ Chưa search event!"); return end
    if not TE_ensureVehicleList() then return end
    local labels = {}; for label, _ in pairs(TE_History) do labels[#labels+1] = label end
    local pTypes = {}; for _ in ipairs(labels) do table.insert(pTypes, "checkbox") end
    local eventPrompt = gg.prompt(labels, {}, pTypes)
    if not eventPrompt then return end
    local vehicleNames, vehicleData = GameStatusVehicles[1], GameStatusVehicles[2]
    local vTypes = {}; for _ in ipairs(vehicleNames) do table.insert(vTypes, "checkbox") end
    local selected = gg.prompt(vehicleNames, {}, vTypes)
    if not selected then return end
    local chosen = {}
    for i, v in ipairs(selected) do
        if v then table.insert(chosen, {name = vehicleNames[i], data = vehicleData[i]}) end
    end
    if #chosen == 0 then return end
    for i, isSelected in ipairs(eventPrompt) do
        if isSelected then
            local hist = TE_History[labels[i]]
            hist.vehicleOriginals = hist.vehicleOriginals or {}
            for addr, _ in pairs(hist.verified) do
                local vStart = TE_readOne(addr + TE.AllowVehicleList1, gg.TYPE_QWORD)
                local vEnd   = TE_readOne(addr + TE.AllowVehicleList2, gg.TYPE_QWORD)
                if vStart and vEnd and vStart ~= 0 and vEnd > vStart then
                    local maxCapacity = math.floor((vEnd - vStart) / 0x18)
                    local infoMsg = string.format(
                        "Event: %s\nMax Slots: %d\nReplacing first %d vehicle(s).",
                        labels[i], maxCapacity, #chosen
                    )
                    if gg.alert(infoMsg, "OK", "CANCEL") ~= 1 then return end
                    local writeBatch, origBatch = {}, {}
                    local countToReplace = math.min(#chosen, maxCapacity)
                    for j = 1, countToReplace do
                        local offset = (j - 1) * 0x18
                        local idx = 0
                        for num in chosen[j].data:gmatch("([^;]+)") do
                            local targetAddr = vStart + offset + (idx * 4)
                            local curVal = TE_readOne(targetAddr, gg.TYPE_DWORD)
                            if curVal ~= nil then
                                table.insert(origBatch, {address = targetAddr, flags = gg.TYPE_DWORD, value = curVal})
                            end
                            table.insert(writeBatch, {
                                address = targetAddr,
                                flags = gg.TYPE_DWORD,
                                value = tonumber((num:gsub(",", ""))) or 0
                            })
                            idx = idx + 1
                        end
                    end
                    if #origBatch > 0 then table.insert(hist.vehicleOriginals, origBatch) end
                    gg.setValues(writeBatch)
                end
            end
            gg.toast("✅ Vehicle(s) replaced for: " .. labels[i])
        end
    end
end
local function TE_setVehicleLimit()
    if not next(TE_History) then gg.toast("⚠️ Chưa search event!"); return end
    local labels = {}
    for label, _ in pairs(TE_History) do labels[#labels+1] = label end
    local sel = gg.prompt(labels, {}, (function()
        local t = {}; for _ = 1, #labels do t[#t+1] = "checkbox" end; return t
    end)())
    if not sel then return end
    local inp = gg.prompt({"Limit:"}, {"1"}, {"number"})
    if not inp then return end
    local limitVal = tonumber(inp[1]) or 1
    for i, isSelected in ipairs(sel) do
        if isSelected then
            local hist = TE_History[labels[i]]
            for addr, _ in pairs(hist.verified) do
                local lStart = TE_readOne(addr + TE.SetVehicleLimit1, gg.TYPE_QWORD)
                local lEnd   = TE_readOne(addr + TE.SetVehicleLimit2, gg.TYPE_QWORD)
                if lStart and lEnd and lStart ~= 0 then
                    local count = math.floor((lEnd - lStart) / 4)
                    local batch = {}
                    for j = 0, count-1 do
                        batch[#batch+1] = {address=lStart + j*4, flags=gg.TYPE_DWORD, value=limitVal}
                    end
                    gg.setValues(batch)
                end
            end
            gg.toast("✅ Updated: " .. labels[i])
        end
    end
end
local function TE_verifyVehicleCache()
    if not TE_VehicleCache.base or not TE_VehicleCache.limitBase then return false end
    if TE_readOne(TE_VehicleCache.base, gg.TYPE_DWORD) == nil or TE_readOne(TE_VehicleCache.limitBase, gg.TYPE_DWORD) == nil then
        gg.toast("❌ Vehicle/Limit cache expired")
        TE_VehicleCache.base = nil
        TE_VehicleCache.limitBase = nil
        return false
    end
    return true
end
local function TE_searchVehicleMemory()
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber(string.rep("0;", 64) .. "::253", gg.TYPE_DWORD, false, gg.SIGN_EQUAL, 0, -1, 1000)
    if gg.getResultsCount() == 0 then gg.toast("❌ Vehicle memory not found"); return nil end
    local vehicleBase = gg.getResults(1)[1].address
    gg.clearResults(); gg.setRanges(gg.REGION_ANONYMOUS)
    gg.searchNumber(string.rep("0;", 64) .. "::253", gg.TYPE_DWORD, false, gg.SIGN_EQUAL, 0, -1, 50)
    if gg.getResultsCount() == 0 then gg.toast("❌ Limit memory not found"); return nil end
    local limitBase = gg.getResults(1)[1].address
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    TE_VehicleCache.base = vehicleBase
    TE_VehicleCache.limitBase = limitBase
    TE_VehicleCache.timestamp = os.time()
    gg.toast("✅ Vehicle memory cached")
    return { vehicleBase, limitBase }
end
local function TE_allowVehicleNewLists()
    if not next(TE_History) then gg.toast("⚠️ Search for Event first!"); return end
    if not TE_ensureVehicleList() then return end
    local labels = {}; for label, _ in pairs(TE_History) do labels[#labels+1] = label end
    local pTypes = {}; for _ in ipairs(labels) do table.insert(pTypes, "checkbox") end
    local eventPrompt = gg.prompt(labels, {}, pTypes)
    if not eventPrompt then return end
    local vehicleNames = GameStatusVehicles[1]
    local vTypes = {}; for _ in ipairs(vehicleNames) do table.insert(vTypes, "checkbox") end
    local selected = gg.prompt(vehicleNames, {}, vTypes)
    if not selected then return end
    local chosenVehicles = {}
    for i, sel in ipairs(selected) do
        if sel then table.insert(chosenVehicles, { name = vehicleNames[i], data = GameStatusVehicles[2][i] }) end
    end
    local chosenCount = #chosenVehicles
    if chosenCount == 0 then return end
    local limitInput = gg.prompt({"Enter Vehicle Limit:"}, {"20"}, {"number"})
    if not limitInput then return end
    local limitValue = tonumber(limitInput[1]) or 1
    local memoryAddrs = TE_verifyVehicleCache() and { TE_VehicleCache.base, TE_VehicleCache.limitBase } or TE_searchVehicleMemory()
    if not memoryAddrs then return end
    local vehicleBase, limitBase = memoryAddrs[1], memoryAddrs[2]
    local writeBatch = {}
    for i, v in ipairs(chosenVehicles) do
        local offset = (i - 1) * 0x18
        local idx = 0
        for num in v.data:gmatch("([^;]+)") do
            table.insert(writeBatch, {
                address = vehicleBase + offset + (idx * 4),
                flags = gg.TYPE_DWORD,
                value = tonumber((num:gsub(",", ""))) or 0
            })
            idx = idx + 1
        end
    end
    for i = 0, chosenCount - 1 do
        table.insert(writeBatch, { address = limitBase + (i * 4), flags = gg.TYPE_DWORD, value = limitValue })
    end
    local ok = pcall(function() gg.setValues(writeBatch) end)
    if not ok then
        gg.toast("❌ Write failed")
        TE_VehicleCache.base = nil
        return
    end
    local vehicleEnd = vehicleBase + (chosenCount * 0x18)
    local limitEnd = limitBase + (chosenCount * 4)
    for i, isSelected in ipairs(eventPrompt) do
        if isSelected then
            local hist = TE_History[labels[i]]
            hist.vehicleOriginals = hist.vehicleOriginals or {}
            for addr, _ in pairs(hist.verified) do
                local ptrOffsets = {
                    TE.AllowVehicleList1, TE.AllowVehicleList2, TE.AllowVehicleList3,
                    TE.SetVehicleLimit1, TE.SetVehicleLimit2, TE.SetVehicleLimit3
                }
                local origPtrs = {}
                for _, po in ipairs(ptrOffsets) do
                    local curP = TE_readOne(addr + po, gg.TYPE_QWORD)
                    if curP then table.insert(origPtrs, {address = addr + po, flags = gg.TYPE_QWORD, value = curP}) end
                end
                if #origPtrs > 0 then table.insert(hist.vehicleOriginals, origPtrs) end
                gg.setValues({
                    { address = addr + TE.AllowVehicleList1, flags = gg.TYPE_QWORD, value = vehicleBase },
                    { address = addr + TE.AllowVehicleList2, flags = gg.TYPE_QWORD, value = vehicleEnd },
                    { address = addr + TE.AllowVehicleList3, flags = gg.TYPE_QWORD, value = vehicleEnd },
                    { address = addr + TE.SetVehicleLimit1, flags = gg.TYPE_QWORD, value = limitBase },
                    { address = addr + TE.SetVehicleLimit2, flags = gg.TYPE_QWORD, value = limitEnd },
                    { address = addr + TE.SetVehicleLimit3, flags = gg.TYPE_QWORD, value = limitEnd }
                })
            end
            gg.toast("✅ New Lists Linked to: " .. labels[i])
        end
    end
    gg.clearResults()
end
local function TE_editGameModeValues(modeInfo)
    if not modeInfo or #modeInfo == 0 then gg.toast("⚠️ No mode info to edit"); return end
    local promptLabels, promptDefault, promptTypes, promptMap = {}, {}, {}, {}
    for idx, m in ipairs(modeInfo) do
        if m.mode == "Distance Mode" then
            table.insert(promptLabels, string.format("Mode %d | 🏁 Distance Value", m.jump))
            table.insert(promptDefault, tostring(m.t198)); table.insert(promptTypes, "number")
            table.insert(promptMap, {idx = idx, field = "t198"})
            table.insert(promptLabels, string.format("Mode %d | 🏆 Max Points", m.jump))
            table.insert(promptDefault, tostring(m.t1C8)); table.insert(promptTypes, "number")
            table.insert(promptMap, {idx = idx, field = "t1C8"})
        else
            table.insert(promptLabels, string.format("Mode %d | ⏱ Min Time", m.jump))
            table.insert(promptDefault, tostring(m.t198)); table.insert(promptTypes, "number")
            table.insert(promptMap, {idx = idx, field = "t198"})
            table.insert(promptLabels, string.format("Mode %d | ⏱ Max Time", m.jump))
            table.insert(promptDefault, tostring(m.t1B0)); table.insert(promptTypes, "number")
            table.insert(promptMap, {idx = idx, field = "t1B0"})
            table.insert(promptLabels, string.format("Mode %d | 🏆 Max Points", m.jump))
            table.insert(promptDefault, tostring(m.t1C8)); table.insert(promptTypes, "number")
            table.insert(promptMap, {idx = idx, field = "t1C8"})
        end
    end
    local userInput = gg.prompt(promptLabels, promptDefault, promptTypes)
    if not userInput then gg.toast("⚠️ Edit canceled"); return end
    local writeList, editedCount = {}, 0
    for pIdx, map in ipairs(promptMap) do
        local newVal = tonumber(userInput[pIdx])
        if newVal then
            local m = modeInfo[map.idx]
            local targetPtr = (map.field == "t198" and m.ptr198) or (map.field == "t1B0" and m.ptr1B0) or (map.field == "t1C8" and m.ptr1C8)
            if targetPtr then
                table.insert(writeList, { address = targetPtr, flags = gg.TYPE_FLOAT, value = newVal })
                editedCount = editedCount + 1
            end
        end
    end
    if #writeList == 0 then gg.toast("⚠️ Nothing to write"); return end
    local ok, err = pcall(function() gg.setValues(writeList) end)
    gg.toast(ok and string.format("✅ Edited %d values successfully!", editedCount) or ("❌ Write failed: " .. tostring(err)))
end
local function TE_analyzeGameMode()
    if not next(TE_History) then gg.toast("⚠️ Chưa search!"); return end
    local labels = {}
    for label, _ in pairs(TE_History) do labels[#labels+1] = label end
    local ch = gg.choice(labels, nil, "Event để phân tích:")
    if not ch then return end
    local label = labels[ch]; local hist = TE_History[label]
    if not hist or not hist.results or #hist.results == 0 then gg.toast("⚠️ No pointers"); return end
    local inp = gg.prompt({"Total Modes [1-5]:"}, {"1"}, {"number"})
    if not inp then return end
    local jumps = math.min(math.max(math.floor(tonumber(inp[1]) or 1), 1), 5)
    local jumpOffsets = {0, 0x8, 0x10, 0x18, 0x20}
    local modeInfo = {}
    for _, entry in ipairs(hist.results) do
        if type(entry) == "table" and type(entry.address) == "number" then
            local basePtrAddress = TE_safeAdd(entry.address, TE.AnalyzeGameMode)
            local basePtr = basePtrAddress and TE_safeRead(basePtrAddress, gg.TYPE_QWORD)
            if basePtr and basePtr ~= 0 then
                for i = 1, jumps do
                    local jumpPtrAddress = TE_safeAdd(basePtr, jumpOffsets[i])
                    local jumpPtr = jumpPtrAddress and TE_safeRead(jumpPtrAddress, gg.TYPE_QWORD)
                    if jumpPtr and jumpPtr ~= 0 then
                        local function readF(o)
                            local pAddr = TE_safeAdd(jumpPtr, o)
                            local p = pAddr and TE_safeRead(pAddr, gg.TYPE_QWORD)
                            if not p or p == 0 then return 0, nil end
                            return TE_safeRead(p, gg.TYPE_FLOAT) or 0, p
                        end
                        local v198, p198 = readF(TE.EventScoreCheck1)
                        local v1B0, p1B0 = readF(TE.EventScoreCheck2)
                        local v1C8, p1C8 = readF(TE.EventScoreCheck3)
                        v198, v1B0, v1C8 = tonumber(v198) or 0, tonumber(v1B0) or 0, tonumber(v1C8) or 0
                        if not (v198 == 0 and v1B0 == 0 and v1C8 == 0) then
                            modeInfo[#modeInfo+1] = {
                                jump=i, mode=(v1B0 == 0) and "Distance Mode" or "Time Attack Mode",
                                t198=v198, t1B0=v1B0, t1C8=v1C8,
                                ptr198=p198, ptr1B0=p1B0, ptr1C8=p1C8
                            }
                        end
                    end
                end
            end
        end
    end
    if #modeInfo == 0 then gg.toast("❌ Không có mode hợp lệ!"); return end
    hist.analysis = { modeInfo = modeInfo }
    local msg = "📌 Game Mode Analysis\nEvent: " .. label .. "\n\n"
    for _, m in ipairs(modeInfo) do
        msg = msg .. string.format("Mode %d (%s)\n", m.jump, m.mode)
        if m.mode == "Distance Mode" then
            msg = msg .. string.format("Distance → %.2f\nMax Points → %.2f\n\n", m.t198, m.t1C8)
        else
            msg = msg .. string.format("Min → %.2f\nMax → %.2f\nMax Points → %.2f\n\n", m.t198, m.t1B0, m.t1C8)
        end
    end
    gg.alert(msg)
    local editChoice = gg.alert("Chỉnh sửa giá trị chế độ chơi?", "✅ Edit Values", "❌ No")
    if editChoice == 1 then TE_editGameModeValues(modeInfo) end
end
local function TE_showEventScoreCalculation()
    if not next(TE_History) then gg.toast("⚠️ No history found"); return end
    local labels = {}
    for k in pairs(TE_History) do table.insert(labels, k) end
    local e = gg.choice(labels, nil, "Select Event")
    if not e then return end
    local eventName = labels[e]
    local event = TE_History[eventName]
    if not event or not event.analysis or not event.analysis.modeInfo then
        gg.toast("⚠️ Run game mode analysis first")
        TE_analyzeGameMode()
        return
    end
    local modes = event.analysis.modeInfo
    if #modes == 0 then gg.toast("⚠️ No modes detected"); return end
    local menu, promptDefaults, promptTypes = {}, {}, {}
    for i, m in ipairs(modes) do
        menu[i] = string.format("Mode %d: %s", m.jump, m.mode)
        promptDefaults[i] = false
        promptTypes[i] = "checkbox"
    end
    local mResults = gg.prompt(menu, promptDefaults, promptTypes)
    if not mResults then return end
    for mIndex, isSelected in ipairs(mResults) do
        if isSelected then
            local m = modes[mIndex]
            local msg = string.format("📌 Score Table\nEvent: %s\nMode %d (%s)\n\n", eventName, m.jump, m.mode)
            local sourceCode
            if m.mode == "Time Attack Mode" then
                msg = msg .. "Score → Time\n--------------\n"
                sourceCode = string.format([[
local sheet = {{}, {}}
sheet[1][2] = %s
sheet[2][2] = %s
local function eval(score)
  local x = (score - 1000) / 14000
  return sheet[2][2] - (sheet[2][2] - sheet[1][2]) * math.sqrt(x)
end
print('Score | Time Needed')
for score = 15000, 1000, -1000 do
  local r = eval(score)
  if score == 15000 or score == 1000 then
    print(score .. '  |  ' .. string.format('%%.0fs', r))
  else
    print(score .. '  |  ' .. string.format('%%.9fs', r))
  end
end
]], tostring(tonumber(m.t198) or 0), tostring(tonumber(m.t1B0) or 0))
            else
                msg = msg .. "Score → Distance\n-------------------\n"
                sourceCode = string.format([[
local b1, b2 = 0, %s
print("B1 =", b1)
print("B2 =", b2)
print("")
for tier = 15, 1, -1 do
  local X = 1000 + (tier - 1) * 1000
  local original = b2 - (b2 - b1) * math.sqrt((X - 1000) / 14000)
  local mirrored = b1 + b2 - original
  print(string.format("%%02d. | Score %%5d = %%.4fm", tier, X, mirrored))
end
]], tostring(tonumber(m.t198) or 0))
            end
            local stdout, err = TE_runJudge0(sourceCode, m.mode)
            if stdout then
                gg.toast(msg)
                gg.alert("OUTPUT:\n\n" .. stdout)
            else
                gg.alert("Error: " .. (err or "Unknown"))
            end
        end
    end
end
local function TeamEventMenu()
    local menu = {
        "🔍 SEARCH EVENT (BƯỚC 1)","✅ ENABLE TEAM EVENT","❌ DISABLE TEAM EVENT",
        "📝 SHOW LOGS","🥀 New Vehicle + Limit","🚗 Set Vehicle Limit",
        "🥀 Existing Allow Vehicle [Replaced]","🔬 GAME MODES INFO","🥇 SCORING SYSTEM","⬅️ Quay lại"
    }
    local choice = gg.choice(menu, nil, "🎯 TEAM EVENT")
    if choice == nil or choice == 10 then return MainMenu() end
    if choice == 1 then TE_searchEvent()
    elseif choice == 2 then TE_enableEvent()
    elseif choice == 3 then TE_disableEvent()
    elseif choice == 4 then TE_showLogs()
    elseif choice == 5 then TE_allowVehicleNewLists()
    elseif choice == 6 then TE_setVehicleLimit()
    elseif choice == 7 then TE_allowVehiclesInExisting()
    elseif choice == 8 then TE_analyzeGameMode()
    elseif choice == 9 then TE_showEventScoreCalculation() end
    return TeamEventMenu()
end

-- ═══════════════════════════════════════════════════════════════
--  EVENTS SHOP
-- ═══════════════════════════════════════════════════════════════
local _evShop = nil
local _resourcePool = nil
local _rewardAmount = 100

local function ADZ_FindEventShop()
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("21600", gg.TYPE_DWORD)
    local rs = gg.getResults(100); gg.clearResults()
    if #rs == 0 then return nil end
    local now = os.time(); local reads = {}
    for _, v in ipairs(rs) do
        table.insert(reads,{address=v.address+0x10,flags=gg.TYPE_DWORD})
        table.insert(reads,{address=v.address-0x1C,flags=gg.TYPE_DWORD})
        table.insert(reads,{address=v.address-0x14,flags=gg.TYPE_DWORD})
    end
    local vals = gg.getValues(reads)
    for i = 1, #rs do
        local o = (i-1)*3
        if vals[o+1].value==-1 and vals[o+2].value<now and vals[o+3].value>now then
            local sa = rs[i].address-0x160
            local nm = ADZ_ReadStr(sa+0x19, 64)
            if nm=="" then local pp=gg.getValues({{address=sa+0x28,flags=gg.TYPE_QWORD}})[1].value
                if pp~=0 then nm = readStringAt(pp, 64) end end
            return {address=sa, name=nm~="" and nm or "Unknown"}
        end
    end
    return nil
end
local function ADZ_FreeEventItems(sa)
    local pS = gg.getValues({{address=sa+0x520,flags=gg.TYPE_QWORD}})[1].value
    local pE = gg.getValues({{address=sa+0x528,flags=gg.TYPE_QWORD}})[1].value
    if pS==0 or pE==0 or pE<=pS then return {} end
    local cnt = math.floor((pE-pS)/8)
    local reads = {}
    for i=1,cnt do reads[i] = {address=pS+(i-1)*8,flags=gg.TYPE_QWORD} end
    local ptrs = gg.getValues(reads)
    local ids, writes = {}, {}
    for i, v in ipairs(ptrs) do
        if v.value~=0 then
            local b = v.value
            writes[#writes+1] = {address=b+0x4,flags=gg.TYPE_DWORD,value=0}
            writes[#writes+1] = {address=b+0x28,flags=gg.TYPE_DWORD,value=-1}
            ids[i] = gg.getValues({{address=b+0x20,flags=gg.TYPE_QWORD}})[1].value
        end
    end
    if #writes>0 then gg.setValues(writes) end
    return ids
end
local function ADZ_InjectCharSkin(sa, itemIdx)
    local ids = ADZ_FreeEventItems(sa)
    if not ids[itemIdx] then gg.alert("❌ Item #"..itemIdx.." không tồn tại!"); return end
    local zp = yj.Allzeropages(); if not zp then return end
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("h 0C 43 41 52 52 49 45 00", gg.TYPE_BYTE)
    gg.refineNumber("12", gg.TYPE_BYTE)
    local r = gg.getResults(gg.getResultsCount())
    if #r==0 then gg.alert("❌ CARRIE not found"); return end
    local rds = {}
    for _, v in ipairs(r) do rds[#rds+1] = {address=v.address-0x8,flags=gg.TYPE_DWORD} end
    local vs = gg.getValues(rds); local cands = {}
    for i, v in ipairs(vs) do if v.value==1 then cands[#cands+1] = r[i].address+0x70 end end
    if #cands==0 then gg.alert("❌ No CARRIE"); return end
    local prds = {}
    for _, a in ipairs(cands) do prds[#prds+1] = {address=a,flags=gg.TYPE_QWORD} end
    local pvs = gg.getValues(prds); local tgt
    for i, pv in ipairs(pvs) do
        if pv.value~=0 and readStringAt(pv.value,64)=="textures/drivers/common/carrie/carrie_torso.png" then
            tgt = cands[i]-0xB0; break
        end
    end
    if not tgt then gg.alert("❌ Skin ptr"); return end
    local sp = gg.getValues({{address=tgt,flags=gg.TYPE_QWORD}})[1].value
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber(sp, gg.TYPE_QWORD)
    local refs = gg.getResults(gg.getResultsCount()); if #refs==0 then return end
    local rr, ww = {}, {}
    for _, ref in ipairs(refs) do for off=0x8,0x1C,4 do rr[#rr+1]={address=ref.address+off,flags=gg.TYPE_DWORD} end end
    local rv = gg.getValues(rr)
    for i, v in ipairs(rv) do ww[i] = {address=zp+(i-1)*4,flags=gg.TYPE_DWORD,value=v.value} end
    gg.setValues(ww); local n = #ww/6
    gg.setValues({{address=ids[itemIdx]+0x60,flags=gg.TYPE_QWORD,value=zp},
                  {address=ids[itemIdx]+0x68,flags=gg.TYPE_QWORD,value=zp+n*24},
                  {address=ids[itemIdx]+0x70,flags=gg.TYPE_QWORD,value=zp+n*24}})
    gg.toast("✅ "..n.." char skins → item #"..itemIdx)
end
local function ADZ_InjectAnim(sa, itemIdx)
    local ids = ADZ_FreeEventItems(sa)
    if not ids[itemIdx] then gg.alert("❌ Item #"..itemIdx.." không tồn tại!"); return end
    local zp = yj.Allzeropages(); if not zp then return end
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("h 0E 42 49 47 20 53 41 44", gg.TYPE_BYTE)
    gg.refineNumber('14', gg.TYPE_BYTE)
    local rs = gg.getResults(gg.getResultsCount()); local t
    for _, v in ipairs(rs) do
        if gg.getValues({{address=v.address-0x38,flags=gg.TYPE_DWORD}})[1].value==1734959630 then
            t = v.address-0x40; break
        end
    end
    if not t then gg.alert("❌ Anim not found"); return end
    local ap = gg.getValues({{address=t,flags=gg.TYPE_QWORD}})[1].value
    if ap==0 then return end
    gg.clearResults(); gg.searchNumber(ap, gg.TYPE_QWORD)
    local refs = gg.getResults(gg.getResultsCount())
    local rr, ww = {}, {}
    for _, ref in ipairs(refs) do for off=0x8,0x1C,4 do rr[#rr+1]={address=ref.address+off,flags=gg.TYPE_DWORD} end end
    local rv = gg.getValues(rr)
    for i, v in ipairs(rv) do ww[i] = {address=zp+(i-1)*4,flags=gg.TYPE_DWORD,value=v.value} end
    gg.setValues(ww); local n = #ww/6
    gg.setValues({{address=ids[itemIdx]+0x78,flags=gg.TYPE_QWORD,value=zp},
                  {address=ids[itemIdx]+0x80,flags=gg.TYPE_QWORD,value=zp+n*24},
                  {address=ids[itemIdx]+0x88,flags=gg.TYPE_QWORD,value=zp+n*24}})
    gg.toast("✅ "..n.." anims → item #"..itemIdx)
end
local function ADZ_InjectVehSkin(sa, itemIdx)
    local ids = ADZ_FreeEventItems(sa)
    if not ids[itemIdx] then gg.alert("❌ Item #"..itemIdx.." không tồn tại!"); return end
    local zp = yj.Allzeropages(); if not zp then return end
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("h 1E 6A 65 65 70 5F 68 75 65 5F 76 69 6F 6C 65 74", gg.TYPE_BYTE)
    gg.refineNumber('30', gg.TYPE_BYTE)
    local rs = gg.getResults(gg.getResultsCount()); local t
    for _, v in ipairs(rs) do
        if gg.getValues({{address=v.address+0x18,flags=gg.TYPE_DWORD}})[1].value==1701145096 then
            t = v.address-0x8; break
        end
    end
    if not t then gg.alert("❌ VehSkin not found"); return end
    local sp = gg.getValues({{address=t,flags=gg.TYPE_QWORD}})[1].value
    if sp==0 then return end
    gg.clearResults(); gg.searchNumber(sp, gg.TYPE_QWORD)
    local refs = gg.getResults(gg.getResultsCount())
    local rr, ww = {}, {}
    for _, ref in ipairs(refs) do
        for _, off in ipairs({0x20,0x24,0x28,0x2C,0x30,0x34,0x8,0xC,0x10,0x14,0x18,0x1C}) do
            rr[#rr+1] = {address=ref.address+off,flags=gg.TYPE_DWORD}
        end
    end
    local rv = gg.getValues(rr)
    for i, v in ipairs(rv) do ww[i] = {address=zp+(i-1)*4,flags=gg.TYPE_DWORD,value=v.value} end
    gg.setValues(ww); local n = #ww/12
    gg.setValues({{address=ids[itemIdx]+0x90,flags=gg.TYPE_QWORD,value=zp},
                  {address=ids[itemIdx]+0x98,flags=gg.TYPE_QWORD,value=zp+n*48},
                  {address=ids[itemIdx]+0xA0,flags=gg.TYPE_QWORD,value=zp+n*48}})
    gg.toast("✅ "..n.." veh skins → item #"..itemIdx)
end
local function ADZ_InjectTireSkin(sa, itemIdx)
    local ids = ADZ_FreeEventItems(sa)
    if not ids[itemIdx] then gg.alert("❌ Item #"..itemIdx.." không tồn tại!"); return end
    local zp = yj.Allzeropages(); if not zp then return end
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("h 0A 77 68 65 65 6C 00 00", gg.TYPE_BYTE)
    gg.refineNumber("10", gg.TYPE_BYTE)
    local w = gg.getResults(gg.getResultsCount())
    if #w==0 then gg.alert("❌ WHEEL not found"); return end
    local wbase = w[1].address; local waddrs = {}
    for k = 0, 5 do waddrs[#waddrs+1] = wbase + k*4 end
    gg.clearResults()
    gg.searchNumber("h 1E 6A 65 65 70 5F 68 75 65 5F 76 69 6F 6C 65 74", gg.TYPE_BYTE)
    gg.refineNumber('30', gg.TYPE_BYTE)
    local rs = gg.getResults(gg.getResultsCount()); local t
    for _, v in ipairs(rs) do
        if gg.getValues({{address=v.address+0x18,flags=gg.TYPE_DWORD}})[1].value==1701145096 then
            t = v.address-0x8; break
        end
    end
    if not t then return end
    local sp = gg.getValues({{address=t,flags=gg.TYPE_QWORD}})[1].value
    if sp==0 then return end
    gg.clearResults(); gg.searchNumber(sp, gg.TYPE_QWORD)
    local refs = gg.getResults(gg.getResultsCount())
    local rr, ww = {}, {}
    for _, ref in ipairs(refs) do
        for _, off in ipairs({0x20,0x24,0x28,0x2C,0x30,0x34}) do rr[#rr+1]={address=ref.address+off,flags=gg.TYPE_DWORD} end
        for _, wa in ipairs(waddrs) do rr[#rr+1]={address=wa,flags=gg.TYPE_DWORD} end
        for _, off in ipairs({0x8,0xC,0x10,0x14,0x18,0x1C}) do rr[#rr+1]={address=ref.address+off,flags=gg.TYPE_DWORD} end
    end
    local rv = gg.getValues(rr)
    for i, v in ipairs(rv) do ww[i] = {address=zp+(i-1)*4,flags=gg.TYPE_DWORD,value=v.value} end
    gg.setValues(ww); local n = #ww/18
    gg.setValues({{address=ids[itemIdx]+0xA8,flags=gg.TYPE_QWORD,value=zp},
                  {address=ids[itemIdx]+0xB0,flags=gg.TYPE_QWORD,value=zp+n*72},
                  {address=ids[itemIdx]+0xB8,flags=gg.TYPE_QWORD,value=zp+n*72}})
    gg.toast("✅ "..n.." tire skins → item #"..itemIdx)
end
local function ADZ_EventGetParts(sa, qty)
    local ids = ADZ_FreeEventItems(sa); if not ids[1] then return end
    local zp = yj.Allzeropages(); local cfg = yj.Allzeropages()
    if not zp or not cfg then return end
    for i, v in ipairs({0,1,2,3,4,999999}) do
        gg.setValues({{address=cfg+(i-1)*4,flags=gg.TYPE_DWORD,value=v}})
    end
    local wv = {}
    for _ = 1, qty do
        for _, off in ipairs({0,0,0,0,0,0,0x14,0x4,0,0,0,0,0,0,0x14,0x8,0,0,0,0,0,0,0x14,0xC,0,0,0,0,0,0,0x14,0x10}) do
            wv[#wv+1] = {address=cfg+off,flags=gg.TYPE_DWORD}
        end
    end
    local rv = gg.getValues(wv); local ww = {}
    for i, v in ipairs(rv) do ww[i] = {address=zp+(i-1)*4,flags=gg.TYPE_DWORD,value=v.value} end
    gg.setValues(ww)
    gg.setValues({{address=ids[1]+0x150,flags=gg.TYPE_QWORD,value=zp},
                  {address=ids[1]+0x158,flags=gg.TYPE_QWORD,value=zp+qty*128},
                  {address=ids[1]+0x160,flags=gg.TYPE_QWORD,value=zp+qty*128}})
    gg.toast("✅ Parts x"..qty.." → item #1")
end
local function ADZ_EventUnlockAllVehicles(sa)
    local ids = ADZ_FreeEventItems(sa); if not ids[1] then return end
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("h AE 47 31 40 00 00 00 00 18 48 49 4C 4C 20 43 4C 49 4D 42 45", gg.TYPE_BYTE)
    local r = gg.getResults(1); if #r==0 then return end
    local base = r[1].address; gg.clearResults()
    gg.searchNumber(base-0x18, gg.TYPE_QWORD)
    local ptrs = gg.getResults(gg.getResultsCount()); local lp
    for _, p in ipairs(ptrs) do if (p.address%0x100)==0 then lp=p.address; break end end
    if not lp then return end
    local codes, off = {}, 0
    while off < 0x1000 do
        local c = gg.getValues({{address=lp+off,flags=gg.TYPE_QWORD}})[1].value
        if not c or c==0 then break end
        codes[#codes+1] = c; off = off+8
    end
    local zp = yj.Allzeropages(); if not zp then return end
    local ww, idx = {}, 0
    for _, c in ipairs(codes) do
        for k=0,5 do
            idx = idx+1
            ww[idx] = {address=zp+(idx-1)*4,flags=gg.TYPE_DWORD,value=gg.getValues({{address=c+k*4,flags=gg.TYPE_DWORD}})[1].value}
        end
    end
    gg.setValues(ww); local n = #codes
    gg.setValues({{address=ids[1]+0x48,flags=gg.TYPE_QWORD,value=zp},
                  {address=ids[1]+0x50,flags=gg.TYPE_QWORD,value=zp+n*24},
                  {address=ids[1]+0x58,flags=gg.TYPE_QWORD,value=zp+n*24},
                  {address=ids[1]+0x2C,flags=gg.TYPE_DWORD,value=19}})
    gg.toast("✅ "..n.." vehicles unlocked → item #1")
end

local function ADZ_GetResourcePool()
    gg.clearResults(); gg.setRanges(RANGE_VALUE)
    gg.searchNumber("h 0A 73 74 61 72 73 00 00", gg.TYPE_BYTE)
    gg.refineNumber("h 0A", gg.TYPE_BYTE)
    local stars = gg.getResults(gg.getResultsCount())
    local starsAdd
    for _, v in ipairs(stars) do
        local chk = gg.getValues({{address=v.address+0x18,flags=gg.TYPE_DWORD}})[1].value
        if chk == 1096045322 then starsAdd = v.address; break end
    end
    gg.clearResults()
    if not starsAdd then return nil end
    gg.searchNumber(starsAdd, gg.TYPE_DWORD)
    local ptrs = gg.getResults(gg.getResultsCount())
    local poolPtr
    for _, p in ipairs(ptrs) do
        local p1 = gg.getValues({{address=p.address+0x8,flags=gg.TYPE_QWORD}})[1].value
        if p1 ~= 0 then
            local hdr = gg.getValues({{address=p1,flags=gg.TYPE_DWORD}})[1].value
            if hdr == 1919120138 then poolPtr = p.address; break end
        end
    end
    if not poolPtr then return nil end
    local out = {}
    local off = 0
    while off < 0x200 do
        local code = gg.getValues({{address=poolPtr+off,flags=gg.TYPE_QWORD}})[1].value
        if not code or code == 0 then break end
        local name = yj.getString(code + 0x19)
        if name == "" then
            local backup = gg.getValues({{address=code+0x28,flags=gg.TYPE_QWORD}})[1].value
            if backup ~= 0 then name = yj.getString(backup) end
        end
        if name == "" then break end
        out[#out+1] = {name=name, address=code}
        off = off + 8
    end
    gg.clearResults()
    return out
end

function ADZ_ReplaceEventReward()
    _evShop = _evShop or ADZ_FindEventShop()
    if not _evShop then
        gg.alert("❌ Chưa có Event Shop!\nVào tab Event trước.")
        return
    end
    _resourcePool = _resourcePool or ADZ_GetResourcePool()
    if not _resourcePool or #_resourcePool == 0 then
        gg.alert("❌ Không tìm được resource pool!\nVào Event Shop rồi thử lại.")
        return
    end
    local ids = ADZ_FreeEventItems(_evShop.address)
    if #ids == 0 then
        gg.alert("❌ Không có item trong shop!")
        return
    end
    local resLabels = {}
    for i, r in ipairs(_resourcePool) do resLabels[i] = r.name end
    resLabels[#resLabels+1] = "⬅️ Quay lại"
    local rc = gg.choice(resLabels, nil, "🎁 Chọn loại resource để thay vào reward")
    if not rc or rc == #resLabels then return end
    local resource = _resourcePool[rc]
    local itemLabels = {}
    for i = 1, #ids do itemLabels[i] = "Item #" .. i end
    itemLabels[#itemLabels+1] = "🌟 TẤT CẢ ITEMS"
    itemLabels[#itemLabels+1] = "⬅️ Quay lại"
    local ic = gg.choice(itemLabels, nil, "🎯 Chọn item cần thay reward\n→ " .. resource.name)
    if not ic or ic == #itemLabels then return end
    local amt = gg.prompt({"Số lượng reward:"}, {tostring(_rewardAmount)}, {"number"})
    if not amt then return end
    _rewardAmount = tonumber(amt[1]) or 100
    local baseZp = yj.Allzeropages()
    if not baseZp then
        gg.alert("❌ Không tìm được zero page!")
        return
    end
    local resData = {}
    for j = 0, 5 do
        resData[j] = gg.getValues({{address=resource.address + j*4, flags=gg.TYPE_DWORD}})[1].value
    end
    local targets = {}
    if ic == #itemLabels - 1 then
        for i = 1, #ids do
            if ids[i] and ids[i] ~= 0 then targets[#targets+1] = ids[i] end
        end
    else
        if ids[ic] and ids[ic] ~= 0 then targets[1] = ids[ic] end
    end
    local writes = {}
    for idx, itemPtr in ipairs(targets) do
        local zp = baseZp + (idx - 1) * 0x20
        writes[#writes+1] = {address=zp+0x18, flags=gg.TYPE_DWORD, value=_rewardAmount}
        for j = 0, 5 do
            writes[#writes+1] = {address=zp+j*4, flags=gg.TYPE_DWORD, value=resData[j]}
        end
        writes[#writes+1] = {address=itemPtr+0x120, flags=gg.TYPE_QWORD, value=zp}
        writes[#writes+1] = {address=itemPtr+0x128, flags=gg.TYPE_QWORD, value=zp+0x20}
        writes[#writes+1] = {address=itemPtr+0x130, flags=gg.TYPE_QWORD, value=zp+0x20}
    end
    if #writes > 0 then gg.setValues(writes) end
    gg.alert(string.format(
        "✅ Đã thay reward cho %d item\n→ %s x%d\n\n💡 Thoát Event Shop rồi vào lại để thấy.",
        #targets, resource.name, _rewardAmount))
end

function ADZ_EventsShopMenu()
    _evShop = _evShop or ADZ_FindEventShop()
    if not _evShop then
        gg.alert("❌ Không tìm Event Shop!\nVào tab Event trong game rồi thử lại.")
        return MainMenu()
    end
    local items = {
        "🛒 Bật Free Event Shop Items",
        "🗑️ Xoá toàn bộ event items",
        "🎭 Inject All Character Skins  → item #2",
        "🎬 Inject All Character Anims  → item #3",
        "🚗 Inject All Vehicle Skins    → item #4",
        "🛞 Inject All Tire Skins       → item #5",
        "🔩 Get Parts xN                → item #1",
        "🚙 Unlock All Vehicles + Max   → item #1",
        "🎁 Thay Reward Event (Type+Amount) ",
        "🔄 Reload shop data",
        "⬅️ Quay lại"
    }
    local c = gg.choice(items, nil, "🎉 EVENT SHOP: ".._evShop.name)
    if not c or c == #items then return MainMenu() end
    if c==1 then ADZ_FreeEventItems(_evShop.address); gg.alert("✅ Đã bật!")
    elseif c==2 then
        local ids = ADZ_FreeEventItems(_evShop.address)
        local w = {}
        for _, b in ipairs(ids) do
            if b and b~=0 then
                for off=0x18,0x27C,4 do w[#w+1]={address=b+off,flags=gg.TYPE_DWORD,value=0} end
            end
        end
        if #w>0 then gg.setValues(w) end
        gg.toast("✅ Đã xoá event items")
    elseif c==3 then ADZ_InjectCharSkin(_evShop.address, 2)
    elseif c==4 then ADZ_InjectAnim(_evShop.address, 3)
    elseif c==5 then ADZ_InjectVehSkin(_evShop.address, 4)
    elseif c==6 then ADZ_InjectTireSkin(_evShop.address, 5)
    elseif c==7 then
        local x = gg.prompt({"Số parts:"},{"300"},{"number"})
        if x then ADZ_EventGetParts(_evShop.address, tonumber(x[1])) end
    elseif c==8 then ADZ_EventUnlockAllVehicles(_evShop.address)
    elseif c==9 then ADZ_ReplaceEventReward()
    elseif c==10 then _evShop = nil; _resourcePool = nil; gg.toast("🔄 Reload")
    end
    ADZ_EventsShopMenu()
end

