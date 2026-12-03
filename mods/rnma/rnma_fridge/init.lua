local MODNAME = minetest.get_current_modname()
local FOOD_INTERVAL = 300
local INV_SIZE = 10 * 5
local open_fridges = {}

for _, name in ipairs({
    "mcl_farming:sweet_berry",
    "mcl_farming:melon_item",
    "mcl_farming:carrot_item",
    "mcl_farming:potato_item",
    "mcl_farming:beetroot_item",
}) do
    if minetest.registered_items[name] then
        local groups = table.copy(minetest.registered_items[name].groups or {})
        groups.crop_food = 1
        minetest.override_item(name, { groups = groups })
    end
end

--------------------------------------------------
-- FOOD TABLE
--------------------------------------------------

local foods = {
    {name = "group:crop_food", chance = 50, min = 4, max = 18},
    {name = "mcl_farming:pumpkin_pie", chance = 10, min = 1, max = 1},
    {name = "mcl_farming:bread", chance = 10, min = 3, max = 8},
    {name = "mcl_farming:cookie", chance = 10, min = 6, max = 16},
    {name = "mcl_farming:beetroot_soup", chance = 10, min = 1, max = 3},

    {name = "mcl_ocean:dried_kelp", chance = 10, min = 5, max = 32},

    {name = "mcl_mushrooms:mushroom_stew", chance = 10, min = 1, max = 3},

    {name = "vegan_food:tofu", chance = 10, min = 1, max = 3},
    {name = "vegan_food:cooked_seitan", chance = 10, min = 1, max = 5},
    {name = "vegan_food:milk_bucket", chance = 10, min = 1, max = 3},
    {name = "vegan_food:seitan_stew", chance = 5, min = 1, max = 2},
}

--------------------------------------------------
-- ITEM & PRIORITY STACK HELPERS
--------------------------------------------------

local function get_group_items(groupname)
    local items = {}
    for name, def in pairs(minetest.registered_items) do
        if def.groups and def.groups[groupname] and def.groups[groupname] > 0 then
            table.insert(items, name)
        end
    end
    return items
end

local function resolve_item(itemname)
    if itemname:sub(1, 6) ~= "group:" then
        return itemname
    end

    local group = itemname:sub(7)
    local items = get_group_items(group)
    if #items < 1 then
        return nil
    end

    return items[math.random(#items)]
end

local function get_random_food()
    local total = 0
    for _, entry in ipairs(foods) do
        total = total + entry.chance
    end

    local roll = math.random(total)
    local current = 0

    for _, entry in ipairs(foods) do
        current = current + entry.chance
        if roll <= current then
            local itemname = resolve_item(entry.name)
            if not itemname then
                return nil
            end

            local count = math.random(entry.min, entry.max)
            return ItemStack(itemname .. " " .. count)
        end
    end
end

local function add_item_prioritize_stacks(inv, item)
    if not item or item:is_empty() then
        return
    end

    local size = inv:get_size("main")
    local partial_slots = {}
    local empty_slots = {}

    for i = 1, size do
        local stack = inv:get_stack("main", i)
        if stack:is_empty() then
            table.insert(empty_slots, i)
        elseif stack:get_name() == item:get_name() and stack:get_free_space() > 0 then
            table.insert(partial_slots, i)
        end
    end

    -- 1. Prioritize topping up existing stacks of the same food first
    while #partial_slots > 0 and not item:is_empty() do
        local pick_idx = math.random(#partial_slots)
        local slot = table.remove(partial_slots, pick_idx)
        local stack = inv:get_stack("main", slot)

        item = stack:add_item(item)
        inv:set_stack("main", slot, stack)
    end

    -- 2. Place any remaining items into a random empty slot
    while #empty_slots > 0 and not item:is_empty() do
        local pick_idx = math.random(#empty_slots)
        local slot = table.remove(empty_slots, pick_idx)

        inv:set_stack("main", slot, item)
        item:clear()
    end
end

--------------------------------------------------
-- SOUND, ROTATION & POSITION HELPERS
--------------------------------------------------

local function play_fridge_sound(pos, is_open)
    --local sound_name = is_open and "rnma_fridge_open" or "rnma_fridge_close"
    local sound_name = is_open and "default_chest_open" or "default_chest_close"
    minetest.sound_play(sound_name, {
        pos = pos,
        gain = 0.8,
        max_hear_distance = 12,
    }, true)
end

local function get_entity_pos(pos, param2)
    local dir = minetest.facedir_to_dir(param2 or 0)
    local back_offset = 0.03125
    return {
        x = pos.x + (dir.x * back_offset),
        y = pos.y - 0.50,
        z = pos.z + (dir.z * back_offset),
    }
end

local function get_entity_yaw(param2)
    -- Added + math.pi (180 degrees) so the fridge doors face the player on placement
    return -((param2 or 0) % 4) * (math.pi / 2) + math.pi
end

--------------------------------------------------
-- FRIDGE ENTITY
--------------------------------------------------

minetest.register_entity(MODNAME .. ":fridge_entity", {
    initial_properties = {
        visual = "mesh",
        mesh = "rnma_fridge2.gltf",
        textures = {"rnma_fridge.png"},
        visual_size = {x = 10, y = 10, z = 10},
        physical = false,
        pointable = false,
        static_save = true,
        glow = 6,
        backface_culling = false,
    },

    on_activate = function(self, staticdata)
        if staticdata ~= "" then
            self.anchor_pos = minetest.string_to_pos(staticdata)
        end
        if self.anchor_pos then
            local node = minetest.get_node(self.anchor_pos)
            self.object:set_yaw(get_entity_yaw(node.param2))
            self.object:set_pos(get_entity_pos(self.anchor_pos, node.param2))
        end
    end,

    get_staticdata = function(self)
        return self.anchor_pos and minetest.pos_to_string(self.anchor_pos) or ""
    end,

    open_door = function(self)
        if self.object.play_animation then
            self.object:play_animation("open both door", {
                min_frame = 0.0,
                max_frame = 0.5,
                speed = 1.0,
                loop = false,
            })
        else
            self.object:set_animation({x = 0.0, y = 0.5}, 1.0, 0.0, false)
        end
    end,

    close_door = function(self)
        if self.object.play_animation then
            self.object:play_animation("close both doot", {
                min_frame = 0.0,
                max_frame = 0.5,
                speed = 1.0,
                loop = false,
            })
        else
            self.object:set_animation({x = 0.5, y = 0.0}, 1.0, 0.0, false)
        end
    end,
})

--------------------------------------------------
-- FIND / SPAWN ENTITY
--------------------------------------------------

local function find_fridge_entity(pos)
    local node = minetest.get_node(pos)
    local center = get_entity_pos(pos, node.param2)

    for _, obj in ipairs(minetest.get_objects_inside_radius(center, 1.5)) do
        local ent = obj:get_luaentity()
        if ent and ent.name == MODNAME .. ":fridge_entity" then
            return ent
        end
    end
end

local function spawn_fridge_entity(pos)
    if find_fridge_entity(pos) then
        return
    end

    local node = minetest.get_node(pos)
    local center = get_entity_pos(pos, node.param2)
    local obj = minetest.add_entity(
        center,
        MODNAME .. ":fridge_entity",
        minetest.pos_to_string(pos)
    )

    if obj then
        obj:set_yaw(get_entity_yaw(node.param2))
    end
end

--------------------------------------------------
-- FORMSPEC & SINGLE TIMER DISPLAY
--------------------------------------------------

local function get_time_left(pos)
    local timer = minetest.get_node_timer(pos)
    local left = math.max(0, math.ceil(timer:get_timeout() - timer:get_elapsed()))
    local mins = math.floor(left / 60)
    local secs = left % 60
    return string.format("%02d:%02d", mins, secs)
end

local function get_formspec(pos)
    local timerval = get_time_left(pos)

    return
        "formspec_version[6]" ..
        "size[14,14]" ..
        "box[0.2,0.2;13.5,7.3;#cfd1d2]" ..
       -- "list[current_player;main;0.3,9;11,4;0]" ..
        "label[0.6,0.3;Fridge]" ..


        'listimages[rnma_fridge_slots.png;rnma_fridge_slots.png^[brighten]' ..
           --     'listimages[rnma_square_slot_border.png;rnma_square_slot_border.png^[brighten]' ..
        "list[nodemeta:" .. pos.x .. "," .. pos.y .. "," .. pos.z .. ";main;0.8,1;10,5;0]" ..
       -- "listcolors[rgba(162,166,168,0.76);rgba(178,180,181,0.44);rgb(49,49,49)]" ..
       -- "listcolors[#A2A6A8C2;#B2B4B471;#313131FF]" ..
        "label[5,8;Time till more food: " .. timerval .. "]" ..
       -- "listring[]".. 
     --  "listcolors[]" .. 
      --  "style_type[list;border=false]" ..
        --"listcolors[#A2A6A8C2;#B2B4B471;#00000000]" ..
        'listimages[rnma_slot_empty.png;rnma_slot_empty.png^[brighten]' ..
        "list[current_player;main;0.3,9;11,4;0]" 
end

local function update_gui_loop(pname)
    local pos = open_fridges[pname]
    if not pos then
        return
    end

    local player = minetest.get_player_by_name(pname)
    if not player then
        open_fridges[pname] = nil
        return
    end

    minetest.show_formspec(pname, MODNAME .. ":fridge_gui", get_formspec(pos))
    minetest.after(1, update_gui_loop, pname)
end

minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= MODNAME .. ":fridge_gui" or not fields.quit then
        return
    end

    local pname = player:get_player_name()
    local pos = open_fridges[pname]
    open_fridges[pname] = nil

    if pos then
        local still_open = false
        for _, other_pos in pairs(open_fridges) do
            if vector.equals(pos, other_pos) then
                still_open = true
                break
            end
        end

        if not still_open then
            local ent = find_fridge_entity(pos)
            if ent then
                ent:close_door()
            end
            play_fridge_sound(pos, false)
        end
    end
end)

--------------------------------------------------
-- NODE
--------------------------------------------------

minetest.register_node(MODNAME .. ":fridge", {
    description = "Fridge",
    drawtype = "airlike",
    inventory_image = "rnma_fridge_inv.png",
    wield_image = "rnma_fridge_inv.png",
    paramtype = "light",
    paramtype2 = "facedir",
    sunlight_propagates = true,
    walkable = true,
    pointable = true,

    selection_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.5, 0.5, 1.5, 0.5}
    },

    collision_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.5, 0.5, 1.5, 0.5}
    },

    --[[on_construct = function(pos)
        local meta = minetest.get_meta(pos)
        local inv = meta:get_inventory()
        inv:set_size("main", INV_SIZE)

        spawn_fridge_entity(pos)
        minetest.get_node_timer(pos):start(FOOD_INTERVAL)
    end,]]

    on_construct = function(pos)

        local meta = minetest.get_meta(pos)
        local inv = meta:get_inventory()

        inv:set_size("main", INV_SIZE)

        spawn_fridge_entity(pos)

        for i = 1, 5 do
            local item = get_random_food()

            if item and not item:is_empty() then
                add_item_prioritize_stacks(
                    inv,
                    item
                )
            end
        end

        minetest.get_node_timer(pos):start(
            FOOD_INTERVAL
        )
    end,

    on_destruct = function(pos)
        local ent = find_fridge_entity(pos)
        if ent then
            ent.object:remove()
        end
    end,

    on_timer = function(pos)
        local inv = minetest.get_inventory({type = "node", pos = pos})
        local item = get_random_food()
        if item and not item:is_empty() then
        add_item_prioritize_stacks(inv, item)
        end
        return true
    end,
    on_rightclick = function(pos, node, clicker)
        if not clicker or not clicker:is_player() then
        return
        end
        local pname = clicker:get_player_name()
        local already_open = open_fridges[pname] ~= nil
        open_fridges[pname] = vector.new(pos)
        spawn_fridge_entity(pos)
        local ent = find_fridge_entity(pos)
        if ent then
        ent:open_door()
        end
        if not already_open then
        play_fridge_sound(pos, true)
        end
        minetest.show_formspec(pname, MODNAME .. ":fridge_gui", get_formspec(pos))
        if not already_open then
        minetest.after(1, update_gui_loop, pname)
        end
    end,
})

minetest.register_lbm({
    label = "Restore Fridge Entities",
    name = MODNAME .. ":fridge",
    nodenames = {MODNAME .. ":fridge"},
    run_at_every_load = true,
    action = function(pos)
        spawn_fridge_entity(pos)
    end,
})