local data = {}

data.char_data = {
    hp = 0, maxhp = 1,
    mana = 0, maxmana = 1,
    moves = 0, maxmoves = 1,
    level = 0, tnl = 0,
    exp = 0, enl = 0,
}

data.current_room = {
    name = "Unknown",
    exits = {}
}

return data
