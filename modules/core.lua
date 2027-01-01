local REQUIRED_GG_PKG = "com.anhhoangGG.VNG"
local REQUIRED_GG_URL = "https://www.mediafire.com/file/kcl8zj0jckw4wap/.apk/file"
local STRICT_GG_LOCK = true

local function ggPathExists(path)
    if not path or path == "" then return false end
    local f = io and io.open and io.open(path, "rb")
    if f then f:close(); return true end
    local f2 = io and io.open and io.open(path .. "/.", "rb")
    if f2 then f2:close(); return true end
    return false
end

local function isRequiredGG()
    local pkg = tostring(REQUIRED_GG_PKG or "")
    if pkg == "" then return true end

    local ggDirs = {
        "/data/data/" .. pkg,
        "/data/user/0/" .. pkg,
        "/data/data/" .. pkg .. "/files",
        "/data/user/0/" .. pkg .. "/files",
        "/data/data/" .. pkg .. "/cache",
        "/data/user/0/" .. pkg .. "/cache",
    }
    for _, d in ipairs(ggDirs) do
        if ggPathExists(d) then return true end
    end

    if gg and gg.getFile then
        local ok, curFile = pcall(gg.getFile)
        if ok and type(curFile) == "string" and curFile:find(pkg, 1, true) then
            return true
        end
    end

    if gg and gg.getTargetInfo then
        local ok, info = pcall(gg.getTargetInfo)
        if ok and type(info) == "table" then
            for _, v in pairs(info) do
                if type(v) == "string" and v:find(pkg, 1, true) then
                    return true
                end
            end
        end
    end

    if debug and debug.getinfo then
        local ok, d = pcall(debug.getinfo, 1, "S")
        if ok and type(d) == "table" and type(d.source) == "string" and d.source:find(pkg, 1, true) then
            return true
        end
    end

    if os and os.getenv then
        local keys = {"VSPACE_PKG", "VSPACE_PACKAGE", "PACKAGE_NAME", "ANDROID_DATA", "HOME"}
        for _, k in ipairs(keys) do
            local ok, val = pcall(os.getenv, k)
            if ok and type(val) == "string" and val:find(pkg, 1, true) then
                return true
            end
        end
    end

    return not STRICT_GG_LOCK
end

local function copyRequiredGGUrl()
    local copied = false
    pcall(function()
        if gg and gg.copyText then
            gg.copyText(REQUIRED_GG_URL)
            copied = true
        end
    end)
    if copied then
        gg.toast("📋 Đã copy link GG: " .. REQUIRED_GG_PKG)
    else
        gg.toast("⚠️ Không tự copy được, bấm Copy lại")
    end
end

local function checkRequiredGG()
    gg.setVisible(false)
    if isRequiredGG() then return end

    copyRequiredGGUrl()
    while true do
        local msg = "❌ CHẶN MÔI TRƯỜNG!\n\n"
            .. "Script chỉ chạy trên bản GameGuardian:\n"
            .. REQUIRED_GG_PKG .. "\n\n"
            .. "📋 Link tải đã copy:\n"
            .. REQUIRED_GG_URL
        local c = gg.choice({"📋 Copy lại link", "🚪 Thoát"}, nil, msg)
        if c == 1 then
            copyRequiredGGUrl()
        else
            os.exit()
        end
    end
end

local LIB_BASE = nil
local archType = 0
local currentRange = nil
local RANGE_VALUE = nil
local gameVersion = nil
local BaseGameStatus = nil
local BaseGameStatusRaw = nil
local BaseRegion = nil

local function getArchKey()
    if archType == 1 then return "arm64-v8a"
    elseif archType == 2 then return "armeabi-v7a"
    elseif archType == 3 then return "x86_64"
    elseif archType == 4 then return "x86" end
    return "Unknown"
end

local function ShowPrintMenu(reason)
    gg.setVisible(true)
    local lines = {
        "==========================================",
        "ANHDEPZAI HUB - HCR2 Script V3.5",
        "Author: anh2k9VN | ANHDEPZAI 🇻🇳",
        "Target Arch: " .. tostring(getArchKey()),
        "Game Version: " .. tostring(gameVersion or "Unknown"),
        "=========================================="
    }
    if reason and reason ~= "" then
        lines[#lines + 1] = tostring(reason)
    else
        lines[#lines + 1] = "Cảm ơn bạn đã sử dụng script!"
    end
    print(table.concat(lines, "\n"))
    os.exit()
end

-- ═══════════════════════════════════════════════════════════════
--  LOADING BAR (1% -> 100%)
-- ═══════════════════════════════════════════════════════════════
local function buildBar(pct, width)
    width = width or 15
    pct = math.max(0, math.min(100, pct))
    local filled = math.floor((pct / 100) * width + 0.5)
    if pct > 0 and filled == 0 then filled = 1 end
    if filled > width then filled = width end
    return "[" .. string.rep("█", filled) .. string.rep("░", width - filled) .. "] " .. pct .. "%"
end

local function showLoadingStep(label, pct, sleepMs)
    gg.toast(string.format("%s\n%s", label or "Loading...", buildBar(pct, 15)))
    if sleepMs and sleepMs > 0 then
        gg.sleep(sleepMs)
    end
end

local function runLoading1to100(label, totalMs)
    totalMs = totalMs or 1200
    local stepDelay = math.max(12, math.floor(totalMs / 20))
    for pct = 5, 100, 5 do
        showLoadingStep(label, pct, stepDelay)
    end
end

-- CREATIVE: two features extracted from the user's supplied source
CREATIVE = { PAGE_SIZE = 75 }
_creativeAllocHandles = nil
_creativeCachedAnchors = nil
_creativeAnyThemeCache = nil
_creativeShowHiddenCache = nil
_creativeClaimed = {}
CREATIVE_GROUP_SLOTS = { dynamic = { ptr1 = 0x48, ptr2 = 0x50, ptr3 = 0x58 }, static = { ptr1 = 0x60, ptr2 = 0x68, ptr3 = 0x70 }, props = { ptr1 = 0x78, ptr2 = 0x80, ptr3 = 0x88 } }
CREATIVE_GROUP_ORDER = { "dynamic", "static", "props" }
CREATIVE_THEME_ZERO_OFFSETS = { 0x00, 0x04, 0x08, 0x0C, 0x10, 0x14 }

-- ═══════════════════════════════════════════════════════════════
--  yj MODULE
-- ═══════════════════════════════════════════════════════════════
yj = {}

function yj.floatToDec(f)
    local page = gg.allocatePage(gg.PROT_READ | gg.PROT_WRITE, false)
    gg.setValues({{address = page, flags = gg.TYPE_FLOAT, value = f}})
    local v = gg.getValues({{address = page, flags = gg.TYPE_DWORD}})[1].value
    gg.freePage(page)
    return v
end

function yj.getString(addr)
    local bytes = {}
    for i = 0, 255 do
        local v = gg.getValues({{address = addr + i, flags = 1}})[1].value
        if v == 0 then break end
        if v < 0 then v = v + 256 end
        bytes[#bytes + 1] = string.char(v)
    end
    return table.concat(bytes)
end
function yj.stringBytes(str)
    local bytes = {}
    for i = 1, #str do bytes[i] = string.byte(str, i) end
    return bytes
end
function yj.Csearchcalculatestheoffset(value, flags)
    gg.clearResults()
    gg.setRanges(flags)
    gg.searchNumber(value, 1)
    if gg.getResultsCount() == 0 then return nil end
    return gg.getResults(1)[1].address
end
function yj.CsetValuesoffset(offset, flags, value)
    gg.setValues({{address = offset, flags = flags, value = value}})
end
function yj.Allzeropages()
    gg.clearList()
    gg.clearResults()
    gg.setRanges(gg.REGION_STACK)
    gg.searchNumber("0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0;0::253", 4, false, gg.SIGN_EQUAL, 0, -1, 2048)
    local r = gg.getResults(1)
    if r and #r > 0 and r[1].address then
        gg.clearResults()
        return r[1].address + 0x18
    end
    gg.toast("Không tìm thấy vùng nhớ trang 0")
    return nil
end

-- ═══════════════════════════════════════════════════════════════
--  ANTI-DETECT + SETUP
-- ═══════════════════════════════════════════════════════════════
local blockedApps = {
    "com.gushi.gtpcanary", "com.packagesniffer.frtparlak",
    "com.rhmsoft.edit", "app.greyshirts.sslcapture",
    "frtparlak.rootsniffer", "com.minhui.wifianalyzer",
    "io.neoterm", "com.foxcyber.gg", "sstool.only.com.sstool"
}
local function checkBlocked()
    gg.setVisible(false)
    for _, pkg in ipairs(blockedApps) do
        if gg.isPackageInstalled(pkg) then
            gg.alert("⛔ Detected forbidden app!\n\n📦 " .. pkg)
            os.exit()
        end
    end
end
local function checkGG()
    gg.setVisible(false)
    local ok = pcall(function() gg.require("101.1", 16142) end)
    if not ok then gg.alert("❌ Please use original Game Guardian 101.1!"); os.exit() end
end
local function checkHCR2()
    gg.setVisible(false)
    if gg.getTargetPackage() ~= "com.fingersoft.hcr2" then
        gg.alert("❗ Please select HCR2 on top of Game Guardian!")
        os.exit()
    end
end
local function getHCR2Version()
    local info = gg.getTargetInfo()
    if info and info.versionName then return tostring(info.versionName) end
    return "Unknown"
end
local function detectArch()
    local info = gg.getTargetInfo()
    local libDir = info.nativeLibraryDir:lower()
    if libDir:find("arm64") or libDir:find("aarch64") then return 1
    elseif libDir:find("armeabi") or libDir:find("v7a") then return 2
    elseif libDir:find("x86_64") then return 3
    elseif libDir:find("x86") then return 4 end
    return 0
end
local function getLib()
    local libs = gg.getRangesList("libcocos2dcpp.so")
    if #libs == 0 then
        local c = gg.choice({"⏩ Continue", "❌ Exit"}, nil, "❗ Couldn't find libcocos2dcpp.so!")
        if c ~= 1 then os.exit() end
        return false
    end
    LIB_BASE = libs[1].start
    return true
end
local function selectRange()
    gg.setVisible(false)
    local ranges = {
        { name = "C alloc", value = gg.REGION_C_ALLOC },
        { name = "C data",  value = gg.REGION_C_DATA },
        { name = "Other",   value = gg.REGION_OTHER }
    }
    local labels = {}
    for _, r in ipairs(ranges) do table.insert(labels, r.name) end
    local pick = gg.choice(labels, 0, "⏱️ Chọn vùng nhớ (khuyến nghị: C alloc)")
    if not pick then os.exit() end
    if pick ~= 1 then gg.alert("⚠️ Range này có thể không hoạt động tốt!\nVui lòng dùng C alloc.") end
    RANGE_VALUE = ranges[pick].value
    currentRange = ranges[pick].name
    gg.setRanges(RANGE_VALUE)
    gg.toast("✅ Range: " .. currentRange)
    gg.sleep(500)
end

-- ═══════════════════════════════════════════════════════════════
--  GAME STATUS FINDER
-- ═══════════════════════════════════════════════════════════════
local function findGameStatus()
    local SEARCH_REGIONS = { gg.REGION_C_ALLOC, gg.REGION_OTHER }
    for _, region in ipairs(SEARCH_REGIONS) do
        gg.clearResults()
        gg.setRanges(region)
        gg.searchNumber("h 73 74 61 72 74 75 70 5F 63 6F 75 6E 74", gg.TYPE_BYTE)
        gg.refineNumber("h 73", gg.TYPE_BYTE)
        local scan_results = gg.getResults(gg.getResultsCount())
        gg.clearResults()
        for _, d in ipairs(scan_results) do
            local ptr = gg.getValues({{ address = d.address + 0x1F, flags = gg.TYPE_QWORD }})[1]
            if ptr and ptr.value and ptr.value >= 0x10000 and ptr.value < 0x7FFFFFFFFFFF then
                local ver = gg.getValues({{ address = ptr.value + 0x10, flags = gg.TYPE_DWORD }})[1]
                local v = ver and tonumber(ver.value)
                if v == 65792 or v == 65793 or v == 16843008 or v == 16843009 then
                    local tp = gg.getValues({{ address = ptr.value + 0x80, flags = gg.TYPE_QWORD }})[1]
                    if tp and tp.value and tp.value ~= 0 then
                        local td = gg.getValues({{ address = tp.value, flags = gg.TYPE_DWORD }})[1]
                        if td and td.value and td.value ~= 0 then
                            BaseRegion = region
                            BaseGameStatusRaw = ver.address
                            BaseGameStatus = td.address
                            gg.setRanges(RANGE_VALUE)
                            return true
                        end
                    end
                end
            end
        end
    end
    gg.setRanges(RANGE_VALUE)
    return false
end

local function readStringAt(addr, maxLen)
    maxLen = maxLen or 64
    local reads = {}
    for i = 0, maxLen - 1 do reads[#reads + 1] = { address = addr + i, flags = gg.TYPE_BYTE } end
    local result = gg.getValues(reads)
    local bytes = {}
    for _, v in ipairs(result) do
        if v.value == 0 then break end
        local b = v.value < 0 and v.value + 256 or v.value
        bytes[#bytes + 1] = string.char(b)
    end
    return table.concat(bytes)
end

local PART_CAPS = {
    ["_magnet"] = 15, ["_heavyweight"] = 15, ["_glide"] = 15,
    ["_rollcage"] = 15, ["_air_control"] = 15, ["_winter_tyres"] = 15,
    ["_start_boost"] = 10, ["_jump"] = 10, ["_wheelie_boost"] = 10,
    ["_fume_boost"] = 10, ["_flip_speed_boost"] = 10,
    ["_afterburner"] = 7, ["_turbo_boost"] = 7, ["_spoiler"] = 7,
    ["_perfect_landing_boost"] = 7,
    ["_thrusters"] = 4, ["_nitro"] = 4, ["_fuel_boost"] = 4, ["_coin_boost"] = 4,
}
local function partMaxLevel(name)
    name = tostring(name or "")
    for suffix, cap in pairs(PART_CAPS) do
        if name:find(suffix .. "$") then return cap end
    end
    return 3
end
local function checkGameStatus()
    if not BaseGameStatus or BaseGameStatus == 0 then
        gg.alert("❌ Chưa scan được GameStatus!\n\n💡 Vào Garage (bấm 1 xe) rồi chạy lại script.")
        return false
    end
    return true
end

-- ═══════════════════════════════════════════════════════════════
--  LIB OFFSETS
-- ═══════════════════════════════════════════════════════════════
local libOffsets = {
    ["arm64-v8a"] = {
        [1] = { name = "Auto Win", edits = {
            {0x12602C0, "55008052r"},
            {0x12604DC, "0990321Er"},
            {0x1DFAA34, "00008052r"},
            {0x258DC40, "00000000r"}
        }},
        [2] = { name = "Fake Unlock", edits = {{0x173FE64, "20008052r"}} },
        [3] = { name = "Free Upgrades", edits = {
            {0x1000210, "0090641Er"},
            {0x100022C, "0090641Er"}
        }},
        [4] = { name = "Force Boss", edits = {
            {0x1733540, "00C15FBCr"},
            {0x1750C28, "00C15FBCr"}
        }},
        [5] = { name = "Fake VIP ", edits = {{0x17453E0, "20008052r"}} },
    },
    ["armeabi-v7a"] = {},
}

local function applyLibEdits(entry, backupTable, enable)
    if not entry or not entry.edits or #entry.edits == 0 then return false end
    if not LIB_BASE then gg.alert("❌ LIB_BASE chưa có!"); return false end
    if enable then
        for i, e in ipairs(entry.edits) do
            local off = e[1]; local strV = tostring(e[2])
            local isRel = strV:sub(-1) == "r"
            local addr = isRel and (LIB_BASE + off) or off
            local orig = gg.getValues({{address = addr, flags = gg.TYPE_DWORD}})
            if orig and orig[1] then backupTable[i] = {address = addr, value = orig[1].value} end
            if not pcall(function() gg.setValues({{address = addr, flags = gg.TYPE_DWORD, value = strV}}) end) then
                return false
            end
        end
        return true
    else
        if not backupTable or not next(backupTable) then return false end
        local restore = {}
        for _, b in pairs(backupTable) do
            restore[#restore + 1] = {address = b.address, flags = gg.TYPE_DWORD, value = b.value}
        end
        if #restore > 0 then gg.setValues(restore) end
        return true
    end
end

