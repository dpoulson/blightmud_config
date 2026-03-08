import os
import re

MAP_DIR = os.path.expanduser("~/.config/blightmud/maps/")

def generate_visual_grid():
    rooms = {}
    exits_data = {}
    min_x = min_y = 999
    max_x = max_y = -999

    # 1. Collect all rooms and identify boundaries
    for filename in os.listdir(MAP_DIR):
        if not filename.endswith(".lua"): continue
        with open(os.path.join(MAP_DIR, filename), 'r') as f:
            content = f.read()
            # Extract ID, Coords, and the Exits sub-table
            matches = re.finditer(r'\["(\d+)"\]=\{.*?"exits"\]=\{(.*?)\}.*?"coords"\]="([-0-9,]+)"', content)
            for m in matches:
                r_id, e_body, coords = m.groups()
                x, y, z = map(int, coords.split(','))

                y = -y
                
                if z == 0:
                    rooms[(x, y)] = r_id
                    # Parse directions for this room
                    exits_data[(x, y)] = {
                        'n': '"n"' in e_body or '"north"' in e_body,
                        's': '"s"' in e_body or '"south"' in e_body,
                        'e': '"e"' in e_body or '"east"' in e_body,
                        'w': '"w"' in e_body or '"west"' in e_body
                    }
                    min_x, max_x = min(min_x, x), max(max_x, x)
                    min_y, max_y = min(min_y, y), max(max_y, y)

    if not rooms:
        print("No rooms found on Z=0.")
        return

    print(f"\n--- Zeb Grid Map (Z:0) ---\n")

    # 2. Draw the Grid
    # We process from Max Y down to Min Y
    for y in range(max_y, min_y - 1, -1):
        row_str = ""
        conn_str = "" # For vertical exit lines (|)
        
        for x in range(min_x, max_x + 1):
            # --- Handle Room and Horizontal Exits ---
            if (x, y) in rooms:
                row_str += "[#]" # The Room
                # Check for an East exit to the next room
                if exits_data[(x, y)].get('e'):
                    row_str += "---"
                else:
                    row_str += "   "
            else:
                row_str += "      " # Empty space

            # --- Handle Vertical Exits (|) ---
            if (x, y) in rooms and exits_data[(x, y)].get('s'):
                conn_str += " |    "
            else:
                conn_str += "      "

        print(row_str)
        print(conn_str)

if __name__ == "__main__":
    generate_visual_grid()