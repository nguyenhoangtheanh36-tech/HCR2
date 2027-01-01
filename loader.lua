local RAW_BASE  = "https://raw.githubusercontent.com/nguyenhoangtheanh36-tech/HCR2/main/"
local CACHE_DIR = "/storage/emulated/0/ANHDEPZAI_HCR2_CACHE/"

local MODULES = {
    "modules/core.lua",
    "modules/vehicles.lua",
    "modules/events.lua",
    "modules/creative_swap.lua",
    "modules/equip_parts.lua",
}

local function readBin(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local d = f:read("*a"); f:close()
    return d
end

local function writeBin(path, data)
    local dir = path:match("^(.*)/[^/]+$")
    if dir then pcall(function() os.execute('mkdir -p "' .. dir .. '"') end) end
    local f = io.open(path, "wb")
    if not f then return false end
    f:write(data); f:close()
    return true
end

local function runModule(rel)
    local code = nil
    if gg and gg.makeRequest then
        local ok, res = pcall(gg.makeRequest, RAW_BASE .. rel)
        if ok and res and res.code == 200 and res.content and #res.content > 0 then
            code = res.content
            writeBin(CACHE_DIR .. rel, code)
        end
    end
    if not code then
        code = readBin(CACHE_DIR .. rel)
            or readBin((CACHE_DIR .. rel):gsub("^/storage/emulated/0/", "/sdcard/"))
    end
    if not code then
        gg.alert("❌ Thiếu module & cache:\n" .. rel); os.exit()
    end
    local fn, err = load(code, "@" .. rel)
    if not fn then
        gg.alert("❌ Lỗi cú pháp " .. rel .. ":\n" .. tostring(err)); os.exit()
    end
    local okRun, runErr = pcall(fn)
    if not okRun then
        gg.alert("❌ Lỗi chạy " .. rel .. ":\n" .. tostring(runErr)); os.exit()
    end
end

for _, rel in ipairs(MODULES) do
    runModule(rel)
end

-- ═══════════════════════════════════════════════════════════════
--  ABOUT
-- ═══════════════════════════════════════════════════════════════
local function About()
    local info = [[
╔══════════════════════════════════╗
║      ꧁AɴнDᴇᴘZᴀı꧂ SCRIPT V3.4      ║
╚══════════════════════════════════╝

📌 Version: V3.anhdepzai
🎮 Game: Hill Climb Racing 2
⚙️ GG: 101.1

📢 Contact:
   💬 Discord  :: Andepzai
   ✈️ Telegram :: t.me/anhdepzai360
   📺 Tik Tok :: @anh_dep_zai

⚡ FEATURES (33):
   ✅ Auto Win (ARMV8)
   ✅ Fake Unlock
   ✅ Free Upgrade
   ✅ Force Boss
   ✅ Fake VIP
   ✅ Upgrade Parts Without Scrap
   ✅ Fly Hack
   ✅ Unlock Any Vehicle
   ✅ Tracks Editor
   ✅ Vehicle Hacks
   ✅ Free Chests
   ✅ Free Purchases
   ✅ Adventure Chest Hack V1
   ✅ Debug Mode
   ✅ VIP Pass (Real)
   ✅ Max Vehicles
   ✅ Max Mastery
   ✅ Max Parts
   ✅ Set Fuel & Coins
   ✅ Unlimited In-Game Fuel 
   ✅ Mastery & Cups
   ✅ Team Event Menu
   ✅ Event Menu
   ✅ Vehicle Speed
   ✅ Global Vision
   ✅ Player Data
   ✅ Super Parts Custom
   ✅ Events Shop
   ✅ Downforce
   ✅ Hidden Garage Background
   ✅ Creative (Any Theme + Hidden)
   ✅ Swap Map
   ✅ Equip Tuning Parts
   ✅ About

⚠️ BAN ACCOUNT 
]]
    gg.alert(info, "OK")
    return MainMenu()
end


-- ═══════════════════════════════════════════════════════════════
--  MAIN MENU V3.4 (Đã tích hợp Vô hạn nhiên liệu)
-- ═══════════════════════════════════════════════════════════════
function MainMenu()
    gg.setVisible(false)
    local menu = {
        "🔥 Auto Win (ARMV8)",
        "🎭 Fake Unlock",
        "🔧 Free Upgrade",
        "👹 Force Boss (1.76.1)",
        "🎭 Fake VIP",
        "⚡ Upgrade Parts Without Scrap",
        "🚀 Fly Hack",
        "🚗 Unlock Any Vehicle",
        "🛣️ Tracks Editor",
        "🏎️ Vehicle Hacks",
        "⚡ Free Chests",
        "💳 Free Purchases",
        "🧰 Adventure Chest Hack V1",
        "💎 Debug Mode",
        "⭐ VIP Pass (Real)",
        "🚀 Max Vehicles",
        "⭐ Max Mastery",
        "🔩 Max Parts",
        "💰 Set Fuel & Coins",
        "⛽ Vô hạn nhiên liệu (In-game)",
        "🕹️ Mastery & Cups",
        "🎯 Team Event Menu",
        "🎉 Event Menu",
        "🚗 Vehicle Speed",
        "👁️ Global Vision",
        "👤 Player Data",
        "🔩 Super Parts Custom",
        "🎉 Events Shop",
        "🛞 Downforce",
        "🖼️ Mở khóa Background gara ẩn",
        "🎨 Creative (Any Theme + Hidden)",
        "🗺️ Swap Map",
        "🔩 Equip Tuning Parts",
        "ℹ️ About",
        "❌ Exit"
    }
    local verLabel = tostring(gameVersion or "Unknown")
local nowStr = os.date("%d/%m/%Y %H:%M:%S")
local title = string.format("AɴнDᴇᴘZᴀı V3.5 | Version: %s\n🕒 %s", verLabel, nowStr)
local choice = gg.choice(menu, nil, title)
    if not choice then return end
    if choice == 1 then autoWin()
    elseif choice == 2 then fakeUnlock()
    elseif choice == 3 then freeUpgrade()
    elseif choice == 4 then forceBoss()
    elseif choice == 5 then FakeVIPMenu()
    elseif choice == 6 then upgradeWithoutScrap()
    elseif choice == 7 then flyHack()
    elseif choice == 8 then unlockAnyVehicle()
    elseif choice == 9 then tracksEditor()
    elseif choice == 10 then vehicleHacksMenu()
    elseif choice == 11 then freeChests()
    elseif choice == 12 then freePurchases()
    elseif choice == 13 then advChestHackV1()
    elseif choice == 14 then debugMode()
    elseif choice == 15 then vipPassFunc()
    elseif choice == 16 then MaxVehicles()
    elseif choice == 17 then MaxMastery()
    elseif choice == 18 then MaxParts()
    elseif choice == 19 then SetFuelCoins()
    elseif choice == 20 then UnlimitedInGameFuel()
    elseif choice == 21 then MasteryCupsMenu()
    elseif choice == 22 then TeamEventMenu()
    elseif choice == 23 then EventMenu()
    elseif choice == 24 then VehicleSpeedMenu()
    elseif choice == 25 then GlobalVisionMenu()
    elseif choice == 26 then ADZ_PlayerMenu()
    elseif choice == 27 then ADZ_SuperPartsMenu()
    elseif choice == 28 then ADZ_EventsShopMenu()
    elseif choice == 29 then ADZ_DownforceMenu()
    elseif choice == 30 then ADZ_UnlockHiddenGarageBg()
    elseif choice == 31 then CreativeMenu()
    elseif choice == 32 then SwapMapMenu()
    elseif choice == 33 then equipTuningPartsMenu()
    elseif choice == 34 then About()
    elseif choice == 35 then
        ShowPrintMenu()
    end
end


-- ═══════════════════════════════════════════════════════════════
--  KHỞI ĐỘNG
-- ═══════════════════════════════════════════════════════════════
showLoadingStep("🛡️ Kiểm tra bản GameGuardian...", 5, 120)
checkRequiredGG()

showLoadingStep("🚀 AɴнDᴇᴘZᴀı V3.5 - Kiểm tra ứng dụng...", 10, 120)
checkBlocked()

showLoadingStep("⚙️ Kiểm tra GameGuardian 101.1...", 25, 120)
checkGG()

showLoadingStep("🎮 Kiểm tra HCR2...", 40, 120)
checkHCR2()

showLoadingStep("📚 Đọc libcocos2dcpp.so & kiến trúc...", 55, 120)
getLib()
archType = detectArch()
gameVersion = getHCR2Version()

if archType == 3 or archType == 4 then
    gg.alert("⚠️ Phát hiện Emulator!\nAuto Win / Fake Unlock / Free Upgrade / Force Boss sẽ không hoạt động.")
end

selectRange()

showLoadingStep("🧹 Dọn dẹp bộ nhớ tạm...", 70, 100)
gg.clearResults()
gg.clearList()
gg.setRanges(RANGE_VALUE)

showLoadingStep("🔍 Đang quét GameStatus...", 85, 120)
local foundStatus = findGameStatus()

showLoadingStep("✅ Hoàn tất khởi động!", 100, 300)
if not foundStatus then
    gg.toast("⚠️ Chưa tìm thấy GameStatus")
end

MainMenu()

while true do
    if gg.isVisible(true) then
        gg.setVisible(false)
        MainMenu()
    end
    gg.sleep(100)
end
