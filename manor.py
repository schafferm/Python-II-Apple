def play_game():
    # Define the game map using a dictionary
    rooms = {
        "Entrance Hall": {
            "description": "You are in a dimly lit entrance hall. A heavy wooden door is locked behind you.",
            "exits": {"north": "Library", "east": "Kitchen"},
            "item": "torch"
        },
        "Library": {
            "description": "Dusty bookshelves tower over you. There is a strange glow coming from the east.",
            "exits": {"south": "Entrance Hall", "east": "Secret Study"},
            "item": "silver key"
        },
        "Kitchen": {
            "description": "Rusted pots hang from the ceiling. A faint draft blows from the north.",
            "exits": {"west": "Entrance Hall", "north": "Secret Study"},
            "item": "apple"
        },
        "Secret Study": {
            "description": "A small room with a heavy iron chest in the center.",
            "exits": {"west": "Library", "south": "Kitchen"},
            "item": None
        }
    }

    current_room = "Entrance Hall"
    inventory = []

    print("=== WELCOME TO THE FORGOTTEN MANOR ===")
    print("Commands: go [direction], get [item], inventory, quit")
    print("Goal: Find the key and open the chest in the Secret Study!\n")

    # Main game loop
    while True:
        room = rooms[current_room]
        print(f"\n--- {current_room} ---")
        print(room["description"])
        print("Exits:", ", ".join(room["exits"].keys()))

        if room["item"]:
            print(f"You see a {room['item']} here.")

        # Get player input
        command = input("\n> ").strip().lower().split()

        if not command:
            continue

        action = command[0]

        # Quit command
        if action == "quit":
            print("Thanks for playing!")
            break

        # Movement command
        elif action == "go":
            if len(command) < 2:
                print("Go where?")
                continue
            direction = command[1]
            if direction in room["exits"]:
                current_room = room["exits"][direction]
            else:
                print("You can't go that way.")

        # Pick up item command
        elif action == "get":
            if len(command) < 2:
                print("Get what?")
                continue
            target_item = " ".join(command[1:])
            if room["item"] == target_item:
                inventory.append(target_item)
                room["item"] = None
                print(f"You picked up the {target_item}.")
            else:
                print(f"There is no {target_item} here.")

        # Check inventory command
        elif action == "inventory":
            if inventory:
                print("You are carrying:", ", ".join(inventory))
            else:
                print("Your inventory is empty.")

        # Open chest (Win condition)
        elif action == "open" and current_room == "Secret Study":
            if "silver key" in inventory:
                print("\nYou unlock the iron chest with the silver key and find a pile of gold! YOU WIN!")
                break
            else:
                print("The chest is locked. You need a key.")

        else:
            print("Invalid command. Try 'go [direction]', 'get [item]', 'inventory', or 'quit'.")

if __name__ == "__main__":
    play_game()
