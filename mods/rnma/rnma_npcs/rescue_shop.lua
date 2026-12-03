local MODNAME = rnma_shops.modname

rescued_animal_types = {
    {id = "chicken", points = 10, vouchers = 3},
    {id = "cow", points = 10, vouchers = 3},
    {id = "polar_bear", points = 15, vouchers = 8},
}

local rescue_trade_lookup = {}
for _, def in ipairs(rescued_animal_types) do
    rescue_trade_lookup["rnma_entities:" .. def.id] = def.vouchers
    rescue_trade_lookup["rnma_entities:" .. def.id .. "_set"] = def.vouchers
    rescue_trade_lookup["rnma_npcs:" .. def.id] = def.vouchers
    rescue_trade_lookup["rnma_npcs:" .. def.id .. "_set"] = def.vouchers
end

local function get_rescue_reward(itemname)
    if rescue_trade_lookup[itemname] then
        return rescue_trade_lookup[itemname]
    end
    for _, def in ipairs(rescued_animal_types) do
        if itemname:sub(-(#def.id + 1)) == ":" .. def.id
            or itemname:sub(-(#def.id + 5)) == "_" .. def.id .. "_set" then
            return def.vouchers
        end
    end
    if minetest.get_item_group(itemname, "rescued_animals") > 0 then
        return 3
    end
    return nil
end

rnma_shops.register_shop("rescue", {
    npc_name = "rnma_npcs:rescue_npc",
    node_name = MODNAME .. ":npc_rescue",
    node_description = "Npc Rescue Shop",
    wield_image = "rnma_npc_rescue_inv.png",
    nametag = "Rescue Shop",
    entity_texture = "npc_1.png",
    title = "Rescue Shop",
    greeting = "Hi. I run a local sanctuary and can take any rescues you dont have room for to it! I will need the carriers though but will give you vouchers so you can get more!",
    input_label = "Place rescued animals here:",
    trade_all_label = "Surrender All Animals",
    no_items_message = "No rescued animals found in the trade slots or your backpack!",
    get_confirm_message = function(voucher_count)
        return "Warning this will surrender all rescued animals in your inventory(except hotbar) in exchange for " ..
            voucher_count .. " vouchers. Are you sure?"
    end,
    trade_currency = "rnma_npcs:voucher",
    currency_item = "rnma_npcs:voucher",
    currency_label = "voucher(s)",
    get_item_reward = get_rescue_reward,
    shop_items = {
        {
            item = "rnma_entities:animal_carrier",
            description = "Animal Carrier",
            count = 1,
            cost = 1,
        },
        {
            item = "mobs:nametag",
            description = "Name Tag",
            count = 1,
            cost = 5,
        },
        {
            item = "mobs:saddle",
            description = "Saddle",
            count = 1,
            cost = 25,
        },
        {
            item = "mobs:protector",
            description = "Protector Rune",
            count = 1,
            cost = 30,
        },
        {
            item = "mobs:protector2",
            description = "Protector Rune II",
            count = 1,
            cost = 50,
        },
    },
})
