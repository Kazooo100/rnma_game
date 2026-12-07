local MP = core.get_modpath(core.get_current_modname())
local S, NS = dofile(MP.."/intllib.lua")

local mooshroom_species = {
    {id = "red",     desc = "Red",     tex = "rnma_mooshroom_red.png",  item = "mcl_mushrooms:mushroom_red"},
    {id = "brown_buttom",     desc = "Brown Button",     tex = "rnma_mooshroom_brown_button.png",  item = "mcl_mushrooms:mushroom_brown"},
    {id = "parrot",   desc = "Parrot",   tex = "mocreatures_birdgreen.png",  item = "mocreatures_birdgreen"},
    {id = "bluebird", desc = "Bluebird", tex = "mocreatures_birdblue.png",   item = "mocreatures_birdblue"},
}

mobs:register_mob("rnma_entities:mooshroom", {


    --visuals animalia
	type = "animal",
	passive = true,

	visual = "mesh",
	--mesh = "animalia_cow.b3d",
    mesh = "rnma_mooshroom.gltf",
	visual_size = {x = 10, y = 10},

	textures = {
		{"animalia_mooshroom_red.png"},
		{"animalia_mooshroom_red.png^animalia_cow_udder.png"},
		{"animalia_mooshroom_brown.png"},
		{"animalia_mooshroom_brown.png^animalia_cow_udder.png"},
	},

	makes_footstep_sound = true,

	hp_min = 20,
	hp_max = 20,
	armor = 100,
	damage = 0,

	walk_velocity = 2,
	run_velocity = 4,
	view_range = 10,

	runaway = true,
	fear_height = 3,
	water_damage = 1,
	fall_damage = true,
	stepheight = 1.1,

	collisionbox = {-0.25, 0, -0.25, 0.25,  1.5,  0.25},

	sounds = {
		random = "rnma_cow",
		damage = "rnma_cow_hurt",
		death = "rnma_cow_death",
	},

	animation = {
		speed_normal = 10,
		speed_run = 30,

		stand_start = 1,
		stand_end = 59,
		stand_speed = 10,

		walk_start = 71,
		walk_end = 89,
		walk_speed = 15,

		run_start = 71,
		run_end = 89,
	},

	follow = 	{"mcl_farming:wheat_item",
        "mcl_farming:hay_block",
        "mcl_farming:melon_item",
        "mcl_farming:melon_block",
                "mcl_farming:sweet_berry",
                "mcl_farming:pumpkin_block",
                "mcl_core:apple",
                "mcl_ocean:dried_kelp",},

	on_rightclick = function(self, clicker)
        if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then 
		--score.change(clicker, "gscore",10)
		return end
	end,

    on_death = function(self, killer)
		--score.good_increase(killer, 5)
		score.change(killer, "animals_killed",1)
		score.change(killer, "bscore",50)
	end,

	do_custom = function(self, dtime)

		self.egg_timer = (self.egg_timer or 0) + dtime
		if self.egg_timer < 10 then
			return
		end
		self.egg_timer = 0

		if self.child
		or math.random(1, 100) > 1 then
			return
		end

		local pos = self.object:getpos()
        if math.random(2) == 1 then
            --core.add_item(pos, "rnma_animals:egg")
            core.add_item(pos, "mcl_mushrooms:mushroom_red")
		else
			core.add_item(pos, "mcl_mushrooms:mushroom_brown")
        end
			core.sound_play("rnma_cow", {
                pos = pos,
                gain = 1.0,
                max_hear_distance = 16,
            },true)
	end,

})


mobs:register_egg("rnma_entities:mooshroom", S("Rescued Mooshroom"), "mobs_mc_spawn_icon_mooshroom.png", 0)
rescue_egg("rnma_entities:cow_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:mooshroom","hay")
