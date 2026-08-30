import heapq


def manhattan_distance(a, b):
    return abs(a[0] - b[0]) + abs(a[1] - b[1])


def reconstruct_path(parent, start, goal):
    path = [goal]

    current = goal

    while current != start:
        current = parent[current]
        path.append(current)

    path.reverse()

    return path


def astar(start, goal, hospital_map):
    open_set = []

    heapq.heappush(
        open_set,
        (0, start)
    )

    came_from = {}

    g_cost = {
        start: 0
    }

    visited = set()

    while open_set:

        _, current = heapq.heappop(open_set)

        if current in visited:
            continue

        if current == goal:
            return reconstruct_path(
                came_from,
                start,
                goal
            )

        visited.add(current)

        for neighbor in hospital_map.get_neighbors(current):

            if neighbor in visited:
                continue

            tentative_g = (
                g_cost[current] + 1
            )

            if (
                neighbor not in g_cost
                or tentative_g < g_cost[neighbor]
            ):

                came_from[neighbor] = current

                g_cost[neighbor] = tentative_g

                h_cost = manhattan_distance(
                    neighbor,
                    goal
                )

                f_cost = (
                    tentative_g + h_cost
                )

                heapq.heappush(
                    open_set,
                    (f_cost, neighbor)
                )

    return None