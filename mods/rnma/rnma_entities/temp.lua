mobs:register_mob("rnma_entities:sheep", {


    --visuals animalia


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


mobs:register_egg("rnma_entities:sheep", S("Rescued Sheep"), "mobs_mc_spawn_icon_sheep.png", 0)
rescue_egg("rnma_entities:sheep_set", "rnma_entities:animal_carrier")
--register_hay_feeder("rnma_entities:chicken")
register_feeder("rnma_entities:sheep","hay")