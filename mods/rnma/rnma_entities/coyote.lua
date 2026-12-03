-- simple coyote to use with animal mobs !!!
-- This is a " kitten " version of the animal mobs, with some minor modifications.
-- sounds :
-- https://freesound.org/people/ScouseMouseJB/sounds/276267/
-- https://freesound.org/people/TobiasKosmos/sounds/163280/

local MP = core.get_modpath(core.get_current_modname())
local S, NS = dofile(MP.."/intllib.lua")

mobs:register_mob("rnma_entities:coyote", {
	--nametag = "coyote",
	type = "animal",
	passive = true,
	attack_type = "dogfight",
	attacks_monsters = false, ---
	attack_npcs = false, ---
	owner_loyal = true,----
	group_attack = true,
	reach = 2,
        damage = 3,
	pathfinding = true,
	hp_min = 45,
	hp_max = 45,
	armor = 80,
    collisionbox = {-0.4, -0.01, -0.4, 0.4, 0.7, 0.4},
	visual = "mesh",
	--visual_size = {x = 0.5, y = 0.5},
	mesh = "mobs_coyote.glb",
	--rotate = 180,
	textures = {
		{"rnma_coyote.png"},
        {"rnma_coyote2.png"},
	},
	makes_footstep_sound = false,
	sounds = {
		random = "bark",
		death = "yelp",
	},
	walk_velocity = 3,
	walk_chance = 15,
	run_velocity = 5,
	stand_chance = 50,
	runaway = true,
	jump = true,
	jump_height = 2,
	stepheight = 1.1, -- a partir de 2, ele pode fugir
	fall_damage = 1,
	drops = {
		--{name = "", chance = 1, min = 0, max = 1},
	},
	water_damage = 0,
	lava_damage = 5,
	fear_height = 3,
	animation = {
		speed_normal = 20,
		speed_run = 30,
		stand1_start = 0,
		stand1_end = 40,
		walk_start = 41,
		walk_end = 60,
		run_start = 41,
		run_end = 60,
		punch_start = 61,
		punch_end = 80,
		howl_start = 81,
		howl_end = 100,
		sleep_start = 101,
		sleep_end = 120,
        stand2_start = 101,
		stand2_end = 120,
      --  stand3_start = 81,
	--	stand3_end = 100,
		fly_start = 101,
		fly_end = 120,
	},
	follow = {
		"mobs_animal:rat", "group:food_fish_raw", "mobs:glass_milk",
		"mobs_fish:tropical", "mobs_fish:clownfish", "xocean:fish_edible",
		"group:food_fish_raw", "mobs:meat_raw", "mobs:chicken_raw", "bonemeal:bone",

		--"mobs_animalia:cat_toy",
		"mcl_fishing:fish_raw","mcl_fishing:salmon_raw","mcl_fishing:clownfish_raw", "mcl_fishing:pufferfish_raw", 
		"group:food_meat_raw", "vegan_food:milk_bucket",
	},
	view_range = 45,
	owner = "", --
	--order = "follow",--
	runaway = true ,

	on_rightclick = function(self, clicker)


        if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then return end


		--if mobs:feed_tame(self, clicker, 8, true, true) then return end
		if mobs:protect(self, clicker) then return end
		--if mobs:capture_mob(self, clicker, 50, 50, 90, false, nil) then return end

		-- by right-clicking owner can switch between staying and walking
		if self.owner and self.owner == clicker:get_player_name() then

			if self.order ~= "stand" then
				self.order = "stand"
				self.state = "stand"
				self.object:set_velocity({x = 0, y = 0, z = 0})
				mobs:set_animation(self, "fly")

			else
				self.order = "follow"
				mobs:set_animation(self, "walk")

			end
		end
	end,

	on_death = function(self, killer)
		--score.good_increase(killer, 5)
		score.change(killer, "animals_killed",1)
		score.change(killer, "bscore",50)
	end,




})



--[[if not mobs.custom_spawn_animal then
mobs:spawn({
	name = "rnma_entities:coyote",
	nodes = {"group:dirt"},
	min_light = 14,
	interval = 60,
	chance = 10000, -- 22000
	min_height = 5,
	max_height = 50,
	day_toggle = true,
})
end]]


--mobs:register_egg("rnma_entities_dog", "Dog", "dog_egg.png", 1)

-- spawn egg

mobs:register_egg("rnma_entities:coyote", S("Rescued Coyote"), "mobs_mc_spawn_icon_wolf.png", 0)
--mobs:register_egg("rnma_entities:chicken", S("Rescued Chicken"), "mobs_mc_spawn_icon_chicken.png", 0)
rescue_egg("rnma_entities:coyote_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:coyote","meat")
