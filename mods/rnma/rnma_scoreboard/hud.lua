-- Create HUD elements when player joins
minetest.register_on_joinplayer(function(player)
    local name = player:get_player_name()
    local meta = player:get_meta()

    local gscore_text   = "Merits: " .. meta:get_int("score:gscore")
    local bscore_text = "Sins: " .. meta:get_int("score:bscore")

    saved_huds[name] = {}

    -- Title
    saved_huds[name].title = player:hud_add({
        hud_elem_type = "text",
        position  = {x = 1, y = 0.5},
        offset    = {x = -120, y = -25},
        text      = "Stats",
        alignment = 0,
        scale     = { x = 100, y = 30},
        number    = 0xFFFFFF,
    })

    -- Good Score
    saved_huds[name].gscore = player:hud_add({
        hud_elem_type = "text",
        position  = {x = 1, y = 0.5},
        offset    = {x = -180, y = 0},
        text      = gscore_text,
        alignment = -1,
        scale     = { x = 50, y = 10},
        number    = 0xFFFFFF,
    })

    -- Bad Score
    saved_huds[name].bscore = player:hud_add({
        hud_elem_type = "text",
        position  = {x = 1, y = 0.5},
        offset    = {x = -70, y = 0},
        text      = bscore_text,
        alignment = -1,
        scale     = { x = 50, y = 10},
        number    = 0xFFFFFF,
    })

    -- Background image
    saved_huds[name].background = player:hud_add({
        hud_elem_type = "image",
        position  = {x = 1, y = 0.5},
        offset    = {x = -220, y = 0},
        text      = "scoreboard.png",
        scale     = { x = 1, y = 1},
        alignment = { x = 1, y = 0 },
        z_index = -10,
    })
end)

-- Update HUD when score changes
function score.update_hud(player)
    if not player_exists(player) then return end

    local name = player:get_player_name()
    local meta = player:get_meta()
    local ids  = saved_huds[name]

    if not ids then return end

    local gscore_text   = "Merit: " .. meta:get_int("score:gscore")
    local bscore_text = "Sins: " .. meta:get_int("score:bscore")

    player:hud_change(ids.gscore,   "text", gscore_text)
    player:hud_change(ids.bscore, "text", bscore_text)
end

-- Clean up HUD data when player leaves
minetest.register_on_leaveplayer(function(player)
    saved_huds[player:get_player_name()] = nil
end)
