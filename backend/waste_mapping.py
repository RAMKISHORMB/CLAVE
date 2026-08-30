# ============================================================
# SMART MEDICAL WASTE ROBOT
# AI CLASS → ROBOT COMPARTMENT MAPPING
# ============================================================

WASTE_TO_COMPARTMENT = {

    # C1 — SHARPS
    "used_syringes": "C1",
    "scalpels": "C1",
    "hemostats": "C1",
    "forceps": "C1",
    "tweezers": "C1",
    "mayo_scissors": "C1",
    "episiotomy_scissors": "C1",
    "stitch_removal_scissors": "C1",

    # C2 — INFECTIOUS / CONTAMINATED
    "used_medical_gloves": "C2",
    "blood_soaked_bandages": "C2",
    "used_masks": "C2",

    # C3 — PHARMACEUTICAL
    "expired_tablets": "C3",
    "vaccine_or_medicine_vials": "C3",
    "ampoules_full": "C3",
    "disinfectant_bottles": "C3",

    # C4 — GENERAL / OTHER
    "iv_bottles": "C4",
    "general_organic_waste": "C4",

    # Safety fallback
    "uncategorized_or_overlapping": "HOLD"
}


def get_compartment(waste_type):
    """
    Convert AI predicted waste type into
    the robot's physical compartment.
    """

    return WASTE_TO_COMPARTMENT.get(
        waste_type,
        "HOLD"
    )


def get_compartment_description(compartment):

    descriptions = {
        "C1": "SHARPS",
        "C2": "INFECTIOUS",
        "C3": "PHARMACEUTICAL",
        "C4": "GENERAL / OTHER",
        "HOLD": "UNCLASSIFIED - SAFETY HOLD"
    }

    return descriptions.get(compartment, "UNKNOWN")


if __name__ == "__main__":

    test_waste = "used_syringes"

    compartment = get_compartment(test_waste)
    description = get_compartment_description(compartment)

    print("==========================================")
    print(" AI → ROBOT COMPARTMENT TEST")
    print("==========================================")

    print(f"AI Waste Type : {test_waste}")
    print(f"Compartment   : {compartment}")
    print(f"Category      : {description}")