
local small_painting_names = {"1","2","3","4","5","6","7"}

for i, name in ipairs(small_painting_names) do
paintingtexture = "rnma_painting_small" .. name .. ".png",
--print("PaintingTexture:", paintingtexture),
    core.register_node("rnma_paintings:small_" .. name, {
        description = "Small Painting " .. name,
        tiles = {
        --paintingtexture,
        "rnma_painting_small"..name..".png",
        "rnma_painting_smallback.png",
        "rnma_painting_smallback.png",
        "rnma_painting_smallback.png",
        "rnma_painting_smallback.png",
        "rnma_painting_smallback.png",},

        paramtype = "light",
        sunlight_propagates = true,
        paramtype2= "wallmounted",
        walkable = false,
        legacy_wallmounted = true,
        drawtype = "nodebox",
    -- Can also be used for collision_box
        selection_box = {
            type = "fixed",
            fixed = {{-16/32, -16/32, -16/32, 16/32, -14/32, 16/32}},
        },
        collision_box = {
            type = "fixed",
            fixed = {{-16/32, -16/32, -16/32, 16/32, -14/32, 16/32}},
        },
        node_box = {
            type = "fixed",
                fixed = {-16/32, -16/32, -16/32, 16/32, -14/32, 16/32},
        },
    })
end

--local tall_painting_names = {"1","2","3","4","5","6","7"}

mcl_paintings.register_painting("rnma_paintings:tall1", {
    title = "Tall Painting 1",
	texture = "rnma_painting_tall1.png",
	width = 1,
	height = 2,
})

mcl_paintings.register_painting("rnma_paintings:tall2", {
    title = "Tall Painting 2",
	texture = "rnma_painting_tall2.png",
	width = 1,
	height = 2,
})


local medium_painting_names = {"1","2","3","4","5","6"}

for i, name in ipairs(medium_painting_names) do
paintingtexture = "rnma_painting_medium" .. name .. ".png",
--print("PaintingTexture:", paintingtexture),
mcl_paintings.register_painting("rnma_paintings:medium_" .. name, {
    title = "Medium Painting " .. name,
	texture = "rnma_painting_medium"..name..".png",
	width = 2,
	height = 2,
})
end

local big_painting_names = {"1","2","3"}
for i, name in ipairs(big_painting_names) do
paintingtexture = "rnma_painting_big" .. name .. ".png",
--print("PaintingTexture:", paintingtexture),
mcl_paintings.register_painting("rnma_paintings:big_" .. name, {
    title = "Big Painting " .. name,
	texture = "rnma_painting_big"..name..".png",
	width = 4,
	height = 4,
})
end

mcl_paintings.register_painting("rnma_paintings:landscape1", {
    title = "Landscape Painting 1",
	texture = "rnma_painting_landscape1.png",
	width = 4,
	height = 3,
})

mcl_paintings.register_painting("rnma_paintings:landscape2", {
    title = "Landscape Painting 2",
	texture = "rnma_painting_landscape2.png",
	width = 4,
	height = 3,
})

mcl_paintings.register_painting("rnma_paintings:long", {
    title = "Long Painting 2",
	texture = "rnma_painting_long.png",
	width = 4,
	height = 2,
})