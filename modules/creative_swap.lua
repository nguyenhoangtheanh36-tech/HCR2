function cr_alignUp(addr, align) return addr % align == 0 and addr or (addr + align - (addr % align)) end
function cr_isClaimed(base, size) for cb, info in pairs(_creativeClaimed) do if base < cb + info.size and base + size > cb then return true end end return false end
function cr_isDangerousRegion(region)
    local perms = region.type or ""; if perms ~= "" and perms ~= "rw-p" then return true end
    local name, internal = region.name or "", region.internalName or ""
    return name:match("%.bss") or internal:match(":bss") or name:match("%.data") or internal:match(":data") or name:match("%[stack%]") or name:match("%[heap%]")
end
function cr_findEmpty(size)
    for _, region in ipairs(gg.getRangesList()) do
        if region.state == "O" and not cr_isDangerousRegion(region) and (region["end"] - region.start) >= size then
            local base = cr_alignUp(region.start, 8)
            if base + size <= region["end"] and not cr_isClaimed(base, size) then
                local reads = {}; for i = base, base + size - 1, 8 do reads[#reads+1] = {address=i, flags=32} end
                local allZero = true; for _, v in ipairs(gg.getValues(reads)) do if v.value ~= 0 then allZero = false; break end end
                if allZero then return base end
            end
        end
    end
    return nil
end
function cr_allocNew(size)
    local base = cr_findEmpty(size); if not base then return nil end; _creativeClaimed[base] = {size=size}
    return { base = base, size = size,
        write = function(self, values) local w = {}; for i, v in ipairs(values) do w[#w+1] = {address=self.base+(i-1)*8, flags=32, value=v} end; gg.setValues(w) end,
        free = function(self) local w = {}; for a = self.base, self.base + self.size - 1, 8 do w[#w+1] = {address=a, flags=32, value=0} end; gg.setValues(w); _creativeClaimed[self.base] = nil end
    }
end

function cr_getRawAnchors()
    gg.clearResults(); gg.setRanges(BaseRegion or gg.REGION_C_ALLOC); gg.searchNumber("h 20 66 6F 72 65 73 74 32 5F 67 66 78 2E 6A 73 6F 6E", 1); gg.refineNumber("h 20", 1)
    local results = gg.getResults(gg.getResultsCount()); gg.clearResults(); return results
end
function cr_verifyAnchorHash(v)
    local check = gg.getValues({{address=v.address+0x18, flags=4},{address=v.address+0x20, flags=4}})
    if check[1] and check[1].value and check[2] and check[2].value then return {address=v.address, flags=4} end
    return nil
end
function cr_verifyAnchorPtr(addr)
    local ptrA = gg.getValues({{address=addr-0x8, flags=32}})[1].value; if ptrA == 0 then return false end
    local checkA = gg.getValues({{address=ptrA+0x8, flags=4},{address=ptrA+0x10, flags=32}})
    local dwordAt8, ptr2 = checkA[1].value, checkA[2].value
    if dwordAt8 ~= 23 or ptr2 == 0 or not readStringAt(ptr2, 32):find("countryside_gfx_01.json", 1, true) then return false end
    local ptrB = gg.getValues({{address=addr+0x8, flags=32}})[1].value
    if ptrB == 0 or gg.getValues({{address=ptrB, flags=1}})[1].value ~= 26 or not readStringAt(ptrB+1, 8):find("city_gfx", 1, true) then return false end
    return true
end
function cr_resolveAnchors()
    if _creativeCachedAnchors and gg.getValues({{address=_creativeCachedAnchors[1]-0x8, flags=32}})[1].value ~= 0 then return _creativeCachedAnchors end
    _creativeCachedAnchors = nil; local raw = cr_getRawAnchors(); local valid = {}
    for _, v in ipairs(raw) do local ok = cr_verifyAnchorHash(v); if ok then valid[#valid+1] = ok end end
    local hits = gg.getValues(valid); gg.clearResults(); if not hits or #hits == 0 then return nil end
    local verified = {}; for _, hit in ipairs(hits) do
        gg.clearResults(); gg.searchNumber(hit.address, 32); local ptrs = gg.getResults(gg.getResultsCount()); gg.clearResults()
        for _, ptr in ipairs(ptrs) do if cr_verifyAnchorPtr(ptr.address) then verified[#verified+1] = ptr.address end end
    end
    if #verified == 0 then return nil end; _creativeCachedAnchors = verified; return verified
end

function cr_readSlotGroups(sPtr)
    local gv = gg.getValues({{address=sPtr+0x48,flags=32},{address=sPtr+0x50,flags=32},{address=sPtr+0x58,flags=32},{address=sPtr+0x60,flags=32},{address=sPtr+0x68,flags=32},{address=sPtr+0x70,flags=32},{address=sPtr+0x78,flags=32},{address=sPtr+0x80,flags=32},{address=sPtr+0x88,flags=32}})
    return { dynamic = {s=gv[1].value, e=gv[2].value, c=gv[3].value}, static = {s=gv[4].value, e=gv[5].value, c=gv[6].value}, props = {s=gv[7].value, e=gv[8].value, c=gv[9].value} }
end
function cr_collectPoolRange(gs, ge, dest)
    for a = gs, ge - 1, 0x8 do local p = gg.getValues({{address=a, flags=32}})[1].value; if p ~= 0 then dest[#dest+1] = p end end
end
function cr_isSentinel(sPtr) return gg.getValues({{address=sPtr, flags=1}})[1].value == 6 and readStringAt(sPtr+1, 3):find("all", 1, true) end
function cr_readAllPools(anchors)
    local pool = { dynamic = {}, static = {}, props = {} }; local anchorSlots = {}
    for _, anchor in ipairs(anchors) do for cur = anchor - 0x8, anchor + 0x1000, 0x8 do
        local sPtr = gg.getValues({{address=cur, flags=32}})[1].value; if sPtr == 0 or cr_isSentinel(sPtr) then break end
        local origGroups = cr_readSlotGroups(sPtr); anchorSlots[#anchorSlots+1] = {addr=cur, sPtr=sPtr, origGroups=origGroups}
        for _, grp in ipairs(CREATIVE_GROUP_ORDER) do local g = origGroups[grp]; if g.s ~= 0 and g.e > g.s then cr_collectPoolRange(g.s, g.e, pool[grp]) end end
    end end
    return pool, anchorSlots
end
function cr_chunkPool(pool)
    local pages = { dynamic = {}, static = {}, props = {} }
    for _, grp in ipairs(CREATIVE_GROUP_ORDER) do local src = pool[grp]; local i = 1; while i <= #src do local page = {}; for j = i, math.min(i+CREATIVE.PAGE_SIZE-1, #src) do page[#page+1] = src[j] end; pages[grp][#pages[grp]+1] = page; i = i + CREATIVE.PAGE_SIZE end end
    return pages
end
function cr_zeroRequiresTheme(sPtr, writes) for _, off in ipairs(CREATIVE_THEME_ZERO_OFFSETS) do writes[#writes+1] = {address=sPtr+off, flags=4, value=0} end end
function cr_writeHiddenTheme(sPtr, writes) writes[#writes+1] = {address=sPtr+0x00, flags=1, value=0x0C}; for i, b in ipairs({0x68,0x69,0x64,0x64,0x65,0x6E}) do writes[#writes+1] = {address=sPtr+i, flags=1, value=b} end end
function cr_zeroGroupSlot(sPtr, gs, writes) writes[#writes+1] = {address=sPtr+gs.ptr1, flags=32, value=0}; writes[#writes+1] = {address=sPtr+gs.ptr2, flags=32, value=0}; writes[#writes+1] = {address=sPtr+gs.ptr3, flags=32, value=0} end

function cr_anyThemeRevert()
    local cache = _creativeAnyThemeCache; if not cache then gg.toast("Nothing to revert"); return end
    local writes = {}; for _, slot in ipairs(cache.slots) do local og, sp = slot.origGroups, slot.sPtr
        writes[#writes+1] = {address=sp+0x48, flags=32, value=og.dynamic.s}; writes[#writes+1] = {address=sp+0x50, flags=32, value=og.dynamic.e}; writes[#writes+1] = {address=sp+0x58, flags=32, value=og.dynamic.c}
        writes[#writes+1] = {address=sp+0x60, flags=32, value=og.static.s}; writes[#writes+1] = {address=sp+0x68, flags=32, value=og.static.e}; writes[#writes+1] = {address=sp+0x70, flags=32, value=og.static.c}
        writes[#writes+1] = {address=sp+0x78, flags=32, value=og.props.s}; writes[#writes+1] = {address=sp+0x80, flags=32, value=og.props.e}; writes[#writes+1] = {address=sp+0x88, flags=32, value=og.props.c}
        for _, rb in ipairs(slot.origTheme) do writes[#writes+1] = rb end
    end
    gg.setValues(writes); if _creativeAllocHandles then for _, h in ipairs(_creativeAllocHandles) do h:free() end; _creativeAllocHandles = nil end
    _creativeAnyThemeCache = nil; gg.toast("Reverted " .. #cache.slots .. " slot(s)")
end
function cr_anyThemeApply()
    if archType ~= 1 or not tostring(gameVersion):find("1.76.1", 1, true) then
        gg.alert("⚠️ Any Theme Objects chỉ hỗ trợ HCR2 1.76.1 ARM64.\nThiết bị/game hiện tại: " .. tostring(gameVersion) .. " / arch=" .. tostring(archType))
        return
    end
    if _creativeAnyThemeCache then gg.toast("Already applied"); return end
    local anchors = cr_resolveAnchors(); if not anchors then return end
    local pool, anchorSlots = cr_readAllPools(anchors); if #anchorSlots == 0 then return end
    local pages = cr_chunkPool(pool); local numPages = math.min(math.max(#pages.dynamic, #pages.static, #pages.props), #anchorSlots)
    for _, slot in ipairs(anchorSlots) do local r = {}; for i = 0, 6 do r[i+1] = {address=slot.sPtr+i, flags=1} end; slot.origTheme = gg.getValues(r) or {} end
    local allocHandles = {}; local pageAllocs = {}
    for pi = 1, numPages do pageAllocs[pi] = {}; for _, grp in ipairs(CREATIVE_GROUP_ORDER) do local pg = pages[grp][pi]; if pg and #pg > 0 then local h = cr_allocNew(#pg * 8); if not h then for _, hh in ipairs(allocHandles) do hh:free() end; return end; h:write(pg); allocHandles[#allocHandles+1] = h; pageAllocs[pi][grp] = h end end end
    local allWrites = {}
    for pi = 1, numPages do local sPtr = anchorSlots[pi].sPtr
        for _, grp in ipairs(CREATIVE_GROUP_ORDER) do local gs, h, pg = CREATIVE_GROUP_SLOTS[grp], pageAllocs[pi][grp], pages[grp][pi]
            if h and pg and #pg > 0 then local endAddr = h.base + #pg * 8; allWrites[#allWrites+1] = {address=sPtr+gs.ptr1, flags=32, value=h.base}; allWrites[#allWrites+1] = {address=sPtr+gs.ptr2, flags=32, value=endAddr}; allWrites[#allWrites+1] = {address=sPtr+gs.ptr3, flags=32, value=endAddr}
            else cr_zeroGroupSlot(sPtr, gs, allWrites) end
        end
        cr_zeroRequiresTheme(sPtr, allWrites)
    end
    for si = numPages + 1, #anchorSlots do cr_writeHiddenTheme(anchorSlots[si].sPtr, allWrites) end
    gg.setValues(allWrites); _creativeAllocHandles = allocHandles; _creativeAnyThemeCache = { slots = anchorSlots }
end
function cr_anyThemeObjects(state) if state then cr_anyThemeApply() else cr_anyThemeRevert() end end

function cr_collectHiddenInPtr(ptr, dest)
    local rangeR = gg.getValues({{address=ptr+0x30, flags=32},{address=ptr+0x38, flags=32}}); local pStart, pEnd = rangeR[1].value, rangeR[2].value
    if pStart == 0 or pEnd <= pStart or (pEnd - pStart) > 0x10000 then return end
    for cur2 = pStart, pEnd - 1, 0x8 do local ptr3 = gg.getValues({{address=cur2, flags=32}})[1].value; if ptr3 ~= 0 then dest[#dest+1] = {address=ptr3+0x101, flags=1, value=0} end end
end
function cr_collectHidden(anchors)
    local targets = {}
    for _, anchor in ipairs(anchors) do for cur = anchor - 0x20, anchor + 0x1000, 0x8 do local ptr = gg.getValues({{address=cur, flags=32}})[1].value; if ptr == 0 or cr_isSentinel(ptr) then break end; cr_collectHiddenInPtr(ptr, targets) end end
    return targets
end
function cr_showHiddenObjects(state)
    if not state then
        if not _creativeShowHiddenCache then return end
        gg.setValues(_creativeShowHiddenCache)
        _creativeShowHiddenCache = nil
        gg.toast("Hidden objects restored")
        return
    end
    if archType ~= 1 or not tostring(gameVersion):find("1.76.1", 1, true) then
        gg.alert("⚠️ Show Hidden Objects chỉ hỗ trợ HCR2 1.76.1 ARM64.\nThiết bị/game hiện tại: " .. tostring(gameVersion) .. " / arch=" .. tostring(archType))
        return
    end
    local anchors = cr_resolveAnchors(); if not anchors then return end
    local targets = cr_collectHidden(anchors); if #targets == 0 then return end
    if not _creativeShowHiddenCache then
        local r = {}; for _, w in ipairs(targets) do r[#r+1] = {address=w.address, flags=w.flags} end
        _creativeShowHiddenCache = gg.getValues(r)
    end
    gg.setValues(targets)
end

local function CreativeMenu()
    local items = {
        "🎨 Any Theme Objects " .. (_creativeAnyThemeCache and "🟢 ON" or "⚫ OFF"),
        "👁️ Show Hidden Objects " .. (_creativeShowHiddenCache and "🟢 ON" or "⚫ OFF"),
        "⬅️ Quay lại"
    }
    local c = gg.choice(items, nil, "🎨 CREATIVE | ANHDEPZAI")
    if not c or c == 3 then return MainMenu() end
    if c == 1 then cr_anyThemeObjects(_creativeAnyThemeCache == nil)
    elseif c == 2 then cr_showHiddenObjects(_creativeShowHiddenCache == nil) end
    return CreativeMenu()
end


-- ═══════════════════════════════════════════════════════════════
--  SWAP MAP (tích hợp từ swap map v2.lua)
--  Dùng vùng nhớ đã chọn ở bước khởi động: C alloc / C data / Other.
-- ═══════════════════════════════════════════════════════════════
local function SwapMapMenu()
    if not RANGE_VALUE then
        gg.alert("❌ Chưa chọn vùng nhớ. Hãy khởi động lại script và chọn C alloc / C data / Other.")
        return MainMenu()
    end
    CZGZGZG = RANGE_VALUE
    gg.setRanges(CZGZGZG)
    LPP3()
    return MainMenu()
end

function LPP3()
   DRAYQ = gg.choice( {
	 "Forest",
	 "Mountain",
	 "Mine",
	 "Desert Valley",
	 "Exit"} , 0, "By ANHDEPZAI")
        if DRAYQ == nil then else
        if DRAYQ == 1 then DFK='h 6A 73 6F 6E 2F 6C 65 76 65 6C 73 2F 66 6F 72 65 73 74 5F 64 69 73 74 61 6E 63 65 2E 6A 73 6F 6E' o1() end
        if DRAYQ == 2 then DFK='h 6A 73 6F 6E 2F 6C 65 76 65 6C 73 2F 6D 6F 75 6E 74 61 69 6E 5F 64 69 73 74 61 6E 63 65 5F 30 31 2E 6A 73 6F 6E' o1() end
        if DRAYQ == 3 then DFK='h 6A 73 6F 6E 2F 6C 65 76 65 6C 73 2F 6D 69 6E 65 5F 64 69 73 74 61 6E 63 65 2E 6A 73 6F 6E' o1() end
        if DRAYQ == 4 then DFK='h 6A 73 6F 6E 2F 6C 65 76 65 6C 73 2F 72 6F 75 74 65 36 36 5F 64 69 73 74 61 6E 63 65 2E 6A 73 6F 6E' o1() end
        if DRAYQ == 5 then return end
    end
end

function o1()
   hjka = gg.choice( {
	 "3d test ",
"amused park cup",
"amused park cup 2",
"amusementpark cup 3",
"amusementpark distance",
"amusementpark glitchtest",
"amusement park distance",
"ancient arena distance 1",
"angry bill ",
"angry bill  03",
"angry bill event ",
"angry jump ",
"arena cup",
"arena cup 2",
"arena hard distance ",
"backwaterbog crocodile cup ",
"beach cup 4",
"beach cup ",
"beach distance ",
"big air cup ",
"boards ",
"boards  easy",
"boggy road ",
"bog cup ",
"bonus level ",
"cargo  2",
"cargo event ",
"city 01 ",
"city 02 ",
"city capital 01 ",
"city distance ",
"city hard distance ",
"city highway 01 ",
"city highway 02 ",
"city highway 03 ",
"city highway 04 ",
"city lights 01 ",
"clacier cup 1",
"classic event ",
"cny event ",
"collect balloons event",
"countryside ",
"countryside cup 01 ",
"countryside cup 02 ",
"countryside cup 03 ",
"countryside distance ",
"countryside sensor dev ",
"cuptown cup",
"cuptown cup 02",
"cuptown distance",
"cuptown distance  test",
"cuptown easy cup",
"darkforest distance ",
"dark forest cup ",
"dark roads ",
"desert caves ",
"desert to city ",
"downhill ",
"downhill cup ",
"downhill trials ",
"easy mine ",
"equip tuningparts event",
"floor is lava ",
"football 01 ",
"forest 01 ",
"forest 02 ",
"forest 03 ",
"forest 04 ",
"forest 05 ",
"forest ",
"forest cup logs ",
"forest distance ",
"forest hard distance ",
"formula city 2 ",
"formula city ",
"glacier cup 04",
"glacier cup 2",
"glacier distance ",
"gloomvale cup ",
"gravityland ",
"halloween 2",
"halloween event ",
"halloween event  2",
"halloween event  3",
"hallo cup ",
"hillclimb2 ",
"hillclimb mine ",
"hillclimb mountain ",
"hillclimb winter ",
"jump cargo ",
"jump original ",
"level arena bronze",
"level countryside ",
"level forest2 ",
"level tutorial",
"long city 01 ",
"long desert ",
"long glacier 01 ",
"long mine 01 ",
"long winter ",
"marshland cup ",
"mine ",
"mine  2",
"mine distance ",
"moon ",
"moon distance ",
"moon tricks ",
"mountain 01 ",
"mountain 02 ",
"mountain 06 ",
"mountain 07 ",
"mountain ",
"mountain bridges ",
"mountain cup 01 ",
"mountain distance ",
"mountain downhill 01",
"nationalpark distance",
"nationalpark distance ",
"paradisebay",
"potatofield",
"rocky road ",
"rocky road  verse3",
"roofs 01 ",
"roofs 02 ",
"rookie cup ",
"rookie forest ",
"route66 distance ",
"route66 fast ",
"route66 slow ",
"savanna cup",
"savanna distance ",
"skill ",
"speedball ",
"spring falls cup",
"spring falls cup 03",
"stormrider cup",
"testarea ",
"test ",
"test  deform",
"test cup ",
"test water ",
"thunderstorm avoid event",
"trailerpark cup",
"trailerpark distance ",
"tunnels ",
"tutorial 6",
"tutorial ",
"underwater cup 1",
"underwater cup ",
"underwater distance ",
"underwater kraken cup 1",
"underwater long cup 1",
"uphill cup ",
"water run ",
"wheelie ",
"winter cup ",
"winter cup  easy",
"winter cup  tuningparts",
"winter distance ",
"winter hard distance ",
"workshop cup ",
"workshop distance ",
"workshop factory cup ",
"bobble-head",
"double-exhaust",
"exhaust-extreme",
"exhaust-long",
"exhaust-turned",
"horn",
"mirror-green",
"rocket",
"adv_token_stack01",
"coin_stack01",
"coin_stack02",
"dual_room",
"gemcoin_stack01",
"gemcoin_stack02",
"gem_stack01",
"gem_stack02",
"single_adv_token",
"single_coin",
"single_diamond1",
"single_diamond2",
"single_diamond3",
"single_room",
"helipack",
"driver",
"driver_naked",
"driver_sitting",
"driver-hat",
"Abduction Alert",
"Thunder 6",
"Halloween",
"Pumpkin Halloween",
"crystal caverns test",
"crystal caverns distrance",
"bonus levels",
"hillclimb savanna blocks",
"water run ta blocks",
"nikita",
"hillclimb gloomvale",
"uphills blocks",
"greatbelow cup",
"xmas_chaser_3_team",
"the climb"} , 0, "By anhdepzai")
if hjka == nil then else
if hjka==1 then QQA="rube/levels/3d_test_blocks.rube" zxcz() end
if hjka==2 then QQA="rube/levels/amused_park_cup.rube" zxcz() end
if hjka==3 then QQA="rube/levels/amused_park_cup_2.rube" zxcz() end
if hjka==4 then QQA="rube/levels/amusementpark_cup_3.rube" zxcz() end
if hjka==5 then QQA="rube/levels/amusementpark_distance.rube" zxcz() end
if hjka==6 then QQA="rube/levels/amusementpark_glitchtest.rube" zxcz() end
if hjka==7 then QQA="rube/levels/amusement_park_distance.rube" zxcz() end
if hjka==8 then QQA="rube/levels/ancient_arena_distance_1.rube" zxcz() end
if hjka==9 then QQA="rube/levels/angry_bill_blocks.rube" zxcz() end
if hjka==10 then QQA="rube/levels/angry_bill_blocks_03.rube" zxcz() end
if hjka==11 then QQA="rube/levels/angry_bill_event_blocks.rube" zxcz() end
if hjka==12 then QQA="rube/levels/angry_jump_blocks.rube" zxcz() end
if hjka==13 then QQA="rube/levels/arena_cup.rube" zxcz() end
if hjka==14 then QQA="rube/levels/arena_cup_2.rube" zxcz() end
if hjka==15 then QQA="rube/levels/arena_hard_distance_blocks.rube" zxcz() end
if hjka==16 then QQA="rube/levels/backwaterbog_crocodile_cup_blocks.rube" zxcz() end
if hjka==17 then QQA="rube/levels/beach_cup_4.rube" zxcz() end
if hjka==18 then QQA="rube/levels/beach_cup_blocks.rube" zxcz() end
if hjka==19 then QQA="rube/levels/beach_distance_blocks.rube" zxcz() end
if hjka==20 then QQA="rube/levels/big_air_cup_blocks.rube" zxcz() end
if hjka==21 then QQA="rube/levels/boards_blocks.rube" zxcz() end
if hjka==22 then QQA="rube/levels/boards_blocks_easy.rube" zxcz() end
if hjka==23 then QQA="rube/levels/boggy_road_blocks.rube" zxcz() end
if hjka==24 then QQA="rube/levels/bog_cup_blocks.rube" zxcz() end
if hjka==25 then QQA="rube/levels/bonus_level_blocks.rube" zxcz() end
if hjka==26 then QQA="rube/levels/cargo_blocks_2.rube" zxcz() end
if hjka==27 then QQA="rube/levels/cargo_event_blocks.rube" zxcz() end
if hjka==28 then QQA="rube/levels/city_01_blocks.rube" zxcz() end
if hjka==29 then QQA="rube/levels/city_02_blocks.rube" zxcz() end
if hjka==30 then QQA="rube/levels/city_capital_01_blocks.rube" zxcz() end
if hjka==31 then QQA="rube/levels/city_distance_blocks.rube" zxcz() end
if hjka==32 then QQA="rube/levels/city_hard_distance_blocks.rube" zxcz() end
if hjka==33 then QQA="rube/levels/city_highway_01_blocks.rube" zxcz() end
if hjka==34 then QQA="rube/levels/city_highway_02_blocks.rube" zxcz() end
if hjka==35 then QQA="rube/levels/city_highway_03_blocks.rube" zxcz() end
if hjka==36 then QQA="rube/levels/city_highway_04_blocks.rube" zxcz() end
if hjka==37 then QQA="rube/levels/city_lights_01_blocks.rube" zxcz() end
if hjka==38 then QQA="rube/levels/clacier_cup_1.rube" zxcz() end
if hjka==39 then QQA="rube/levels/classic_event_blocks.rube" zxcz() end
if hjka==40 then QQA="rube/levels/cny_event_blocks.rube" zxcz() end
if hjka==41 then QQA="rube/levels/collect_balloons_event.rube" zxcz() end
if hjka==42 then QQA="rube/levels/countryside_blocks.rube" zxcz() end
if hjka==43 then QQA="rube/levels/countryside_cup_01_blocks.rube" zxcz() end
if hjka==44 then QQA="rube/levels/countryside_cup_02_blocks.rube" zxcz() end
if hjka==45 then QQA="rube/levels/countryside_cup_03_blocks.rube" zxcz() end
if hjka==46 then QQA="rube/levels/countryside_distance_blocks.rube" zxcz() end
if hjka==47 then QQA="rube/levels/countryside_sensor_dev_blocks.rube" zxcz() end
if hjka==48 then QQA="rube/levels/cuptown_cup.rube" zxcz() end
if hjka==49 then QQA="rube/levels/cuptown_cup_02.rube" zxcz() end
if hjka==50 then QQA="rube/levels/cuptown_distance.rube" zxcz() end
if hjka==51 then QQA="rube/levels/cuptown_distance_blocks_test.rube" zxcz() end
if hjka==52 then QQA="rube/levels/cuptown_easy_cup.rube" zxcz() end
if hjka==53 then QQA="rube/levels/darkforest_distance_blocks.rube" zxcz() end
if hjka==54 then QQA="rube/levels/dark_forest_cup_blocks.rube" zxcz() end
if hjka==55 then QQA="rube/levels/dark_roads_blocks.rube" zxcz() end
if hjka==56 then QQA="rube/levels/desert_caves_blocks.rube" zxcz() end
if hjka==57 then QQA="rube/levels/desert_to_city_blocks.rube" zxcz() end
if hjka==58 then QQA="rube/levels/downhill_blocks.rube" zxcz() end
if hjka==59 then QQA="rube/levels/downhill_cup_blocks.rube" zxcz() end
if hjka==60 then QQA="rube/levels/downhill_trials_blocks.rube" zxcz() end
if hjka==61 then QQA="rube/levels/easy_mine_blocks.rube" zxcz() end
if hjka==62 then QQA="rube/levels/equip_tuningparts_event.rube" zxcz() end
if hjka==63 then QQA="rube/levels/floor_is_lava_blocks.rube" zxcz() end
if hjka==64 then QQA="rube/levels/football_01_blocks.rube" zxcz() end
if hjka==65 then QQA="rube/levels/forest_01_blocks.rube" zxcz() end
if hjka==66 then QQA="rube/levels/forest_02_blocks.rube" zxcz() end
if hjka==67 then QQA="rube/levels/forest_03_blocks.rube" zxcz() end
if hjka==68 then QQA="rube/levels/forest_04_blocks.rube" zxcz() end
if hjka==69 then QQA="rube/levels/forest_05_blocks.rube" zxcz() end
if hjka==70 then QQA="rube/levels/forest_blocks.rube" zxcz() end
if hjka==71 then QQA="rube/levels/forest_cup_logs_blocks.rube" zxcz() end
if hjka==72 then QQA="rube/levels/forest_distance_blocks.rube" zxcz() end
if hjka==73 then QQA="rube/levels/forest_hard_distance_blocks.rube" zxcz() end
if hjka==74 then QQA="rube/levels/formula_city_2_blocks.rube" zxcz() end
if hjka==75 then QQA="rube/levels/formula_city_blocks.rube" zxcz() end
if hjka==76 then QQA="rube/levels/glacier_cup_04.rube" zxcz() end
if hjka==77 then QQA="rube/levels/glacier_cup_2.rube" zxcz() end
if hjka==78 then QQA="rube/levels/glacier_distance_blocks.rube" zxcz() end
if hjka==79 then QQA="rube/levels/gloomvale_cup_blocks.rube" zxcz() end
if hjka==80 then QQA="rube/levels/gravityland_blocks.rube" zxcz() end
if hjka==81 then QQA="rube/levels/halloween_blocks2.rube" zxcz() end
if hjka==82 then QQA="rube/levels/halloween_event_blocks.rube" zxcz() end
if hjka==83 then QQA="rube/levels/halloween_event_blocks_2.rube" zxcz() end
if hjka==84 then QQA="rube/levels/halloween_event_blocks_3.rube" zxcz() end
if hjka==85 then QQA="rube/levels/hallo_cup_blocks.rube" zxcz() end
if hjka==86 then QQA="rube/levels/hillclimb2_blocks.rube" zxcz() end
if hjka==87 then QQA="rube/levels/hillclimb_mine_blocks.rube" zxcz() end
if hjka==88 then QQA="rube/levels/hillclimb_mountain_blocks.rube" zxcz() end
if hjka==89 then QQA="rube/levels/hillclimb_winter_blocks.rube" zxcz() end
if hjka==90 then QQA="rube/levels/jump_cargo_blocks.rube" zxcz() end
if hjka==91 then QQA="rube/levels/jump_original_blocks.rube" zxcz() end
if hjka==92 then QQA="rube/levels/level_arena_bronze.rube" zxcz() end
if hjka==93 then QQA="rube/levels/level_countryside_blocks.rube" zxcz() end
if hjka==94 then QQA="rube/levels/level_forest2_blocks.rube" zxcz() end
if hjka==95 then QQA="rube/levels/level_tutorial.rube" zxcz() end
if hjka==96 then QQA="rube/levels/long_city_01_blocks.rube" zxcz() end
if hjka==97 then QQA="rube/levels/long_desert_blocks.rube" zxcz() end
if hjka==98 then QQA="rube/levels/long_glacier_01_blocks.rube" zxcz() end
if hjka==99 then QQA="rube/levels/long_mine_01_blocks.rube" zxcz() end
if hjka==100 then QQA="rube/levels/long_winter_blocks.rube" zxcz() end
if hjka==101 then QQA="rube/levels/marshland_cup_blocks.rube" zxcz() end
if hjka==102 then QQA="rube/levels/mine_blocks.rube" zxcz() end
if hjka==103 then QQA="rube/levels/mine_blocks_2.rube" zxcz() end
if hjka==104 then QQA="rube/levels/mine_distance_blocks.rube" zxcz() end
if hjka==105 then QQA="rube/levels/moon_blocks.rube" zxcz() end
if hjka==106 then QQA="rube/levels/moon_distance_blocks.rube" zxcz() end
if hjka==107 then QQA="rube/levels/moon_tricks_blocks.rube" zxcz() end
if hjka==108 then QQA="rube/levels/mountain_01_blocks.rube" zxcz() end
if hjka==109 then QQA="rube/levels/mountain_02_blocks.rube" zxcz() end
if hjka==110 then QQA="rube/levels/mountain_06_blocks.rube" zxcz() end
if hjka==111 then QQA="rube/levels/mountain_07_blocks.rube" zxcz() end
if hjka==112 then QQA="rube/levels/mountain_blocks.rube" zxcz() end
if hjka==113 then QQA="rube/levels/mountain_bridges_blocks.rube" zxcz() end
if hjka==114 then QQA="rube/levels/mountain_cup_01_blocks.rube" zxcz() end
if hjka==115 then QQA="rube/levels/mountain_distance_blocks.rube" zxcz() end
if hjka==116 then QQA="rube/levels/mountain_downhill_01.rube" zxcz() end
if hjka==117 then QQA="rube/levels/nationalpark_distance.rube" zxcz() end
if hjka==118 then QQA="rube/levels/nationalpark_distance_blocks.rube" zxcz() end
if hjka==119 then QQA="rube/levels/paradisebay.rube" zxcz() end
if hjka==120 then QQA="rube/levels/potatofield.rube" zxcz() end
if hjka==121 then QQA="rube/levels/rocky_road_blocks.rube" zxcz() end
if hjka==122 then QQA="rube/levels/rocky_road_blocks_verse3.rube" zxcz() end
if hjka==123 then QQA="rube/levels/roofs_01_blocks.rube" zxcz() end
if hjka==124 then QQA="rube/levels/roofs_02_blocks.rube" zxcz() end
if hjka==125 then QQA="rube/levels/rookie_cup_blocks.rube" zxcz() end
if hjka==126 then QQA="rube/levels/rookie_forest_blocks.rube" zxcz() end
if hjka==127 then QQA="rube/levels/route66_distance_blocks.rube" zxcz() end
if hjka==128 then QQA="rube/levels/route66_fast_blocks.rube" zxcz() end
if hjka==129 then QQA="rube/levels/route66_slow_blocks.rube" zxcz() end
if hjka==130 then QQA="rube/levels/savanna_cup.rube" zxcz() end
if hjka==131 then QQA="rube/levels/savanna_distance_blocks.rube" zxcz() end
if hjka==132 then QQA="rube/levels/skill_blocks.rube" zxcz() end
if hjka==133 then QQA="rube/levels/speedball_blocks.rube" zxcz() end
if hjka==134 then QQA="rube/levels/spring_falls_cup.rube" zxcz() end
if hjka==135 then QQA="rube/levels/spring_falls_cup_03.rube" zxcz() end
if hjka==136 then QQA="rube/levels/stormrider_cup.rube" zxcz() end
if hjka==137 then QQA="rube/levels/testarea_blocks.rube" zxcz() end
if hjka==138 then QQA="rube/levels/test_blocks.rube" zxcz() end
if hjka==139 then QQA="rube/levels/test_blocks_deform.rube" zxcz() end
if hjka==140 then QQA="rube/levels/test_cup_blocks.rube" zxcz() end
if hjka==141 then QQA="rube/levels/test_water_blocks.rube" zxcz() end
if hjka==142 then QQA="rube/levels/thunderstorm_avoid_event.rube" zxcz() end
if hjka==143 then QQA="rube/levels/trailerpark_cup.rube" zxcz() end
if hjka==144 then QQA="rube/levels/trailerpark_distance_blocks.rube" zxcz() end
if hjka==145 then QQA="rube/levels/tunnels_blocks.rube" zxcz() end
if hjka==146 then QQA="rube/levels/tutorial_6.rube" zxcz() end
if hjka==147 then QQA="rube/levels/tutorial_blocks.rube" zxcz() end
if hjka==148 then QQA="rube/levels/underwater_cup_1.rube" zxcz() end
if hjka==149 then QQA="rube/levels/underwater_cup_blocks.rube" zxcz() end
if hjka==150 then QQA="rube/levels/underwater_distance_blocks.rube" zxcz() end
if hjka==151 then QQA="rube/levels/underwater_kraken_cup_1.rube" zxcz() end
if hjka==152 then QQA="rube/levels/underwater_long_cup_1.rube" zxcz() end
if hjka==153 then QQA="rube/levels/uphill_cup_blocks.rube" zxcz() end
if hjka==154 then QQA="rube/levels/water_run_blocks.rube" zxcz() end
if hjka==155 then QQA="rube/levels/wheelie_blocks.rube" zxcz() end
if hjka==156 then QQA="rube/levels/winter_cup_blocks.rube" zxcz() end
if hjka==157 then QQA="rube/levels/winter_cup_blocks_easy.rube" zxcz() end
if hjka==158 then QQA="rube/levels/winter_cup_blocks_tuningparts.rube" zxcz() end
if hjka==159 then QQA="rube/levels/winter_distance_blocks.rube" zxcz() end
if hjka==160 then QQA="rube/levels/winter_hard_distance_blocks.rube" zxcz() end
if hjka==161 then QQA="rube/levels/workshop_cup_blocks.rube" zxcz() end
if hjka==162 then QQA="rube/levels/workshop_distance_blocks.rube" zxcz() end
if hjka==163 then QQA="rube/levels/workshop_factory_cup_blocks.rube" zxcz() end
if hjka==164 then QQA="rube/attachments/bobble-head.rube" zxcz() end
if hjka==165 then QQA="rube/attachments/double-exhaust.rube" zxcz() end
if hjka==166 then QQA="rube/attachments/exhaust-extreme.rube" zxcz() end
if hjka==167 then QQA="rube/attachments/exhaust-long.rube" zxcz() end
if hjka==168 then QQA="rube/attachments/exhaust-turned.rube" zxcz() end
if hjka==169 then QQA="rube/attachments/horn.rube" zxcz() end
if hjka==170 then QQA="rube/attachments/mirror-green.rube" zxcz() end
if hjka==171 then QQA="rube/attachments/rocket.rube" zxcz() end
if hjka==172 then QQA="rube/elements/adv_token_stack01.rube" zxcz() end
if hjka==173 then QQA="rube/elements/coin_stack01.rube" zxcz() end
if hjka==174 then QQA="rube/elements/coin_stack02.rube" zxcz() end
if hjka==175 then QQA="rube/elements/dual_room.rube" zxcz() end
if hjka==176 then QQA="rube/elements/gemcoin_stack01.rube" zxcz() end
if hjka==177 then QQA="rube/elements/gemcoin_stack02.rube" zxcz() end
if hjka==178 then QQA="rube/elements/gem_stack01.rube" zxcz() end
if hjka==179 then QQA="rube/elements/gem_stack02.rube" zxcz() end
if hjka==180 then QQA="rube/elements/single_adv_token.rube" zxcz() end
if hjka==181 then QQA="rube/elements/single_coin.rube" zxcz() end
if hjka==182 then QQA="rube/elements/single_diamond1.rube" zxcz() end
if hjka==183 then QQA="rube/elements/single_diamond2.rube" zxcz() end
if hjka==184 then QQA="rube/elements/single_diamond3.rube" zxcz() end
if hjka==185 then QQA="rube/elements/single_room.rube" zxcz() end
if hjka==186 then QQA="rube/equipment/helipack.rube" zxcz() end
if hjka==187 then QQA="rube/driver.rube" zxcz() end
if hjka==188 then QQA="rube/driver_naked.rube" zxcz() end
if hjka==189 then QQA="rube/driver_sitting.rube" zxcz() end
if hjka==190 then QQA="rube/driver-hat.rube" zxcz() end
if hjka==191 then QQA="rube/levels/ufo_team_event_blocks.rube" zxcz() end
if hjka==192 then QQA="rube/levels/thunder_event_blocks.rube" zxcz() end
if hjka==193 then QQA="rube/levels/halloween_event_blocks_3_r.rube" zxcz() end
if hjka==194 then QQA="rube/levels/angry_halloween_event.rube" zxcz() end
if hjka==195 then QQA="rube/levels/crystal_caverns_test.rubee" zxcz() end
if hjka==196 then QQA="rube/levels/crystal_caverns_distance.rube" zxcz() end
if hjka==197 then QQA="rube/levels/bonus_level_blocks.rube" zxcz() end
if hjka==198 then QQA="rube/levels/hillclimb_savanna_blocks.rube" zxcz() end
if hjka==199 then QQA="rube/levels/water_run_ta_blocks.rube" zxcz() end
if hjka==200 then QQA="rube/levels/heist_02.rube" zxcz() end
if hjka==201 then QQA="rube/levels/hillclimb_gloomvale.rube" zxcz() end
if hjka==202 then QQA="rube/levels/uphills_blocks.rube" zxcz() end
if hjka==203 then QQA="rube/levels/xmas_events_blocks2.rube" zxcz() end
if hjka==204 then QQA="rube/levels/xmas_events_blocks2.rube" zxcz() end
if hjka==205 then QQA="rube/levels/the_climb_005/glacier_02.rube" zxcz() end
    end
end
function DEESA()
AAA = v[ZZCR].address
QQQQW=gg.getValues({{address = v[ZZCR].address-16, flags = gg.TYPE_DWORD}})

WSS = QQQQW[1].value
VVC=0
VVB=0

if WSS ==37 then
else
ZZCR=ZZCR+1
DEESA()
end
end
function DEES()
if ZERRDD==1 then
DEESA()
else
DEESX()
end
end
function DEESXAA()
AAA = jg[1].address + 0x1C0 +8
GTA=gg.getValues({{address = AAA, flags = gg.TYPE_DWORD}})
ZZCR=ZZCR+1
GTT = GTA[1].value
if GTT==49 then AAA = jg[1].address + 0x1C0
AAA=AAA+8
gg.clearResults() else DEESX() end
end
function DEESX()
gg.clearResults()
AAA = v[ZZCR].address
gg.searchNumber(""..AAA.."", gg.TYPE_QWORD, false, gg.SIGN_EQUAL, 0, -1)
jg=gg.getResults(1)
sl=gg.getResultCount()

if sl==1 then
DEESXAA()

else
ZZCR=ZZCR+1
DEESX()
end
end
function zxcz()
ZZCR=1
gg.clearResults()
GYYYD=string.len(QQA)
gg.setRanges(CZGZGZG)
gg.clearList()
gg.clearResults()
gg.setVisible(false)
gg.clearList()
gg.setVisible(false)
gg.searchNumber(""..DFK.."", gg.TYPE_BYTE)
gg.searchNumber(":json/", gg.TYPE_BYTE)
gg.searchNumber(":j", gg.TYPE_BYTE)
v = gg.getResults(10000)
DEESX()
gg.setVisible(false)

XCD=gg.getValues({{address = AAA+16, flags = gg.TYPE_QWORD}})
gg.setValues({{address = AAA+8,flags = gg.TYPE_DWORD,value = GYYYD}})
gg.clearList()
SDREE = XCD[1].value
gg.clearResults()
gg.startFuzzy(gg.TYPE_BYTE, SDREE, SDREE+48)
gg.getResults(GYYYD)
gg.editAll(":"..QQA.."", gg.TYPE_BYTE)
gg.setVisible(false)

gg.toast("✅")
gg.clearResults()
gg.clearList()
ZERRDD=0
end

