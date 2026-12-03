--License for code WTFPL and otherwise stated in readmes

-- intllib
local MP = core.get_modpath(core.get_current_modname())
local S, NS = dofile(MP.."/intllib.lua")

--dofile(core.get_modpath("mobs").."/api.lua")

--###################
--################### POLARBEAR
--###################


mobs:register_mob("rnma_entities:polarbear", {
	type = "animal",
	runaway = false,
	passive = false,


	stepheight = 1.2,
	hp_min = 30,
	hp_max = 30,
	collisionbox = {-0.7, -0.01, -0.7, 0.7, 1.39, 0.7},
	visual = "mesh",
	mesh = "mobs_mc_polarbear.b3d",
	textures = {
		{"mobs_mc_polarbear.png"},
	},
	visual_size = {x=3.0, y=3.0},
	makes_footstep_sound = true,
	damage = 6,
	reach = 2,
	walk_velocity = 1.2,
	run_velocity = 2.4,
	group_attack = true,
	attack_type = "dogfight",
    owner_loyal = true,
    attack_monsters = true,
    attack_animals = true,
    attack_npcs = true,
    attack_players = true,
	--[[drops = {
		-- 3/4 chance to drop raw cod (poor approximation)
		{
			name = "mcl_fishing:fish_raw",
			chance = 2,
			min = 0,
			max = 2,
			looting = "common",
		},
		-- 1/4 to drop raw salmon
		{
			name = "mcl_fishing:salmon_raw",
			chance = 4,
			min = 0,
			max = 2,
			looting = "common",
		},

	},]]
	water_damage = 0,
	floats = 1,
	lava_damage = 5,
	light_damage = 0,
	fear_height = 4,
	--[[sounds = {
		random = "Cowhurt1", -- TODO: Replace
		distance = 16,
	},]]
    sounds = {
		random = "mobs_mc_bear_random",
		attack = "mobs_mc_bear_attack",
		damage = "mobs_mc_bear_hurt",
		death = "mobs_mc_bear_death",
		war_cry = "mobs_mc_bear_growl",
		distance = 16,
	},
	animation = {
		speed_normal = 25,		speed_run = 50,
		stand_start = 0,		stand_end = 0,
		walk_start = 0,		walk_end = 40,
		run_start = 0,		run_end = 40,
	},

	view_range = 20,

    on_rightclick = function(self, clicker)
        if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then return end
	end,

    on_death = function(self, killer)
		--score.good_increase(killer, 5)
		score.change(killer, "animals_killed",1)
		score.change(killer, "bscore",50)
	end,

    do_custom = function(self, dtime)

        self.rearing_timer = (self.rearing_timer or 0) + dtime

        if self.rearing_timer < 10 then
            return
        end

        

        --if self.tamed or math.random(100) > 10 then return end
        self:set_animation ("stand")
        self.rearing_timer = 0
        --self:mob_sound(self.sounds.hurt)

    end,
})


-- spawn egg
mobs:register_egg("rnma_entities:polarbear", S("Rescued Polar Bear"), "mobs_mc_spawn_icon_polarbear.png", 0)
rescue_egg("rnma_entities:polarbear_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:polarbear","meat")





------------
--ocelot
----------

