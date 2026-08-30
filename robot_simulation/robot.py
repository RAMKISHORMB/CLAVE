from robot_state import RobotState


class Robot:
    def __init__(self, x, y, orientation="NORTH"):
        self.x = x
        self.y = y
        self.orientation = orientation

        self.speed = 1.0
        self.battery = 100.0

        self.state = RobotState.IDLE

        self.collected_waste = []
        self.current_target = None

        self.base_position = (x, y)

    def get_position(self):
        return self.x, self.y

    def set_state(self, new_state):
        print(f"[STATE] {self.state.value} -> {new_state.value}")
        self.state = new_state

    def move(self, new_x, new_y):
        self.x = new_x
        self.y = new_y

        print(f"[MOVE] Robot moved to ({self.x}, {self.y})")

        self.consume_battery(0.5)

    def stop(self):
        print("[ROBOT] Robot stopped.")

    def rotate(self, direction):
        self.orientation = direction
        print(f"[ROBOT] Orientation changed to {direction}")

    def update_position(self, x, y):
        self.x = x
        self.y = y

    def consume_battery(self, amount):
        self.battery = max(0, self.battery - amount)

        print(f"[BATTERY] {self.battery:.1f}%")

        if self.battery <= 20:
            print("[WARNING] Low battery!")

    def collect_waste(self, waste):
        self.collected_waste.append(waste)
        print(f"[COLLECTION] Waste collected: {waste}")

    def set_target(self, target):
        self.current_target = target
        print(f"[TARGET] New target: {target}")

    def return_to_base(self):
        print(f"[MISSION] Returning to base at {self.base_position}")
        self.current_target = self.base_position