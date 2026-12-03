rnma_inventory.register_page({
    title = "Welcome",
    content = "label[0,7;Replace me]"
})

rnma_inventory.register_page({
    title = "Cows",

    content =
        "image[0,0;4,4;animals.png]" ..
        "label[4.5,0.6;Cows are weird]" ..
        "image[0,5;1,1;rnma_slot_head.png]" ..
        "label[1.2,5.2;Example icon]" ..
        "label[0,7;Scroll containers let pages be any length]"
})

function rnma_inventory.show_help(player, index)

    index = index or 1

    local page =
        rnma_inventory.pages[index]
        or rnma_inventory.pages[1]

    local names = {}

    for _, p in ipairs(rnma_inventory.pages) do
        table.insert(names, p.title)
    end

    -- default content height
    local scroll_height = page.scroll_height or 8

    -- visible height = 7.15
    local scroll_max =
        math.max(
            0,
            math.floor((scroll_height - 7.15) * 100)
        )

    local formspec =
        "formspec_version[6]" ..
        "size[16,10]" ..

        -- Tabs
        "button[0.5,0;2,0.8;tab_inventory;Inventory]" ..
        "button[3,0;2,0.8;tab_stats;Stats]" ..
        "button[5.5,0;2,0.8;tab_help;Help]" ..

        -- topic panel
        "box[0.8,1.2;3.7,7.5;#442b20aa]" ..

        -- content panel
        "box[5.0,1.2;9.5,7.5;#442b20aa]" ..

        -- topics
        "textlist[1,1.4;3.1,7;" ..
        "help_topics;" ..
        table.concat(names, ",") ..
        ";" .. index .. "]" ..

        -- dynamic scrollbar
        "scrollbaroptions[max=" ..
        scroll_max ..
        ";thumbsize=100]" ..

        "scrollbar[14.2,1.3;0.4,7.2;vertical;help_scroll;0]" ..

        -- content area
        "scroll_container[5.15,1.35;8.8,7.15;help_scroll;vertical]"

    if page.content then

        formspec =
            formspec ..
            page.content
    end
    if page.image then
        formspec =
            formspec ..
            "image[0,0;3,3;"..
            page.image.."]"

        formspec =
            formspec ..
            "hypertext[3,0;6,7;;<style color=#d96b14>" ..
            minetest.formspec_escape(page.text)..
            "</style>]"
    elseif page.text then
        formspec =
            formspec ..
            "hypertext[0,0;9,7;;<style color=#d96b14>" ..
            minetest.formspec_escape(page.text)..
            "</style>]"
    end

    formspec =
        formspec ..
        "scroll_container_end[]"

    minetest.show_formspec(
        player:get_player_name(),
        "rnma_inventory:main",
        formspec
    )
end
minetest.register_on_player_receive_fields(function(player, formname, fields)

    if formname ~= "rnma_inventory:main" then
        return
    end

    if fields.tab_inventory then
        rnma_inventory.show_inventory(player)
        return
    end

    if fields.tab_stats then
        rnma_inventory.show_stats(player)
        return
    end

    if fields.tab_help then
        rnma_inventory.show_help(player, 1)
        return
    end

    if fields.help_topics then

        local e =
            minetest.explode_textlist_event(
                fields.help_topics
            )

        if e.type == "CHG" then

            rnma_inventory.show_help(
                player,
                e.index
            )

            return
        end
    end
end)

local mp = minetest.get_modpath(
    minetest.get_current_modname()
)

dofile(mp .. "/logs.lua")