local char_data = {
    hp = 0, maxhp = 1,
    mana = 0, maxmana = 1,
    moves = 0, maxmoves = 1,
    level = 0, tnl = 0,
    exp = 0, enl = 0,
}

local current_room = {
    name = "Unknown",
    exits = {}
}

blight.status_height(5)

plugin.load("mapper")

local my_map = Mapper.create("zeb") 

my_map:save(
    "/home/daz/",
    "." .. os.date("%Y-%m-%d_%H:%M"))

gmcp_subscribers = {}

function parse_room_id(id)
    local s = tostring(id)
    local area_id = tonumber(s:sub(1, 3))
    local z = tonumber(s:sub(4, 6))
    local y = tonumber(s:sub(7, 9))
    local x = tonumber(s:sub(10, 12))
    
    return x, y, z, area_id
end

function update_map_from_gmcp(data)
    local room_id = data.num
    local room_name = data.name
    local zone_name = data.zone
    
    local x, y, z, area_code = parse_room_id(room_id)

    local area = my_map:get_area(zone_name)
    
    -- 2. If it's nil, we use the plugin's own add_area but force the reference
    if area == nil then
        my_map:add_area(zone_name)
        area = my_map:get_area(zone_name)
        blight.output("Area created and retrieved: " .. zone_name)
    end

    -- my_map:save("/home/daz/zeb.map")

end

local function get_color_code(percent)
    if percent > 0.50 then
        return "\27[32m" -- Green
    elseif percent > 0.20 then
        return "\27[33m" -- Yellow
    else
        return "\27[31m" -- Red
    -- Note: \27[0m resets the color to default
    end
end

local function format_exits(exits_table)
    if not exits_table then return "None" end
    local exit_list = {}
    -- Common directions to check for in order
    local directions = {"n", "s", "e", "w", "u", "d", "ne", "nw", "se", "sw"}
    
    for _, dir in ipairs(directions) do
        if exits_table[dir] then
            table.insert(exit_list, dir:upper())
        end
    end
    
    -- Catch any non-standard exits (like 'out' or 'enter')
    for dir, _ in pairs(exits_table) do
        local is_standard = false
        for _, std in ipairs(directions) do
            if dir == std then is_standard = true break end
        end
        if not is_standard then table.insert(exit_list, dir) end
    end

    return "[ " .. table.concat(exit_list, " ") .. " ]"
end



local function make_bar(current, max, width)
    -- Ensure we don't divide by zero and clamp the ratio
    local ratio = (max > 0) and (current / max) or 0
    local percent = math.min(math.max(ratio, 0), 1)
    
    local filled_len = math.floor(percent * width)
    local empty_len = width - filled_len
    
    local color = get_color_code(percent)
    local reset = "\27[0m"
    
    -- Construct the bar with the color wrapping only the 'filled' part
    local filled_str = color .. string.rep("■", filled_len) .. reset
    local empty_str = string.rep(" ", empty_len)
    
    return "[" .. filled_str .. empty_str .. "]"
end

local function render_status()
    local hp_pct = math.floor((char_data.hp / char_data.maxhp) * 100)
    local mana_pct = math.floor((char_data.mana / char_data.maxmana) * 100)

    local hp_bar = make_bar(char_data.hp, char_data.maxhp, 30)
    local mana_bar = make_bar(char_data.mana, char_data.maxmana, 30)
    local xp_bar = make_bar(char_data.exp, char_data.enl, 30)
    
    blight.status_line(1, string.format("HP:   %s %d/%d (%d%%)", 
        hp_bar, char_data.hp, char_data.maxhp, hp_pct))
    blight.status_line(2, string.format("SP:   %s %d/%d (%d%%)",
        mana_bar, char_data.mana, char_data.maxmana, mana_pct))
    
    blight.status_line(3, string.format("XP:   %s %d/%d Level: %d (Spare: %d)", 
        xp_bar, char_data.exp, char_data.enl, char_data.level, char_data.exp - char_data.tnl))

    local exits_str = format_exits(current_room.exits)
    blight.status_line(4, "\27[33mExits: " .. exits_str .. "\27[32m =========== \27[36mRoom:  " .. current_room.name .. "\27[0m")

end

function register_gmcp_func(event, callback)
    if not gmcp_subscribers[event] then
        gmcp_subscribers[event] = {}
    end
    table.insert(gmcp_subscribers[event], callback)
end

register_gmcp_func("room.info", function (data)
    -- blight.output("Received GMCP room data: " .. json.encode(data))
    update_map_from_gmcp(data)
    if data.name then current_room.name = data.name end
    if data.exits then current_room.exits = data.exits end
    render_status()
end)

register_gmcp_func("char.vitals", function (data)
    if data.hp then char_data.hp = data.hp end
    if data.mana then char_data.mana = data.mana end
    if data.moves then char_data.moves = data.moves end
    render_status()
end)

register_gmcp_func("char.maxstats", function (data)
    if data.maxhp then char_data.maxhp = data.maxhp end
    if data.maxmana then char_data.maxmana = data.maxmana end
    if data.maxmoves then char_data.maxmoves = data.maxmoves end
    render_status()
end)

register_gmcp_func("char.status", function (data)
    if data.level then char_data.level = data.level end
    if data.tnl then char_data.tnl = data.tnl end
    if data.exp then char_data.exp = data.exp end
    if data.enl then char_data.enl = data.enl end
    render_status()
end)

blight.output("Loading GMCP module")
gmcp.echo(false)

gmcp.on_ready(function ()
    blight.output("Registering GMCP")    
    -- Extract unique GMCP categories from subscribed events
    local categories = {}
    for event, _ in pairs(gmcp_subscribers) do
        local category = event:match("^([^.]+)")
        if category and not categories[category] then
            categories[category] = true
            gmcp.register(category)
            blight.output("Registered GMCP category: " .. category)
        end
    end
    
    -- Dynamically register GMCP receivers for all subscribed events
    for event, callbacks in pairs(gmcp_subscribers) do
        gmcp.receive(event, function (data)
            local obj = json.decode(data)
            -- Call all registered subscribers for this event
            for _, callback in ipairs(callbacks) do
                callback(obj)
            end
        end)
    end
end)

