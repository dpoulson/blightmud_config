local mapping = {}

plugin.load("mapper")
local my_map = Mapper.create("zeb")

function mapping.parse_room_id(id)
    local s = tostring(id)
    local area_id = tonumber(s:sub(1, 3))
    local z = tonumber(s:sub(4, 6))
    local y = tonumber(s:sub(7, 9))
    local x = tonumber(s:sub(10, 12))
    return x, y, z, area_id
end

function mapping.update_map_from_gmcp(data)
    local room_id = data.num
    local zone_name = data.zone
    local x, y, z, area_code = mapping.parse_room_id(room_id)

    local area = my_map:get_area(zone_name)
    
    if area == nil then
        my_map:add_area(zone_name)
        blight.output("Area created: " .. zone_name)
    end
end

function mapping.save_map()
    my_map:save("~/.config/blightmud/maps/zeb", "." .. os.date("%Y-%m-%d_%H:%M"))
end

return mapping