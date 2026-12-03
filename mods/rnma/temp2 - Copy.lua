local MODNAME = minetest.get_current_modname()
local RESPAWN_INTERVAL = 300
rescued_animal_types = {
    {id = "chicken", points = 10,  vouchers = 3},
    {id = "cow", points = 10,  vouchers = 3},
    {id = "polar_bear", points = 15,  vouchers = 8},
}
local trade_sessions = {}
local rescued_lookup = {}
for _, def in ipairs(rescued_animal_types) do
    --rescued_lookup[MODNAME .. ":" .. def.id .. "_set"] = def
    rescued_lookup["rnma_entities:" .. def.id .. "_set"] = def
end

local function update_vouchers(invname)
    local inv = minetest.get_inventory({
        type = "detached",
        name = invname
    })
    if not inv then
        return
    end
    local total = 0
    for _, stack in ipairs(inv:get_list("main")) do
        local def = rescued_lookup[stack:get_name()]
        if def then
            total = total + (def.vouchers * stack:get_count())
        end
    end
    inv:set_list("vouchers", {})
    if total > 0 then
        inv:set_stack(
            "vouchers",
            1,
            ItemStack("rnma_entities:voucher " .. total)
        )
    end
end
local function get_npc_rescue_formspec(pname)
    return
'formspec_version[6]' ..
'size[14,14]' ..
'box[0.2,0.2;6.7,4.4;rgba(207\, 209\, 210\, 1)]' ..
'box[0.2,4.8;6.7,3.8;rgba(207\, 209\, 210\, 1)]' ..
'label[0.4,0.5;nRescue Shop]' ..
---make so can only accept items in "group:rescued_animals"/animal_types table rnma_entites:animal_type_set' ..
--'list[detached:rnma_entities_rescue_<player>;main;0.3,5;3,3;0]' ..
--displays and gives vouchers on click based on amount in rescued animals table' ..
--'list[detached:rnma_entities_rescue_<player>;vouchers;4.9,6.2;1,1;0]' ..

    'list[detached:' .. MODNAME .. '_rescue_' .. pname .. ';main;0.3,5;3,3;0]' ..
    'list[detached:' .. MODNAME .. '_rescue_' .. pname .. ';vouchers;4.9,6.2;1,1;0]' ..

'box[7.1,0.2;6.7,8.4;rgba(207\, 209\, 210\, 1)]' ..
--on click remove one voucher from player inventory and add one rnma_entities:animal_carrier item' ..
'image_button[7.6,0.6;1.5,1.5;buy_carrier.png;buy_carrier;buy_carrier;false;true;buy_carrier.png^[brighten]' ..
'image_button[9.7,0.6;1.5,1.5;buy_carrier.png;buy_carrier;buy_sword;false;true;buy_sword.png^[brighten]' ..
'image_button[11.7,0.6;1.5,1.5;buy_carrier.png;buy_carrier;buy_carrier3;false;true;buy_carrier.png^[brighten]' ..
'label[0,1.2;Hi. I run a local sanctuary and can take any rescues you dont have room for to it! I will need the carriers though but will give you vouchers so you can get more!]' ..
'listimages[rnma_slot_empty.png;rnma_slot_empty.png^[brighten]' ..
'list[current_player;main;0.3,9;11,4;0]' 
end
----node
minetest.register_node(MODNAME .. ":npc_rescue", {
    description = "Npc Rescue Shop",
    drawtype = "airlike",
    inventory_image = "rnma_npc_rescue_inv.png",
    wield_image = "rnma_npc_rescue_inv.png",
    paramtype = "light",
    paramtype2 = "facedir",
    sunlight_propagates = true,
    walkable = true,
    pointable = true,
    selection_box = {
        type = "fixed",
        fixed = {-0.1, -0.5, -0.1, 0.1, 1.2, 0.1}
    },
    collision_box = {
        type = "fixed",
        fixed = {-0.1, -0.5, -0.1, 0.1, 1.2, 0.1}
    },
    on_construct = function(pos)
        spawn_npc_rescue_entity(pos)
        minetest.get_node_timer(pos):start(RESPAWN_INTERVAL)
    end,
    on_destruct = function(pos)
        local ent = find_npc_rescue_entity(pos)
        if ent then
            ent.object:remove()
        end
    end,
    on_timer = function(pos)
        local ent = find_npc_rescue_entity(pos)
        if ent then return true end
        spawn_npc_rescue_entity(pos)
        return true
    end,
})
--respawn
minetest.register_lbm({
    label = "Restore npc_rescue Entities",
    name = MODNAME .. ":npc_rescue",
    nodenames = {MODNAME .. ":npc_rescue"},
    run_at_every_load = true,
    action = function(pos)
        spawn_npc_rescue_entity(pos)
    end,
})
local function spawn_npc_rescue_entity(pos)
    	mobs:add_mob(pos, {
		name = "rnma_npcs:rescue_npc",
		nametag = "Rescuer",
		ignore_count = true -- ignores mob count per map area
	})
end
local function find_npc_rescue_entity(pos)
    local node = minetest.get_node(pos)
    local center = get_entity_pos(pos, node.param2)
    for _, obj in ipairs(minetest.get_objects_inside_radius(center, 1.5)) do
        local ent = obj:get_luaentity()
        if ent and ent.name == MODNAME .. ":rescue_npc" then
            return ent
        end
    end
end
--entity 
mobs:register_mob("rnma_npcs:rescue_npc", {
	description = S("Trader"),
	type = "npc",
	passive = true,
	--[[damage = 3,
	attack_type = "dogfight",
	attack_monsters = true,
	attack_animals = false,
	attack_npcs = false,
	attack_players = false,
	pathfinding = false,]]
	hp_min = 10,
	hp_max = 20,
	armor = 0,
	collisionbox = {-0.35,-1.0,-0.35, 0.35,0.8,0.35},
	visual = "mesh",
	mesh = "mobs_character.b3d",
	textures = {
		{"mobs_trader.png"}, -- by Frerin
		{"mobs_trader2.png"},
		{"mobs_trader3.png"},
		{"mobs_trader4.png"} -- female by Astrobe
	},
	makes_footstep_sound = true,
	sounds = {},
	walk_velocity = 0,
	run_velocity = 0,
	jump_height = 0,
	drops = {},
	water_damage = 0,
	lava_damage = 4,
	fire_damage = 4,
	light_damage = 0,
	follow = {
        "group:crop_food",
        "mcl_farming:pumpkin_pie",
        "mcl_farming:bread",
        "mcl_farming:cookie",
        "mcl_farming:beetroot_soup",
        "mcl_ocean:dried_kelp",
        "mcl_mushrooms:mushroom_stew",
        "vegan_food:tofu",
        "vegan_food:cooked_seitan",
        "vegan_food:milk_bucket",
        "vegan_food:seitan_stew",},
	view_range = 7,
	fear_height = 3,
	animation = {
		speed_normal = 30, speed_run = 30,
		stand_start = 0, stand_end = 79,
		walk_start = 168, walk_end = 187,
		run_start = 168, run_end = 187,
		punch_start = 189, punch_end = 198}, -- was 200 and 219},
	-- stop attacking on right-click and open shop
    on_rightclick = function(self, clicker)

        if not clicker or not clicker:is_player() then
            return
        end

        if rescue_rightclick(self, clicker, "rnma_npcs:rescue_npc") then
            return
        end

        if mobs:protect(self, clicker) then
            return
        end

        self.attack = nil
        self:set_velocity(0)
        self:set_animation("stand")

        local pname = clicker:get_player_name()
        local invname = MODNAME .. "_rescue_" .. pname

        trade_sessions[pname] = invname

        if not minetest.get_inventory({
            type = "detached",
            name = invname
        }) then

            minetest.create_detached_inventory(invname, {

                allow_put = function(_, listname, _, stack)

                    if listname ~= "main" then
                        return 0
                    end

                    if rescued_lookup[stack:get_name()] then
                        return stack:get_count()
                    end

                    return 0
                end,

                allow_take = function(_, _, _, stack)
                    return stack:get_count()
                end,

                on_put = function()
                    update_vouchers(invname)
                end,

                on_move = function()
                    update_vouchers(invname)
                end,

                on_take = function(inv, listname)

                    if listname == "vouchers" then
                        inv:set_list("main", {})
                        inv:set_list("vouchers", {})
                        return
                    end

                    update_vouchers(invname)
                end,
            })

            local inv = minetest.get_inventory({
                type = "detached",
                name = invname
            })

            inv:set_size("main", 9)
            inv:set_size("vouchers", 1)
        end

        minetest.show_formspec(
            pname,
            MODNAME .. ":npc_rescue_gui",
            get_npc_rescue_formspec(pname)
        )
    end,
	-- show that npc is a trader once spawned
	on_spawn = function(self)
        self:set_velocity(0)
		self:set_animation("stand")
		self.nametag = S("Trader")
		self.object:set_properties({
			nametag = self.nametag,
			nametag_color = "#FFFFFF"
		})
		return true -- return true so on_spawn is run once only
	end,
})

--[[minetest.register_on_player_receive_fields(function(player, formname, fields)

    if formname ~= MODNAME .. ":npc_rescue_gui" then
        return
    end

    if not fields.quit then
        return
    end

    local pname = player:get_player_name()
    local invname = trade_sessions[pname]

    if not invname then
        return
    end

    local inv = minetest.get_inventory({
        type = "detached",
        name = invname
    })

    if not inv then
        return
    end

    local pinv = player:get_inventory()

    for _, stack in ipairs(inv:get_list("main")) do
        pinv:add_item("main", stack)
    end

    inv:set_list("main", {})
    inv:set_list("vouchers", {})
end)]]

minetest.register_on_player_receive_fields(function(player, formname, fields)

    if formname ~= MODNAME .. ":npc_rescue_gui" then
        return
    end

    local pname = player:get_player_name()

    if fields.buy_carrier then

        local pinv = player:get_inventory()

        if pinv:contains_item("main", "rnma_entities:voucher") then

            pinv:remove_item("main", "rnma_entities:voucher 1")

            local leftover = pinv:add_item(
                "main",
                "rnma_entities:animal_carrier"
            )

            if not leftover:is_empty() then
                minetest.add_item(
                    player:get_pos(),
                    leftover
                )
            end
        end

        return
    end

    if fields.quit then

        local invname = trade_sessions[pname]

        if not invname then
            return
        end

        local inv = minetest.get_inventory({
            type = "detached",
            name = invname
        })

        if not inv then
            return
        end

        local pinv = player:get_inventory()

        for _, stack in ipairs(inv:get_list("main")) do
            pinv:add_item("main", stack)
        end

        inv:set_list("main", {})
        inv:set_list("vouchers", {})
    end
end)