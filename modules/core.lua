LIB_BASE = LIB_BASE or nil
archType = archType or 0
currentRange = currentRange or nil
RANGE_VALUE = RANGE_VALUE or nil
gameVersion = gameVersion or nil
BaseGameStatus = BaseGameStatus or nil
BaseGameStatusRaw = BaseGameStatusRaw or nil
BaseRegion = BaseRegion or nil

function getArchKey()
    if archType == 1 then return "arm64-v8a"
    elseif archType == 2 then return "armeabi-v7a"
    elseif archType == 3 then return "x86_64"
    elseif archType == 4 then return "x86" end
    return "Unknown"
end

function ShowPrintMenu(reason)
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
--  CREATIVE GLOBALS
-- ═══════════════════════════════════════════════════════════════
CREATIVE = CREATIVE or { PAGE_SIZE = 75 }
_creativeAllocHandles = _creativeAllocHandles or nil
_creativeCachedAnchors = _creativeCachedAnchors or nil
_creativeAnyThemeCache = _creativeAnyThemeCache or nil
_creativeShowHiddenCache = _creativeShowHiddenCache or nil
_creativeClaimed = _creativeClaimed or {}
CREATIVE_GROUP_SLOTS = CREATIVE_GROUP_SLOTS or {
    dynamic = { ptr1 = 0x48, ptr2 = 0x50, ptr3 = 0x58 },
    static  = { ptr1 = 0x60, ptr2 = 0x68, ptr3 = 0x70 },
    props   = { ptr1 = 0x78, ptr2 = 0x80, ptr3 = 0x88 }
}
CREATIVE_GROUP_ORDER = CREATIVE_GROUP_ORDER or { "dynamic", "static", "props" }
CREATIVE_THEME_ZERO_OFFSETS = CREATIVE_THEME_ZERO_OFFSETS or { 0x00, 0x04, 0x08, 0x0C, 0x10, 0x14 }

-- ═══════════════════════════════════════════════════════════════
--  yj MODULE
-- ═══════════════════════════════════════════════════════════════
yj = yj or {}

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
--  GAME STATUS FINDER & HELPERS
-- ═══════════════════════════════════════════════════════════════
function findGameStatus()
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
                            if RANGE_VALUE then gg.setRanges(RANGE_VALUE) end
                            return true
                        end
                    end
                end
            end
        end
    end
    if RANGE_VALUE then gg.setRanges(RANGE_VALUE) end
    return false
end

function readStringAt(addr, maxLen)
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

PART_CAPS = PART_CAPS or {
    ["_magnet"] = 15, ["_heavyweight"] = 15, ["_glide"] = 15,
    ["_rollcage"] = 15, ["_air_control"] = 15, ["_winter_tyres"] = 15,
    ["_start_boost"] = 10, ["_jump"] = 10, ["_wheelie_boost"] = 10,
    ["_fume_boost"] = 10, ["_flip_speed_boost"] = 10,
    ["_afterburner"] = 7, ["_turbo_boost"] = 7, ["_spoiler"] = 7,
    ["_perfect_landing_boost"] = 7,
    ["_thrusters"] = 4, ["_nitro"] = 4, ["_fuel_boost"] = 4, ["_coin_boost"] = 4,
}

function partMaxLevel(name)
    name = tostring(name or "")
    for suffix, cap in pairs(PART_CAPS) do
        if name:find(suffix .. "$") then return cap end
    end
    return 3
end

function checkGameStatus()
    if not BaseGameStatus or BaseGameStatus == 0 then
        gg.alert("❌ Chưa scan được GameStatus!\n\n💡 Vào Garage (bấm 1 xe) rồi chạy lại script.")
        return false
    end
    return true
end

-- ═══════════════════════════════════════════════════════════════
--  LIB OFFSETS
-- ═══════════════════════════════════════════════════════════════
libOffsets = libOffsets or {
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

function applyLibEdits(entry, backupTable, enable)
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
