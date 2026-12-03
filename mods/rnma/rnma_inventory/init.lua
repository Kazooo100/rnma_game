rnma_inventory = {pages = {}, stats = {}}
local mp = minetest.get_modpath(minetest.get_current_modname())

function rnma_inventory.register_page(def)
    table.insert(rnma_inventory.pages, def)
end

dofile(mp .. '/inventory.lua')
dofile(mp .. '/stats.lua')
dofile(mp .. '/journal.lua')
dofile(mp .. '/settings.lua')

-- Override mcl_inventory formspec builders and updaters
if mcl_inventory then
    if mcl_inventory.build_survival_formspec then
        local old_build_survival = mcl_inventory.build_survival_formspec
        function mcl_inventory.build_survival_formspec(player)
            if rnma_inventory.is_survival(player) then
                return rnma_inventory.get_inventory_formspec(player)
            end
            return old_build_survival(player)
        end
    end

    if mcl_inventory.update_inventory_formspec then
        local old_update = mcl_inventory.update_inventory_formspec
        function mcl_inventory.update_inventory_formspec(player)
            if rnma_inventory.is_survival(player) then
                rnma_inventory.apply_inventory(player)
                return
            end
            return old_update(player)
        end
    end

    if mcl_inventory.update_inventory then
        local old_update_inv = mcl_inventory.update_inventory
        function mcl_inventory.update_inventory(player)
            if rnma_inventory.is_survival(player) then
                rnma_inventory.apply_inventory(player)
                return
            end
            return old_update_inv(player)
        end
    end
end

-- Wrap player:set_inventory_formspec so other mcl_* mods cannot revert it in Survival
local function hook_player_metatable(player)
    local mt = getmetatable(player)
    if mt and not mt._rnma_hooked then
        mt._rnma_hooked = true
        local orig_set_inv_fs = mt.set_inventory_formspec
        mt.set_inventory_formspec = function(self, fs)
            if self and self:is_player() and rnma_inventory.is_survival(self) then
                local custom_fs = rnma_inventory.get_inventory_formspec(self)
                return orig_set_inv_fs(self, custom_fs)
            end
            return orig_set_inv_fs(self, fs)
        end
    end
end

-- Helper to apply both the 12-slot hotbar textures and survival inventory
local function setup_player_ui(player)
    if not player or not player:is_player() then return end

    local inv = player:get_inventory()
    inv:set_size('main', 44)
    player:hud_set_hotbar_itemcount(12)
    player:hud_set_hotbar_image("rnma_hotbar.png")
    player:hud_set_hotbar_selected_image("rnma_hotbar_selected.png")

    rnma_inventory.apply_inventory(player)
end

-- Update inventory formspec when a player switches gamemodes
if mcl_gamemode and mcl_gamemode.register_on_gamemode_change then
    mcl_gamemode.register_on_gamemode_change(function(player, old_gamemode, new_gamemode)
        minetest.after(0, function()
            if player and player:is_player() then
                setup_player_ui(player)
                if new_gamemode ~= "survival" and mcl_inventory and mcl_inventory.update_inventory_formspec then
                    mcl_inventory.update_inventory_formspec(player)
                end
            end
        end)
    end)
end

minetest.register_on_joinplayer(function(player)
    hook_player_metatable(player)
    setup_player_ui(player)

    -- Re-run after mcl_gamemode and mcl_inventory finish their initial join callbacks
    minetest.after(0.2, function()
        if not player or not player:is_player() then return end
        if mcl_gamemode and mcl_gamemode.get_gamemode and mcl_gamemode.set_gamemode then
            local current_gm = mcl_gamemode.get_gamemode(player)
            if current_gm == "survival" then
                mcl_gamemode.set_gamemode(player, "survival")
            end
        end
        setup_player_ui(player)
    end)
end)

minetest.register_on_respawnplayer(function(player)
    minetest.after(0.1, function()
        setup_player_ui(player)
    end)
end)

minetest.register_chatcommand('journal', {
    func = function(name)
        rnma_inventory.show_inventory(minetest.get_player_by_name(name))
    end
})

minetest.register_on_player_receive_fields(function(player, formname, fields)
    -- "" is the formname sent when pressing the default Inventory key
    if formname ~= 'rnma_inventory:main' and formname ~= '' then return end
    if fields.tab_inventory then return rnma_inventory.show_inventory(player) end
    if fields.tab_stats then return rnma_inventory.show_stats(player) end
    if fields.tab_help then return rnma_inventory.show_help(player, 1) end
    if fields.settings then return rnma_inventory.show_settings(player) end
    if fields.hanger and mcl_skins and mcl_skins.show_formspec then return mcl_skins.show_formspec(player) end
    if fields.help_topics then
        local e = minetest.explode_textlist_event(fields.help_topics)
        if e.type == 'CHG' then return rnma_inventory.show_help(player, e.index) end
    end
end)

core.register_on_mods_loaded(function()
    local empty_caps = {
        full_punch_interval = 0.25,
        max_drop_level = 0,
        groupcaps = {},
        damage_groups = { fleshy = 1 },
    }

    -- 1. Override the fallback empty hand
    if core.registered_items[""] then
        core.override_item("", {
            tool_capabilities = empty_caps,
        }, {"_mcl_diggroups"})
    end

    -- 2. Override all registered survival mcl_meshhand nodes
    for name, def in pairs(core.registered_items) do
        if name:sub(1, 13) == "mcl_meshhand:" then
            local is_creative = def.tool_capabilities
                and def.tool_capabilities.groupcaps
                and def.tool_capabilities.groupcaps.creative_breakable

            if not is_creative then
                core.override_item(name, {
                    tool_capabilities = empty_caps,
                }, {"_mcl_diggroups"})
            end
        end
    end

    if mcl_meshhand and mcl_meshhand.survival_hand_tool_caps then
        mcl_meshhand.survival_hand_tool_caps.groupcaps = {}
    end

    -- 3. Remove dig_immediate from specific nodes while keeping other groups intact
    local function remove_dig_immediate(itemname)
        local def = core.registered_items[itemname]
        if def and def.groups then
            local new_groups = table.copy(def.groups)
            new_groups.dig_immediate = nil
            core.override_item(itemname, {
                groups = new_groups
            })
        end
    end

    local no_instant_break = {
        "mcl_torches:torch",
        "mcl_torches:torch_wall",
        "mcl_trees:sapling_dark_oak",
        "mcl_core:darksapling", -- Fallback for older Mineclonia versions
        "mcl_redstone:redstone",
    }

    for _, itemname in ipairs(no_instant_break) do
        remove_dig_immediate(itemname)
    end

    -- Also catch all placed redstone wire power-level nodes (wire_0 to wire_15, etc.)
    for name, _ in pairs(core.registered_nodes) do
        if name:sub(1, 18) == "mcl_redstone:wire_" then
            remove_dig_immediate(name)
        end
    end
end)


--[[core.override_item("mcl_throwing:egg", {
	--groups = {redstone_wire = 1, dig_immediate = 3, attached_node = 1, dig_by_water = 1, destroy_by_lava_flow=1, dig_by_piston = 1, unsticky = 1, craftitem = 1, not_in_creative_inventory = wire ~= 0 and 1 or 0},
	--groups = {redstone_wire = 1, attached_node = 1, dig_by_water = 1, destroy_by_lava_flow=1, dig_by_piston = 1, unsticky = 1, craftitem = 1, not_in_creative_inventory = wire ~= 0 and 1 or 0},
	on_place = mcl_throwing.get_player_throw_function("mcl_throwing:snowball_entity"),
	on_secondary_use = mcl_throwing.get_player_throw_function("mcl_throwing:snowball_entity"),
	_on_dispense = mcl_throwing.dispense_function,
	

}, {"_mcl_diggroups"})]]

--core.override_item("mcl_throwing:egg", {},{"on_place","on_secondary_use","_on_dispense"})