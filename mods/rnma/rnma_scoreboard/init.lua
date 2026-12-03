saved_huds = {}
score = {}

function player_exists(player)
    return player ~= nil and player:is_player()
end

function score.change(player, stat, int)
    if player and player:is_player() then
            local meta = player:get_meta()

            -- read current score (default 0)
            local val = meta:get_int("score:" .. stat)

            -- modify
            meta:set_int("score:" .. stat, val + int)
		--core.chat_send_player(player:get_player_name(), meta:get_int("score:" .. stat))
        score.update_hud(player)
    end
end

-- Load optional extra bits
local modpath = minetest.get_modpath(minetest.get_current_modname())

-- Load hud code
dofile(modpath.."/hud.lua")
-- Load coin code
--dofile(modpath.."/coin.lua")