
------------
---Carriers
------------

core.register_craftitem("rnma_entities:animal_carrier", {
    description = "Animal Carrier",
    inventory_image = "rnma_animal_carrier.png"
})

core.register_craftitem("rnma_entities:testing_stick", {
    description = "testing stick",
    inventory_image = "rnma_animal_carrier.png",

    on_place = function(itemstack, user, pointed_thing)

        if not pointed_thing or pointed_thing.type ~= "node" then
            return itemstack
        end

        local pos = pointed_thing.under
        local meta = minetest.get_meta(pos)

        minetest.chat_send_player(
            user:get_player_name(),
            "lbm_test = " .. meta:get_string("lbm_test")
        )

        return itemstack
    end,
})

-----------------
--Feeder Decor
---------------


core.register_node("rnma_entities:feeder_hay_decor", {
    description = "Hay Feeder",
            drawtype = "nodebox",
    tiles = {
    "rnma_feeder_hay.png",
    "rnma_feeder_bottom.png",
    "rnma_feeder_left.png",
    "rnma_feeder_left.png",
    "rnma_feeder_front.png",
    "rnma_feeder_front.png",
    },
    -- Can also be used for collision_box
    selection_box = {
        type = "fixed",
        fixed = {{-12/32, -16/32, -12/32, 12/32, 6/32, 12/32}},
    },
    node_box = {
        type = "fixed",
        fixed = {
            {-12/32, -16/32, -12/32, -9/32, 5/32, -9/32},
            {-12/32, -16/32, 9/32, -9/32, 5/32, 12/32},
            {-11/32, -16/32, -9/32, -10/32, 5/32, 9/32},
            {-9/32, -16/32, -11/32, 12/32, 5/32, -10/32},
            {-9/32, -16/32, 10/32, 12/32, 5/32, 11/32},
            {9/32, -16/32, -12/32, 12/32, 5/32, -11/32},
            {9/32, -16/32, -10/32, 12/32, 5/32, -9/32},
            {9/32, -16/32, 9/32, 12/32, 5/32, 10/32},
            {9/32, -16/32, 11/32, 12/32, 5/32, 12/32},
            {10/32, -16/32, -9/32, 11/32, 5/32, 9/32},
            {-9/32, 0, -9/32, 9/32, 4/32, 9/32},
            {-12/32, 3/32, -12/32, 12/32, 6/32, -9/32},
            {-12/32, 3/32, -9/32, -9/32, 6/32, 12/32},
            {-9/32, 3/32, 9/32, 12/32, 6/32, 12/32},
            {9/32, 3/32, -9/32, 12/32, 6/32, 9/32},
            {-12/32, -16/32, -12/32, 12/32, -13/32, 12/32},
        },
    },
})

core.register_node("rnma_entities:feeder_meat_decor", {
    description = "Meat Feeder",
            drawtype = "nodebox",
    tiles = {
    "rnma_feeder_meat.png",
    "rnma_feeder_bottom.png",
    "rnma_feeder_left.png",
    "rnma_feeder_left.png",
    "rnma_feeder_front.png",
    "rnma_feeder_front.png",
    },
    -- Can also be used for collision_box
    selection_box = {
        type = "fixed",
        fixed = {{-12/32, -16/32, -12/32, 12/32, 6/32, 12/32}},
    },
    node_box = {
        type = "fixed",
        fixed = {
            {-12/32, -16/32, -12/32, -9/32, 5/32, -9/32},
            {-12/32, -16/32, 9/32, -9/32, 5/32, 12/32},
            {-11/32, -16/32, -9/32, -10/32, 5/32, 9/32},
            {-9/32, -16/32, -11/32, 12/32, 5/32, -10/32},
            {-9/32, -16/32, 10/32, 12/32, 5/32, 11/32},
            {9/32, -16/32, -12/32, 12/32, 5/32, -11/32},
            {9/32, -16/32, -10/32, 12/32, 5/32, -9/32},
            {9/32, -16/32, 9/32, 12/32, 5/32, 10/32},
            {9/32, -16/32, 11/32, 12/32, 5/32, 12/32},
            {10/32, -16/32, -9/32, 11/32, 5/32, 9/32},
            {-9/32, 0, -9/32, 9/32, 4/32, 9/32},
            {-12/32, 3/32, -12/32, 12/32, 6/32, -9/32},
            {-12/32, 3/32, -9/32, -9/32, 6/32, 12/32},
            {-9/32, 3/32, 9/32, 12/32, 6/32, 12/32},
            {9/32, 3/32, -9/32, 12/32, 6/32, 9/32},
            {-12/32, -16/32, -12/32, 12/32, -13/32, 12/32},
        },
    },
})


---------------------
---Spawners/Feeders
---------------------

local SPAWN_INTERVAL = 450 --in seconds


local function get_random_air_adjacent(pos)
    local spots = {
        {x=0, y=1, z=0},
        {x=1, y=0, z=0},
        {x=-1,y=0, z=0},
        {x=0, y=0, z=1},
        {x=0, y=0, z=-1},
    }

    local valid = {}

    for _, off in ipairs(spots) do
        local p = vector.add(pos, off)

        if minetest.get_node(p).name == "air" then
            valid[#valid + 1] = p
        end
    end

    if #valid == 0 then
        return nil
    end

    return valid[math.random(#valid)]
end

local function Feeder_Spawn_Animal(pos, animal_type)
    --local node = minetest.get_node(pos)+y1or sides if air
    --local center = get_entity_pos(pos, node.param2)

    local spawn_pos = get_random_air_adjacent(pos)

    if not spawn_pos then
        return
    end

    mobs:add_mob(spawn_pos, {
        name = animal_type,
       -- child = true,
        --owner = "singleplayer",
       -- nametag = "Bessy",
        ignore_count = true -- ignores mob count per map area
    })
end

local function add_feed(pos, feeder_items)
    local inv = minetest.get_meta(pos):get_inventory()
    --local item_name = feeder_items[math.random(#feeder_items)]
    inv:add_item(
        "main",
        ItemStack(feeder_items[math.random(#feeder_items)] .. " " .. math.random(1,5))
    )
end

local function init_feeder(pos, animal_type, feeder_items)
    local meta = minetest.get_meta(pos)
    local inv = meta:get_inventory()

    --[[prevent duplicate initialisation
    if meta:get_int("initialized") == 1 then
        return
    end]]

    meta:set_int("initialized", 1)

    -- clear any exported inventory contents
    inv:set_size("main", 5)
    inv:set_list("main", {})

    -- starter animals + food
    for i = 1, 5 do
        Feeder_Spawn_Animal(pos, animal_type)
        add_feed(pos, feeder_items)
    end

    minetest.get_node_timer(pos):start(SPAWN_INTERVAL)
end

function register_feeder(animal_type, feeder_type)
    --local animal name = animal_type:gsub
    local animal_name = string.split(animal_type, ":")[2]

    local feeder_items
    local feeder_top
    local feeder_color



    if feeder_type == "hay" then
        feeder_items = {"mcl_farming:wheat_item","mcl_farming:wheat_item","mcl_farming:wheat_item","mcl_farming:wheat","mcl_farming:hay_block"}
        feeder_top = "rnma_feeder_hay.png"
        feeder_color = "#ebbd3a"
    end

    if feeder_type == "meat" then
        feeder_items = {"mobs:meat_raw","mobs:meat_raw","mobs:meatblock_raw"}
        feeder_top = "rnma_feeder_meat.png"
        feeder_color = "#a81b1b"
    end

    core.register_node("rnma_entities:feeder_"..feeder_type.."_" .. animal_name, {

        groups = {rnma_feeder = 1,},


        animal_type = animal_type,
        feeder_items = table.copy(feeder_items),
        description = animal_name:gsub("^%l", string.upper) .. " ".. feeder_type:gsub("^%l", string.upper) .." Feeder",
        drawtype = "nodebox",
        tiles = {
        feeder_top,
        "rnma_feeder_bottom.png",
        "rnma_feeder_left.png",
        "rnma_feeder_left.png",
        "rnma_feeder_front.png",
        "rnma_feeder_front.png",
        },
        -- Can also be used for collision_box
        selection_box = {
            type = "fixed",
            fixed = {{-12/32, -16/32, -12/32, 12/32, 6/32, 12/32}},
        },
        node_box = {
            type = "fixed",
            fixed = {
                {-12/32, -16/32, -12/32, -9/32, 5/32, -9/32},
                {-12/32, -16/32, 9/32, -9/32, 5/32, 12/32},
                {-11/32, -16/32, -9/32, -10/32, 5/32, 9/32},
                {-9/32, -16/32, -11/32, 12/32, 5/32, -10/32},
                {-9/32, -16/32, 10/32, 12/32, 5/32, 11/32},
                {9/32, -16/32, -12/32, 12/32, 5/32, -11/32},
                {9/32, -16/32, -10/32, 12/32, 5/32, -9/32},
                {9/32, -16/32, 9/32, 12/32, 5/32, 10/32},
                {9/32, -16/32, 11/32, 12/32, 5/32, 12/32},
                {10/32, -16/32, -9/32, 11/32, 5/32, 9/32},
                {-9/32, 0, -9/32, 9/32, 4/32, 9/32},
                {-12/32, 3/32, -12/32, 12/32, 6/32, -9/32},
                {-12/32, 3/32, -9/32, -9/32, 6/32, 12/32},
                {-9/32, 3/32, 9/32, 12/32, 6/32, 12/32},
                {9/32, 3/32, -9/32, 12/32, 6/32, 9/32},
                {-12/32, -16/32, -12/32, 12/32, -13/32, 12/32},
            },
        },

        --[[on_construct = function(pos)

            local meta = minetest.get_meta(pos)
            local inv = meta:get_inventory()

            inv:set_size("main", 5)



            local amount = 5
            for i = 1, amount do
                Feeder_Spawn_Animal(pos, animal_type)
                add_feed(pos,feeder_items)
            end

            minetest.get_node_timer(pos):start(
                SPAWN_INTERVAL
            )
        end,]]

        on_construct = function(pos)
            --init_feeder(pos, animal_type, feeder_items)
        end,

        after_place_node = function(pos, placer, itemstack, pointed_thing)
            --init_feeder(pos, animal_type, feeder_items)
        end,

        on_timer = function(pos)
                --[[local meta = minetest.get_meta(pos)
                if meta:get_int("starter_animals_spawned") ~= 1 then
                    meta:set_int("starter_animals_spawned", 1)
                    init_feeder(pos, animal_type, feeder_items)
                end]]

                if math.random(7) == 1 then
                    add_feed(pos,feeder_items)
                else
                Feeder_Spawn_Animal(pos, animal_type)
                end
            return true
        end,

        on_rightclick = function(pos, node, clicker)
            if not clicker or not clicker:is_player() then
            return
            end

            --local Name = firstToUpper(name3) 
            --local meta = player:get_meta()
        -- local pname = clicker:get_player_name()
            --  minetest.show_formspec(pname, MODNAME .. ":fridge_gui", get_formspec(pos))
            minetest.show_formspec(clicker:get_player_name(), 'rnma_'..feeder_type..'_feeder:main',
                'formspec_version[6]' ..
                'size[14,8.5]' ..
                'box[0.2,0.2;13.5,2.5;'.. feeder_color..']' ..
                'listimages[rnma_square_slot_border2.png;rnma_square_slot_border2.png^[brighten]' ..
                'list[nodemeta:' .. pos.x .. "," .. pos.y .. "," .. pos.z .. ";main;3.6,1.1;5,1;0]" ..
                'label[0.9,0.5;'.. animal_name:gsub("^%l", string.upper) ..' '..feeder_type:gsub("^%l", string.upper)..' Feeder]'.. 
                'listimages[rnma_slot_empty.png;rnma_slot_empty.png^[brighten]' ..
                'list[current_player;main;0.2,3.2;11,4;0]' )
            end,

})
end

--[[minetest.register_lbm({
    name = "rnma_entities:init_feeders",
    nodenames = {
        "group:rnma_feeder","rnma_entities:feeder_hay_llama"
    },
    run_at_every_load = true,
    --run_at_every_load = false,
    action = function(pos, node)
    minetest.log("action", "[RNMA] LBM fired: " .. node.name)

    local meta = minetest.get_meta(pos)
    meta:set_string("lbm_test", "yes")

    local def = minetest.registered_nodes[node.name]

    if def and def.animal_type and def.feeder_items then
        init_feeder(pos, def.animal_type, def.feeder_items)
    end
end,
})]]


----Restore Feeders
---!!!!!!!!!!!!!!!!!!!!!!!
---DISABLE BEFORE EDITING MAP!!!!!!!!
-----------------------------------------[[

if core.settings:get_bool("rnma.edit_map") ~= true then

minetest.register_lbm({
    name = "rnma_entities:init_feeders",
    nodenames = {"group:rnma_feeder"},
    run_at_every_load = true,
    action = function(pos, node)
        local def = minetest.registered_nodes[node.name]
        local meta = minetest.get_meta(pos)
        if meta:get_int("starter_animals_spawned") ~= 1 then
            meta:set_int("starter_animals_spawned", 1)
            init_feeder(pos, def.animal_type, def.feeder_items)
        end
    end
})
end