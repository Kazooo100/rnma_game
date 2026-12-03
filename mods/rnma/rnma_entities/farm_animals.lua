local MP = core.get_modpath(core.get_current_modname())
local S, NS = dofile(MP.."/intllib.lua")



--License for code WTFPL and otherwise stated in readmes

-- intllib
local MP = core.get_modpath(core.get_current_modname())
local S, NS = dofile(MP.."/intllib.lua")


--dofile(core.get_modpath("mobs").."/api.lua")

--###################
--################### CHICKEN
--###################

local chicken_egg = ""

if core.get_modpath("mcl_throwing") and core.registered_items["mcl_throwing:egg"] then
    core.override_item("mcl_throwing:egg", {},{"on_place","on_secondary_use","_on_dispense"})
    chicken_egg="mcl_throwing:egg"
else
    core.register_craftitem("rnma_entities:egg", {
        description = "Egg",
        inventory_image = "mcl_throwing_egg.png",
    })
    if core.get_modpath("mcl_farming") and core.registered_items["mcl_farming:pumpkin_pie"] then
	core.register_craft({
		type = "shapeless",
		output = "mcl_farming:pumpkin_pie",
        recipe = {"mcl_farming:pumpkin", "mcl_farming:sugar", "rnma_entities:egg"},
		--recipe = {"group:food_pumpkin", "group:food_sugar", "rnma_entities:egg"},
	})
    end
end


mobs:register_mob("rnma_entities:chicken", {
	type = "animal",

	hp_min = 4,
	hp_max = 4,
	runaway = true,
	floats = 1,
    pushable = true,
    --visuals animalia
    visual = "mesh",
	mesh = "animalia_chicken.b3d",
	visual_size = {x = 10, y = 10},
    collisionbox = {-0.125, -0.01, -0.125, 0.125,  0.25,  0.125},
	textures = {
		{"animalia_chicken_1.png"},
		{"animalia_chicken_2.png"},
		{"animalia_chicken_3.png"},
		{"animalia_rooster_1.png"},
		{"animalia_rooster_2.png"},
		{"animalia_rooster_3.png"},
	},
	child_texture = {
		{"animalia_chicken_child.png"},
	},
    animation = {
		speed_normal = 20,
		speed_run = 45,

		stand_start = 1,
		stand_end = 39,
		stand_speed = 20,

		walk_start = 41,
		walk_end = 59,
		walk_speed = 30,

		run_start = 41,
		run_end = 59,

		eat_start = 61,
		eat_end = 89,
		eat_speed = 45,

		falling_start = 91,
		falling_end = 99,
		falling_speed = 70,
	},

    --[[sounds = {
		random = "mobs_chicken",
		death = "Chickenhurt1", -- TODO: replace
		damage = "Chickenhurt1", -- TODO: replace
		distance = 16,
	},]]
    sounds = {
		random = {name="mobs_mc_chicken_buck", gain=0.7},
		damage = "mobs_mc_chicken_hurt",
		death = "mobs_mc_chicken_hurt",
		eat = "mobs_mc_animal_eat_generic",
		distance = 16,
	},



	makes_footstep_sound = true,
	walk_velocity = 1,
	--[[drops = {
		{name = mobs_mc.items.chicken_raw,
		chance = 1,
		min = 1,
		max = 1,},
		{name = mobs_mc.items.feather,
		chance = 1,
		min = 0,
		max = 2,},
	},]]
	water_damage = 1,
	lava_damage = 4,
	light_damage = 0,
	fall_damage = 0,
	fall_speed = -2.25,

	follow = 	{"mcl_farming:wheat_seeds",
		"mcl_farming:melon_seeds",
		"mcl_farming:pumpkin_seeds",
		"mcl_farming:beetroot_seeds",
        "mcl_farming:melon_item",
                "mcl_farming:potato_item_baked",
                "mcl_farming:sweet_berry",
                "mcl_farming:pumpkin_pie",
                "mcl_core:apple",
                "mcl_ocean:dried_kelp",
        "mcl_farming:beetroot_seeds",},
	view_range = 16,
	fear_height = 4,

	on_rightclick = function(self, clicker)
		--if mobs:feed_tame(self, clicker, 1, false, false) then return end
        if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then return end
		--if mobs:protect(self, clicker) then return end
		--if mobs:capture_mob(self, clicker, 0, 60, 5, false, nil) then return end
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
        if math.random(5) == 1 then
            --core.add_item(pos, "rnma_animals:egg")
            core.add_item(pos, "mcl_throwing:egg")
            core.sound_play("mobs_mc_chicken_lay_egg", {
                pos = pos,
                gain = 1.0,
                max_hear_distance = 16,
            },true)
        end
            core.add_item(pos, "mcl_mobitems:feather")
	end,	

})


core.override_item("mcl_throwing:egg", {},{"on_place","on_secondary_use","_on_dispense"})

--[[core.register_craftitem("rnma_entities:egg", {
    description = "Egg",
    inventory_image = "mcl_throwing_egg.png",
})
--todo make egg eatable/cake able/throwbale but with no chicks
--core.register_alias("rnma_entities:egg", "mcl_throwing:egg")
--mcl_throwing:egg
--core.register_alias_force("rnma_entities:egg", "mcl_throwing:egg")
--core.register_alias_force("mcl_throwing:egg", "rnma_entities:egg")


if core.get_modpath("mcl_farming") and core.registered_items["mcl_farming:pumpkin_pie"] then
	core.register_craft({
		type = "shapeless",
		output = "mcl_farming:pumpkin_pie",
        recipe = {"mcl_farming:pumpkin", "mcl_farming:sugar", "rnma_entities:egg"},
		--recipe = {"group:food_pumpkin", "group:food_sugar", "rnma_entities:egg"},
	})
end]]



mobs:register_egg("rnma_entities:chicken", S("Rescued Chicken"), "mobs_mc_spawn_icon_chicken.png", 0)
rescue_egg("rnma_entities:chicken_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:chicken","hay")


--------
--Cow
--------

mobs:register_mob("rnma_entities:cow", {


    --visuals animalia
	type = "animal",
	passive = true,

	visual = "mesh",
	mesh = "animalia_cow.b3d",
    --mesh = "animalia_cow.gltf",
	visual_size = {x = 10, y = 10},

	textures = {
		{"animalia_cow_1.png"},
		{"animalia_cow_2.png"},
		{"animalia_cow_3.png"},
		{"animalia_cow_4.png"},
		{"animalia_cow_5.png"},
		{"animalia_cow_1.png^animalia_cow_udder.png"},
		{"animalia_cow_2.png^animalia_cow_udder.png"},
		{"animalia_cow_3.png^animalia_cow_udder.png"},
		{"animalia_cow_4.png^animalia_cow_udder.png"},
		{"animalia_cow_5.png^animalia_cow_udder.png"},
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
        if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then return end
	end,

    on_death = function(self, killer)
		--score.good_increase(killer, 5)
		score.change(killer, "animals_killed",1)
		score.change(killer, "bscore",50)
	end,

})


mobs:register_egg("rnma_entities:cow", S("Rescued Cow"), "mobs_mc_spawn_icon_cow.png", 0)
rescue_egg("rnma_entities:cow_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:cow","hay")



-----
--Pig
-----

mobs:register_mob("rnma_entities:pig", {


    --visuals animalia

	type = "animal",
	passive = true,

	visual = "mesh",
	mesh = "animalia_pig.b3d",
	visual_size = {x = 10, y = 10},
	textures = {
		{"animalia_pig_1.png"},
		{"animalia_pig_2.png"},
		{"animalia_pig_3.png"},
		{"animalia_pig_1.png^animalia_pig_tusks.png"},
		{"animalia_pig_2.png^animalia_pig_tusks.png"},
		{"animalia_pig_3.png^animalia_pig_tusks.png"},
	},
	child_texture = {
		{"animalia_pig_1.png"},
		{"animalia_pig_2.png"},
		{"animalia_pig_3.png"},
	},
	makes_footstep_sound = true,

	hp_min = 20,
	hp_max = 20,
	damage = 2,

	walk_velocity = 3,
	run_velocity = 6,
	view_range = 12,
	stepheight = 1.1,
	water_damage = 1,

	collisionbox = {-0.175, 0, -0.175, 0.175, 0.7, 0.175},

	sounds = {

        --make tame pigs use random non tame play hurt randomly
		random = "rnma_pig",
		damage = "rnma_pig_hurt",
		--death = "rnma_pig_death",
	},

	animation = {
		speed_normal = 20,
		speed_run = 40,

		stand_start = 1,
		stand_end = 60,
		stand_speed = 20,

		walk_start = 70,
		walk_end = 89,
		walk_speed = 30,

		run_start = 100,
		run_end = 119,
		run_speed = 40,
	},

	follow = 	{"mcl_farming:wheat_item",
        "mcl_farming:hay_block",
        "mcl_farming:melon_item",
        "mcl_farming:melon_block",
                "mcl_farming:potato_item",
                "mcl_farming:carrot_item",
                "mcl_farming:beetroot_item",
                "mcl_farming:sweet_berry",
                "mcl_farming:pumpkin_block",
                "mcl_core:apple",
                
                "mcl_ocean:dried_kelp",},

	on_rightclick = function(self, clicker)
        if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then return end
	end,

    on_death = function(self, killer)
		--score.good_increase(killer, 5)
		score.change(killer, "animals_killed",1)
		score.change(killer, "bscore",50)
	end,

    do_custom = function(self, dtime)

        self.cry_timer = (self.cry_timer or 0) + dtime

        if self.cry_timer < 10 then
            return
        end


        if self.tamed or math.random(100) > 10 then
            return
        end
        self:mob_sound("rnma_pig_hurt")
        self.cry_timer = 0
        --self:mob_sound(self.sounds.hurt)

    end,

})


mobs:register_egg("rnma_entities:pig", S("Rescued pig"), "mobs_mc_spawn_icon_pig.png", 0)
rescue_egg("rnma_entities:pig_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:pig","hay")

-----
--sheep
-----


--colors reset on reload 
dofile(MP .. "/sheep2.lua")
--dofile(MP .. "/sheep4.lua")

--###################
--################### LLAMA
--###################

mobs:register_mob("rnma_entities:llama", {


    --visuals mobs_mc
	type = "animal",
	hp_min = 15,
	hp_max = 30,
	passive = false,
	collisionbox = {-0.45, -0.01, -0.45, 0.45, 1.86, 0.45},
	visual = "mesh",
	mesh = "mobs_mc_llama.b3d",
	textures = { -- 1: chest -- 2: decor (carpet) -- 3: llama base texture
		{"blank.png", "blank.png", "mobs_mc_llama_brown.png"},
		{"blank.png", "blank.png", "mobs_mc_llama_creamy.png"},
		{"blank.png", "blank.png", "mobs_mc_llama_gray.png"},
		{"blank.png", "blank.png", "mobs_mc_llama_white.png"},
		{"blank.png", "blank.png", "mobs_mc_llama.png"},
		-- TODO: Implement carpet (aka decor) on llama
	},
	visual_size = {x=3, y=3},
	makes_footstep_sound = true,
	runaway = true,
	walk_velocity = 1,
	run_velocity = 4.4,
	floats = 1,
	water_damage = 0,
	lava_damage = 4,
	light_damage = 0,
	fear_height = 4,
	sounds = {
		random = "mobs_mc_llama",
		-- TODO: Death and damage sounds
		distance = 16,
	},
	animation = {
		speed_normal = 24,
		stand_start = 0,
		stand_end = 0,
		walk_start = 0,
		walk_end = 40,
		hurt_start = 118,
		hurt_end = 154,
		death_start = 154,
		death_end = 179,
		eat_start = 49,
		eat_end = 78,
		look_start = 78,
		look_end = 108,
	},
	view_range = 16,



	follow = 	{"mcl_farming:wheat_item",
        "mcl_farming:hay_block",
        "mcl_farming:melon_item",
        "mcl_farming:melon_block",
                "mcl_farming:sweet_berry",
                "mcl_farming:pumpkin_block",
                "mcl_core:apple",
                "mcl_ocean:dried_kelp",},

	on_rightclick = function(self, clicker)
        if rescue_rightclick(self, clicker, "rnma_entities:animal_carrier") then return end
	end,

    on_death = function(self, killer)
		--score.good_increase(killer, 5)
		score.change(killer, "animals_killed",1)
		score.change(killer, "bscore",50)
	end,

})


mobs:register_egg("rnma_entities:llama", S("Rescued llama"), "mobs_mc_spawn_icon_llama.png", 0)
rescue_egg("rnma_entities:llama_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:llama","hay")


----
--horse
----

dofile(MP .. "/horse.lua")


---
--turkey
----

--visuals pixel animals



------
--cat
------

dofile(MP .. "/cat.lua")
dofile(MP .. "/ocelot.lua")

---
--mooshrooms
-----

dofile(MP .. "/mooshroom.lua")


----
--dog
---

dofile(MP .. "/dog.lua")

----
--coyote
---

dofile(MP .. "/coyote.lua")

---
--ocelot
----