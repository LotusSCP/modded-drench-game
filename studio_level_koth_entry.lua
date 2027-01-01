-- level_koth_entry: made in Oldfart Studio from level_koth_entry.lvl. Written by the Studio's export;
-- edit the level in the Studio (its project file), not here.
local O = {
    key = "level_koth_entry",
    name = "level_koth_entry",
    entry = "level_koth_entry",
    register = false,
    vanilla = false,
    patch = true,
    baked = false,
    changed = nil,
    entry_kind = nil,
    number = nil,
    course_name = nil,
    course = 0,
    areas = {
        [1] = {
            p8 = {
                geo = nil,
                nodes = 12,
                hide = {  },
                del = {  },
                add = {  },
                rooms = 0,
                switch = {  }
            }
        }
    },
    stars = {},
    command = nil,
    actpieces = nil
}

-- The runtime half of a level made in Oldfart Studio from an opened level
-- (STUDIO P2). The Studio writes the table O above this text; nothing else is
-- set up by hand. What it does, on every machine the same way:
--
--   * stands up the level's additions: one model an area (its geo layout in
--     this mod's .lvl) and their floors, loaded once as static surfaces
--     (load_static_object_collision) - again whenever the area is loaded anew;
--   * a vanilla course ("replace the original course"): its own objects as
--     edited - moved, turned, new parameters, removed - on the game's spawn
--     list before they spawn (so every way in counts: the painting, Oldfart's
--     star select and its course worlds, a death, an area warp), and on the
--     ones the level already stood up when the hook came;
--   * the music and sky set per area; the stars' names (act names);
--   * water, lava and toxic gas (their surfaces, rising and flowing), wind zones;
--   * the level's own geometry as edited (STUDIO P8): the rebuilt pictures stood up as a model (in
--     the game's own rooms), the old ones hidden in the area's graph, the changed collision swapped;
--   * the Forge items, when Oldfart's Mod Menu is in the lobby: put down once
--     by the lowest player of the room, synced to the others like the Forge's own;
--   * a `.lvl` of its own is registered, and /<command> takes you there;
--   * a `.lvl` that patches another mod's level (O.patch) keeps that level's number.

local function call(name, ...)
    local fn = _G[name]
    if type(fn) ~= "function" then return nil end
    local ok, a = pcall(fn, ...)
    if ok then return a end
    return nil
end

local S = { level = nil, objects = {}, spawned = {}, forge = {}, wait = 0 }

if O.entry ~= nil and O.register then
    S.level = call("level_register", O.entry, O.course or 0, O.name, O.key, 28000, 0x28, 0x28, 0x28)
    if type(S.level) ~= "number" or S.level == 0 then S.level = nil end
    _G.OldfartStudioLevels = rawget(_G, "OldfartStudioLevels") or {}
    _G.OldfartStudioLevels[O.entry] = S.level
else
    S.level = O.level
end

-- (STUDIORH 1204) an add-on's level asks for the romhack's own Lua names (its objects' behaviours and
-- models: `id_bhvFlame`, `E_MODEL_SKY`). The engine asks THIS mod's Lua first (the level file is
-- ours), and a name the game itself defines (`id_bhvFlame`) would answer with the game's behaviour:
-- the romhack's flames, stars, NPCs would turn vanilla. Such a name is answered with the romhack's
-- value, found by the behaviour's name (the engine names an unnamed hooked behaviour itself) or
-- the model's geo; a name the game does not define is left to the engine (it asks every mod).
if O.forward ~= nil then
    -- (every global this block reads is taken first: inside __index a global is __index again)
    local mt = getmetatable(_ENV)
    local old = mt ~= nil and mt.__index or nil
    local kind_of, err_model = type, E_MODEL_ERROR_MODEL
    local function before(t, k)
        if kind_of(old) == "function" then return old(t, k) end
        if kind_of(old) == "table" then return old[k] end
        return nil
    end
    local function forwarded(k)
        local f = O.forward[k]
        if f == nil then return nil end
        local id = nil
        if f[1] == "bhv" then
            id = call("get_id_from_behavior_name", f[2])
            if id == call("get_id_from_behavior_name", "") then id = nil end      -- not found: id_bhv_max_count
        elseif f[1] == "model" then
            id = call("smlua_model_util_get_id", f[2])
            if id == err_model then id = nil end
        end
        return id
    end
    setmetatable(_ENV, { __index = function(t, k)
        local v = before(t, k)
        if v ~= nil and O.forward[k] ~= nil then
            local mine = forwarded(k)
            if mine ~= nil then return mine end
        end
        return v
    end })
end

-- (STUDIORH 1204) a level that takes another mod's level over under its own script name: a
-- vanilla one is its LEVEL_ constant (O.level); one that mod registers itself (level_register)
-- is found by its script name once it is there (that mod loads after this one)
local function patch_find()
    if not O.patch or S.level ~= nil then return end
    for n = 50, 50 + 255 do
        local info = call("smlua_level_util_get_info", n)
        if info == nil then break end
        if info.scriptEntryName == O.entry then
            S.level = info.levelNum
            break
        end
    end
    if S.level ~= nil then
        _G.OldfartStudioLevels = rawget(_G, "OldfartStudioLevels") or {}
        _G.OldfartStudioLevels[O.entry] = S.level
        local w = rawget(_G, "OldfartStudioWorld")
        if w ~= nil and w[O.key] ~= nil then w[O.key].level = S.level end
    end
end
if O.patch and S.level ~= nil then
    _G.OldfartStudioLevels = rawget(_G, "OldfartStudioLevels") or {}
    _G.OldfartStudioLevels[O.entry] = S.level
end

-- the game's level this one stands for: Oldfart's copies of the castle and of the courses (the
-- worlds its rounds and runs play in) jump into the game's own script, so a level built on the
-- game's is edited in them too (COMPAT 1204, `OldfartModMenu.level_of`)
local function level_is_mine(n)
    if S.level == nil or n == nil then return false end
    if n == S.level then return true end
    local mm = O.vanilla and rawget(_G, "OldfartModMenu") or nil
    if type(mm) ~= "table" or type(mm.level_of) ~= "function" then return false end
    local ok, v = pcall(mm.level_of, n)
    return ok and v == S.level
end

local function mine_here()
    local np = gNetworkPlayers[0]
    if np == nil or S.level == nil then return nil end
    if not level_is_mine(np.currLevelNum) then return nil end
    return O.areas[np.currAreaIndex], np.currAreaIndex
end

-- the additions: a model object and its floors -------------------------------------------------

-- Coop DX's spawn_(non_)sync_object spawns with the local Mario as parent (smlua_obj_utils.c:
-- spawn_object copies his position AND his three angles): an object that never sets its angles
-- faces wherever Mario faced at that moment. A model or collision stood up at the origin then
-- turns the whole level round the origin (FIXOBJ 1204: the demo's black shards, floors and the
-- lava somewhere else). Every object this runtime spawns is squared first.
local function square(o, yaw)
    yaw = yaw or 0
    o.oFaceAnglePitch, o.oFaceAngleYaw, o.oFaceAngleRoll = 0, yaw, 0
    o.oMoveAnglePitch, o.oMoveAngleYaw, o.oMoveAngleRoll = 0, yaw, 0
end

local function model_init(o)
    square(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.header.gfx.skipInViewCheck = true
    o.oDrawingDistance = 32000
end

local function model_loop(o) end

local function floor_loop(o)
    if o.oAction ~= 0 then return end
    local here = mine_here()
    local name = here ~= nil and here.cols ~= nil and here.cols[o.oBehParams + 1] or nil
    if name == nil then return end
    local col = call("smlua_collision_util_get", name)
    if col == nil then return end
    o.collisionData = col
    call("load_static_object_collision")
    o.oAction = 1
end

local BHV_MODEL = hook_behavior(nil, OBJ_LIST_LEVEL, true, model_init, model_loop, "studio_" .. O.key .. "_model")
local BHV_FLOOR = hook_behavior(nil, OBJ_LIST_SURFACE, true, function(o) square(o); o.oFlags = 0 end, floor_loop,
    "studio_" .. O.key .. "_floor")

local function alive(o)
    return o ~= nil and o.activeFlags ~= ACTIVE_FLAG_DEACTIVATED
end

local function stand_up(here)
    if here.geo ~= nil and not alive(S.spawned.model) then
        local id = call("smlua_model_util_get_id", here.geo)
        if id ~= nil then
            S.spawned.model = call("spawn_non_sync_object", BHV_MODEL, id, 0, 0, 0, function(_) end)
        end
    end
    if here.cols ~= nil and not alive(S.spawned.floor) then
        for k = 1, #here.cols do
            local o = call("spawn_non_sync_object", BHV_FLOOR, E_MODEL_NONE, 0, 0, 0, function(obj)
                obj.oBehParams = k - 1
            end)
            if k == 1 then S.spawned.floor = o end
        end
    end
end

-- the course's own objects ---------------------------------------------------------------------

local function bhv_id(name)
    return type(name) == "string" and _G["id_" .. name] or nil
end

local function same(a, b) return math.abs(a - b) < 2 end

-- an area of the level as the game holds it: Coop DX's Lua has no `gAreas` (smlua_cobject.c
-- exposes no such global), only the area the game has loaded now (`gMarioStates[0].area`, the
-- game's gCurrentArea) - nil for any other
local function area_of(index)
    local m = gMarioStates[0]
    local area = m ~= nil and m.area or nil
    if area ~= nil and area.index == index then return area end
    return nil
end

-- the spawn list of the loaded area, before its objects spawn again
local function patch_spawn_infos()
    for index, here in pairs(O.areas) do
        local area = area_of(index)
        local info = area ~= nil and area.objectSpawnInfos or nil
        local guard = 0
        while info ~= nil and guard < 2000 do
            guard = guard + 1
            for _, e in ipairs(here.edits or {}) do
                if e.kind == "object" and not e.done_info and same(info.startPos.x, e.x)
                    and same(info.startPos.y, e.y) and same(info.startPos.z, e.z)
                    and (e.p == nil or info.behaviorArg == e.p) then
                    if e.del then
                        info.behaviorArg = info.behaviorArg | 0xFF00
                    else
                        if e.nx ~= nil then
                            info.startPos.x, info.startPos.y, info.startPos.z = e.nx, e.ny, e.nz
                        end
                        if e.ry ~= nil then
                            info.startAngle.x = math.floor(e.rx * 65536 / 360) & 0xFFFF
                            info.startAngle.y = math.floor(e.ry * 65536 / 360) & 0xFFFF
                            info.startAngle.z = math.floor(e.rz * 65536 / 360) & 0xFFFF
                        end
                        if e.np ~= nil then info.behaviorArg = e.np end
                    end
                    e.done_info = true
                end
            end
            info = info.next
        end
    end
end

-- the objects this area already stood up (the level's first area, macro and special objects).
-- (STUDIORH 1204) every match is found first and deleted last: Coop DX's walk to the next object
-- (smlua_obj_utils.c obj_get_next_internal) stops at an object marked for deletion, so a delete
-- made during the walk hid every object after it (BoB: tree B stayed, two moved trees stayed put)
local function apply_spawned(here)
    local found = {}
    for _, e in ipairs(here.edits or {}) do
        local id = bhv_id(e.bhv)
        if id ~= nil and not e.done_obj then
            local o = obj_get_first_with_behavior_id(id)
            while o ~= nil do
                if same(o.oPosX, e.x) and same(o.oPosY, e.y) and same(o.oPosZ, e.z) then
                    local taken = false
                    for _, f in ipairs(found) do if f[2] == o then taken = true break end end
                    if not taken then
                        found[#found + 1] = { e, o }
                        break
                    end
                end
                o = obj_get_next_with_same_behavior_id(o)
            end
        end
    end
    for _, f in ipairs(found) do
        local e, o = f[1], f[2]
        if not e.del then
            if e.nx ~= nil then
                o.oPosX, o.oPosY, o.oPosZ = e.nx, e.ny, e.nz
                o.oHomeX, o.oHomeY, o.oHomeZ = e.nx, e.ny, e.nz
            end
            if e.ry ~= nil then
                o.oFaceAngleYaw = math.floor(e.ry * 65536 / 360)
                o.oMoveAngleYaw = o.oFaceAngleYaw
            end
            if e.np ~= nil then
                o.oBehParams = e.np
                o.oBehParams2ndByte = (e.np >> 16) & 0xFF
            end
        end
        e.done_obj = true
    end
    for _, f in ipairs(found) do
        if f[1].del then obj_mark_for_deletion(f[2]) end
    end
end

local function reset_marks()
    for _, here in pairs(O.areas) do
        for _, e in ipairs(here.edits or {}) do e.done_info, e.done_obj = nil, nil end
    end
end

-- the Forge's items, through Oldfart's Mod Menu ----------------------------------------------

local function room_lowest()
    local me = gNetworkPlayers[0]
    for i = 1, MAX_PLAYERS - 1 do
        local np = gNetworkPlayers[i]
        if np ~= nil and np.connected and np.currLevelNum == me.currLevelNum and np.currAreaIndex == me.currAreaIndex
            and np.currActNum == me.currActNum and np.globalIndex < me.globalIndex then
            return false
        end
    end
    return true
end

local spawn_put

local function forge_put(here, index)
    if (here.forge == nil and here.spawn == nil) or S.forge[index] then return end
    local me = gNetworkPlayers[0]
    if me == nil or not me.currAreaSyncValid then return end
    S.wait = S.wait + 1
    if S.wait < 45 then return end
    S.forge[index] = true
    if not room_lowest() then return end
    if here.spawn ~= nil then spawn_put(here) end
    local menu = rawget(_G, "OldfartModMenu")
    if menu == nil or type(menu.lay_thing) ~= "function" or here.forge == nil then return end
    for _, row in ipairs(here.forge) do
        local standing = false
        if type(menu.thing_near) == "function" then standing = menu.thing_near(row) end
        if not standing then pcall(menu.lay_thing, row) end
    end
end

-- the 100-coin star's words, swapped for a castle star's "save?" while a castle secret star stands
-- in its 7th slot here, given back as soon as the level is left
local HUNDRED = nil
local function hundred_coins_words(on)
    local d = gBehaviorValues ~= nil and gBehaviorValues.dialogs or nil
    if d == nil then return end
    if on and HUNDRED == nil then
        HUNDRED = d.HundredCoinsDialog
        d.HundredCoinsDialog = d.CollectedStarDialog
    elseif not on and HUNDRED ~= nil then
        d.HundredCoinsDialog = HUNDRED
        HUNDRED = nil
    end
end

-- new game objects on a vanilla course: synced, put down once like the Forge's
spawn_put = function(here)
    local act = gNetworkPlayers[0] ~= nil and gNetworkPlayers[0].currActNum or 1
    for _, row in ipairs(here.spawn) do
        local id, model = bhv_id(row.bhv), _G[row.model]
        -- (DEMO3B) an object of some acts only: put down in those acts
        local in_act = row.acts == nil or act < 1 or (row.acts & (1 << (act - 1))) ~= 0
        if id ~= nil and model ~= nil and in_act then
            local standing = false
            local o = obj_get_first_with_behavior_id(id)
            while o ~= nil do
                if same(o.oHomeX, row.x) and same(o.oHomeZ, row.z) then standing = true end
                o = obj_get_next_with_same_behavior_id(o)
            end
            if not standing then
                call("spawn_sync_object", id, model, row.x, row.y, row.z, function(obj)
                    obj.oBehParams = row.p
                    obj.oBehParams2ndByte = (row.p >> 16) & 0xFF
                    square(obj, math.floor(row.ry * 65536 / 360))
                    obj.oHomeX, obj.oHomeY, obj.oHomeZ = row.x, row.y, row.z
                    -- a castle secret star stays a star of the castle: no level exit (the area has no exit
                    -- warp node), the dance and back to play, like the Toads' and MIPS's stars
                    if row.bhv == "bhvStar" and (O.course or 0) == 0 then
                        obj.oInteractionSubtype = obj.oInteractionSubtype | INT_SUBTYPE_NO_EXIT
                        -- (STUDIORH 1204, rig) the castle's 7th star slot is the one the game takes for a
                        -- course's 100 coins: its dance asked "You've collected 100 coins!". A star kept
                        -- in play asks the game's own "save?" of a castle star there (no 100 coins here)
                        if ((row.p >> 24) & 0xFF) == 6 then hundred_coins_words(true) end
                    end
                    -- the romhack's words for it (a new Toad's dialog), before its first frame reads them
                    local hub = rawget(_G, "OldfartStudioHub")
                    if hub ~= nil and type(hub.placed) == "function" then pcall(hub.placed, obj) end
                end)
            end
        end
    end
end

-- water, lava, toxic gas, wind (STUDIO P6) ----------------------------------------------------
-- A liquid's surface is an object with the liquid's own model at its level;
-- lava's floor is that object's collision, so a rising level carries both.
-- Water and gas swim/choke through the area's own environment regions (the
-- export wrote them into the area's collision; `regions` are their numbers,
-- moved with set_environment_region); a vanilla course has only the game's
-- regions, so there the level hooks answer inside the liquid's boxes (the
-- engine asks them in an area that has water of its own).

S.liq = {}
S.ofw = {}

-- (SHUB2) Oldfart's custom water: with Oldfart in the lobby a vanilla course's
-- new water (`hook` rows) joins its water table (`_G.OldfartModMenu.water_*`),
-- which Oldfart's swim makes swimmable in every area - also one with no water of
-- its own, where the engine never asks the water hook below.
local function oldfart_water()
    local mm = rawget(_G, "OldfartModMenu")
    if mm ~= nil and type(mm.water_add) == "function" and type(mm.water_lift) == "function" then return mm end
    return nil
end

local function oldfart_water_clear()
    local mm = oldfart_water()
    if mm ~= nil then
        for id in pairs(S.ofw) do mm.water_remove(id) end
    end
    S.ofw = {}
end

local function oldfart_water_put(k, row, y)
    if not row.hook or row.kind ~= "water" then return end
    local mm = oldfart_water()
    if mm == nil then return end
    for b, box in ipairs(row.boxes) do
        local id = "studio:" .. O.key .. ":" .. k .. ":" .. b
        if S.ofw[id] == nil then
            if mm.water_add(id, box[1], box[2], box[3], box[4], y, row.bottom) then S.ofw[id] = y end
        elseif S.ofw[id] ~= y then
            mm.water_lift(id, y)
            S.ofw[id] = y
        end
    end
end

local function liquid_row(o)
    local here = mine_here()
    return here ~= nil and here.liquids ~= nil and here.liquids[o.oBehParams + 1] or nil
end

local function liquid_init(o)
    square(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.header.gfx.skipInViewCheck = true
    o.oDrawingDistance = 32000
    o.oCollisionDistance = 100000
end

local function liquid_loop(o)
    local row = liquid_row(o)
    if row == nil then return end
    local st = S.liq[o.oBehParams + 1]
    local y = (st ~= nil and st.y) or row.level
    o.oPosX, o.oPosY, o.oPosZ = 0, y - row.level, 0
    if row.col ~= nil then
        if o.collisionData == nil then o.collisionData = call("smlua_collision_util_get", row.col) end
        if o.collisionData ~= nil then
            -- the field indices are C macros the Lua API never had (object_fields.h:55,73):
            -- O_POS_INDEX 0x06, O_FACE_ANGLE_INDEX 0x12
            call("obj_build_transform_from_pos_and_angle", o, 0x06, 0x12)
            call("load_object_collision_model")
        end
    end
end

local BHV_LIQUID = hook_behavior(nil, OBJ_LIST_SURFACE, true, liquid_init, liquid_loop,
    "studio_" .. O.key .. "_liquid")

-- (S-SELECT) the acts: a piece of some acts only (a tower from act 2) is its own model and floor in this
-- mod's level file, placed by the level's own script with its act mask (the engine checks the act);
-- this behaviour gives it its look and floor. Where the script could not take it (`spawn`), it is put
-- down here in its acts. A liquid can stand at its own level in an act, or be there in some acts only.
local function act_now()
    local np = gNetworkPlayers[0]
    return np ~= nil and np.currActNum or 1
end

local function act_in(mask, act)
    if mask == nil or (mask & 0x1F) == 0x1F or act == nil or act < 1 then return true end
    return (mask & (1 << (act - 1))) ~= 0
end

local function liquid_base(row)
    local by = row.act_level
    local y = by ~= nil and by[act_now()] or nil
    return y or row.level
end

local function actpiece_row(o)
    local ap = O.actpieces
    return ap ~= nil and ap.rows[o.oBehParams & 0xFFFF] or nil
end

local function actpiece_init(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.header.gfx.skipInViewCheck = true
    o.oDrawingDistance = 32000
    o.oFaceAnglePitch, o.oFaceAngleYaw, o.oFaceAngleRoll = 0, 0, 0
    o.oMoveAnglePitch, o.oMoveAngleYaw, o.oMoveAngleRoll = 0, 0, 0
    local row = actpiece_row(o)
    if row == nil then return end
    o.oCollisionDistance = math.max(row.r, row.h) + 1500
    if row.geo ~= nil then
        local id = call("smlua_model_util_get_id", row.geo)
        if id ~= nil then call("obj_set_model_extended", o, id) end
    end
    if row.col ~= nil then o.collisionData = call("smlua_collision_util_get", row.col) end
end

local function actpiece_loop(o)
    if o.collisionData ~= nil then
        call("obj_build_transform_from_pos_and_angle", o, 0x06, 0x12)
        call("load_object_collision_model")
    end
end

local BHV_ACTS = nil
if O.actpieces ~= nil then
    BHV_ACTS = hook_behavior(nil, OBJ_LIST_SURFACE, true, actpiece_init, actpiece_loop, O.actpieces.bhv)
    _ENV["id_" .. O.actpieces.bhv] = BHV_ACTS     -- the level script names it (OBJECT_WITH_ACTS_EXT2)
end

local function actpieces_update()
    local ap = O.actpieces
    local np = gNetworkPlayers[0]
    if ap == nil or BHV_ACTS == nil or np == nil or S.acts_done == np.currAreaIndex then return end
    S.acts_done = np.currAreaIndex
    for k, row in ipairs(ap.rows) do
        if row.spawn and row.area == np.currAreaIndex and act_in(row.acts, act_now()) then
            call("spawn_non_sync_object", BHV_ACTS, E_MODEL_NONE, row.x, row.y, row.z, function(o)
                o.oBehParams = k
            end)
        end
    end
end

-- (S-POLISH) the level's own water boxes at their height in this act: the game reads its regions anew
-- with every area it loads, so they are set once the area is there; the surface it draws and the
-- water Mario swims follow the region.
local function regions_update(here, index)
    if S.reg_done == index then return end
    S.reg_done = index
    local by = here.region_act
    if by == nil then return end
    local act = act_now()
    for k, acts in pairs(by) do
        local y = acts[act]
        if y ~= nil then call("set_environment_region", k, y) end
    end
end

local function anyone_at(at)
    for i = 0, MAX_PLAYERS - 1 do
        local m = gMarioStates[i]
        local np = gNetworkPlayers[i]
        if m ~= nil and np ~= nil and np.connected and np.currLevelNum == gNetworkPlayers[0].currLevelNum
            and np.currAreaIndex == gNetworkPlayers[0].currAreaIndex then
            local dx, dz = m.pos.x - at[1], m.pos.z - at[3]
            if dx * dx + dz * dz < 130 * 130 and m.pos.y > at[2] - 40 and m.pos.y < at[2] + 160 then
                return true
            end
        end
    end
    return false
end

local function liquid_want(row, st)
    local world = rawget(_G, "OldfartStudioWorldLiquid")      -- STUDIO WORLD: an event moved it
    if world ~= nil and row.id ~= nil then
        local y = world(O.key, row.id, st.y)
        if y ~= nil then return y end
    end
    local r = row.rise
    if r == nil or r.mode == "crystal" then return nil end
    if r.mode == "cycle" then
        local n = math.floor(r.period * 30)
        local t = ((call("get_global_timer") or 0) % n) / n
        local y0 = liquid_base(row)
        return y0 + (r.to - y0) * (0.5 - 0.5 * math.cos(t * 2 * math.pi))
    end
    if r.mode == "switch" then
        if not st.pressed and anyone_at(r.at) then
            st.pressed = true
            call("play_sound", SOUND_GENERAL_WATER_LEVEL_TRIG, gGlobalSoundSource)
        end
        if st.pressed then return r.to end
    end
    return liquid_base(row)
end

-- (SBAKE 1208) the flow moves the picture's tile: its G_SETTILESIZE commands, set when the step
-- changes (a quarter texel); the corners themselves (one call each a frame) only where the engine
-- cannot hand the list out
local function liquid_tiles(row, st)
    if st.cmds ~= nil then return st.cmds end
    st.cmds = false
    if row.dl == nil or row.tile == nil or type(gfx_get_from_name) ~= "function" then return false end
    local ok, g, n = pcall(gfx_get_from_name, row.dl)
    if not ok or g == nil or type(n) ~= "number" then return false end
    local cmds = {}
    for i = 0, n - 1 do
        local c = gfx_get_command(g, i)
        if c ~= nil and gfx_get_op(c) == 0xF2 then cmds[#cmds + 1] = c end
    end
    if #cmds > 0 then st.cmds = cmds end
    return st.cmds
end

local function liquid_scroll(row, st)
    if row.vtx == nil or row.flow == nil then return end
    local cmds = liquid_tiles(row, st)
    if cmds then
        local t = get_global_timer() / 30
        local du = math.floor(t * row.flow[1] * row.wrap[1]) % row.wrap[1]
        local dv = math.floor(t * row.flow[2] * row.wrap[2]) % row.wrap[2]
        local uls = math.floor(-du / 8) % math.floor(row.wrap[1] / 8)
        local ult = math.floor(-dv / 8) % math.floor(row.wrap[2] / 8)
        if uls ~= st.uls or ult ~= st.ult then
            st.uls, st.ult = uls, ult
            for _, c in ipairs(cmds) do
                gfx_set_command(c, "gsDPSetTileSize(%i, %i, %i, %i, %i)", 0, uls, ult,
                    uls + (row.tile[1] - 1) * 4, ult + (row.tile[2] - 1) * 4)
            end
        end
        return
    end
    if st.vtx == nil then
        local ok, v, n = false, nil, nil
        if type(vtx_get_from_name) == "function" then ok, v, n = pcall(vtx_get_from_name, row.vtx) end
        if not ok or v == nil or type(n) ~= "number" then st.vtx = false return end
        st.vtx, st.n, st.base = v, n, {}
        for i = 0, st.n - 1 do
            local x = call("vtx_get_vertex", v, i)
            if x ~= nil then st.base[i] = { x.tu, x.tv } end
        end
    end
    if st.vtx == false then return end
    local t = (call("get_global_timer") or 0) / 30
    local du = math.floor(t * row.flow[1] * row.wrap[1]) % row.wrap[1]
    local dv = math.floor(t * row.flow[2] * row.wrap[2]) % row.wrap[2]
    for i = 0, st.n - 1 do
        local x = call("vtx_get_vertex", st.vtx, i)
        local b = st.base[i]
        if x ~= nil and b ~= nil then x.tu, x.tv = b[1] + du, b[2] + dv end
    end
end

local function liquid_update(k, row)
    local st = S.liq[k]
    if row.acts ~= nil and not act_in(row.acts, act_now()) then
        -- (S-SELECT) not in this act: no surface, its water boxes out of reach
        if st == nil then
            S.liq[k] = { y = -11000, off = true }
            for _, idx in ipairs(row.regions or {}) do call("set_environment_region", idx, -11000) end
        end
        return
    end
    if st == nil then
        st = { y = liquid_base(row) }
        S.liq[k] = st
        if st.y ~= row.level then           -- (S-SELECT) its own level in this act: the water boxes too
            for _, idx in ipairs(row.regions or {}) do call("set_environment_region", idx, math.floor(st.y)) end
        end
        if row.rise ~= nil and row.rise.mode == "switch" then
            call("spawn_non_sync_object", id_bhvFloorSwitchHiddenObjects, E_MODEL_PURPLE_SWITCH,
                row.rise.at[1], row.rise.at[2], row.rise.at[3], function(o) square(o) end)
        end
    end
    if not alive(st.obj) then
        local id = call("smlua_model_util_get_id", row.geo)
        if id ~= nil then
            st.obj = call("spawn_non_sync_object", BHV_LIQUID, id, 0, 0, 0, function(o)
                o.oBehParams = k - 1
            end)
        end
    end
    local want = liquid_want(row, st)
    if want == nil then
        -- follow the region (Oldfart's water-level crystal, another mod)
        if row.regions ~= nil and row.regions[1] ~= nil then
            local h = call("get_environment_region", row.regions[1])
            if type(h) == "number" and h > -10000 then st.y = h end
        end
    else
        if row.rise ~= nil and row.rise.mode == "switch" then
            local s = row.rise.speed
            if st.y < want then st.y = math.min(want, st.y + s) elseif st.y > want then st.y = math.max(want, st.y - s) end
        else
            st.y = want
        end
        local y = math.floor(st.y)
        if st.set ~= y then                 -- (SBAKE 1208) only when the level moved
            st.set = y
            for _, idx in ipairs(row.regions or {}) do
                call("set_environment_region", idx, y)
            end
        end
    end
    oldfart_water_put(k, row, math.floor(st.y))
    liquid_scroll(row, st)
end

local function liquids_update(here)
    for k, row in ipairs(here.liquids or {}) do liquid_update(k, row) end
end

-- `y`: a body's height (nil: any) - under the basin's floor (`bottom`) is not in this water
local function liquid_at(kind, x, z, y)
    local here = mine_here()
    if here == nil or here.liquids == nil then return nil end
    for k, row in ipairs(here.liquids) do
        if row.hook and row.kind == kind and (y == nil or row.bottom == nil or y >= row.bottom - 50) then
            for _, b in ipairs(row.boxes) do
                if x > b[1] and x < b[3] and z > b[2] and z < b[4] then
                    local st = S.liq[k]
                    return (st ~= nil and st.y) or row.level
                end
            end
        end
    end
    return nil
end

local function wind_update(here)
    if here.wind == nil then return end
    local m = gMarioStates[0]
    if m == nil then return end
    for _, w in ipairs(here.wind) do
        local b = w.box
        if m.pos.x > b[1] and m.pos.x < b[4] and m.pos.y > b[2] and m.pos.y < b[5] and m.pos.z > b[3] and m.pos.z < b[6] then
            if w.up then
                if (m.action & ACT_FLAG_AIR) ~= 0 or m.vel.y > 0 then
                    if m.vel.y < w.strength * 2 then m.vel.y = m.vel.y + w.strength * 0.35 end
                elseif (m.action & ACT_FLAG_STATIONARY) ~= 0 or (m.action & ACT_FLAG_MOVING) ~= 0 then
                    m.vel.y = w.strength
                    call("set_mario_action", m, ACT_FREEFALL, 0)
                end
            else
                local a = math.rad(w.yaw)
                m.pos.x = m.pos.x + math.sin(a) * w.strength
                m.pos.z = m.pos.z + math.cos(a) * w.strength
            end
        end
    end
end

-- STUDIO P8: the level's own geometry as edited ------------------------------------------------
-- (here.p8: geo = the model of the rebuilt display lists and the new faces, nodes = how many graph
-- nodes the area's geo layout makes, hide = the graph nodes (0-based, in the order the layout made
-- them) of the display lists rebuilt, del = triangles of the level's collision to take out (9 numbers
-- each), add = new collision triangles (type, force, room, 9 numbers), rooms = the area's room count,
-- switch = its room switch nodes)

local P8_DRAWN = { [0x15] = true, [0x16] = true, [0x17] = true, [0x19] = true, [0x1A] = true, [0x1B] = true,
    [0x1C] = true, [0x1D] = true, [0x30] = true }
local P8_SWITCH = 0x10C
local P8_NO_CAM = {}
for _, name in ipairs({ "SURFACE_RAYCAST", "SURFACE_NO_CAM_COLLISION", "SURFACE_NO_CAM_COLLISION_77",
        "SURFACE_NO_CAM_COL_VERY_SLIPPERY", "SURFACE_VANISH_CAP_WALLS", "SURFACE_SWITCH" }) do
    local v = _G[name]
    if type(v) == "number" then P8_NO_CAM[v] = true end
end
local P8_TRY = { { 1 / 3, 1 / 3, 1 / 3 }, { 0.6, 0.2, 0.2 }, { 0.2, 0.6, 0.2 }, { 0.2, 0.2, 0.6 } }

-- the nodes the area's geo layout made, in the order it made them. An object's node (GRAPH_NODE_TYPE_OBJECT,
-- 0x18) the game hangs into the graph later (the castle's upper floor has 32 in its rooms) is no node of
-- the layout: counting it shifted every index and left the old pictures drawn (FIXGEO 1204)
local P8_OBJECT_NODE = 0x18

local function p8_graph(root)
    local out = {}
    local function walk(n, depth)
        if n == nil or depth > 64 or #out > 30000 or n.type == P8_OBJECT_NODE then return end
        out[#out + 1] = n
        local first = n.children
        if first ~= nil then
            local c = first
            repeat
                walk(c, depth + 1)
                c = c.next
            until c == nil or c == first or #out > 30000
        end
    end
    walk(root, 0)
    return out
end

local function p8_same(s, r, i)
    local want = {}
    for k = 0, 2 do want[#want + 1] = { r[i + 3 * k], r[i + 3 * k + 1], r[i + 3 * k + 2] } end
    for _, v in ipairs({ s.vertex1, s.vertex2, s.vertex3 }) do
        local hit = false
        for _, w in ipairs(want) do
            if v.x == w[1] and v.y == w[2] and v.z == w[3] then hit = true end
        end
        if not hit then return false end
    end
    return true
end

-- one of the level's triangles, found by a ray onto it and checked corner by corner
local function p8_find(r, i)
    local x1, y1, z1, x2, y2, z2, x3, y3, z3 = r[i], r[i + 1], r[i + 2], r[i + 3], r[i + 4], r[i + 5],
        r[i + 6], r[i + 7], r[i + 8]
    local ux, uy, uz, vx, vy, vz = x2 - x1, y2 - y1, z2 - z1, x3 - x1, y3 - y1, z3 - z1
    local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
    local l = math.sqrt(nx * nx + ny * ny + nz * nz)
    if l < 1e-6 then return nil end
    nx, ny, nz = nx / l, ny / l, nz / l
    for side = 1, -1, -2 do
        for _, w in ipairs(P8_TRY) do
            local px = x1 * w[1] + x2 * w[2] + x3 * w[3]
            local py = y1 * w[1] + y2 * w[2] + y3 * w[3]
            local pz = z1 * w[1] + z2 * w[2] + z3 * w[3]
            local hit = call("collision_find_surface_on_ray", px + nx * 8 * side, py + ny * 8 * side,
                pz + nz * 8 * side, -nx * 16 * side, -ny * 16 * side, -nz * 16 * side, 3)
            local s = hit ~= nil and hit.surface or nil
            if s ~= nil and s.object == nil and p8_same(s, r, i) then return s end
        end
    end
    return nil
end

local function p8_collision(p)
    local gone, missed, made = 0, 0, 0
    local del = p.del or {}
    for i = 1, #del - 8, 9 do
        local s = p8_find(del, i)
        if s ~= nil then
            call("smlua_collision_delete_surface", s)
            gone = gone + 1
        else
            missed = missed + 1
        end
    end
    local add = p.add or {}
    for i = 1, #add - 11, 12 do
        local s = call("smlua_collision_add_surface", false, add[i], { x = add[i + 3], y = add[i + 4], z = add[i + 5] },
            { x = add[i + 6], y = add[i + 7], z = add[i + 8] }, { x = add[i + 9], y = add[i + 10], z = add[i + 11] })
        if s ~= nil then
            s.force = add[i + 1]
            s.room = add[i + 2]
            if P8_NO_CAM[add[i]] then s.flags = s.flags | 2 end
            made = made + 1
        end
    end
    if missed > 0 then
        print(("[studio %s] %d of the level's triangles were not found to take out"):format(O.key, missed))
    end
    return gone, made
end

local function p8_area(here, index)
    local p = here.p8
    local area = area_of(index)
    if area == nil or area.root == nil then return end
    S.p8switch = {}
    local list = p8_graph(area.root.node)
    if #list ~= p.nodes then
        if #(p.hide or {}) > 0 then
            print(("[studio %s] area %d: its graph has %d nodes, not %d - the old pictures stay"):format(
                O.key, index, #list, p.nodes))
        end
    else
        for _, k in ipairs(p.hide or {}) do
            local n = list[k + 1]
            if n ~= nil and P8_DRAWN[n.type] then n.flags = n.flags & ~1 end
        end
        for _, k in ipairs(p.switch or {}) do
            local n = list[k + 1]
            if n ~= nil and n.type == P8_SWITCH then S.p8switch[#S.p8switch + 1] = n end
        end
    end
    p8_collision(p)
end

local function p8_update(here, index)
    local p = here.p8
    if p == nil then return end
    -- once each time the area is loaded (its graph and its surfaces are made anew then; a warp
    -- inside the area loads nothing)
    if S.p8done ~= index then
        S.p8done = index
        p8_area(here, index)
    end
    if p.geo ~= nil and not alive(S.p8obj) then
        local id = call("smlua_model_util_get_id", p.geo)
        if id ~= nil then
            S.p8obj = call("spawn_non_sync_object", BHV_MODEL, id, 0, 0, 0, function(_) end)
        end
    end
    -- a new room (a number above the area's own): the game's room switch would wrap round to room 1
    if p.rooms ~= nil and p.rooms > 0 and S.p8switch ~= nil and #S.p8switch > 0 then
        local m = gMarioStates[0]
        local beyond = m ~= nil and m.currentRoom ~= nil and m.currentRoom > p.rooms
        for _, n in ipairs(S.p8switch) do
            if beyond then n.flags = n.flags & ~1 else n.flags = n.flags | 1 end
        end
    end
end

-- hooks ------------------------------------------------------------------------------------------

local function area_settings(here)
    if here.music ~= nil then call("set_background_music", 0, here.music, 0) end
    if here.sky ~= nil then call("set_override_skybox", here.sky) end
end

hook_event(HOOK_ON_LEVEL_INIT, function()
    hundred_coins_words(false)
    S.forge, S.wait, S.spawned, S.liq, S.p8done, S.p8obj, S.acts_done = {}, 0, {}, {}, nil, nil, nil
    S.reg_done = nil
    patch_find()
    oldfart_water_clear()
    if not level_is_mine(gNetworkPlayers[0].currLevelNum) then return end
    reset_marks()
    if O.vanilla then patch_spawn_infos() end
    local here = mine_here()
    if here ~= nil then
        if O.vanilla then apply_spawned(here) end
        area_settings(here)
    end
    for act, name in pairs(O.stars or {}) do
        if O.course ~= nil and O.course > 0 then
            call("smlua_text_utils_act_name_replace", O.course, act, name)
        end
    end
end)

hook_event(HOOK_ON_WARP, function()
    S.forge, S.wait, S.spawned, S.liq, S.acts_done, S.reg_done = {}, 0, {}, {}, nil, nil
    oldfart_water_clear()
    local here = mine_here()
    if here ~= nil then
        if O.vanilla then apply_spawned(here) end
        area_settings(here)
    end
end)

hook_event(HOOK_UPDATE, function()
    local np0 = gNetworkPlayers[0]
    if np0 ~= nil and S.p8area ~= np0.currAreaIndex then      -- another area loaded: its graph, its surfaces
        S.p8area, S.p8done = np0.currAreaIndex, nil
    end
    local here, index = mine_here()
    if here == nil then
        if next(S.ofw) ~= nil then oldfart_water_clear() end
        return
    end
    stand_up(here)
    p8_update(here, index)
    forge_put(here, index)
    liquids_update(here)
    actpieces_update()
    regions_update(here, index)
    wind_update(here)
end)

-- (SBAKE 1208) asked for every object every frame: hooked only where a liquid of this level answers
-- through it (a baked level's water is in its own collision)
local function any_liquid(kind)
    for _, here in pairs(O.areas) do
        for _, row in ipairs(here.liquids or {}) do
            if row.hook and row.kind == kind then return true end
        end
    end
    return false
end

if any_liquid("water") then
    hook_event(HOOK_ON_FIND_WATER_LEVEL, function(x, z)
        return liquid_at("water", x, z)
    end)
end

-- (FIXOBJ 1204) the same water swum where the area has no region of its own (a vanilla course
-- like Bob-omb Battlefield, where the engine never asks the hook above): the mod's shared
-- studio_water.lua (Oldfart's own swim) asks every level registered here; with Oldfart in the
-- lobby that runtime stays off and Oldfart's custom water swims it (`oldfart_water_put`)
if O.vanilla then
    for _, here in pairs(O.areas) do
        for _, row in ipairs(here.liquids or {}) do
            if row.hook and row.kind == "water" then
                _G.OldfartStudioWater = rawget(_G, "OldfartStudioWater") or { asks = {} }
                _G.OldfartStudioWater.asks = _G.OldfartStudioWater.asks or {}
                _G.OldfartStudioWater.asks[O.key] = function(x, z, y) return liquid_at("water", x, z, y) end
            end
        end
    end
end

if any_liquid("gas") then
    hook_event(HOOK_ON_FIND_POISON_GAS_LEVEL, function(x, z)
        return liquid_at("gas", x, z)
    end)
end

-- (STUDIORH 1204) the course's own name (a course slot's level, also a romhack's edited)
if O.course_name ~= nil and (O.course or 0) > 0 then
    call("smlua_text_utils_course_name_replace", O.course, O.course_name)
end
-- (DEMO3B) a course of its own beyond the game's 15 (the free save slot) has its 100-coin star too:
-- the game gives it only to courses 1-15 (interaction.c); the export's stars runtime (studio_stars.lua,
-- S-STARS) spawns it as the game spawns it (star 7), once for every Studio mod in the lobby
if (O.course or 0) > 15 and not O.vanilla then
    local stars = rawget(_G, "OldfartStudioStars")
    if type(stars) ~= "table" then
        stars = {}
        _G.OldfartStudioStars = stars
    end
    stars.coin = stars.coin or {}
    stars.coin[O.course] = true
end

-- (DEMO3B) its stars' names from the start: the star select (the game's, Oldfart's) shows them
-- before the level is ever entered (they were only set when the level loaded: "STAR 1")
if (O.course or 0) > 0 then
    for act, name in pairs(O.stars or {}) do
        call("smlua_text_utils_act_name_replace", O.course, act, name)
    end
end

-- (STUDIORH 1204) Entered as: a secret or bonus level goes straight in, also where the game (or the
-- romhack whose level this edits) would show its own star select first; its stars count as ever
if O.entry_kind == "secret" and HOOK_USE_ACT_SELECT ~= nil then
    hook_event(HOOK_USE_ACT_SELECT, function(levelNum)
        if S.level ~= nil and levelNum == S.level then return false end
        return nil
    end)
end

if O.command ~= nil and S.level ~= nil then
    hook_chat_command(O.command, "- go to " .. O.name, function()
        call("warp_to_level", S.level, 1, 1)
        return true
    end)
end


-- What this level changes in the game's own, for Oldfart's Mod Menu (COMPAT 1204) ----------------
--
-- This level keeps the game's script and edits it from Lua, so the engine still calls it the
-- original; or (baked) it carries the game's level whole with its edits, and the engine calls it
-- replaced although most of it is still the original. Oldfart places things from lists made for the original (a runner's act objects,
-- the game modes' places, the entrance shuffle, its level fixes); it reads this row and steps
-- aside, or takes this level's own objects instead. Written at load, never stored: with this
-- mod switched off, nothing of it is left anywhere.
do
    local reg = rawget(_G, "OldfartStudioHub") or { hacks = {} }
    reg.hacks = reg.hacks or {}
    reg.levels = reg.levels or {}
    -- (STUDIO SBAKE) a level baked from the game's own (its own script now, the engine calls it
    -- replaced): O.changed says what of the original it changed, area by area
    if O.baked and type(O.level) == "number" and reg.levels[O.level] == nil then
        local row = { key = O.key, name = O.name, course = O.course, geometry = false, objects = false,
                      baked = true, castle = O.level == LEVEL_CASTLE or O.level == LEVEL_CASTLE_GROUNDS
                          or O.level == LEVEL_CASTLE_COURTYARD, areas = {} }
        for index, a in pairs(O.changed or {}) do
            row.areas[index] = { geometry = a.geometry == true, objects = a.objects == true,
                                 edits = a.edits or {}, spawn = a.spawn or {} }
            row.geometry = row.geometry or a.geometry == true
            row.objects = row.objects or a.objects == true
        end
        reg.levels[O.level] = row
    end
    if O.vanilla and type(O.level) == "number" and reg.levels[O.level] == nil then
        local row = { key = O.key, name = O.name, course = O.course, geometry = false, objects = false,
                      castle = O.level == LEVEL_CASTLE or O.level == LEVEL_CASTLE_GROUNDS
                          or O.level == LEVEL_CASTLE_COURTYARD, areas = {} }
        for index, a in pairs(O.areas) do
            local geometry = a.geo ~= nil or a.p8 ~= nil or (a.cols ~= nil and #a.cols > 0)
                or a.liquids ~= nil or a.paintings ~= nil or a.vpaint ~= nil or a.doors ~= nil
            local objects = (a.edits ~= nil and #a.edits > 0) or (a.spawn ~= nil and #a.spawn > 0)
                or (a.forge ~= nil and #a.forge > 0)
            row.areas[index] = { geometry = geometry, objects = objects, edits = a.edits or {},
                                 spawn = a.spawn or {} }
            row.geometry = row.geometry or geometry
            row.objects = row.objects or objects
        end
        reg.levels[O.level] = row
    end
    -- a level of its own (no course slot): the number Oldfart's star select puts on its emblem -
    -- the export's own, else the one in its key ("course_16")
    reg.numbers = reg.numbers or {}
    if not O.vanilla and type(S.level) == "number" then
        local n = tonumber(O.number) or tonumber(string.match(tostring(O.key or ""), "(%d+)$"))
        if n ~= nil and n > 0 then reg.numbers[S.level] = math.floor(n) end
    end
    -- how the level is entered (contract with STUDIORH, COMPAT 1204): O.entry_kind = "course" (a star
    -- select first, the default) or "secret" (straight in, as the game's secret and Bowser levels)
    -- an add-on to a classic hack: OldfartStudioHub.entryFor[<the hack's word, rh.slug>][level]
    reg.entry = reg.entry or {}
    reg.entry_set = reg.entry_set or {}
    local entry = reg.entry
    if type(O.hack_word) == "string" then
        reg.entryFor = reg.entryFor or {}
        reg.entryFor[O.hack_word] = reg.entryFor[O.hack_word] or {}
        entry = reg.entryFor[O.hack_word]
    end
    local at = S.level or O.level
    if type(at) == "number" and (O.entry_kind == "course" or O.entry_kind == "secret") then
        entry[at] = O.entry_kind
        reg.entry_set[at] = true                -- chosen in the Studio: no painting overrules it
    elseif type(at) == "number" and not O.vanilla and not O.patch and reg.entry[at] == nil then
        -- (STUDIORH) automatic: a course slot's level is a main course; any other a secret level,
        -- unless a painting leads to it (paintings.lua.txt makes it a main course as it hangs it)
        reg.entry[at] = (tonumber(O.course) or 0) > 0 and "course" or "secret"
    end
    _G.OldfartStudioHub = reg
end
