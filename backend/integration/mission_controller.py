# ============================================================
# SMART MEDICAL-WASTE ROBOT
# MISSION CONTROLLER
#
# Connects:
# AI Classification
#       +
# Waste Mapping
#       +
# Robot Navigation
#       +
# Segregation
# ============================================================

from pathlib import Path
import sys

# Allow Python to access the backend modules
BACKEND_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BACKEND_DIR))

from ai_robot_bridge import analyze_waste
from waste_mapping import get_compartment_description


# ------------------------------------------------------------
# ROBOT MISSION STATES
# ------------------------------------------------------------

MISSION_STATES = [
    "SEARCHING",
    "NAVIGATING",
    "AT_WASTE_LOCATION",
    "ANALYZING",
    "SEGREGATING",
    "CONTINUING_MISSION",
    "CHARGING",
    "MISSION_COMPLETE",
    "SAFETY_HOLD"
]


class MissionController:

    def __init__(self):
        self.state = "SEARCHING"
        self.current_compartment = None
        self.current_waste = None
        self.mission_count = 0

    # --------------------------------------------------------
    # STATE UPDATE
    # --------------------------------------------------------

    def set_state(self, state):

        if state not in MISSION_STATES:
            raise ValueError(f"Invalid robot state: {state}")

        self.state = state

        print(f"\n[ROBOT STATE] {self.state}")

    # --------------------------------------------------------
    # NAVIGATION
    # --------------------------------------------------------

    def navigate_to_waste(self, waste_location):

        self.set_state("NAVIGATING")

        print(f"[NAVIGATION] Target location: {waste_location}")

        # A* / random navigation will be connected here.
        print("[NAVIGATION] Path planning requested.")

        print("[NAVIGATION] Robot reached waste location.")

        self.set_state("AT_WASTE_LOCATION")

    # --------------------------------------------------------
    # AI ANALYSIS
    # --------------------------------------------------------

    def analyze(self, image_path):

        self.set_state("ANALYZING")

        print(f"[AI] Analysing image:")
        print(f"[AI] {image_path}")

        result = analyze_waste(image_path)

        self.current_waste = result["waste_type"]
        self.current_compartment = result["compartment"]

        print("\n[AI RESULT]")
        print(f"Waste Type : {result['waste_type']}")
        print(f"Confidence : {result['confidence']}")
        print(f"Class ID   : {result['class_id']}")

        print("\n[ROBOT DECISION]")
        print(f"Compartment : {result['compartment']}")
        print(f"Category    : {result['category']}")
        print(f"Action      : {result['action']}")

        return result

    # --------------------------------------------------------
    # SEGREGATION
    # --------------------------------------------------------

    def segregate(self, result):

        compartment = result["compartment"]

        if compartment == "HOLD":

            self.set_state("SAFETY_HOLD")

            print(
                "[SAFETY] Waste classification uncertain."
            )

            print(
                "[SAFETY] Robot will NOT activate segregation."
            )

            return False

        self.set_state("SEGREGATING")

        print(
            f"[SEGREGATION] Selecting compartment {compartment}"
        )

        print(
            f"[SEGREGATION] "
            f"{get_compartment_description(compartment)}"
        )

        print(
            "[SEGREGATION] Activating servo mechanism..."
        )

        print(
            "[SEGREGATION] Waste released."
        )

        print(
            "[SEGREGATION] Returning flap to neutral position."
        )

        self.mission_count += 1

        return True

    # --------------------------------------------------------
    # CONTINUE MISSION
    # --------------------------------------------------------

    def continue_mission(self):

        self.set_state("CONTINUING_MISSION")

        print(
            "[MISSION] Selecting next waste location..."
        )

        self.set_state("SEARCHING")


# ============================================================
# DEMONSTRATION
# ============================================================

if __name__ == "__main__":

    print("=" * 60)
    print(" SMART MEDICAL-WASTE ROBOT")
    print(" COMPLETE MISSION CONTROLLER TEST")
    print("=" * 60)

    controller = MissionController()

    # --------------------------------------------------------
    # Find a test image
    # --------------------------------------------------------

    image_folder = (
        BACKEND_DIR
        / "Dataset"
        / "Raw"
        / "used_syringes"
    )

    image_files = list(image_folder.glob("*.jpg"))

    if not image_files:

        print("\n❌ No test image found.")
        print(f"Checked: {image_folder}")

        sys.exit(1)

    test_image = image_files[0]

    print(f"\nTest image:")
    print(test_image)

    # --------------------------------------------------------
    # 1. Navigate
    # --------------------------------------------------------

    controller.navigate_to_waste(
        "Hospital Ward A - Waste Point 01"
    )

    # --------------------------------------------------------
    # 2. AI analysis
    # --------------------------------------------------------

    result = controller.analyze(test_image)

    # --------------------------------------------------------
    # 3. Segregation
    # --------------------------------------------------------

    success = controller.segregate(result)

    # --------------------------------------------------------
    # 4. Continue
    # --------------------------------------------------------

    if success:

        controller.continue_mission()

    # --------------------------------------------------------
    # Summary
    # --------------------------------------------------------

    print("\n" + "=" * 60)
    print(" MISSION TEST COMPLETE")
    print("=" * 60)

    print(f"Processed waste : {controller.mission_count}")
    print(f"Last waste      : {controller.current_waste}")
    print(f"Last compartment: {controller.current_compartment}")
    print(f"Final state     : {controller.state}")

    print("=" * 60)