from robot import Robot
from robot_state import RobotState
from hospital_map import HospitalMap
from random_navigation import RandomNavigator
from obstacle_avoidance import ObstacleAvoidance
from waste_points import get_waste_points
from segregation import SegregationSystem
from astar import astar

import sys
from pathlib import Path

# ------------------------------------------------
# CONNECT TO REAL AI MODEL
# ------------------------------------------------

BACKEND_PATH = Path(__file__).parent.parent / "backend"

sys.path.insert(
    0,
    str(BACKEND_PATH)
)

from ai_predict import predict_waste


# ================================================================
# DISPLAY HEADER
# ================================================================

def display_header(title):

    print("\n")
    print("=" * 60)
    print(title)
    print("=" * 60)


# ================================================================
# REAL AI DETECTION
# ================================================================

def real_ai_detection(image_path):

    prediction = predict_waste(image_path)

    return {
        "class_name": prediction["waste_type"],
        "confidence": prediction["confidence"],
        "class_id": prediction["class_id"]
    }


# ================================================================
# GET REAL TEST IMAGE
# ================================================================

def get_real_test_image():

    image_folder = (
        BACKEND_PATH
        / "Dataset"
        / "Raw"
        / "used_syringes"
    )

    images = list(image_folder.glob("*.jpg"))

    if not images:

        raise FileNotFoundError(
            f"No JPG images found in:\n{image_folder}"
        )

    return images[0]


# ================================================================
# FOLLOW A* PATH
# ================================================================

def follow_path(robot, path):

    if not path:

        print("[A*] No path found.")

        return False

    print(
        f"[A*] Path found with "
        f"{len(path)} positions."
    )

    for position in path[1:]:

        x, y = position

        robot.move(
            x,
            y
        )

    return True


# ================================================================
# MAIN
# ================================================================

def main():

    # ------------------------------------------------
    # INITIALIZATION
    # ------------------------------------------------

    display_header(
        "SMART MEDICAL-WASTE ROBOT SIMULATION"
    )

    hospital = HospitalMap()

    robot = Robot(
        x=1,
        y=1
    )

    navigator = RandomNavigator(
        hospital
    )

    obstacle_system = ObstacleAvoidance()

    segregation_system = SegregationSystem()

    waste_points = get_waste_points()

    print(
        "[SYSTEM] Robot initialized."
    )

    print(
        f"[SYSTEM] Starting position: "
        f"{robot.get_position()}"
    )

    print(
        f"[SYSTEM] Battery: "
        f"{robot.battery}%"
    )

    # ------------------------------------------------
    # REAL AI MODEL
    # ------------------------------------------------

    display_header(
        "AI MODEL STATUS"
    )

    print(
        "[AI] Loading trained model..."
    )

    try:

        test_image = get_real_test_image()

        print(
            "[AI] Model ready."
        )

        print(
            f"[AI] Test image: "
            f"{test_image.name}"
        )

    except Exception as e:

        print(
            "[AI ERROR]",
            e
        )

        return

    # ------------------------------------------------
    # DISPLAY INITIAL MAP
    # ------------------------------------------------

    display_header(
        "HOSPITAL MAP"
    )

    waste_positions = [

        waste.get_position()

        for waste in waste_points
    ]

    hospital.display_map(
        robot_position=robot.get_position(),
        waste_positions=waste_positions
    )

    # ------------------------------------------------
    # RANDOM EXPLORATION
    # ------------------------------------------------

    display_header(
        "RANDOM EXPLORATION"
    )

    robot.set_state(
        RobotState.EXPLORING
    )

    navigator.explore_multiple_steps(
        robot,
        steps=5
    )

    # =================================================
    # CASE 1: REAL AI WASTE DETECTION
    # =================================================

    display_header(
        "CASE 1: REAL AI WASTE DETECTION"
    )

    robot.set_state(
        RobotState.APPROACHING_WASTE
    )

    robot.stop()

    robot.set_state(
        RobotState.SCANNING
    )

    print(
        "\n[CAMERA] Capturing waste image..."
    )

    print(
        f"[CAMERA] Image: "
        f"{test_image.name}"
    )

    # ------------------------------------------------
    # REAL MODEL PREDICTION
    # ------------------------------------------------

    ai_result = real_ai_detection(
        test_image
    )

    print(
        "\n--------------- AI RESULT ----------------"
    )

    print(
        f"Waste Type : "
        f"{ai_result['class_name']}"
    )

    print(
        f"Confidence : "
        f"{ai_result['confidence']:.2f}"
    )

    print(
        f"Class ID   : "
        f"{ai_result['class_id']}"
    )

    print(
        "------------------------------------------"
    )

    # ------------------------------------------------
    # CLASSIFICATION STATE
    # ------------------------------------------------

    robot.set_state(
        RobotState.CLASSIFIED
    )

    # ------------------------------------------------
    # SEND AI RESULT TO SEGREGATION SYSTEM
    # ------------------------------------------------

    result = segregation_system.segregate(
        ai_result["class_name"],
        ai_result["confidence"]
    )

    # ------------------------------------------------
    # COLLECT WASTE
    # ------------------------------------------------

    if result["status"] == "SEGREGATED":

        robot.set_state(
            RobotState.SEGREGATING
        )

        robot.collect_waste(
            ai_result["class_name"]
        )

    # =================================================
    # CASE 2: LOW CONFIDENCE
    # =================================================

    display_header(
        "CASE 2: LOW CONFIDENCE WASTE"
    )

    low_confidence_waste = waste_points[1]

    robot.set_state(
        RobotState.SCANNING
    )

    # Keep simulation for low-confidence demonstration
    ai_result = {
        "class_name": "used_masks",
        "confidence": 0.68
    }

    print(
        f"\n[AI RESULT] Waste: "
        f"{ai_result['class_name']}"
    )

    print(
        f"[AI RESULT] Confidence: "
        f"{ai_result['confidence']}"
    )

    robot.set_state(
        RobotState.LOW_CONFIDENCE
    )

    result = segregation_system.segregate(
        ai_result["class_name"],
        ai_result["confidence"]
    )

    print(
        f"[CASE 2 RESULT] "
        f"{result['status']}"
    )

    # =================================================
    # CASE 3: OBSTACLE AVOIDANCE
    # =================================================

    display_header(
        "CASE 3: OBSTACLE AVOIDANCE"
    )

    robot.set_state(
        RobotState.OBSTACLE_DETECTED
    )

    direction = obstacle_system.handle_obstacle(
        robot,
        front=0.25,
        left=1.20,
        right=0.40
    )

    if direction in [
        "LEFT",
        "RIGHT"
    ]:

        robot.set_state(
            RobotState.AVOIDING
        )

        robot.rotate(
            direction
        )

        print(
            "[AVOIDANCE] Obstacle avoided."
        )

    # =================================================
    # CASE 4: A* NAVIGATION
    # =================================================

    display_header(
        "CASE 4: A* NAVIGATION"
    )

    known_waste = waste_points[2]

    start = robot.get_position()

    goal = known_waste.get_position()

    print(
        f"[A*] Start: {start}"
    )

    print(
        f"[A*] Goal: {goal}"
    )

    robot.set_target(
        goal
    )

    robot.set_state(
        RobotState.NAVIGATING
    )

    path = astar(
        start,
        goal,
        hospital
    )

    follow_path(
        robot,
        path
    )

    # =================================================
    # COLLECT THIRD WASTE
    # =================================================

    display_header(
        "COLLECTING KNOWN WASTE"
    )

    robot.set_state(
        RobotState.SCANNING
    )

    ai_result = {
        "class_name": "expired_tablets",
        "confidence": 0.91
    }

    print(
        f"\n[AI RESULT] Waste: "
        f"{ai_result['class_name']}"
    )

    print(
        f"[AI RESULT] Confidence: "
        f"{ai_result['confidence']}"
    )

    result = segregation_system.segregate(
        ai_result["class_name"],
        ai_result["confidence"]
    )

    if result["status"] == "SEGREGATED":

        robot.set_state(
            RobotState.SEGREGATING
        )

        robot.collect_waste(
            ai_result["class_name"]
        )

    # =================================================
    # LOW BATTERY EVENT
    # =================================================

    display_header(
        "LOW BATTERY EVENT"
    )

    robot.battery = 18.0

    print(
        f"[BATTERY] "
        f"{robot.battery}%"
    )

    robot.set_state(
        RobotState.LOW_BATTERY
    )

    print(
        "[MISSION] Low battery detected."
    )

    robot.return_to_base()

    # =================================================
    # RETURN TO BASE USING A*
    # =================================================

    display_header(
        "RETURNING TO BASE"
    )

    robot.set_state(
        RobotState.RETURNING
    )

    return_path = astar(
        robot.get_position(),
        robot.base_position,
        hospital
    )

    follow_path(
        robot,
        return_path
    )

    # =================================================
    # MISSION COMPLETE
    # =================================================

    display_header(
        "MISSION COMPLETE"
    )

    robot.set_state(
        RobotState.MISSION_COMPLETE
    )

    print(
        "\nFinal Robot Position:",
        robot.get_position()
    )

    print(
        "Final Battery:",
        f"{robot.battery:.1f}%"
    )

    print(
        "Collected Waste:",
        robot.collected_waste
    )

    print(
        "\nAI → CLASSIFICATION → "
        "SEGREGATION → ROBOT"
    )

    print(
        "\nSimulation completed successfully."
    )


# ================================================================
# RUN
# ================================================================

if __name__ == "__main__":

    main()