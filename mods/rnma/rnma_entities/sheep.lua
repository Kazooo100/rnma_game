local S = core.get_translator("rnma_entities")
local random = math.random

local palette = {
    black = {"Black", "#000000b0"},
    blue = {"Blue", "#015dbb70"},
    brown = {"Brown", "#663300a0"},
    cyan = {"Cyan", "#01ffd870"},
    dark_green = {"Dark Green", "#005b0770"},
    dark_grey = {"Dark Grey", "#303030b0"},
    green = {"Green", "#61ff0170"},
    grey = {"Grey", "#5b5b5bb0"},
    magenta = {"Magenta", "#ff05bb70"},
    orange = {"Orange", "#ff840170"},
    pink = {"Pink", "#ff65b570"},
    red = {"Red", "#ff0000a0"},
    violet = {"Violet", "#2000c970"},
    white = {"White", "#ababab00"},
    yellow = {"Yellow", "#e3ff0070"},
}

local spawn_colours = {
    "white",
    "white",
    "white",
    "white",
    "grey",
    "dark_grey",
    "black",
    "brown",
    "brown",
    "grey",
}

local function regrow_wool(self)

    self.gotten = false

    local texture

    if self.dye_color and self.dye_color ~= "white" then
        texture = {
            "animalia_sheep.png^(animalia_sheep_wool.png^[multiply:"
            .. palette[self.dye_color][2] .. ")"
        }
    else
        texture = {
            "animalia_sheep.png^animalia_sheep_wool.png"
        }
    end

    self.object:set_properties({textures = texture})
    self.base_texture = texture
end

mobs:register_mob("rnma_entities:sheep", {

    type = "animal",
    passive = true,

    visual = "mesh",
    mesh = "animalia_sheep.b3d",
    visual_size = {x = 10, y = 10},

    textures = {
        {"animalia_sheep.png^animalia_sheep_wool.png"},
    },

    makes_footstep_sound = true,

    hp_min = 15,
    hp_max = 15,

    armor = 100,
    damage = 0,

    walk_velocity = 3,
    run_velocity = 6,
    view_range = 12,
    stepheight = 1.1,

    water_damage = 1,

    collisionbox = {-0.2, 0, -0.2, 0.2, 0.8, 0.2},

    sounds = {
        random = "animalia_sheep",
        damage = "animalia_sheep_hurt",
        death = "animalia_sheep_death",
    },

    animation = {
        speed_normal = 10,
        speed_run = 30,

        stand_start = 1,
        stand_end = 59,
        stand_speed = 10,

        walk_start = 70,
        walk_end = 89,
        walk_speed = 20,

        run_start = 100,
        run_end = 119,
        run_speed = 30,

        eat_start = 130,
        eat_end = 150,
        eat_speed = 20,
    },

    follow = {
        "mcl_farming:wheat_item",
        "mcl_farming:hay_block",
        "mcl_farming:melon_item",
        "mcl_farming:melon_block",
        "mcl_farming:sweet_berry",
        "mcl_farming:pumpkin",
        "mcl_core:apple",
        "mcl_ocean:dried_kelp",
    },

    runaway = true,

    replace_rate = 10,
    replace_what = {
        {"default:dirt_with_grass", "default:dirt", -1},
        {"default:dry_dirt_with_grass", "default:dry_dirt", -1},
        {"default:dry_dirt_with_dry_grass", "default:dry_dirt", -1},
        {"ethereal:bamboo_dirt", "default:dirt", -1},
        {"ethereal:grove_dirt", "default:dirt", -1},
        {"ethereal:cold_dirt", "default:dirt", -1},
        {"ethereal:prairie_dirt", "default:dirt", -1},
        {"ethereal:tawny_dirt", "default:dirt", -1},
    },

    on_replace = function(self, pos, oldnode, newnode)
        self.food = (self.food or 0) + 1
    end,

    do_custom = function(self, dtime)

        -- Detect successful rescue feeding
        if self.hornytimer == 31 then
            self.wool_food = (self.wool_food or 0) + 1
        end

        if (self.food or 0) > 7 then
            self.food = 0
            regrow_wool(self)
        end
    end,

    on_rightclick = function(self, clicker)

        if mobs:protect(self, clicker) then
            return
        end

        if rescue_rightclick(
            self,
            clicker,
            "rnma_entities:animal_carrier"
        ) then
            return
        end


        local tool = clicker:get_wielded_item()
        local tool_name = tool:get_name()

        local player_name = clicker:get_player_name()
        local creative = core.is_creative_enabled(player_name)

        if tool_name == "mobs:shears" then

            if self.gotten
            or self.child
            or player_name ~= self.owner
            or not core.get_modpath("wool") then
                return
            end

            local dye_color = self.dye_color or "white"

            core.add_item(
                self.object:get_pos(),
                ItemStack(
                    "wool:" .. dye_color .. " " .. random(1, 3)
                )
            )

            self.gotten = true

            self.object:set_properties({
                textures = {"animalia_sheep.png"}
            })

            self.base_texture = {
                "animalia_sheep.png"
            }

            if not creative then
                tool:add_wear(650)
                clicker:set_wielded_item(tool)
            end

            return
        end

        if tool_name:match("^dye:") then

            local dye_color = tool_name:split(":")[2]

            if not palette[dye_color] then
                return
            end

            self.dye_color = dye_color

            local texture =
                "animalia_sheep.png^(animalia_sheep_wool.png^[multiply:"
                .. palette[dye_color][2]
                .. ")"

            self.object:set_properties({
                textures = {texture}
            })

            self.base_texture = {texture}

            if not creative then
                tool:take_item()
                clicker:set_wielded_item(tool)
            end
        end
    end,

    on_spawn = function(self)

        local colour =
            spawn_colours[random(#spawn_colours)]

        self.dye_color = colour

        local texture

        if colour == "white" then
            texture = {
                "animalia_sheep.png^animalia_sheep_wool.png"
            }
        else
            texture = {
                "animalia_sheep.png^(animalia_sheep_wool.png^[multiply:"
                .. palette[colour][2] .. ")"
            }
        end

        self.object:set_properties({
            textures = texture
        })
    end

    on_death = function(self, killer)

        score.change(killer, "animals_killed", 1)
        score.change(killer, "bscore", 50)
    end,
})

mobs:register_egg(
    "rnma_entities:sheep",
    S("Rescued Sheep"),
    "mobs_mc_spawn_icon_sheep.png",
    0
)

rescue_egg(
    "rnma_entities:sheep_set",
    "rnma_entities:animal_carrier"
)

register_feeder("rnma_entities:sheep", "hay")