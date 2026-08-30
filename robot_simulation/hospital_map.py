class HospitalMap:
    def __init__(self):
        # 0 = free space
        # 1 = wall / obstacle

        self.grid = [
            [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            [1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1],
            [1, 0, 1, 1, 1, 0, 0, 1, 0, 1, 1, 1, 0, 0, 1],
            [1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1],
            [1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 0, 1, 0, 0, 1],
            [1, 0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1],
            [1, 0, 1, 1, 1, 1, 0, 1, 0, 1, 1, 1, 1, 0, 1],
            [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 1],
            [1, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1],
            [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1],
            [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
        ]

        self.rows = len(self.grid)
        self.cols = len(self.grid[0])

    def is_valid_position(self, x, y):
        return (
            0 <= y < self.rows
            and 0 <= x < self.cols
        )

    def is_obstacle(self, x, y):
        if not self.is_valid_position(x, y):
            return True

        return self.grid[y][x] == 1

    def get_neighbors(self, position):
        x, y = position

        possible_moves = [
            (x + 1, y),
            (x - 1, y),
            (x, y + 1),
            (x, y - 1)
        ]

        valid_neighbors = []

        for nx, ny in possible_moves:
            if self.is_valid_position(nx, ny):
                if not self.is_obstacle(nx, ny):
                    valid_neighbors.append((nx, ny))

        return valid_neighbors

    def display_map(self, robot_position=None, waste_positions=None):
        if waste_positions is None:
            waste_positions = []

        for y in range(self.rows):
            line = ""

            for x in range(self.cols):
                position = (x, y)

                if position == robot_position:
                    line += "R"

                elif position in waste_positions:
                    line += "W"

                elif self.grid[y][x] == 1:
                    line += "#"

                else:
                    line += "."

            print(line)