from pathlib import Path
from ultralytics import YOLO


# ============================================================
# SMART MEDICAL WASTE
# REAL AI → ROBOT BRIDGE
# ============================================================

BASE_DIR = Path(__file__).resolve().parent

MODEL_PATH = (
    BASE_DIR
    / "runs"
    / "biomedical_classifier"
    / "weights"
    / "best.pt"
)

CONFIDENCE_THRESHOLD = 0.70


# ------------------------------------------------------------
# WASTE → ROBOT COMPARTMENT
# ------------------------------------------------------------

COMPARTMENT_MAP = {

    # SHARPS
    "used_syringes": ("C1", "SHARPS"),
    "scalpels": ("C1", "SHARPS"),
    "needles": ("C1", "SHARPS"),

    # INFECTIOUS
    "used_masks": ("C2", "INFECTIOUS"),
    "used_gloves": ("C2", "INFECTIOUS"),

    # PHARMACEUTICAL
    "expired_tablets": ("C3", "PHARMACEUTICAL"),
    "vaccine_or_medicine_vials": ("C3", "PHARMACEUTICAL"),
    "ampoules_full": ("C3", "PHARMACEUTICAL"),
    "ampuoles_broken": ("C3", "PHARMACEUTICAL"),

    # OTHER / GENERAL
    "disinfectant_bottles": ("C4", "OTHER"),
    "uncategorized_or_overlapping": ("C4", "OTHER"),
}


# ------------------------------------------------------------
# LOAD MODEL
# ------------------------------------------------------------

print("=" * 60)
print(" SMART MEDICAL-WASTE AI → ROBOT BRIDGE")
print("=" * 60)

print("\n[MODEL] Loading trained AI model...")

if not MODEL_PATH.exists():
    print("\n[ERROR] Model not found!")
    print(f"[PATH] {MODEL_PATH}")
    raise SystemExit(1)

model = YOLO(str(MODEL_PATH))

print("[MODEL] Loaded successfully!")
print(f"[MODEL] Classes: {len(model.names)}")


# ------------------------------------------------------------
# AI PREDICTION
# ------------------------------------------------------------

def predict_waste(image_path):

    image_path = Path(image_path)

    if not image_path.exists():
        print(f"\n[ERROR] Image not found: {image_path}")
        return None

    print("\n[AI] Scanning waste image...")
    print(f"[IMAGE] {image_path}")

    results = model.predict(
        source=str(image_path),
        imgsz=224,
        verbose=False
    )

    result = results[0]

    class_id = int(result.probs.top1)
    confidence = float(result.probs.top1conf)

    class_name = model.names[class_id]

    return {
        "class_id": class_id,
        "class_name": class_name,
        "confidence": confidence
    }


# ------------------------------------------------------------
# ROBOT DECISION
# ------------------------------------------------------------

def robot_decision(ai_result):

    if ai_result is None:
        return None

    waste_type = ai_result["class_name"]
    confidence = ai_result["confidence"]

    print("\n--------------- AI RESULT ----------------")
    print(f"Waste Type : {waste_type}")
    print(f"Confidence : {confidence:.2f}")
    print(f"Class ID   : {ai_result['class_id']}")

    # LOW CONFIDENCE
    if confidence < CONFIDENCE_THRESHOLD:

        print("\n------------- ROBOT DECISION -------------")
        print("Confidence : LOW")
        print("Action     : RE-SCAN")
        print("------------------------------------------")

        return {
            "status": "RE-SCAN",
            "waste_type": waste_type,
            "confidence": confidence
        }

    # FIND COMPARTMENT
    compartment_info = COMPARTMENT_MAP.get(
        waste_type,
        ("C4", "OTHER")
    )

    compartment, category = compartment_info

    print("\n------------- ROBOT DECISION -------------")
    print(f"Compartment: {compartment}")
    print(f"Category   : {category}")
    print(f"Action     : SEGREGATE INTO {compartment}")
    print("------------------------------------------")

    return {
        "status": "SEGREGATED",
        "waste_type": waste_type,
        "confidence": confidence,
        "compartment": compartment,
        "category": category
    }


# ------------------------------------------------------------
# MAIN TEST
# ------------------------------------------------------------

if __name__ == "__main__":

    # CHANGE THIS IMAGE WHEN TESTING
    TEST_IMAGE = (
        BASE_DIR
        / "Dataset"
        / "Raw"
        / "used_syringes"
        / "3309_jpg.rf.13bfa6c901a67160e60f9cf407d3799e.jpg"
    )

    ai_result = predict_waste(TEST_IMAGE)

    decision = robot_decision(ai_result)

    print("\n============================================================")

    if decision and decision["status"] == "SEGREGATED":

        print(" PIPELINE COMPLETE")
        print(" AI → WASTE CLASS → ROBOT → COMPARTMENT")

    elif decision and decision["status"] == "RE-SCAN":

        print(" PIPELINE PAUSED")
        print(" LOW CONFIDENCE → RE-SCAN REQUIRED")

    else:

        print(" PIPELINE FAILED")

    print("============================================================")