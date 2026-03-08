local mapping = {}
local loaded_areas = {} -- Cache for areas we've already loaded this session
local current_area_name = nil
local base_path = os.getenv("HOME") .. "/.config/blightmud/maps/"

-- Simple serializer to save the table to a file
local function serialize(obj)
    if type(obj) == "number" then return tostring(obj)
    elseif type(obj) == "string" then return string.format("%q", obj)
    elseif type(obj) == "table" then
        local s = "{"
        for k, v in pairs(obj) do
            s = s .. "[" .. serialize(k) .. "]=" .. serialize(v) .. ","
        end
        return s .. "}"
    end
    return "nil"
end

-- Load a specific area file
local function load_area(name)
    if loaded_areas[name] then return loaded_areas[name] end
    
    local filename = base_path .. name .. ".lua"
    local f = io.open(filename, "r")
    if f then
        local content = f:read("*all")
        f:close()
        local chunk = load("return " .. content)
        if chunk then 
            loaded_areas[name] = chunk()
            return loaded_areas[name]
        end
    end
    
    -- If file doesn't exist, return empty table
    loaded_areas[name] = {}
    return loaded_areas[name]
end

function mapping.update_map_from_gmcp(data)
    local id = tostring(data.num)
    local area_name = data.area
    if not id or not area_name then return end

    -- Update our tracking of which area we are in
    current_area_name = area_name

    -- Ensure the area data is loaded into memory
    local area_data = load_area(area_name)

    -- Record the room data
    area_data[id] = {
        name = data.name,
        coords = data.coords,
        exits = data.exits,
        last_visited = os.date("%Y-%m-%d %H:%M:%S")
    }
end

function mapping.save()
    if not current_area_name or not loaded_areas[current_area_name] then
        blight.output("Mapper: Nothing to save.")
        return 
    end

    local filename = base_path .. current_area_name .. ".lua"
    local f = io.open(filename, "w")
    if f then
        f:write(serialize(loaded_areas[current_area_name]))
        f:close()
        blight.output("Map saved for area: " .. current_area_name)
    else
        blight.output("Mapper Error: Could not write to " .. filename)
    end
end

function mapping.get_current_data()
    if not current_area_name then return nil end
    return loaded_areas[current_area_name]
end

function mapping.get_area_name()
    return current_area_name or "Unknown Area"
end

function mapping.draw_text_map(current_id)

    local data = mapping.get_current_data()
    if not data or not current_id then 
        blight.output("Map: No data available for this area.")
        return 
    end

    blight.output("Map: Drawing map: " .. current_id)

    local curr = data[current_id]
    if not curr then 
        blight.output("Map: Current room not found in database.")
        return 
    end

    local cx, cy, cz = curr.coords:match("([^,]+),([^,]+),([^,]+)")
    cx, cy, cz = tonumber(cx), tonumber(cy), tonumber(cz)

    blight.output("--- Area: " .. mapping.get_area_name() .. " (Z:" .. cz .. ") ---")

    -- Check a 3x3 grid around the player
    for y = cy + 1, cy - 1, -1 do
        local line = ""
        for x = cx - 1, cx + 1 do
            local found_id = nil
            -- Find if any room in the current area matches these coordinates
            for id, room in pairs(data) do
                if room.coords == string.format("%d,%d,%d", x, y, cz) then
                    found_id = id
                    break
                end
            end

            if x == cx and y == cy then
                line = line .. "[ @ ]" -- You are here
            elseif found_id then
                line = line .. "[ # ]" -- A mapped room
            else
                line = line .. "  .  " -- Empty space
            end
        end
        blight.output(line)
    end
end

return mapping