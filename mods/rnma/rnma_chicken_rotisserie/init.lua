-- Chicken Rotisserie Mod for Luanti (Bottom-Left Anchored Emissive 32x32x16 Voxel Cabinet)
local MODNAME = minetest.get_current_modname()

local function get_facedir_yaw(param2)
    local dir = minetest.facedir_to_dir((param2 or 0) % 4)
    return math.atan2(-dir.x, dir.z)
end

local function get_entity_pos(node_pos, param2)
    local yaw = get_facedir_yaw(param2)
    local ox = 0.5 * math.cos(yaw)
    local oz = 0.5 * math.sin(yaw)
    return {
        x = node_pos.x + ox,
        y = node_pos.y + 0.5,
        z = node_pos.z + oz,
    }
end

local function spawn_rotisserie_entity(pos)
    local node = minetest.get_node(pos)
    if node.name ~= MODNAME .. ":rotisserie" then
        return nil
    end
    local ent_pos = get_entity_pos(pos, node.param2)
    for _, obj in ipairs(minetest.get_objects_inside_radius(ent_pos, 0.35)) do
        local ent = obj:get_luaentity()
        if ent and ent.name == MODNAME .. ":rotisserie_entity" then
            ent.anchor_pos = vector.new(pos)
            obj:set_pos(ent_pos)
            obj:set_yaw(get_facedir_yaw(node.param2))
            return obj
        end
    end
    return minetest.add_entity(ent_pos, MODNAME .. ":rotisserie_entity", minetest.pos_to_string(pos))
end

local function remove_rotisserie_entity(pos)
    local center = {x = pos.x, y = pos.y + 0.5, z = pos.z}
    for _, obj in ipairs(minetest.get_objects_inside_radius(center, 1.2)) do
        local ent = obj:get_luaentity()
        if ent and ent.name == MODNAME .. ":rotisserie_entity" then
            if not ent.anchor_pos or vector.equals(ent.anchor_pos, pos) then
                obj:remove()
            end
        end
    end
end

minetest.register_entity(MODNAME .. ":rotisserie_entity", {
    initial_properties = {
        visual = "mesh",
        mesh = "chicken_rotisserie.gltf",
        textures = {"chicken_rotisserie.png"},
        use_texture_alpha = true,
        glow = 6,
        visual_size = {x = 1, y = 1, z = 1},
        physical = false,
        pointable = false,
        static_save = true,
        backface_culling = false,
    },
    on_activate = function(self, staticdata)
        if staticdata and staticdata ~= "" then
            self.anchor_pos = minetest.string_to_pos(staticdata)
        end
        if not self.anchor_pos then
            self.object:remove()
            return
        end
        local node = minetest.get_node(self.anchor_pos)
        if node.name ~= MODNAME .. ":rotisserie" then
            self.object:remove()
            return
        end
        self.object:set_pos(get_entity_pos(self.anchor_pos, node.param2))
        self.object:set_yaw(get_facedir_yaw(node.param2))
        self.object:set_animation({x = 0, y = 4}, 1.0, 0, true)
    end,
    get_staticdata = function(self)
        return self.anchor_pos and minetest.pos_to_string(self.anchor_pos) or ""
    end,
})

minetest.register_node(MODNAME .. ":rotisserie", {
    description = "Chicken Rotisserie Cabinet",
    inventory_image = "chicken_rotisserie_inv16.png",
    wield_image = "chicken_rotisserie_inv16.png",
    drawtype = "airlike",
    paramtype = "light",
    paramtype2 = "facedir",
    sunlight_propagates = true,
    walkable = true,
    pointable = true,
    diggable = true,
    light_source = 10,
    groups = {cracky = 2, oddly_breakable_by_hand = 2},
    selection_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.5, 1.5, 1.5, 0.5},
    },
    collision_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.5, 1.5, 1.5, 0.5},
    },
    on_construct = function(pos)
        spawn_rotisserie_entity(pos)
    end,
    after_place_node = function(pos, placer, itemstack, pointed_thing)
        spawn_rotisserie_entity(pos)
    end,
    on_destruct = function(pos)
        remove_rotisserie_entity(pos)
    end,
})

minetest.register_lbm({
    label = "Restore Chicken Rotisserie Entities",
    name = MODNAME .. ":restore_rotisserie",
    nodenames = {MODNAME .. ":rotisserie"},
    run_at_every_load = true,
    action = function(pos)
        spawn_rotisserie_entity(pos)
    end,
})
