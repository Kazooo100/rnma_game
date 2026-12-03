function rnma_inventory.show_inventory(player)
    local n = player:get_player_name()

    local fs = 'formspec_version[6]' ..
        'size[16,10]' ..
        --'background[0,0;16,10;jui_bg_wood.png]' ..
        'image_button[0.5,0;2.2,0.8;jui_tab_active.png;tab_inventory;Inventory]' ..
        'image_button[2.9,0;2.2,0.8;jui_tab.png;tab_stats;Stats]' ..
        'image_button[5.3,0;2.2,0.8;jui_tab.png;tab_help;Help]' ..


       --[[ 'style_type[listimages;hover_image=^[brighten]'..
         Uniformly scaled (1x1) and aligned (y = 1.05) armor & offhand slots
        'listimages[rnma_slot_head.png]' ..
        'image[4.3,1.05;1,1;rnma_slot_head.png]' ..
        'list[current_player;armor;4.3,1.05;1,1;1]' ..
       'listimages[rnma_slot_torso.png;rnma_slot_empty_hover.png^[transform4]' ..
        --[['image[5.4,1.05;1,1;rnma_slot_torso.png]' ..
        'list[current_player;armor;5.4,1.05;1,1;2]' ..
        'listimages[rnma_slot_legs.png;rnma_slot_legs.png^[brighten]' ..
        'image[6.5,1.05;1,1;rnma_slot_legs.png]' ..
        'list[current_player;armor;6.5,1.05;1,1;3]' ..
        'image[7.6,1.05;1,1;rnma_slot_boots.png]' ..
        'list[current_player;armor;7.6,1.05;1,1;4]' ..
        'image[8.7,1.05;1,1;rnma_slot_sheild.png]' ..
        'list[current_player;offhand;8.7,1.05;1,1]' ..]]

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

       -- 'listimages[rnma_slot_empty.png;rnma_slot_empty_hover.png]' ..
        'listimages[rnma_slot_empty.png;rnma_slot_empty.png^[brighten]' ..
        'list[current_player;main;0.5,8;12,1;0]' ..
        'list[current_player;main;4.3,2.5;8,4;12]' ..

        'box[0.7,1;3.2,5.8;#000000]' ..
        mcl_player.get_player_formspec_model(player, 0.6, 0.9, 3.1, 5.7, "")

    minetest.show_formspec(n, 'rnma_inventory:main', fs)
end

-- Automatically refresh the 3D player preview when armor is equipped or removed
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
                rnma_inventory.show_inventory(player)
            end
        end)
    end
end)
