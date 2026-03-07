local M = {}

local colours = require("colours")
local severity_damage = require("damage")


function M.register()

    trigger.add("You killed ", { regex = true }, function(m, line)
        local original = line:line()
        local colour_code = colours["C_BRED"] or ""
        
        -- Wrap the original text in the ANSI code and reset it
        local new_text = colour_code .. line:line() .. colours["C_RESET"]
        
        -- Replace the entire line with the coloured version
        line:replace(new_text)
        mud.send("get all from corpse")
    end)

    for damage_text, range in pairs(severity_damage) do
        trigger.add(damage_text, { regex = false }, function(m, line)
            local raw = line:line()
            local colour = ""
    
            -- Check if the line starts with "You"
            if raw:find("^[>%s]*You") then
                -- Damage dealt by you (Bright Green)
                colour = colours["C_BOLD"] .. colours["C_BGREEN"]
            else
                -- Damage dealt by others/creatures (Bright Red)
                colour = colours["C_BOLD"] .. colours["C_BRED"]
            end
    
            -- Overwrite the line with the chosen color
            line:replace(colour .. raw .. colours["C_RESET"])
        end)
    end

end

return M