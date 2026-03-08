package.loaded["highlights"] = nil
package.loaded["filters"] = nil
package.loaded["triggers"] = nil
package.loaded["mapping"] = nil

local state = require("data")
local ui = require("ui")
local mapping = require("mapping")
local colours = require("colours")
local filters = require("filters")
local highlights = require("highlights")
local custom_triggers = require("triggers")

blight.status_height(5)
gmcp_subscribers = {}

local function render()
    ui.render_status(state.char_data, state.current_room)
end

function register_gmcp_func(event, callback)
    if not gmcp_subscribers[event] then gmcp_subscribers[event] = {} end
    table.insert(gmcp_subscribers[event], callback)
end

-- Subscriptions
register_gmcp_func("Room.Info", function (data)
    if data.name then state.current_room.name = data.name end
    if data.exits then state.current_room.exits = data.exits end
    if data.area then state.current_room.area = data.area end
    if data.coords then state.current_room.coords = data.coords end 
    if data.num then state.current_room.num = data.num end
    mapping.update_map_from_gmcp(data)
    mapping.save()
    render()
end)

register_gmcp_func("Char.Vitals", function (data)
    if data.hp then state.char_data.hp = data.hp end
    if data.fp then state.char_data.mana = data.fp end
    render()
end)

register_gmcp_func("char.base", function (data)
    if data.name then state.char_data.name = data.name end
    if data.race then state.char_data.race = data.race end
    if data.class then state.char_data.class = data.class end
    render()
end)

register_gmcp_func("char.maxstats", function (data)
    if data.maxhp then state.char_data.maxhp = data.maxhp end
    if data.maxmana then state.char_data.maxmana = data.maxmana end
    if data.maxmoves then state.char_data.maxmoves = data.maxmoves end
    render()
end)

register_gmcp_func("char.status", function (data)
    if data.level then state.char_data.level = data.level end
    if data.exp then state.char_data.exp = data.exp end
    if data.enl then state.char_data.enl = data.enl end
    if data.tnl then state.char_data.tnl = data.tnl end
    render()
end)

-- GMCP Initialization Logic
gmcp.echo(false)
gmcp.on_ready(function ()
    blight.output("Registering GMCP...")
    for event, _ in pairs(gmcp_subscribers) do
        local category = event:match("^([^.]+)")
        gmcp.register(category)
        blight.output("Registered GMCP category: " .. category)
    end
    
    for event, callbacks in pairs(gmcp_subscribers) do
        gmcp.receive(event, function (data)
            local obj = json.decode(data)
            for _, callback in ipairs(callbacks) do callback(obj) end
        end)
    end
end)

-- First clear triggers to avoid duplicates
trigger.clear()

-- Process Gags (Filters)
for _, pattern in ipairs(filters) do
    -- Use .add to call the function inside the trigger table
    trigger.add(pattern, { gag = true }, function() end)
end

for _, entry in ipairs(highlights) do
    if entry.pattern and entry.color then
        trigger.add(entry.pattern, { regex = true }, function(m, line)
            local original = line:line()
            local colour_code = colours[entry.color] or ""
            
            -- Wrap the original text in the ANSI code and reset it
            local new_text = colour_code .. line:line() .. colours["C_RESET"]
            
            -- Replace the entire line with the coloured version
            line:replace(new_text)
        end)
    end
end

custom_triggers.register()

alias.add("mapstat", function()
    local data = mapping.get_current_data()
    local name = mapping.get_area_name()

    if not data then
        blight.output("Mapstat: No area data currently loaded.")
        return
    end

    local count = 0
    for _ in pairs(data) do 
        count = count + 1 
    end
    
    blight.output("--- Area: " .. name .. " ---")
    blight.output("Rooms mapped in this file: " .. count)
end)

-- alias.add("m", function() mapping.draw_text_map(state.current_room.num) end)