local map = {
    actorLight = {
        fill = {
            { 1800, 120, -1800, 2530, 201, 193, 177 },
            { 1400, 1920, 1400, 1887, 201, 193, 177 },
            { -1000, 120, 1800, 1789, 194, 186, 171 },
            { -600, 120, -1800, 1789, 178, 170, 156 },
            { -1000, 1720, 600, 1661, 201, 193, 177 },
            { -200, 120, -600, 1265, 182, 173, 158 },
            { -600, 920, -600, 1131, 199, 191, 176 },
            { -600, 120, 600, 1131, 175, 166, 150 },
            { 1800, 120, 1800, 1131, 182, 174, 158 },
            { -1800, 120, -1400, 894, 135, 132, 125 },
            { -1400, 920, -1000, 894, 200, 192, 176 },
            { 1800, 120, 200, 894, 187, 178, 163 },
            { 1000, 320, -200, 825, 183, 175, 159 },
            { 600, 120, 1800, 800, 196, 188, 172 },
            { 1800, 120, 1000, 800, 177, 169, 153 },
            { -1400, 120, -600, 600, 149, 142, 129 },
            { 200, 120, 200, 566, 185, 177, 161 },
            { 200, 120, 1400, 566, 186, 178, 162 },
            { -1800, 320, -200, 447, 73, 74, 76 },
            { -1800, 320, 200, 447, 77, 78, 80 },
            { -1800, 120, 600, 447, 191, 183, 167 },
            { 1000, 120, 600, 447, 74, 75, 77 },
            { -1000, 120, -200, 400, 156, 149, 136 },
            { 200, 120, 600, 400, 172, 165, 152 },
            { 200, 120, 1000, 400, 168, 161, 148 },
            { 600, 120, 200, 400, 170, 163, 151 },
            { 600, 120, 600, 400, 113, 111, 108 },
            { 600, 120, 1000, 400, 116, 115, 112 },
            { 1000, 120, 1000, 400, 111, 109, 106 },
            { 1000, 120, 1400, 400, 173, 166, 153 },
        },
        shade = { 96, 99, 107 },
    },
    blurb = "",
    fogBillboards = {},
    fogHeads = { "of_ofmap_playground_static_dl" },
    format = 2,
    key = "playground",
    lightfog = 2,
    lights = {
        { -450, 770, -1100, 255, 190, 125, 2000, 2.4, 0.04, 0.5, 0, 0, 0 },
        { 450, 770, -1100, 255, 190, 125, 2000, 2.4, 0.04, 0.5, 0, 0, 0 },
    },
    look = {
        musicFile = "of_rising",
        musicStream = "ogg",
        musicVolume = 75,
    },
    made = 1798747677,
    name = "Playground",
    painting = {
        bottom = "ofmap_pnt_playground_bottom",
        top = "ofmap_pnt_playground_top",
    },
    runtime = 135,
    script = "level_ofmap_playground_entry",
    spawns = {
        { 0, 0, 0, 180 },
        { 0, 0, 560, 0 },
        { 220, 0, 520, 0 },
        { 420, 0, 380, 90 },
        { 540, 0, 180, 90 },
        { 560, 0, -60, 90 },
        { 480, 0, -280, 90 },
        { 320, 0, -460, 180 },
        { 120, 0, -540, 180 },
        { -120, 0, -540, 180 },
        { -320, 0, -460, 180 },
        { -480, 0, -280, 270 },
        { -560, 0, -60, 270 },
        { -540, 0, 180, 270 },
        { -420, 0, 380, 270 },
        { -220, 0, 520, 0 },
    },
    stars = {
        { 0, 160, 0, "" },
        { 0, 160, -400, "" },
    },
    world = { -450, 0, -550, 180 },
}
map.venue = {
    face = { top = "ofmap_pnt_playground_top", bottom = "ofmap_pnt_playground_bottom" },
    level = "empty2", budget = 120, faults = 0,
    look = { sky = "", music = "of_rising" },
    baked = true,
    lightfog = 2,
    pools = true,
    actorLight = { shade = { 96, 99, 107 }, fill = {
        { 1800, 120, -1800, 2530, 201, 193, 177 },
        { 1400, 1920, 1400, 1887, 201, 193, 177 },
        { -1000, 120, 1800, 1789, 194, 186, 171 },
        { -600, 120, -1800, 1789, 178, 170, 156 },
        { -1000, 1720, 600, 1661, 201, 193, 177 },
        { -200, 120, -600, 1265, 182, 173, 158 },
        { -600, 920, -600, 1131, 199, 191, 176 },
        { -600, 120, 600, 1131, 175, 166, 150 },
        { 1800, 120, 1800, 1131, 182, 174, 158 },
        { -1800, 120, -1400, 894, 135, 132, 125 },
        { -1400, 920, -1000, 894, 200, 192, 176 },
        { 1800, 120, 200, 894, 187, 178, 163 },
        { 1000, 320, -200, 825, 183, 175, 159 },
        { 600, 120, 1800, 800, 196, 188, 172 },
        { 1800, 120, 1000, 800, 177, 169, 153 },
        { -1400, 120, -600, 600, 149, 142, 129 },
        { 200, 120, 200, 566, 185, 177, 161 },
        { 200, 120, 1400, 566, 186, 178, 162 },
        { -1800, 320, -200, 447, 73, 74, 76 },
        { -1800, 320, 200, 447, 77, 78, 80 },
        { -1800, 120, 600, 447, 191, 183, 167 },
        { 1000, 120, 600, 447, 74, 75, 77 },
        { -1000, 120, -200, 400, 156, 149, 136 },
        { 200, 120, 600, 400, 172, 165, 152 },
        { 200, 120, 1000, 400, 168, 161, 148 },
        { 600, 120, 200, 400, 170, 163, 151 },
        { 600, 120, 600, 400, 113, 111, 108 },
        { 600, 120, 1000, 400, 116, 115, 112 },
        { 1000, 120, 1000, 400, 111, 109, 106 },
        { 1000, 120, 1400, 400, 173, 166, 153 },
    } },
    lights = {
        { -450, 770, -1100, 255, 190, 125, 2000, 2.4, 0.04, 0.5, 0, 0, 0 },
        { 450, 770, -1100, 255, 190, 125, 2000, 2.4, 0.04, 0.5, 0, 0, 0 },
    },
    lean = true, staticCount = 22,
    pieces = {
    },
    spawns = {
        { 0, 0, 0, 180 },
        { 0, 0, 560, 0 },
        { 220, 0, 520, 0 },
        { 420, 0, 380, 90 },
        { 540, 0, 180, 90 },
        { 560, 0, -60, 90 },
        { 480, 0, -280, 90 },
        { 320, 0, -460, 180 },
        { 120, 0, -540, 180 },
        { -120, 0, -540, 180 },
        { -320, 0, -460, 180 },
        { -480, 0, -280, 270 },
        { -560, 0, -60, 270 },
        { -540, 0, 180, 270 },
        { -420, 0, 380, 270 },
        { -220, 0, 520, 0 },
        { 0, 0, -600, 0 },
    },
    world = { -450, 0, -550, 180 },
    objects = {
        { "fcstar", 0, 0, 0, 0 },
        { "fcstar", 0, 0, -400, 0 },
    },
    survey = {
        points = { single = false,  },
    },
}
local look = map.look or {}
if type(look.musicFile) == "string" then
    if look.musicStream ~= nil then
        if type(audio_stream_load) == "function" then
            look.stream = audio_stream_load(look.musicFile .. "." .. look.musicStream)
            if look.stream ~= nil and type(look.musicLoop) == "table"
                and type(audio_stream_set_loop_points) == "function" then
                audio_stream_set_loop_points(look.stream, look.musicLoop[1], look.musicLoop[2] or 0)
            end
        end
    elseif type(smlua_audio_utils_allocate_sequence) == "function"
        and type(smlua_audio_utils_replace_sequence) == "function"
        and type(mod_file_exists) == "function"
        and mod_file_exists("sound/" .. look.musicFile .. ".m64") then
        local seq = smlua_audio_utils_allocate_sequence()
        local floor = type(SEQ_COUNT) == "number" and SEQ_COUNT or 0
        if type(seq) == "number" and seq > floor and seq < 128 then
            smlua_audio_utils_replace_sequence(seq, look.musicBank or 37, look.musicVolume or 75,
                look.musicFile)
            look.musicSeq = seq
        end
    end
end
for _, t in ipairs(type(look.tracks) == "table" and look.tracks or {}) do
    if type(t) == "table" and type(t.file) == "string" then
        if t.stream ~= nil then
            if type(audio_stream_load) == "function" then
                t.handle = audio_stream_load(t.file .. "." .. t.stream)
                if t.handle ~= nil and type(t.loop) == "table"
                    and type(audio_stream_set_loop_points) == "function" then
                    audio_stream_set_loop_points(t.handle, t.loop[1], t.loop[2] or 0)
                end
            end
        elseif type(smlua_audio_utils_allocate_sequence) == "function"
            and type(smlua_audio_utils_replace_sequence) == "function"
            and type(mod_file_exists) == "function"
            and mod_file_exists("sound/" .. t.file .. ".m64") then
            local seq = smlua_audio_utils_allocate_sequence()
            local floor = type(SEQ_COUNT) == "number" and SEQ_COUNT or 0
            if type(seq) == "number" and seq > floor and seq < 128 then
                smlua_audio_utils_replace_sequence(seq, t.bank or 37, t.volume or 75, t.file)
                t.seq = seq
            end
        end
    end
end
map.saved, map.saveQueue = {}, {}
local slug = string.lower(tostring(map.key or "")):gsub("[^%w]", "")
if type(mod_storage_load) == "function" then
    for _, k in ipairs({ "bonus_" .. slug, "coins_" .. slug }) do
        local v = mod_storage_load(k)
        if v ~= nil and v ~= "" then map.saved[k] = v end
    end
end
local tries, wait = 0, 0
if type(hook_event) == "function" and HOOK_UPDATE ~= nil then
    hook_event(HOOK_UPDATE, function()
        if next(map.saveQueue) ~= nil and type(mod_storage_save) == "function" then
            for k, v in pairs(map.saveQueue) do mod_storage_save(k, v) end
            map.saveQueue = {}
        end
        if look.musicStream ~= nil and look.stream == nil and type(look.musicFile) == "string"
            and tries < 10 and type(audio_stream_load) == "function" then
            wait = wait + 1
            if wait >= 60 then
                wait, tries = 0, tries + 1
                look.stream = audio_stream_load(look.musicFile .. "." .. look.musicStream)
                if look.stream ~= nil and type(look.musicLoop) == "table"
                    and type(audio_stream_set_loop_points) == "function" then
                    audio_stream_set_loop_points(look.stream, look.musicLoop[1], look.musicLoop[2] or 0)
                end
            end
        end
    end)
end
local hub = rawget(_G, "OldfartMapsHub")
if hub == nil then
    hub = {}
    _G.OldfartMapsHub = hub
end
hub.maps = hub.maps or {}
hub.maps[#hub.maps + 1] = map
