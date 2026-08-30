class SegregationSystem:

    def __init__(self):

        self.compartments = {

            "C1_SHARPS": [
                "used_syringes",
                "scalpels",
                "episiotomy_scissors",
                "forceps",
                "hemostats",
                "mayo_scissors",
                "stitch_removal_scissors",
                "tweezers"
            ],

            "C2_INFECTIOUS": [
                "used_medical_gloves",
                "blood_soaked_bandages",
                "used_masks",
                "used_medical_paper"
            ],

            "C3_PHARMACEUTICAL": [
                "expired_tablets",
                "vaccine_or_medicine_vials",
                "ampoules_full",
                "ampuoles_broken",
                "syrup_bottles",
                "disinfectant_bottles"
            ],

            "C4_GENERAL_OTHER": [
                "iv_bottles",
                "general_organic_waste",
                "waterbottles",
                "human_organs",
                "uncategorized_or_overlapping"
            ]
        }

    def check_confidence(self, confidence):

        if confidence >= 0.80:
            return "ACCEPT"

        elif confidence >= 0.60:
            return "RE-SCAN"

        else:
            return "UNCERTAIN"

    def get_compartment(self, waste_type):

        for compartment, waste_types in self.compartments.items():

            if waste_type in waste_types:
                return compartment

        return "C4_GENERAL_OTHER"

    def segregate(self, waste_type, confidence):

        decision = self.check_confidence(confidence)

        print(f"\n[AI RESULT] Waste: {waste_type}")
        print(f"[AI RESULT] Confidence: {confidence:.2f}")
        print(f"[DECISION] {decision}")

        # High confidence
        if decision == "ACCEPT":

            compartment = self.get_compartment(waste_type)

            print(f"[SEGREGATION] Selected: {compartment}")
            print(
                f"[SERVO SIMULATION] Opening "
                f"{compartment} compartment..."
            )

            return {
                "status": "SEGREGATED",
                "compartment": compartment
            }

        # Medium confidence
        elif decision == "RE-SCAN":

            print(
                "[AI] Confidence is moderate."
            )

            print(
                "[ACTION] Re-scan required."
            )

            return {
                "status": "RE-SCAN",
                "compartment": None
            }

        # Low confidence
        else:

            print(
                "[WARNING] Waste classification uncertain."
            )

            print(
                "[ACTION] Do not automatically segregate."
            )

            return {
                "status": "UNCERTAIN",
                "compartment": None
            }