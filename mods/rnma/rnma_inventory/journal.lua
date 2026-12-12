rnma_inventory.help_state = rnma_inventory.help_state or {}

local function get_player_help_state(name)
    if not rnma_inventory.help_state[name] then
        rnma_inventory.help_state[name] = {
            open_categories = {},
            initialized = false,
            selected_page_idx = 1,
            nav_scroll_val = 0
        }
    end
    return rnma_inventory.help_state[name]
end

local function build_help_groups(state)
    local uncategorized, category_order, category_groups = {}, {}, {}

    for i, p in ipairs(rnma_inventory.pages) do
        if p.category and p.category ~= "" then
            if not category_groups[p.category] then
                category_groups[p.category] = {main_page_idx = nil, main_page = nil, children = {}}
                table.insert(category_order, p.category)
                if not state.initialized then
                    state.open_categories[p.category] = true
                end
            end

            if p.title == p.category and not category_groups[p.category].main_page_idx then
                category_groups[p.category].main_page_idx = i
                category_groups[p.category].main_page = p
            else
                table.insert(category_groups[p.category].children, {page = p, page_idx = i})
            end
        else
            table.insert(uncategorized, {page = p, page_idx = i})
        end
    end
    state.initialized = true

    return uncategorized, category_order, category_groups
end

function rnma_inventory.show_help(player, page_idx)
    local name = player:get_player_name()
    local state = get_player_help_state(name)
    if page_idx then state.selected_page_idx = page_idx end

    local page = rnma_inventory.pages[state.selected_page_idx] or rnma_inventory.pages[1]
    if not page then return end

    if page.category and page.category ~= "" and state.open_categories[page.category] == nil then
        state.open_categories[page.category] = true
    end

    local uncategorized, category_order, category_groups = build_help_groups(state)

    -- Right content panel scroll calculations
    local scroll_height = page.scroll_height or 8
    local view_height = 7.15
    local overflow = math.max(0, scroll_height - view_height)
    local scroll_max = math.ceil(overflow * 10)
    local thumb_size = scroll_max > 0 and math.max(10, math.floor((view_height / scroll_height) * scroll_max)) or 100

    local nav_view_h, nav_w = 7.1, 3.1
    local nav_elements = ""
    local y = 0.05
    local row_h = 0.48
    local gap = 0.04

    -- Left-aligned text helper for buttons (pads right side so Luanti left-aligns cleanly)
 --[[   local function add_nav_button(btn_name, x_pos, max_width, row_y, height, is_selected, text_color, is_bold, label)
        local bg = is_selected and "#26160fdd" or "#00000000"
        local font_style = is_bold and "bold" or "normal"
        -- Size button width to text length so Luanti renders the label flush-left
        local char_w = is_bold and 0.155 or 0.14
        local fitted_w = math.max(0.5, math.min(max_width, (#label * char_w) + 0.22))
        local escaped = minetest.formspec_escape(label)

        nav_elements = nav_elements ..
            "style[" .. btn_name .. ";border=false;bgcolor=" .. bg ..
            ";bgcolor_hovered=#26160f77;bgcolor_pressed=#26160faa" ..
            ";textcolor=" .. text_color .. ";font=" .. font_style .. ";content_offset=0,0]" ..
            "button[" .. x_pos .. "," .. row_y .. ";" .. fitted_w .. "," .. height .. ";" .. btn_name .. ";" .. escaped .. "]"
    end]]

    local function add_nav_button(btn_name, x_pos, max_width, row_y, height, is_selected, text_color, is_bold, label)
        local bg = is_selected and "#26160fdd" or "#00000000"
        local font_weight = is_bold and "bold" or "normal"
        local colored_text = minetest.colorize(text_color, minetest.formspec_escape(label))

        nav_elements = nav_elements ..
            "style[" .. btn_name .. ";border=false;bgcolor=" .. bg ..
            ";bgcolor_hovered=#26160f77;bgcolor_pressed=#26160faa]" ..
            "button[" .. x_pos .. "," .. row_y .. ";" .. max_width .. "," .. height .. ";" .. btn_name .. ";]" ..
            "style_type[label;font=" .. font_weight .. "]" ..
            "label[" .. (x_pos + 0.10) .. "," .. (row_y + (height * 0.5)) .. ";" .. colored_text .. "]"
    end





    -- 1. Top-level uncategorized pages (bold orange, no boxes unless selected)
    for _, item in ipairs(uncategorized) do
        local is_sel = (item.page_idx == state.selected_page_idx)
        add_nav_button(
            "help_page_" .. item.page_idx,
            0.04,
            nav_w - 0.06,
            y,
            row_h,
            is_sel,
            "#d96b14",
            true,
            item.page.title
        )
        y = y + row_h + gap
    end

    -- 2. Categorized groups: +/- image_button on LEFT, bold category button beside it
    for cat_idx, cat in ipairs(category_order) do
        local group = category_groups[cat]
        local is_open = state.open_categories[cat] == true
        local has_children = #group.children > 0
        local is_cat_sel = (group.main_page_idx ~= nil and group.main_page_idx == state.selected_page_idx)

        if has_children then
            local tex = is_open and "rnma_inventory_help_minus.png" or "rnma_inventory_help_plus.png"
            nav_elements = nav_elements ..
                "image_button[0.06," .. (y + 0.06) .. ";0.36,0.36;" .. tex .. ";help_cat_toggle_" .. cat_idx .. ";]"
        end

        add_nav_button(
            "help_cat_open_" .. cat_idx,
            0.48,
            nav_w - 0.50,
            y,
            row_h,
            is_cat_sel,
            "#d96b14",
            true,
            cat
        )
        y = y + row_h + gap

        -- Subpages: lighter orange (#f3a25f), non-bold, indented
        if is_open then
            local sub_h = 0.44
            for _, item in ipairs(group.children) do
                local is_sub_sel = (item.page_idx == state.selected_page_idx)
                add_nav_button(
                    "help_page_" .. item.page_idx,
                    0.48,
                    nav_w - 0.50,
                    y,
                    sub_h,
                    is_sub_sel,
                    "#f3a25f",
                    false,
                    item.page.title
                )
                y = y + sub_h + gap
            end
        end
    end

    local nav_total_h = math.max(nav_view_h, y + 0.15)
    local nav_scroll_max = math.ceil(math.max(0, nav_total_h - nav_view_h) * 10)
    local nav_thumb = nav_scroll_max > 0 and math.max(10, math.floor((nav_view_h / nav_total_h) * nav_scroll_max)) or 100
    local nav_scroll = math.min(state.nav_scroll_val or 0, nav_scroll_max)

    local formspec =
        "formspec_version[6]size[16,10]" ..
        "style_type[image_button;border=false;bgimg=;bgimg_pressed=]" ..
        "image_button[0.5,0;2.2,0.8;jui_tab.png;tab_inventory;Inventory]" ..
        "image_button[2.9,0;2.2,0.8;jui_tab.png;tab_stats;Stats]" ..
        "image_button[5.3,0;2.2,0.8;jui_tab_active.png;tab_help;Help]" ..
        "image_button_exit[13.0,0.4;0.9,0.9;rnma_button_close.png;quit;;true;false;rnma_button_close.png^[brighten]" ..
        "style_type[button;border=false;bgcolor=#26160fee;bgcolor_hovered=#d96b1455;bgcolor_pressed=#d96b1488;textcolor=#f3a25f]" ..
        "button[0.95,0.92;1.68,0.42;help_expand_all;Expand All]" ..
        "button[2.72,0.92;1.68,0.42;help_collapse_all;Collapse All]" ..
        "box[0.8,1.4;3.7,7.3;#442b20aa]" ..
        "box[5.0,1.2;9.5,7.5;#442b20aa]" ..
        "scrollbaroptions[min=0;max=" .. nav_scroll_max .. ";smallstep=2;largestep=8;thumbsize=" .. nav_thumb .. "]" ..
        "scrollbar[4.12,1.5;0.28," .. nav_view_h .. ";vertical;help_nav_scroll;" .. nav_scroll .. "]" ..
        "scroll_container[0.90,1.5;" .. nav_w .. "," .. nav_view_h .. ";help_nav_scroll;vertical;0.1]" ..
        nav_elements ..
        "scroll_container_end[]" ..
        "scrollbaroptions[min=0;max=" .. scroll_max .. ";smallstep=2;largestep=10;thumbsize=" .. thumb_size .. "]" ..
        "scrollbar[14.2,1.3;0.4,7.2;vertical;help_scroll;0]" ..
        "scroll_container[5.15,1.35;8.8," .. view_height .. ";help_scroll;vertical;0.1]"

    if page.content then formspec = formspec .. page.content end

    if page.image then
        formspec = formspec ..
            "hypertext[0,0;8.7," .. scroll_height .. ";;<style color=#d96b14>" ..
            minetest.formspec_escape(page.title) .. "\n<img width=300 float=left name=" ..
            page.image .. ">\n" .. minetest.formspec_escape(page.text or "") .. "</style>]"
    elseif page.text then
        formspec = formspec ..
            "hypertext[0,0;8.7," .. scroll_height .. ";;<style color=#d96b14>" ..
            minetest.formspec_escape(page.title) .. "\n" .. minetest.formspec_escape(page.text) .. "</style>]"
    end

    formspec = formspec .. "scroll_container_end[]"
    minetest.show_formspec(name, "rnma_inventory:main", formspec)
end

function rnma_inventory.handle_help_fields(player, fields)
    local name = player:get_player_name()
    local state = get_player_help_state(name)

    if fields.help_nav_scroll then
        local ev = minetest.explode_scrollbar_event(fields.help_nav_scroll)
        if ev and ev.value then state.nav_scroll_val = ev.value end
    end

    local _, category_order, category_groups = build_help_groups(state)

    if fields.help_expand_all then
        for _, cat in ipairs(category_order) do state.open_categories[cat] = true end
        rnma_inventory.show_help(player)
        return true
    end

    if fields.help_collapse_all then
        for _, cat in ipairs(category_order) do state.open_categories[cat] = false end
        state.nav_scroll_val = 0
        rnma_inventory.show_help(player)
        return true
    end

    for field_name, _ in pairs(fields) do
        local p_idx = field_name:match("^help_page_(%d+)$")
        if p_idx then
            rnma_inventory.show_help(player, tonumber(p_idx))
            return true
        end

        local t_idx = field_name:match("^help_cat_toggle_(%d+)$")
        if t_idx then
            local cat = category_order[tonumber(t_idx)]
            if cat then
                state.open_categories[cat] = not state.open_categories[cat]
                rnma_inventory.show_help(player)
                return true
            end
        end

        local c_idx = field_name:match("^help_cat_open_(%d+)$")
        if c_idx then
            local cat = category_order[tonumber(c_idx)]
            local group = cat and category_groups[cat]
            if group then
                if group.main_page_idx then
                    rnma_inventory.show_help(player, group.main_page_idx)
                else
                    state.open_categories[cat] = not state.open_categories[cat]
                    if state.open_categories[cat] and group.children[1] then
                        state.selected_page_idx = group.children[1].page_idx
                    end
                    rnma_inventory.show_help(player)
                end
                return true
            end
        end
    end
    return false
end
minetest.register_on_player_receive_fields(function(player, formname, fields)
if formname ~= "rnma_inventory:main" and formname ~= "" then return end
rnma_inventory.handle_help_fields(player, fields)
end)
local mp = minetest.get_modpath(minetest.get_current_modname())
dofile(mp .. "/logs.lua")