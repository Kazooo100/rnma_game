--MCmobs v0.4
--maikerumine
--made for MC like Survival game
--License for code WTFPL and otherwise stated in readmes

-- intllib
local MP = core.get_modpath(core.get_current_modname())
local S, NS = dofile(MP.."/intllib.lua")

--dofile(core.get_modpath("mobs").."/api.lua")

--###################
--################### ZOMBIE VILLAGER
--###################


mobs:register_mob("rnma_entities:redneck", {
	type = "monster",
	passive = false,
	hp_min = 20,
	hp_max = 20,
	--armor = 90,
	collisionbox = {-0.3, -0.01, -0.3, 0.3, 1.94, 0.3},
	visual = "mesh",
	mesh = "mobs_mc_villager_zombie.b3d",
	textures = {
		{"zombie_butcher.png"},
		{"zombie_farmer.png"},
		{"zombie_librarian.png"},
		{"zombie_priest.png"},
		{"zombie_smith.png"}
		--{"zombie_villager.png"}
	},
	visual_size = {x=3, y=3},
	makes_footstep_sound = true,
	damage = 3,
	reach = 2,
	walk_velocity = 1.2,
	run_velocity = 2.4,
	attack_type = "dogfight",
	group_attack = true,
	mob_infotext = false,
	drops = {
		{name = "rnma_npcs:coin",
		chance = 10,
		min = 0,
		max = 3,},
		{name = "mcl_farming:bread",
		chance = 50,
		min = 1,
		max = 1,},
		{name = "mcl_farming:cookie",
		chance = 50, 
		min = 1,
		max = 3,},
		{name = "mcl_farming:melon_item",
		chance = 120, -- 2.5% / 3
		min = 1,
		max = 1,},
		{name = "mcl_farming:carrot_item",
		chance = 120, -- 2.5% / 3
		min = 1,
		max = 1,},
		{name = "mcl_farming:potato_item",
		chance = 120, -- 2.5% / 3
		min = 1,
		max = 1,},
	},
	sounds = {
		random = "mobs_mc_zombie_idle",
		war_cry = "mobs_mc_zombie_idle",
		death = "mobs_mc_zombie_death",
		damage = "mobs_mc_zombie_hurt",
		distance = 16,
	},
	animation = {
		speed_normal = 25,
        speed_run = 50,
		stand_start = 20,
        stand_end = 40,
		walk_start = 0,
        walk_end = 20,
		run_start = 0,
        run_end = 20,
	},
	water_damage = 1,
	lava_damage = 5,
	--light_damage = 1,
	view_range = 16,
	fear_height = 5,
	on_death = function(self, killer)
		--score.good_increase(killer, 5)
		score.change(killer, "kills",1)
		score.change(killer, "gscore",5)
	end,

})

-- spawn
mobs:spawn({
	name = "rnma_entities:redneck",
	nodes = {"group:dirt", "group:sand", "group:soil", "mcl_core:coarse_dirt", "mcl_core:podzol", "mcl_core:mycelium", "mcl_nether:soul_sand", "mcl_core:grass_path"},
	neigbors = {"air"},
	--max_light = 7,
	interval = 5,
	chance = 1,
	active_object_count = 5,
	--min_height = mobs_mc.spawn_height.water + 1,
	--max_height = mobs_mc.spawn_height.overworld_max,
})

-- spawn eggs
mobs:register_egg("rnma_entities:redneck", S("RedNeck"), "mobs_mc_spawn_icon_zombie_villager.png", 0)
