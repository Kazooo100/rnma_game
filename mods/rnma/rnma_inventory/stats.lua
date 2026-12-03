function rnma_inventory.show_stats(player) 
    local meta = player:get_meta()

    local stats = {
        {id = "score",   desc = "Score: "},
        {id = "gscore",  desc = "Merit: "},
        {id = "bscore",  desc = "Sins: "},
        {id = "kills",   desc = "Enemies Killed: "},
        {id = "rescues", desc = "Animals Rescued: "},
        {id = "animals_fed", desc = "Animals Fed: "},
       -- {id = "animals_brushed", desc = "Animals Rescued: "},
        {id = "animals_killed", desc = "Animals Killed: "},
    }

    local lines = {}

    for _, stat in ipairs(stats) do
        local val = meta:get_int("score:" .. stat.id)
        local line = "<b>" .. stat.desc .. "</b>" .. val
        table.insert(lines, line)
    end

    local stattext = "<style color=#d96b14>" .. table.concat(lines, "\n") .. "</style>"

    minetest.show_formspec(player:get_player_name(), 'rnma_inventory:main',
        'formspec_version[6]' ..
        'size[16,10]' ..
       -- 'background[0,0;16,10;jui_bg_wood.png]' ..
        'image_button[0.5,0;2.2,0.8;jui_tab.png;tab_inventory;Inventory]' ..
        'image_button[2.9,0;2.2,0.8;jui_tab_active.png;tab_stats;Stats]' ..
        'image_button[5.3,0;2.2,0.8;jui_tab.png;tab_help;Help]' ..
        'box[2.6,1.2;11,6;#3a2418bb]' ..

        "scrollbaroptions[max=1000;thumbsize=100]" ..
        "scrollbar[14.2,1.3;0.4,7.2;vertical;stat_scroll;0]" ..
        'scroll_container[3,1.5;10,5.5;stat_scroll;vertical;0.1;0.5]' ..
        'hypertext[1.3,0.5;8.5,10;;' .. minetest.formspec_escape(stattext) .. ']' ..
        'scroll_container_end[]'
    ) 
end
