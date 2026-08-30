import random


class RandomNavigator:

    def __init__(self, hospital_map):

        self.hospital_map = hospital_map

        self.visited_positions = set()

    def choose_next_position(self, current_position):

        # Get all valid directions
        neighbors = self.hospital_map.get_neighbors(
            current_position
        )

        if not neighbors:
            return None

        # Prefer positions that have not been visited
        unvisited = [

            position
            for position in neighbors

            if position not in self.visited_positions
        ]

        # Use unvisited positions when possible
        if unvisited:
            return random.choice(unvisited)

        # If everything nearby was visited,
        # choose any valid direction
        return random.choice(neighbors)

    def explore_step(self, robot):

        current_position = robot.get_position()

        self.visited_positions.add(
            current_position
        )

        next_position = self.choose_next_position(
            current_position
        )

        if next_position is None:

            print(
                "[EXPLORATION] No valid movement found."
            )

            return False

        x, y = next_position

        robot.move(x, y)

        self.visited_positions.add(
            next_position
        )

        return True

    def explore_multiple_steps(
        self,
        robot,
        steps=5
    ):

        print(
            f"\n[EXPLORATION] Starting "
            f"random exploration for {steps} steps."
        )

        for step in range(steps):

            print(
                f"\n[EXPLORATION] Step "
                f"{step + 1}"
            )

            success = self.explore_step(
                robot
            )

            if not success:
                break