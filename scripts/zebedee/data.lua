local data = {}

data.char_data = {
    hp = 0, maxhp = 1,
    mana = 0, maxmana = 1,
    moves = 0, maxmoves = 1,
    level = 0, tnl = 0,
    exp = 0, enl = 0,
    class = "", name = "",
    race = ""
}

data.current_room = {
    name = "Unknown",
    exits = {},
    area = "",
    coords = "",
    num = 0
}

return data
