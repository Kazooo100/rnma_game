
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

local SPAWN_INTERVAL = 300

core.register_node("rnma_entities:feeder_hay_decor", {
    description = "Hay Feeder",
            drawtype = "nodebox",
    tiles = {
    "rnma_feeder_top.png",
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


local hay_feeder_animals = {"rnma_entities:chicken","rnma_entities:redneck"}
local hay_feeder_animals = {
    {animal_type = "dove",     animal_name = "Dove", },
    {animal_type = "crow",     animal_name = "Crow", }
}


--for color,colordef in pairs(mcl_dyes.colors) do
----
---switch to global call from animal reg
---
for name, animal_type in pairs(hay_feeder_animals) do
core.register_node("rnma_entities:feeder_hay_" .. animal_name, {

    animal_type = animal_type,
    description = "Hay Feeder",
    drawtype = "nodebox",
    tiles = {
    "rnma_feeder_top.png",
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

    on_construct = function(pos, animal_type)

        local meta = minetest.get_meta(pos)
        local inv = meta:get_inventory()

        inv:set_size("main", 3)

        local amount = 5
        for i = 1, amount do
            Feeder_Spawn_Animal(pos, animal_type)
        end

        minetest.get_node_timer(pos):start(
            SPAWN_INTERVAL
        )
    end,

    on_timer = function(pos, animal_type)
            Feeder_Spawn_Animal(pos, animal_type)
        return true
    end,
})

end