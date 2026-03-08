local ui = {}

local function get_color_code(percent)
    if percent > 0.50 then return "\27[32m"
    elseif percent > 0.20 then return "\27[33m"
    else return "\27[31m" end
end

function ui.format_exits(exits_table)
    if not exits_table then return "None" end
    local exit_list = {}
    local directions = {"n", "s", "e", "w", "u", "d", "ne", "nw", "se", "sw"}
    
    for _, dir in ipairs(directions) do
        if exits_table[dir] then table.insert(exit_list, dir:upper()) end
    end
    
    for dir, _ in pairs(exits_table) do
        local is_standard = false
        for _, std in ipairs(directions) do
            if dir == std then is_standard = true break end
        end
        if not is_standard then table.insert(exit_list, dir) end
    end
    return "[ " .. table.concat(exit_list, " ") .. " ]"
end

function ui.make_bar(current, max, width)
    local ratio = (max > 0) and (current / max) or 0
    local percent = math.min(math.max(ratio, 0), 1)
    local filled_len = math.floor(percent * width)
    local empty_len = width - filled_len
    local color = get_color_code(percent)
    
    return "[" .. color .. string.rep("■", filled_len) .. "\27[0m" .. string.rep(" ", empty_len) .. "]"
end

function ui.render_status(char_data, current_room)
    local hp_pct = math.floor((char_data.hp / char_data.maxhp) * 100)
    local hp_bar = ui.make_bar(char_data.hp, char_data.maxhp, 30)
    local mana_pct = math.floor((char_data.mana / char_data.maxmana) * 100)
    local mana_bar = ui.make_bar(char_data.mana, char_data.maxmana, 30)
    local xp_bar = ui.make_bar(char_data.exp, char_data.enl, 30)

    local spare_xp = char_data.exp - char_data.tnl

    blight.status_line(0, string.format("[ %s - %s %s ]", char_data.name, char_data.race, char_data.class))
    blight.status_line(1, string.format("HP:  %s %d/%d (%d%%)", hp_bar, char_data.hp, char_data.maxhp, hp_pct))
    blight.status_line(2, string.format("SP:  %s %d/%d (%d%%)", mana_bar, char_data.mana, char_data.maxmana, mana_pct))
    blight.status_line(3, string.format("XP:  %s %d/%d Level: %d (Spare: %d)", xp_bar, char_data.exp, char_data.enl, char_data.level, spare_xp))

    local exits_str = ui.format_exits(current_room.exits)
    blight.status_line(4, "\27[33mExits: " .. exits_str .. "\27[32m ===== \27[36mRoom: " .. current_room.name .. "\27[0m")
end

return ui