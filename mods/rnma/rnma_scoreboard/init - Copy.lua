


local function player_exists(player)
	return player ~= nil and player:is_player()
end
--local name = player:get_player_name()

--global player = core.get_player_by_name(name)

-- Get the dig and place count from storage, or default to 0
minetest.register_on_joinplayer(function(player)
	local idx = player:hud_add({
		hud_elem_type = "text",
		position = {x = 1, y = 0},
		offset = {x=-100, y = 20},
		scale = {x = 100, y = 100},
		text = "My Text"
	})
end)


score = {}
local saved_huds = {}


minetest.register_on_joinplayer(function(player)

local meta        = player:get_meta()
local digs_text   = "Digs: " .. meta:get_int("score:digs")
local places_text = "Places: " .. meta:get_int("score:places")
	local idx = 
player:hud_add({
    hud_elem_type = "text",
    position  = {x = 1, y = 0.5},
    offset    = {x = -120, y = -25},
    text      = "Stats",
    alignment = 0,
    scale     = { x = 100, y = 30},
    number    = 0xFFFFFF,
})

player:hud_add({
    hud_elem_type = "text",
    position  = {x = 1, y = 0.5},
    offset    = {x = -180, y = 0},
    text      = digs_text,
    alignment = -1,
    scale     = { x = 50, y = 10},
    number    = 0xFFFFFF,
})

player:hud_add({
    hud_elem_type = "text",
    position  = {x = 1, y = 0.5},
    offset    = {x = -70, y = 0},
    text      = places_text,
    alignment = -1,
    scale     = { x = 50, y = 10},
    number    = 0xFFFFFF,
})

player:hud_add({
    hud_elem_type = "image",
    position  = {x = 1, y = 0.5},
    offset    = {x = -220, y = 0},
    text      = "scoreboard.png",
    scale     = { x = 1, y = 1},
    alignment = { x = 1, y = 0 },
	z_index = -10,
})


end)

function score.update_hud(player)
    local player_name = player:get_player_name()

    -- Get the dig and place count from storage, or default to 0
    local meta        = player:get_meta()
    local digs_text   = "Digs: " .. meta:get_int("score:digs")
    local places_text = "Places: " .. meta:get_int("score:places")
    local percent     = tonumber(meta:get("score:score") or 0.2)

    local ids = saved_huds[player_name]
    if ids then
        player:hud_change(ids["places"], "text", places_text)
        player:hud_change(ids["digs"],   "text", digs_text)
        player:hud_change(ids["bar_foreground"],
                "scale", { x = percent, y = 1 })
    else
        ids = {}
        saved_huds[player_name] = ids

        -- create HUD elements and set ids into `ids`
    end
end

core.register_on_joinplayer(score.update_hud)

core.register_on_leaveplayer(function(player)
    saved_huds[player:get_player_name()] = nil
end)


local modpath = core.get_modpath(core.get_current_modname())

dofile(modpath.."/coin.lua")



local check_timer = 0

core.register_globalstep(function(dtime)
    check_timer = check_timer + dtime
    if check_timer < 0.5 then return end  -- check twice per second
    check_timer = 0

    for _, player in ipairs(core.get_connected_players()) do
        local name = player:get_player_name()
        local meta = player:get_meta()

        local current = meta:get_int("score:digs")
        local last = meta:get_int("score:last_digs")

        if current ~= last then
            -- update HUD text
            --player:hud_change(hud_ids[name], "text", "Digs: " .. current)
	score.update_hud(player)
            -- store new value
            meta:set_int("score:last_digs", current)
        end
    end
end)