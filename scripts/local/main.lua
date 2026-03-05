blight.status_height(5)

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
