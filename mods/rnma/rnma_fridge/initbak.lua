
local MODNAME = minetest.get_current_modname()

minetest.register_entity(MODNAME .. ":fridge", {
    initial_properties = {
        visual_scale = 10,
        drawtype = "mesh",
        tiles = {"rnma_fridge.png"},
        mesh = "rnma_fridge2.glb",
        use_texture_alpha = true,
        glow = 6,
        visual_size = {x = 1, y = 1, z = 1},
        physical = false,
        pointable = false,
        static_save = true,
        backface_culling = false,
    },

})

core.register_node("rnma_fridge:fridge", {
    description = "Fridge",
    walkable = true,
    pointable = true,
    diggable = false,
    wield_image = {"rnma_fridge.png"},
    inventory_mesh = "rnma_fridge2.glb",
    selection_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.45, 0.5, 1.5, 0.5},
       -- fixed = {-16/32, -16/32, -16/32, 16/32, 16/32, 16/32},
       -- fixed = {-1.0, -0.5, -0.45, 1.0, 1.5, 0.45},
    },
    collision_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.45, 0.5, 1.5, 0.5},
       -- fixed = {-1.0, -0.5, -0.45, 1.0, 1.5, 0.45},
        --fixed = {-1.0, -0.5, -0.45, 1.0, 1.5, 0.45},
    },

    on_construct = function(pos)
        local meta = minetest.get_meta(pos)
        local inv = meta:get_inventory()
		inv:set_size("main", 10*5)
        
    end

    on_timer = function(pos)
        --core.set_node(pos, { name = "autodoors:door" })
        local inv = core.get_inventory({ type="node", pos=pos })
        inv:add_item("main", food)
        return true
    end

    on_rightclick = function(pos,clicker)

        minetest.show_formspec(player:get_player_name(), MODNAME .. ":fridge_gui",
            'formspec_version[6]' ..
            'size[14,14]' ..
            'list[current_player;main;0.3,9;11,4;0]' ..
            'list[current_player;main;0.8,1;10,5;0]' ..
            'label[0.9,0.5;Fridge]' ..
            'label[5,8;Time till more food: num]' 
    )
    end
})

local foods ={
		{name = "group:crop_food", chance = 50, min = 4, max = 18,},
		{name = "mcl_farming:pumpkin_pie", chance = 10, min = 1, max = 1,},
    	{name = "mcl_ocean:dried_kelp", chance = 10, min = 5, max = 32,},
        {name = "mcl_ocean:dried_kelp", chance = 10, min = 3, max = 8,},
    }
