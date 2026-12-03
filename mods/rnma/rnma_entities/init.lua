-- mod name and path
local modname = minetest.get_current_modname()
local MP = minetest.get_modpath(modname)


dofile(MP .. "/items.lua")
dofile(MP .. "/rescue_function.lua")

dofile(MP .. "/redneck.lua") -- Mesh and animation by toby109tt  / https://github.com/22i
dofile(MP .. "/farm_animals.lua")
dofile(MP .. "/wild_animals.lua")


