local MODNAME = minetest.get_current_modname()
local S = minetest.get_translator(MODNAME)
local DEFAULT_RESPAWN_INTERVAL = 300

core.register_craftitem("rnma_npcs:voucher", {
    description = "Voucher",
    inventory_image = "rnma_voucher.png",
})

core.register_craftitem("rnma_npcs:coin", {
    description = "Coin",
    inventory_image = "rnma_coin.png",
})

rnma_shops = {}
rnma_shops.S = S
rnma_shops.modname = MODNAME

local active_sessions = {}
local registered_shops = {}

function rnma_shops.get_session(pname)
    return active_sessions[pname]
end

local DEFAULT_NPC_FOLLOW = {
    "group:crop_food",
    "mcl_farming:pumpkin_pie",
    "mcl_farming:bread",
    "mcl_farming:cookie",
    "mcl_farming:beetroot_soup",
    "mcl_ocean:dried_kelp",
    "mcl_mushrooms:mushroom_stew",
    "vegan_food:tofu",
    "vegan_food:cooked_seitan",
    "vegan_food:milk_bucket",
    "vegan_food:seitan_stew",
}

-- Safely give items to player or drop overflow at their feet
function rnma_shops.give_or_drop(player, item_stack_or_str)
    local pinv = player:get_inventory()
    local pos = player:get_pos()
    local stack = type(item_stack_or_str) == "string"
        and ItemStack(item_stack_or_str)
        or item_stack_or_str

    local leftover = pinv:add_item("main", stack)
    if not leftover:is_empty() then
        minetest.add_item(pos, leftover)
    end
end

-- Spawn shop NPC 1 block above spawner node so its -1.0 collisionbox feet don't clip through ground
function rnma_shops.spawn_npc(pos, mob_name, nametag)
    local spawn_pos = {x = pos.x, y = pos.y + 1.0, z = pos.z}
    mobs:add_mob(spawn_pos, {
        name = mob_name,
        nametag = nametag or "Trader",
        ignore_count = true,
    })
end

-- Find existing shop NPC near spawner node
function rnma_shops.find_npc(pos, mob_name)
    local center = {x = pos.x, y = pos.y + 0.5, z = pos.z}
    if get_entity_pos then
        local node = minetest.get_node(pos)
        center = get_entity_pos(pos, node.param2)
    end

    for _, obj in ipairs(minetest.get_objects_inside_radius(center, 2.0)) do
        local ent = obj:get_luaentity()
        if ent and ent.name == mob_name then
            return ent
        end
    end
end

-- Reusable right-hand shop panel inside a scroll_container
function rnma_shops.get_shop_panel_fs(shop_def, start_x, start_y)
    local box_w = 6.7
    local box_h = 8.9
    local fs = "box[" .. start_x .. "," .. start_y .. ";" .. box_w .. "," .. box_h .. ";#cfd1d2]"

    local items = shop_def.shop_items or {}
    local cols = 4
    local step_x = 1.35
    local step_y = 1.35
    local total_rows = math.ceil(#items / cols)
    local visible_h = box_h - 0.4
    local content_h = math.max(visible_h, total_rows * step_y + 0.3)
    local max_scroll = math.max(0, math.ceil((content_h - visible_h) * 10))

    fs = fs ..
        "scrollbaroptions[min=0;max=" .. max_scroll .. ";smallstep=5;largestep=20]" ..
        "scrollbar[" .. (start_x + box_w - 0.45) .. "," .. (start_y + 0.2) .. ";0.3," .. visible_h .. ";vertical;shop_scroll;0]" ..
        "scroll_container[" .. (start_x + 0.2) .. "," .. (start_y + 0.2) .. ";" .. (box_w - 0.75) .. "," .. visible_h .. ";shop_scroll;vertical;0.1]"

    for i, item_def in ipairs(items) do
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)
        local x = 0.2 + (col * step_x)
        local y = 0.2 + (row * step_y)
        local btn_name = "buy_item_" .. i

        local label = item_def.count > 1 and tostring(item_def.count) or ""
        fs = fs ..
            "item_image_button[" .. x .. "," .. y .. ";1,1;" ..
            item_def.item .. ";" .. btn_name .. ";" .. label .. "]" ..
            "tooltip[" .. btn_name .. ";" ..
            minetest.formspec_escape(
                (item_def.description or item_def.item) ..
                "\nCost: " .. item_def.cost .. " " .. (shop_def.currency_label or "coin(s)")
            ) .. "]"
    end

    fs = fs .. "scroll_container_end[]"
    return fs
end

-- Calculates total trade reward in 3x3 grid (and optionally player inventory slots 13+)
local function calculate_trade_total(inv, player, shop_def, include_player_inv)
    if not shop_def.get_item_reward then
        return 0
    end

    local total = 0

    for _, stack in ipairs(inv:get_list("main")) do
        if not stack:is_empty() then
            local reward = shop_def.get_item_reward(stack:get_name())
            if reward then
                total = total + (reward * stack:get_count())
            end
        end
    end

    if include_player_inv and player then
        local pinv = player:get_inventory()
        local psize = pinv:get_size("main")
        for idx = 13, psize do
            local stack = pinv:get_stack("main", idx)
            if not stack:is_empty() then
                local reward = shop_def.get_item_reward(stack:get_name())
                if reward then
                    total = total + (reward * stack:get_count())
                end
            end
        end
    end

    return total
end

-- Updates standard trade output preview slot
local function update_trade_output(invname, shop_def)
    local inv = minetest.get_inventory({type = "detached", name = invname})
    if not inv then return end

    inv:set_list("output", {})
    local total = calculate_trade_total(inv, nil, shop_def, false)
    if total > 0 then
        inv:set_stack("output", 1, ItemStack(shop_def.trade_currency .. " " .. total))
    end
end

-- Generalized Confirmation Dialog usable by any shop (Rescue Surrender All, Weapon Repair All, etc.)
function rnma_shops.show_confirm_fs(pname, message, on_yes_callback)
    local session = active_sessions[pname]
    if not session then return end

    session.pending_confirm = true
    session.on_confirm_yes = on_yes_callback

    local fs = "formspec_version[6]" ..
        "size[9,4.5]" ..
        "box[0.2,0.2;8.6,4.1;#cfd1d2]" ..
        "textarea[0.5,0.5;8.0,2.2;;;" .. minetest.formspec_escape(message) .. "]" ..
        "button[1.5,3.0;2.5,0.8;confirm_action_yes;Yes]" ..
        "button[5.0,3.0;2.5,0.8;confirm_action_no;No]"

    minetest.show_formspec(pname, MODNAME .. ":confirm_dialog", fs)
end

-- Registers a shop, its spawner node, LBM, and NPC entity in one call
function rnma_shops.register_shop(shop_id, shop_def)
    registered_shops[shop_id] = shop_def

    local npc_name = shop_def.npc_name or (MODNAME .. ":" .. shop_id .. "_npc")
    local node_name = shop_def.node_name or (MODNAME .. ":npc_" .. shop_id)
    local nametag = shop_def.nametag or shop_def.title or "Trader"
    local texture = shop_def.entity_texture or "npc_1.png"
    local respawn_interval = shop_def.respawn_interval or DEFAULT_RESPAWN_INTERVAL

    minetest.register_node(node_name, {
        description = shop_def.node_description or (nametag .. " Spawner"),
        drawtype = "airlike",
        inventory_image = shop_def.wield_image or "rnma_npc_rescue_inv.png",
        wield_image = shop_def.wield_image or "rnma_npc_rescue_inv.png",
        paramtype = "light",
        paramtype2 = "facedir",
        sunlight_propagates = true,
        walkable = true,
        pointable = true,
        selection_box = {
            type = "fixed",
            fixed = {-0.1, -0.5, -0.1, 0.1, 1.2, 0.1}
        },
        collision_box = {
            type = "fixed",
            fixed = {-0.1, -0.5, -0.1, 0.1, 1.2, 0.1}
        },
        on_construct = function(pos)
            rnma_shops.spawn_npc(pos, npc_name, nametag)
            minetest.get_node_timer(pos):start(respawn_interval)
        end,
        on_destruct = function(pos)
            local ent = rnma_shops.find_npc(pos, npc_name)
            if ent then
                ent.object:remove()
            end
        end,
        on_timer = function(pos)
            if not rnma_shops.find_npc(pos, npc_name) then
                rnma_shops.spawn_npc(pos, npc_name, nametag)
            end
            return true
        end,
    })

    minetest.register_lbm({
        label = "Restore " .. npc_name .. " Entities",
        name = node_name,
        nodenames = {node_name},
        run_at_every_load = true,
        action = function(pos)
            if not rnma_shops.find_npc(pos, npc_name) then
                rnma_shops.spawn_npc(pos, npc_name, nametag)
            end
        end,
    })

    mobs:register_mob(npc_name, {
        description = S(nametag),
        type = "npc",
        passive = true,
        hp_min = 20,
        hp_max = 20,
        armor = 50,
        collisionbox = {-0.35, -1.0, -0.35, 0.35, 0.8, 0.35},
        visual = "mesh",
        mesh = "mobs_character.b3d",
        textures = {
            {texture},
        },
        makes_footstep_sound = true,
        sounds = {},
        walk_velocity = 0,
        walk_chance = 0,
        run_velocity = 0,
        jump_height = 0,
        drops = {},
        water_damage = 0,
        lava_damage = 4,
        fire_damage = 4,
        light_damage = 0,
        follow = shop_def.follow or DEFAULT_NPC_FOLLOW,
        view_range = 7,
        fear_height = 3,
        animation = {
            speed_normal = 30, speed_run = 30,
            stand_start = 0, stand_end = 79,
        },

        on_rightclick = function(self, clicker)
            if not clicker or not clicker:is_player() then
                return
            end

            if mobs:protect(self, clicker) then
                return
            end

            local tool = clicker:get_wielded_item()
            local item_name = tool and tool:get_short_description() or ""
            if item_name == "" and tool then
                item_name = tool:get_name()
            end

            if rescue_rightclick and rescue_rightclick(self, clicker, "mcl_core:barrier") then
                local player_name = clicker:get_player_name()
                core.chat_send_player(
                    player_name,
                    "Thanks for the snack " .. player_name .. "! I was really craving a " .. item_name .. "!"
                )
                return
            end

            self.attack = nil
            self:set_velocity(0)
            self:set_animation("stand")

            rnma_shops.open_shop(clicker, shop_id)
        end,

        on_spawn = function(self)
            self:set_velocity(0)
            self:set_animation("stand")
            self.nametag = S(nametag)
            self.object:set_properties({
                nametag = self.nametag,
                nametag_color = "#FFFFFF"
            })
            return true
        end,
    })
end

function rnma_shops.open_shop(player, shop_id)
    local shop_def = registered_shops[shop_id]
    if not shop_def then return end

    local pname = player:get_player_name()
    local invname = MODNAME .. "_" .. shop_id .. "_" .. pname
    active_sessions[pname] = {
        shop_id = shop_id,
        invname = invname,
    }

    local input_size = shop_def.input_size or 9

    if not minetest.get_inventory({type = "detached", name = invname}) then
        local callbacks = shop_def.custom_inv_callbacks and shop_def.custom_inv_callbacks(invname, shop_def) or {
            allow_put = function(_, listname, _, stack)
                if listname ~= "main" then
                    return 0
                end
                if shop_def.get_item_reward and shop_def.get_item_reward(stack:get_name()) then
                    return stack:get_count()
                end
                return 0
            end,

            allow_move = function(_, from_list, _, to_list, _, count)
                if from_list == "output" or to_list == "output" then
                    return 0
                end
                return count
            end,

            allow_take = function(inv, listname, index, stack)
                if listname == "output" then
                    local full_stack = inv:get_stack(listname, index)
                    if stack:get_count() < full_stack:get_count() then
                        return 0
                    end
                    return full_stack:get_count()
                end
                return stack:get_count()
            end,

            on_put = function()
                update_trade_output(invname, shop_def)
            end,

            on_move = function()
                update_trade_output(invname, shop_def)
            end,

            on_take = function(inv, listname)
                if listname == "output" then
                    inv:set_list("main", {})
                    inv:set_list("output", {})
                    return
                end
                update_trade_output(invname, shop_def)
            end,
        }

        local inv = minetest.create_detached_inventory(invname, callbacks)
        inv:set_size("main", input_size)
        inv:set_size("output", 1)
    end

    local left_panel_fs = ""
    if shop_def.get_left_panel_fs then
        left_panel_fs = shop_def.get_left_panel_fs(invname, shop_def, player)
    else
        left_panel_fs =
            "label[0.5,4.45;" .. minetest.formspec_escape(shop_def.input_label or "Place items to trade:") .. "]" ..
            "listimages[rnma_square_slot_border.png;rnma_square_slot_border.png^[brighten]" ..
            "list[detached:" .. invname .. ";main;0.5,4.7;3,3;0]" ..
            "label[5.05,5.65;Reward:]" ..
            "list[detached:" .. invname .. ";output;5.0,5.95;1,1;0]" ..
            "button[0.5,8.35;3.5,0.6;trade_all;" ..
            minetest.formspec_escape(shop_def.trade_all_label or "Trade All") .. "]"
    end

    local fs = "formspec_version[6]" ..
        "size[14.1,14.5]" ..
        "box[0.2,0.2;6.7,3.8;#cfd1d2]" ..
        "label[0.4,0.55;" .. minetest.formspec_escape(shop_def.title or "Shop") .. "]" ..
        "textarea[0.4,0.9;6.3,2.9;;;" .. minetest.formspec_escape(shop_def.greeting or "") .. "]" ..
        "box[0.2,4.2;6.7,4.9;#cfd1d2]" ..
        left_panel_fs ..
        rnma_shops.get_shop_panel_fs(shop_def, 7.1, 0.2) ..
        "listimages[rnma_slot_empty.png;rnma_slot_empty.png^[brighten]" ..
        "list[current_player;main;0.3,9.4;11,4;0]" ..
        "listring[detached:" .. invname .. ";main]" ..
        "listring[current_player;main]"

    minetest.show_formspec(pname, MODNAME .. ":shop_gui", fs)
end

-- Return any leftover items in detached input back to player
local function return_detached_items(player, invname)
    local inv = minetest.get_inventory({type = "detached", name = invname})
    if inv then
        for _, stack in ipairs(inv:get_list("main")) do
            if not stack:is_empty() then
                rnma_shops.give_or_drop(player, stack)
            end
        end
        inv:set_list("main", {})
        inv:set_list("output", {})
    end
end

-- Main Shop UI receive_fields
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= MODNAME .. ":shop_gui" then
        return
    end

    local pname = player:get_player_name()
    local session = active_sessions[pname]
    if not session then
        return
    end

    local shop_def = registered_shops[session.shop_id]
    if not shop_def then
        return
    end

    -- 0. Custom left-panel fields (such as Weapon Shop repair buttons)
    if shop_def.on_custom_fields and shop_def.on_custom_fields(player, session, fields) then
        return
    end

    -- 1. Handle Trade-All button -> open generalized confirmation dialog
    if fields.trade_all and shop_def.get_item_reward then
        local inv = minetest.get_inventory({type = "detached", name = session.invname})
        if inv then
            local total = calculate_trade_total(inv, player, shop_def, true)
            if total > 0 then
                local confirm_msg = shop_def.get_confirm_message
                    and shop_def.get_confirm_message(total)
                    or ("Warning this will surrender all eligible items in your inventory(except hotbar) in exchange for " ..
                        total .. " vouchers. Are you sure?")

                rnma_shops.show_confirm_fs(pname, confirm_msg, function(p)
                    local trade_inv = minetest.get_inventory({type = "detached", name = session.invname})
                    if trade_inv then
                        local final_total = calculate_trade_total(trade_inv, p, shop_def, true)
                        if final_total > 0 then
                            trade_inv:set_list("main", {})
                            trade_inv:set_list("output", {})

                            local pinv = p:get_inventory()
                            local psize = pinv:get_size("main")
                            for idx = 13, psize do
                                local stack = pinv:get_stack("main", idx)
                                if not stack:is_empty() and shop_def.get_item_reward(stack:get_name()) then
                                    pinv:set_stack("main", idx, ItemStack(""))
                                end
                            end

                            rnma_shops.give_or_drop(p, shop_def.trade_currency .. " " .. final_total)
                        end
                    end
                end)
            else
                local empty_msg = shop_def.no_items_message or "No eligible items found to trade!"
                minetest.chat_send_player(pname, empty_msg)
            end
        end
        return
    end

    -- 2. Handle Shop Item purchases
    for i, item_def in ipairs(shop_def.shop_items or {}) do
        if fields["buy_item_" .. i] then
            local pinv = player:get_inventory()
            local cost_stack = shop_def.currency_item .. " " .. item_def.cost

            if pinv:contains_item("main", cost_stack) then
                pinv:remove_item("main", cost_stack)
                rnma_shops.give_or_drop(player, item_def.item .. " " .. item_def.count)
            else
                minetest.chat_send_player(pname, "Not enough " .. (shop_def.currency_label or "coins") .. "!")
            end
            return
        end
    end

    -- 3. Return untraded/unrepaired items when closing menu
    if fields.quit and not session.pending_confirm then
        return_detached_items(player, session.invname)
        active_sessions[pname] = nil
    end
end)

-- Shared Confirmation Dialog receive_fields
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= MODNAME .. ":confirm_dialog" then
        return
    end

    local pname = player:get_player_name()
    local session = active_sessions[pname]
    if not session then
        return
    end

    if fields.confirm_action_yes then
        if session.on_confirm_yes then
            session.on_confirm_yes(player)
        end
        session.pending_confirm = false
        session.on_confirm_yes = nil
        rnma_shops.open_shop(player, session.shop_id)
        return
    end

    if fields.confirm_action_no or fields.quit then
        session.pending_confirm = false
        session.on_confirm_yes = nil
        rnma_shops.open_shop(player, session.shop_id)
    end
end)

local modpath = minetest.get_modpath(MODNAME)
dofile(modpath .. "/rescue_shop.lua")
dofile(modpath .. "/weapon_shop.lua")
