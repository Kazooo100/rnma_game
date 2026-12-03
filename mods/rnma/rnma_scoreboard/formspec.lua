
-- Example variable
local my_items = {"Apple", "Banana", "Cherry"}
local selected_index = 1  -- Optional: track selection

-- Function to build formspec with variable content
local function fruit_formspec()
    -- Convert table to comma-separated string for textlist
    local list_string = table.concat(my_items, ",")
    
    -- Build formspec string
    return "formspec_version[4]" ..
           "size[6,4]" ..
           "label[0.5,0.5;Fruit List]" ..
           "textlist[0.5,1;5,2;fruit_list;" .. list_string .. ";" .. selected_index .. "]"
end

-- Show formspec to player
minetest.register_chatcommand("showlist", {
    description = "Show fruit list",
    func = function(name)
        minetest.show_formspec(name, "my_mod:fruit_list", fruit_formspec())
    end
})

-- Handle player clicking an item
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "my_mod:fruit_list" then return end
    
    if fields.fruit_list then
        local event = minetest.explode_textlist_event(fields.fruit_list)
        if event.type == "CHG" then
            selected_index = event.index
            minetest.chat_send_player(player:get_player_name(),
                "You selected: " .. my_items[selected_index])
        end
    end
end)

local function player_exists(player)
    return player ~= nil and player:is_player()
end


local function stats_formspec(player)
    -- Convert table to comma-separated string for textlist
    if not player_exists(player) then return end
    local name = player:get_player_name()
    local meta = player:get_meta()

            -- read current score (default 0)
    local gscore = meta:get_int("score:gscore")
    local gscore = meta:get_int("score:bscore")

    local my_stats = {"Merit: " .. meta:get_int("score:gscore"), "Merit: " .. meta:get_int("score:bscore"), "Cherry"}

    local list_string = table.concat(my_stats, ",")
    
    -- Build formspec string
    return "formspec_version[4]" ..
           "size[6,4]" ..
           "label[0.5,0.5;Stats]" ..
           "textarea[0.5,1;5,2;stat_list;" .. list_string .. ";" .. selected_index .. "]"
               --       "textarea[0.5,1;5,2;stat_list;" .. list_string .. ";]"
              -- "textarea[0.5,1;5,2;stat_list;" .. list_string .. ";" .. (selected_index or "") .. "]"
end


minetest.register_chatcommand("showstats", {
    description = "Show stats",
    func = function(name)
        minetest.show_formspec(name, "rnma_scoreboard:stat_list", stats_formspec())
    end
})