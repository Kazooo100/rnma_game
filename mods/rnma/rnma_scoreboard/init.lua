saved_huds = {}
score = {}

function player_exists(player)
    return player ~= nil and player:is_player()
end



--[[function score.good_increase(player, int)
    if player and player:is_player() then
            local meta = player:get_meta()

            -- read current score (default 0)
            local gscore = meta:get_int("score:gscore")

            -- add 1
            meta:set_int("score:gscore", gscore + int)
		core.chat_send_player(player:get_player_name(), meta:get_int("score:gscore"))
        score.update_hud(player)
    end
end]]

function score.change(player, stat, int)
    if player and player:is_player() then
            local meta = player:get_meta()

            -- read current score (default 0)
            local val = meta:get_int("score:" .. stat)

            -- add 1
            meta:set_int("score:" .. stat, val + int)
		core.chat_send_player(player:get_player_name(), meta:get_int("score:" .. stat))
        score.update_hud(player)
    end
end

-- Load coin code
local modpath = minetest.get_modpath(minetest.get_current_modname())

-- Load hud code
dofile(modpath.."/hud.lua")
-- Load coin code
dofile(modpath.."/coin.lua")


--dofile(modpath.."/formspec.lua")
--[[ Check for score changes
local check_timer = 0

minetest.register_globalstep(function(dtime)
    check_timer = check_timer + dtime
    if check_timer < 0.5 then return end
    check_timer = 0

    for _, player in ipairs(minetest.get_connected_players()) do
        local meta = player:get_meta()

        local current = meta:get_int("score:gscore")
        local last    = meta:get_int("score:last_digs")

        if current ~= last then
            score.update_hud(player)
            meta:set_int("score:last_digs", current)
        end
    end
end)]]