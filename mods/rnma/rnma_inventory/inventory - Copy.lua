function rnma_inventory.get_inventory_formspec(player)
    local fs = 'formspec_version[6]' ..
        'size[16,10]' ..
        --'background[0,0;16,10;jui_bg_wood.png]' ..
        'image_button[0.5,0;2.2,0.8;jui_tab_active.png;tab_inventory;Inventory]' ..
        'image_button[2.9,0;2.2,0.8;jui_tab.png;tab_stats;Stats]' ..
        'image_button[5.3,0;2.2,0.8;jui_tab.png;tab_help;Help]' ..

        -- Head slot
        "listimages[rnma_slot_head.png;rnma_slot_head.png^[brighten]" ..
        "list[current_player;armor;4.3,1.05;1,1;1]" ..

        -- Torso slot
        "listimages[rnma_slot_torso.png;rnma_slot_torso.png^[brighten]" ..
        "list[current_player;armor;5.4,1.05;1,1;2]" ..

        -- Legs slot
        "listimages[rnma_slot_legs.png;rnma_slot_legs.png^[brighten]" ..
        "list[current_player;armor;6.5,1.05;1,1;3]" ..

        -- Boots slot
        "listimages[rnma_slot_boots.png;rnma_slot_boots.png^[brighten]" ..
        "list[current_player;armor;7.6,1.05;1,1;4]" ..

        -- Shield slot
        "listimages[rnma_slot_sheild.png;rnma_slot_sheild.png^[brighten]" ..
        "list[current_player;offhand;8.7,1.05;1,1]" ..

        -- Remove vanilla button styling
        "style_type[button;border=false]" ..
        "style_type[image_button;border=false;bgimg=;bgimg_pressed=]" ..

        -- Aligned hanger, gear, and close buttons on the same row
        'image_button[10.0,1.05;1,1;rnma_button_hanger.png;hanger;;true;false;rnma_button_hanger.png^[brighten]]' ..
        'image_button[11.1,1.05;1,1;rnma_button_gear.png;settings;;true;false;rnma_button_settings.png^[brighten]]' ..
        'image_button_exit[13.0,0.4;0.9,0.9;rnma_button_close.png;quit;;true;false;rnma_button_close.png^[brighten]]' ..

        'listimages[rnma_slot_empty.png;rnma_slot_empty.png^[brighten]' ..
        'list[current_player;main;0.5,8;12,1;0]' ..
        'list[current_player;main;4.3,2.5;8,4;12]' ..

        'box[0.7,1;3.2,5.8;#000000]' ..
        mcl_player.get_player_formspec_model(player, 0.6, 0.9, 3.1, 5.7, "")

    return fs
end

function rnma_inventory.is_survival(player)
    -- Check VoxeLibre / MineClone2 / Mineclonia gamemode API first
    if mcl_gamemode and mcl_gamemode.get_gamemode then
        return mcl_gamemode.get_gamemode(player) == "survival"
    end
    -- Fallback to engine creative privilege/setting check
    return not minetest.is_creative_enabled(player:get_player_name())
end

function rnma_inventory.apply_inventory(player)
    if not player or not player:is_player() then return end
    if rnma_inventory.is_survival(player) then
        player:set_inventory_formspec(rnma_inventory.get_inventory_formspec(player))
    end
end

function rnma_inventory.show_inventory(player)
    if not player or not player:is_player() then return end
    local fs = rnma_inventory.get_inventory_formspec(player)
    if rnma_inventory.is_survival(player) then
        player:set_inventory_formspec(fs)
    end
    minetest.show_formspec(player:get_player_name(), 'rnma_inventory:main', fs)
end

-- Refresh both the open formspec and the persistent inventory key formspec when armor changes
minetest.register_on_player_inventory_action(function(player, action, inventory, inventory_info)
    local is_armor_change = false

    if action == "move" then
        if inventory_info.from_list == "armor" or inventory_info.to_list == "armor" then
            is_armor_change = true
        end
    elseif action == "put" or action == "take" then
        if inventory_info.listname == "armor" then
            is_armor_change = true
        end
    end

    if is_armor_change then
        minetest.after(0.05, function()
            if player and player:is_player() then
                rnma_inventory.apply_inventory(player)
                rnma_inventory.show_inventory(player)
            end
        end)
    end
end)
