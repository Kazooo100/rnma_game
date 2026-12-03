local MODNAME = rnma_shops.modname
local REPAIR_CURRENCY = "rnma_npcs:voucher"

-- Max voucher cost when an item is nearly broken (wear ~ 65535)
local function get_max_tier_cost(item_name)
    if item_name:find("netherite") then
        return 6
    elseif item_name:find("diamond") then
        return 5
    elseif item_name:find("gold") then
        return 4
    elseif item_name:find("iron") or item_name:find("copper") or item_name:find("chain") then
        return 3
    end
    return 2
end

-- Scales voucher cost by wear ratio (1 voucher for light wear up to max tier cost)
local function get_tool_repair_cost(stack)
    if stack:is_empty() then
        return 0
    end
    local wear = stack:get_wear()
    if wear <= 0 then
        return 0
    end

    local max_cost = get_max_tier_cost(stack:get_name())
    local wear_ratio = wear / 65535
    return math.max(1, math.ceil(wear_ratio * max_cost))
end

-- Calculates repair cost for items in the 1x3 detached repair slots
local function calculate_slots_repair_cost(inv)
    local total_cost = 0
    if not inv then return 0 end

    for _, stack in ipairs(inv:get_list("main")) do
        total_cost = total_cost + get_tool_repair_cost(stack)
    end
    return total_cost
end

-- Calculates total repair cost across 1x3 slots, player main inventory (incl. hotbar), and mcl armor slots
local function calculate_all_repair_cost(inv, player)
    local total_cost = calculate_slots_repair_cost(inv)
    if not player then return total_cost end

    local pinv = player:get_inventory()
    for _, listname in ipairs({"main", "armor"}) do
        local list = pinv:get_list(listname)
        if list then
            for _, stack in ipairs(list) do
                total_cost = total_cost + get_tool_repair_cost(stack)
            end
        end
    end

    return total_cost
end

-- Left-hand repair GUI with two item_image_button previews (Repair Slots & Repair All)
local function get_weapon_repair_left_fs(invname, _, player)
    local inv = minetest.get_inventory({type = "detached", name = invname})
    local slots_cost = calculate_slots_repair_cost(inv)
    local all_cost = calculate_all_repair_cost(inv, player)

    local slots_label = slots_cost > 0 and tostring(slots_cost) or ""
    local all_label = all_cost > 0 and tostring(all_cost) or ""

    return
        "listimages[rnma_square_slot_border.png;rnma_square_slot_border.png^[brighten]" ..
        "list[detached:" .. invname .. ";main;0.7,4.9;1,3;0]" ..
        -- Top preview button: repairs items in the 1x3 slots
        "label[4.15,4.7;Repair Slots Cost:]" ..
        "item_image_button[4.3,5.05;1,1;" .. REPAIR_CURRENCY .. ";repair_slots;" .. slots_label .. "]" ..
        "tooltip[repair_slots;Click to repair gear in the 3 slots for " .. slots_cost .. " voucher(s)]" ..
        -- Bottom preview button: repairs everything (slots + inventory + hotbar + armor) with confirmation
        "label[4.2,6.45;Repair All Cost:]" ..
        "item_image_button[4.3,6.8;1,1;" .. REPAIR_CURRENCY .. ";repair_all_prompt;" .. all_label .. "]" ..
        "tooltip[repair_all_prompt;Click to repair all damaged gear (slots, inventory, hotbar, armor) for " .. all_cost .. " voucher(s)]"
end

-- Detached inventory callbacks for the 1x3 repair slots
local function get_weapon_repair_inv_callbacks(invname)
    return {
        allow_put = function(_, listname, _, stack)
            if listname ~= "main" then
                return 0
            end
            if get_tool_repair_cost(stack) > 0 then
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

        allow_take = function(_, _, _, stack)
            return stack:get_count()
        end,

        on_put = function(_, _, _, _, player)
            if player and player:is_player() then
                rnma_shops.open_shop(player, "weapon")
            end
        end,

        on_move = function(_, _, _, _, _, _, player)
            if player and player:is_player() then
                rnma_shops.open_shop(player, "weapon")
            end
        end,

        on_take = function(_, _, _, _, player)
            if player and player:is_player() then
                rnma_shops.open_shop(player, "weapon")
            end
        end,
    }
end

-- Executes full repair across slots, main inventory, hotbar, and mcl armor slots
local function execute_repair_all(player, invname)
    local pname = player:get_player_name()
    local inv = minetest.get_inventory({type = "detached", name = invname})
    local total_cost = calculate_all_repair_cost(inv, player)

    if total_cost <= 0 then
        minetest.chat_send_player(pname, "No damaged gear found to repair!")
        return
    end

    local pinv = player:get_inventory()
    local req_str = REPAIR_CURRENCY .. " " .. total_cost
    if not pinv:contains_item("main", req_str) then
        minetest.chat_send_player(pname, "Not enough vouchers! Need " .. total_cost .. " voucher(s).")
        return
    end

    pinv:remove_item("main", req_str)

    if inv then
        for _, stack in ipairs(inv:get_list("main")) do
            if not stack:is_empty() then
                stack:set_wear(0)
                rnma_shops.give_or_drop(player, stack)
            end
        end
        inv:set_list("main", {})
        inv:set_list("output", {})
    end

    for _, listname in ipairs({"main", "armor"}) do
        local list = pinv:get_list(listname)
        if list then
            for idx, stack in ipairs(list) do
                if not stack:is_empty() and stack:get_wear() > 0 then
                    stack:set_wear(0)
                    pinv:set_stack(listname, idx, stack)
                end
            end
        end
    end

    if mcl_armor and mcl_armor.update then
        mcl_armor.update(player)
    end

    minetest.chat_send_player(pname, "Repaired all your gear for " .. total_cost .. " voucher(s)!")
end

-- Handles clicking either the top "Repair Slots" button or bottom "Repair All" button
local function handle_weapon_repair_fields(player, session, fields)
    local pname = player:get_player_name()
    local inv = minetest.get_inventory({type = "detached", name = session.invname})

    if fields.repair_slots then
        if not inv then return true end
        local cost = calculate_slots_repair_cost(inv)
        if cost <= 0 then
            minetest.chat_send_player(pname, "Place damaged gear in the repair slots first!")
            return true
        end

        local pinv = player:get_inventory()
        local req_str = REPAIR_CURRENCY .. " " .. cost
        if not pinv:contains_item("main", req_str) then
            minetest.chat_send_player(pname, "Not enough vouchers! Need " .. cost .. " voucher(s).")
            return true
        end

        pinv:remove_item("main", req_str)
        for _, stack in ipairs(inv:get_list("main")) do
            if not stack:is_empty() then
                stack:set_wear(0)
                rnma_shops.give_or_drop(player, stack)
            end
        end

        inv:set_list("main", {})
        inv:set_list("output", {})
        minetest.chat_send_player(pname, "Repaired placed gear for " .. cost .. " voucher(s)!")
        rnma_shops.open_shop(player, "weapon")
        return true
    end

    if fields.repair_all_prompt then
        local total_cost = calculate_all_repair_cost(inv, player)
        if total_cost <= 0 then
            minetest.chat_send_player(pname, "No damaged gear found in your slots, inventory, hotbar, or armor!")
            return true
        end

        local msg = "Warning: This will repair all damaged gear in your inventory, hotbar, armor slots, and repair slots for " ..
            total_cost .. " voucher(s). Are you sure?"

        rnma_shops.show_confirm_fs(pname, msg, function(p)
            execute_repair_all(p, session.invname)
        end)
        return true
    end

    return false
end

local weapon_shop_items = {
    -- Swords & Weapons
    {item = "mcl_tools:sword_wood", description = "Wooden Sword", count = 1, cost = 3},
    {item = "mcl_tools:sword_stone", description = "Stone Sword", count = 1, cost = 5},
    {item = "mcl_tools:sword_copper", description = "Copper Sword", count = 1, cost = 10},
    {item = "mcl_tools:sword_iron", description = "Iron Sword", count = 1, cost = 15},
    {item = "mcl_tools:sword_gold", description = "Golden Sword", count = 1, cost = 30},
    {item = "mcl_tools:sword_diamond", description = "Diamond Sword", count = 1, cost = 75},
    {item = "mcl_tools:sword_netherite", description = "Netherite Sword", count = 1, cost = 100},
    {item = "mcl_bows:arrow", description = "16 Arrows", count = 16, cost = 1},
    {item = "mcl_bows:bow", description = "Bow", count = 1, cost = 15},
    {item = "mcl_bows:crossbow", description = "Crossbow", count = 1, cost = 20},
    {item = "mcl_tridents:trident", description = "Trident", count = 1, cost = 50},
    {item = "mcl_tools:mace", description = "Mace", count = 1, cost = 50},
    {item = "mcl_shields:shield", description = "Shield", count = 1, cost = 25},

    -- Chainmail Armor
    {item = "mcl_armor:helmet_chain", description = "Chainmail Helmet", count = 1, cost = 10},
    {item = "mcl_armor:chestplate_chain", description = "Chainmail Chestplate", count = 1, cost = 16},
    {item = "mcl_armor:leggings_chain", description = "Chainmail Leggings", count = 1, cost = 14},
    {item = "mcl_armor:boots_chain", description = "Chainmail Boots", count = 1, cost = 8},

    -- Copper Armor
    {item = "mcl_armor:helmet_copper", description = "Copper Helmet", count = 1, cost = 10},
    {item = "mcl_armor:chestplate_copper", description = "Copper Chestplate", count = 1, cost = 16},
    {item = "mcl_armor:leggings_copper", description = "Copper Leggings", count = 1, cost = 14},
    {item = "mcl_armor:boots_copper", description = "Copper Boots", count = 1, cost = 8},

    -- Iron Armor
    {item = "mcl_armor:helmet_iron", description = "Iron Helmet", count = 1, cost = 15},
    {item = "mcl_armor:chestplate_iron", description = "Iron Chestplate", count = 1, cost = 24},
    {item = "mcl_armor:leggings_iron", description = "Iron Leggings", count = 1, cost = 21},
    {item = "mcl_armor:boots_iron", description = "Iron Boots", count = 1, cost = 12},

    -- Golden Armor
    {item = "mcl_armor:helmet_gold", description = "Golden Helmet", count = 1, cost = 25},
    {item = "mcl_armor:chestplate_gold", description = "Golden Chestplate", count = 1, cost = 40},
    {item = "mcl_armor:leggings_gold", description = "Golden Leggings", count = 1, cost = 35},
    {item = "mcl_armor:boots_gold", description = "Golden Boots", count = 1, cost = 20},

    -- Diamond Armor
    {item = "mcl_armor:helmet_diamond", description = "Diamond Helmet", count = 1, cost = 60},
    {item = "mcl_armor:chestplate_diamond", description = "Diamond Chestplate", count = 1, cost = 95},
    {item = "mcl_armor:leggings_diamond", description = "Diamond Leggings", count = 1, cost = 85},
    {item = "mcl_armor:boots_diamond", description = "Diamond Boots", count = 1, cost = 50},

    -- Netherite Armor
    {item = "mcl_armor:helmet_netherite", description = "Netherite Helmet", count = 1, cost = 80},
    {item = "mcl_armor:chestplate_netherite", description = "Netherite Chestplate", count = 1, cost = 125},
    {item = "mcl_armor:leggings_netherite", description = "Netherite Leggings", count = 1, cost = 110},
    {item = "mcl_armor:boots_netherite", description = "Netherite Boots", count = 1, cost = 70},
}

rnma_shops.register_shop("weapon", {
    npc_name = "rnma_npcs:weapon_npc",
    node_name = MODNAME .. ":npc_weapon",
    node_description = "Weapon/Tool Shop NPC",
    wield_image = "rnma_npc_weapon_inv.png",
    nametag = "Weapon/Tool Shop",
    entity_texture = "npc_10.png",
    title = "Weapon/Tool Shop",
    greeting = "Hi. I can repair your weapons/tools for vouchers! I also sell weapons for coins.",
    currency_item = "rnma_npcs:coin",
    currency_label = "coin(s)",
    input_size = 3,
    get_left_panel_fs = get_weapon_repair_left_fs,
    custom_inv_callbacks = get_weapon_repair_inv_callbacks,
    on_custom_fields = handle_weapon_repair_fields,
    shop_items = weapon_shop_items,
})
