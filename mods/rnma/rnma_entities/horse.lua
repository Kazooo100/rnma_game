
local MP = core.get_modpath(core.get_current_modname())
local S, NS = dofile(MP.."/intllib.lua")

-- helper function for horse texture overlay

local function update_horse_texture(self)

	local texture_mods = ""

	if self.saddle then
		texture_mods = texture_mods .. "^animalia_horse_saddle.png"
	end

	self.texture_mods = texture_mods

	self.object:set_texture_mod(texture_mods)
end

-- drop item

local function drop_item(pos, item)

	local obj = core.add_item(pos, item)

	if obj then
		obj:set_velocity({x = math.random() - 0.5, y = 5, z = math.random() - 0.5})
	end
end

local horse_textures = {
		"animalia_horse_1.png",
		"animalia_horse_2.png",
		"animalia_horse_3.png",
		"animalia_horse_4.png",
		"animalia_horse_5.png",
		--"animalia_horse_6.png",
		"animalia_horse_7.png",
	}

local horse_markings = {
	"animalia_horse_pattern_1.png",
	--"animalia_horse_pattern_2.png",
	"animalia_horse_pattern_3.png",
	"animalia_horse_pattern_4.png",
	}

local horse_skins = {}

for _, base_text in ipairs(horse_textures) do
    for _, marking_text in ipairs(horse_markings) do
		table.insert(horse_skins, {base_text.."^".. marking_text})
	end
end

-- Horse

mobs:register_mob("rnma_entities:horse", {

	type = "animal",
	passive = true,
	pushable = true,
	visual = "mesh",
	mesh = "animalia_horse.gltf",
	visual_size = {x = 10, y = 10},
	textures = horse_skins,
	
	--[[{
		{"animalia_horse_1.png"},
		{"animalia_horse_2.png"},
		{"animalia_horse_3.png"},
		{"animalia_horse_4.png"},
		{"animalia_horse_5.png"},
	},]]

	makes_footstep_sound = true,

	hp_min = 40,
	hp_max = 40,
	armor = 100,
	damage = 8,

	walk_velocity = 4,
	run_velocity = 10,
	view_range = 16,
	stepheight = 1.2,
	fear_height = 4,
	fall_damage = true,
	water_damage = 0.5,

	collisionbox = {-0.325, 0, -0.325,  0.325, 1.95, 0.325},

	sounds = {
		random = "animalia_horse_idle",
		damage = "animalia_horse_hurt",
		death = "animalia_horse_death",
	},

	animation = {
		speed_normal = 20,
		speed_run = 40,

		stand_start = 1,
		stand_end = 59,
		stand_speed = 10,

		walk_start = 70,
		walk_end = 89,
		walk_speed = 20,

		run_start = 101,
		run_end = 119,

		punch_start = 170,
		punch_end = 205,
		punch_speed = 30,

		rear_start = 130,
		rear_end = 160,
		rear_speed = 20,

		eat_start = 210,
		eat_end = 240,
		eat_speed = 30,
	},

	follow = 	{"mcl_farming:wheat_item",
        "mcl_farming:hay_block",
        "mcl_farming:melon_item",
        "mcl_farming:melon_block",
		"mcl_farming:carrot_item",
		"mcl_farming:sugar",
                "mcl_farming:sweet_berry",
                "mcl_farming:pumpkin_block",
                "mcl_core:apple",
                "mcl_ocean:dried_kelp",},

	replace_rate = 10,
	replace_what = {
		{"group:grass", "air", 0},
		{"group:dry_grass", "air", 0},
	},

	--[[drops = {
		{name = "mobs:leather", min = 1, max = 4, chance = 2},
	},]]

	runaway = true,

	do_custom = function(self, dtime)

		-- set required riding values if not already present
		if not self.max_speed_forward then

			self.max_speed_forward = 6
			self.max_speed_reverse = 2
			self.accel = 6
			self.driver_attach_at = {x = 0, y = 1.75, z = 0}
			self.driver_eye_offset = {x = 0, y = 18, z = 0}
			self.driver_scale = {x = 0.09, y = 0.09} -- shrink driver to fit model
--			self.alt_turn = true -- uses left and right keys to turn horse instead
		end

		-- if driver present allow control of horse
		if self.driver then

			mobs.drive(self, "walk", "stand", false, dtime)

			return false -- skip rest of mob functions
		end
	end,

	on_die = function(self, pos)

		-- detach player from horse properly
		if self.driver then
			mobs.detach(self.driver, {x = 1, y = 0, z = 1})
		end

		-- drop saddle if found
		if self.saddle then
			drop_item(pos, "mobs:saddle")
		end
	end,

	on_death = function(self, killer)
		--score.good_increase(killer, 5)
		score.change(killer, "animals_killed",1)
		score.change(killer, "bscore",50)
	end,

	on_rightclick = function(self, clicker)

		-- make sure player is clicking
		if not clicker or not clicker:is_player() then return end

		if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then return end

		if mobs:protect(self, clicker) then return end

		local player_name = clicker:get_player_name()

		-- make sure tamed horse is being clicked by owner only
		if self.tamed and self.owner == player_name then

			local inv = clicker:get_inventory()
			local tool = clicker:get_wielded_item()
			local item = tool:get_name()

			-- detatch player already riding horse
			if self.driver and clicker == self.driver then

				mobs.detach(clicker, {x = 1, y = 0, z = 1})

				self:set_animation("stand")

				return
			end

			-- attach saddle to horse
			if not self.driver and not self.child and not self.saddle
			and tool:get_name() == "mobs:saddle" then

				self.saddle = true
				self.order = "stand"
				self.object:set_properties({stepheight = 1.2})

				-- take saddle from inventory
				inv:remove_item("main", "mobs:saddle")

				update_horse_texture(self)

				return
			end
		end

		-- ride horse if saddled
		if self.saddle and self.owner == player_name then
			mobs.attach(self, clicker)
		end
	end,
})

mobs:register_egg("rnma_entities:horse", S("Rescued Horse"), "mobs_mc_spawn_icon_horse.png", 0)
rescue_egg("rnma_entities:horse_set", "rnma_entities:animal_carrier")
register_feeder("rnma_entities:horse","hay")
