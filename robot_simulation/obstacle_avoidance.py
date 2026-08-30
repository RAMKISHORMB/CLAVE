class ObstacleAvoidance:

    def __init__(
        self,
        emergency_distance=0.30,
        avoid_distance=0.60,
        slow_distance=1.00
    ):

        self.emergency_distance = emergency_distance
        self.avoid_distance = avoid_distance
        self.slow_distance = slow_distance

    def evaluate_distance(self, distance):

        if distance < self.emergency_distance:
            return "EMERGENCY_STOP"

        elif distance < self.avoid_distance:
            return "AVOID"

        elif distance < self.slow_distance:
            return "SLOW_DOWN"

        else:
            return "CLEAR"

    def detect_obstacle(
        self,
        front,
        left,
        right
    ):

        front_status = self.evaluate_distance(front)
        left_status = self.evaluate_distance(left)
        right_status = self.evaluate_distance(right)

        return {
            "front": {
                "distance": front,
                "status": front_status
            },

            "left": {
                "distance": left,
                "status": left_status
            },

            "right": {
                "distance": right,
                "status": right_status
            }
        }

    def choose_safe_direction(
        self,
        left_distance,
        right_distance
    ):

        if (
            left_distance > right_distance
            and left_distance >= self.avoid_distance
        ):
            return "LEFT"

        elif (
            right_distance >= self.avoid_distance
        ):
            return "RIGHT"

        else:
            return "STOP"

    def handle_obstacle(
        self,
        robot,
        front,
        left,
        right
    ):

        sensor_data = self.detect_obstacle(
            front,
            left,
            right
        )

        print("\n[OBSTACLE SENSOR DATA]")
        print(
            f"Front: {front} m "
            f"-> {sensor_data['front']['status']}"
        )

        print(
            f"Left:  {left} m "
            f"-> {sensor_data['left']['status']}"
        )

        print(
            f"Right: {right} m "
            f"-> {sensor_data['right']['status']}"
        )

        # Obstacle avoidance has priority
        if sensor_data["front"]["status"] == "EMERGENCY_STOP":

            print("\n[EMERGENCY] Obstacle too close!")

            robot.stop()

            direction = self.choose_safe_direction(
                left,
                right
            )

            print(
                f"[AVOIDANCE] Safe direction: "
                f"{direction}"
            )

            return direction

        elif sensor_data["front"]["status"] == "AVOID":

            print(
                "\n[AVOIDANCE] Obstacle detected."
            )

            direction = self.choose_safe_direction(
                left,
                right
            )

            return direction

        elif sensor_data["front"]["status"] == "SLOW_DOWN":

            print(
                "\n[AVOIDANCE] Slow down."
            )

            return "SLOW_DOWN"

        else:

            print(
                "\n[NAVIGATION] Path is clear."
            )

            return "CLEAR"