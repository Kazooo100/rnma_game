rnma_inventory={pages={},stats={}}
local mp=minetest.get_modpath(minetest.get_current_modname())

function rnma_inventory.register_page(def) table.insert(rnma_inventory.pages,def) end

dofile(mp..'/inventory.lua')
dofile(mp..'/stats.lua')
dofile(mp..'/journal.lua')
dofile(mp..'/settings.lua')

-- Override mcl_inventory's formspec updater so survival players always get rnma_inventory
if mcl_inventory and mcl_inventory.update_inventory_formspec then
    local old_update = mcl_inventory.update_inventory_formspec
    function mcl_inventory.update_inventory_formspec(player)
        if rnma_inventory.is_survival(player) then
            rnma_inventory.apply_inventory(player)
            return
        end
        return old_update(player)
    end
end

-- Update inventory formspec when a player switches gamemodes (e.g. /gamemode survival)
if mcl_gamemode and mcl_gamemode.register_on_gamemode_change then
    mcl_gamemode.register_on_gamemode_change(function(player, old_gamemode, new_gamemode)
        minetest.after(0, function()
            if player and player:is_player() then
                if new_gamemode == "survival" then
                    rnma_inventory.apply_inventory(player)
                elseif mcl_inventory and mcl_inventory.update_inventory_formspec then
                    mcl_inventory.update_inventory_formspec(player)
                end
            end
        end)
    end)
end

minetest.register_on_joinplayer(function(player)
    local inv=player:get_inventory()
    inv:set_size('main', 44)
    player:hud_set_hotbar_itemcount(12)
    minetest.after(0.1, function()
        rnma_inventory.apply_inventory(player)
    end)
end)

minetest.register_chatcommand('journal',{func=function(name) rnma_inventory.show_inventory(minetest.get_player_by_name(name)) end})

minetest.register_on_player_receive_fields(function(player,formname,fields)
    -- "" is the formname sent when pressing the default Inventory key
    if formname ~= 'rnma_inventory:main' and formname ~= '' then return end
    if fields.tab_inventory then return rnma_inventory.show_inventory(player) end
    if fields.tab_stats then return rnma_inventory.show_stats(player) end
    if fields.tab_help then return rnma_inventory.show_help(player,1) end
    if fields.settings then return rnma_inventory.show_settings(player) end
    if fields.hanger and mcl_skins and mcl_skins.show_formspec then return mcl_skins.show_formspec(player) end
    if fields.help_topics then local e=minetest.explode_textlist_event(fields.help_topics); if e.type=='CHG' then return rnma_inventory.show_help(player,e.index) end end
end)
