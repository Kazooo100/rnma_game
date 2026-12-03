
------------
---Carriers
------------

core.register_craftitem("rnma_entities:animal_carrier", {
    description = "Animal Carrier",
    inventory_image = "rnma_animal_carrier.png"
})


-------------
---Spawners
-------------

local SPAWN_INTERVAL = 450 --in seconds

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


--local hay_feeder_animals = {"rnma_entities:chicken","rnma_entities:redneck"}
--[[local hay_feeder_animals = {
    {animal_type = "dove",     animal_name = "Dove", },
    {animal_type = "crow",     animal_name = "Crow", }
}]]


--for color,colordef in pairs(mcl_dyes.colors) do
----
---switch to global call from animal reg
---
--for animal_name, animal_type in pairs(hay_feeder_animals(animal_type,animal_name)) do

--[[local function add_feed(pos, feeder_items)
        local count = math.random(1, 5)
        item_name = feeder_items
        item_name = "mcl_farming:wheat"
        ItemStack(itemname .. " " .. count)
        item = stack:add_item(item)
end]]



local function add_feed(pos, feeder_items)
    local inv = minetest.get_meta(pos):get_inventory()
    --local item_name = feeder_items[math.random(#feeder_items)]
    inv:add_item(
        "main",
        ItemStack(feeder_items[math.random(#feeder_items)] .. " " .. math.random(1,5))
    )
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




    animal_type = animal_type,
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

    on_construct = function(pos)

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
    end,

    on_timer = function(pos)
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