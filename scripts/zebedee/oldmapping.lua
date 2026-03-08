local mapping = {}

plugin.load("mapper")
local my_map = Mapper.create("zeb")

function mapping.update_map_from_gmcp(data)
    local room_id = tostring(data.num)
    local area_name = data.area
    local exits = data.exits or {}
    local coords = data.coords
    local name = data.name
    local area_id = tonumber(tostring(room_id):sub(1, 3))

    local x, y, z = coords:match("([^,]+),([^,]+),([^,]+)")
    x, y, z = tonumber(x), tonumber(y), tonumber(z)

    local area = my_map:get_area(area_name)
    if area == nil then
        blight.output("Creating area " .. area_name)
        area = my_map:add_area(tostring(area_name))
        blight.output("Area created: " .. area_name)
    end

    mapping.save_map()

    local room = my_map:find_room(room_id)
    
    if not room then
        if current_area then
            -- This creates/updates the room at the specific coordinate
            current_area:set_pos(x, y, z)
            local room = my_map:get_room()
            room.id = room_id
            room.name = room_name
        end
    end

    blight.output("Room ID " .. found)

    -- 4. Map Exits
    for dir, target_id in pairs(exits) do
        -- set_exit(from_id, direction, to_id)
        -- Note: Ensure both IDs are strings to avoid Lua number precision issues
        my_map:set_exit(room_id, dir, tostring(target_id))
    end

    mapping.save_map()
end

function mapping.save_map()
    local timestamp = os.date("%Y-%m-%d_%H-%M")
    local path = os.getenv("HOME") .. "/.config/blightmud/maps/zeb"
    my_map:save(path, "." .. timestamp)
    blight.output("Map saved to " .. path)
end

return mapping