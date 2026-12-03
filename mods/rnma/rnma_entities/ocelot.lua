
-- translation and hairball setting

local MP = core.get_modpath(core.get_current_modname())
local S, NS = dofile(MP.."/intllib.lua")
--local hairball = core.settings:get_bool("mobs_animal.hairball") ~= false


-- Kitten by Jordach / BFD

mobs:register_mob("rnma_entities:ocelot", {

	-- basic settings
	description = S("Ocelot"),
	stepheight = 1.1,
	type = "animal",
	passive = false,
	hp_min = 5,
	hp_max = 10,
	armor = 100,
	reach = 1,

	-- attacks
	specific_attack = {"rnma_entities:chicken",},
	damage = 1,
	attack_type = "dogfight",
	attack_animals = true, -- so it can attack rat
	attack_players = false,

	-- model and textures
	collisionbox = {-0.3, -0.3, -0.3, 0.3, 0.1, 0.3},
	visual = "mesh",
	visual_size = {x = 0.5, y = 0.5},
	mesh = "mobs_kitten.b3d",
	textures = {
		{"rnma_ocelot.png"},
		--[[{"mobs_kitten_splotchy.png"},
		{"mobs_kitten_ginger.png"},
		{"mobs_kitten_sandy.png"},
		{"mobs_kitten_black.png"},

		{"mobs_kitten_tabby_dark.png"},
		{"mobs_kitten_tabby_light.png"},
		{"mobs_kitten_white.png"},
		{"mobs_kitten_grey.png"},
		{"mobs_kitten_siamese.png"},]]

	},

	-- sounds
	makes_footstep_sound = true,
	sounds = {
		random = {"rnma_cat","rnma_cat","rnma_cat_hiss"},
		damage = "rnma_cat_hiss",
	},

	-- movement
	walk_velocity = 4,
	walk_chance = 95,
	stand_chance = 5,
	run_velocity = 9,
	runaway = true,
	runaway_from = {
		"players","player","rnma_entities:redneck"
	},

	-- item drops

	-- damage
	water_damage = 0.01,
	lava_damage = 5,
	fear_height = 3,
	_no_fall_damage = true,
	floats = 1,

	-- animations
	animation = {
		speed_normal = 42,
		stand_start = 97, stand_end = 192,
		walk_start = 0, walk_end = 96,
		run_start = 0, run_end = 96, run_speed = 500,
		stoodup_start = 0, stoodup_end = 0,
	},

	-- items to follow/eat from player
	follow = {
		"mobs_animal:rat", "group:food_fish_raw", "mobs:glass_milk",
		"mobs_fish:tropical", "mobs_fish:clownfish", "xocean:fish_edible",
		"group:food_fish_raw",

		--"mobs_animalia:cat_toy",
		"mcl_fishing:fish_raw","mcl_fishing:salmon_raw","mcl_fishing:clownfish_raw", "mcl_fishing:pufferfish_raw", 
		"group:food_meat_raw", "vegan_food:milk_bucket",
	},
	view_range = 12,

	-- player interaction
	on_rightclick = function(self, clicker)

		-- what are we holding?
		local tool = clicker:get_wielded_item()
		local item = tool and tool:get_name()

		if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then

			-- return empty glass if kitten drinks a glass of milk
			if item == "vegan_food:milk_bucket" 
			--and core.get_modpath("vessels")
			and not mobs.is_creative(clicker:get_player_name()) then

				local pos = self.object:get_pos()

				--core.add_item(pos, "vessels:drinking_glass")
			end

			return
		end

		if mobs:protect(self, clicker) then return end
		--if mobs:capture_mob(self, clicker, 50, 50, 90, false, nil) then return end

		--cattoy
		--"mobs_animalia:cat_toy",


		-- by right-clicking owner can switch between staying and walking
		if self.owner and self.owner == clicker:get_player_name() then

			if self.order ~= "stand" then
				self.order = "stand"
				self.state = "stand"
				self.object:set_velocity({x = 0, y = 0, z = 0})
				self:set_animation("stand")
			else
				self.order = ""
				self:set_animation("stoodup")
			end
		end
	end,

	-- check surrounding nodes on spawn for a specific kitten texture
	--[[on_spawn = function(self)

		local pos = self.object:get_pos() ; pos.y = pos.y - 1
		local tmp

		for n = 1, #kitten_types do

			tmp = kitten_types[n]

			if core.find_node_near(pos, 1, tmp.nodes) then

				self.base_texture = tmp.skins
				self.object:set_properties({textures = tmp.skins})

				return true
			end
		end

		return true -- run only once, false/nil runs every activation
	end,]]

	-- cough up a hairball on occasion
	do_custom = function(self, dtime)

		if not hairball then return end

		self.temp.hairball_timer = (self.temp.hairball_timer or 0) + dtime
		if self.temp.hairball_timer < 10 then return end
		self.temp.hairball_timer = 0

		if self.child or math.random(250) > 1 then return end

		local pos = self.object:get_pos()

		core.add_item(pos, "rnma_entities:hairball")

		core.sound_play("default_dig_snappy", {pos = pos, max_hear_distance = 8}, true)
	end
})

--[[where to spawn

if not mobs.custom_spawn_animal then

	local spawn_on = {"default:dirt_with_grass", "group:grass","group:dirt"}

	if core.get_modpath("ethereal") then
		spawn_on = {"ethereal:grove_dirt", "ethereal:tawny_dirt"}
	end

	mobs:spawn({
		name = "rnma_entities:ocelot",
		nodes = spawn_on,
		neighbors = {"group:flora"},
		min_light = 14,
		interval = 60,
		chance = 10000,
		min_height = 5,
		max_height = 50,
		day_toggle = true
	})
end]]

--spawn egg

mobs:register_egg("rnma_entities:ocelot", S("Rescued Ocelot"), "mobs_mc_spawn_icon_cat.png", 0)
--mobs:register_egg("rnma_entities:chicken", S("Rescued Chicken"), "mobs_mc_spawn_icon_chicken.png", 0)
rescue_egg("rnma_entities:ocelot_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:ocelot","meat")


--[[ items found inside hairball

local hairball_items = {

	--[["default:stick", "default:coal_lump", "default:dry_shrub", "flowers:rose",
	"mobs_animal:rat", "default:grass_1", "farming:seed_wheat", "dye:green", "",
	"farming:seed_cotton", "default:flint", "default:sapling", "dye:white", "",
	"default:clay_lump", "default:paper", "default:dry_grass_1", "dye:red", "",
	"farming:string", "mobs:chicken_feather", "default:acacia_bush_sapling", "",
	"default:bush_sapling", "default:copper_lump", "default:iron_lump", "",
	"dye:black", "dye:brown", "default:obsidian_shard", "default:tin_lump",
	"ethereal:fish_tetra", ]
	
	"","mcl_farming:wheat_seeds","mcl_farming:melon_seeds","mcl_farming:pumpkin_seeds","mcl_farming:beetroot_seeds",
	"","mcl_farming:potato_item","mcl_farming:carrot_item", "mcl_farming:beetroot_item",
	"mobs:raw_meat", "mcl_mobitems:feather", "",
}

-- hairball item

core.register_craftitem("rnma_entities:hairball", {
	description = S("Hairball"),
	inventory_image = "rnma_hairball.png",

	on_use = function(itemstack, user, pointed_thing)

		local pos = user:get_pos()
		local dir = user:get_look_dir()
		local newpos = {x = pos.x + dir.x, y = pos.y + dir.y + 1.5, z = pos.z + dir.z}
		local item = hairball_items[math.random(1, #hairball_items)]

		if item ~= "" and core.registered_items[item] then
			core.add_item(newpos, {name = item})
		end

		core.sound_play("default_place_node_hard", {
				pos = newpos, max_hear_distance = 5}, true)

		itemstack:take_item()

		return itemstack
	end
})]]
