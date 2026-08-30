from pathlib import Path
from typing import Any
import io

from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image

try:
    from ultralytics import YOLO
except ImportError:
    YOLO = None


# ============================================================
# SMART MEDICAL WASTE AI BACKEND
# ============================================================

app = FastAPI(
    title="Smart Medical Waste AI",
    description="AI-powered biomedical waste classification API",
    version="1.0.0",
)


# ============================================================
# CORS
# ============================================================

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ============================================================
# 23 MEDICAL WASTE CLASSES
# ============================================================

CLASS_NAMES = {
    0: "ampoules_full",
    1: "ampuoles_broken",
    2: "blood_soaked_bandages",
    3: "disinfectant_bottles",
    4: "episiotomy_scissors",
    5: "expired_tablets",
    6: "forceps",
    7: "general_organic_waste",
    8: "hemostats",
    9: "human_organs",
    10: "iv_bottles",
    11: "mayo_scissors",
    12: "scalpels",
    13: "stitch_removal_scissors",
    14: "syrup_bottles",
    15: "tweezers",
    16: "uncategorized_or_overlapping",
    17: "used_masks",
    18: "used_medical_gloves",
    19: "used_medical_paper",
    20: "used_syringes",
    21: "vaccine_or_medicine_vials",
    22: "waterbottles",
}


# ============================================================
# WASTE MANAGEMENT RULES
# ============================================================

WASTE_RULES = {
    "ampoules_full": {
        "category": "GLASS",
        "hazard": "MEDIUM",
        "bin": "GLASS CONTAINER",
        "compartment": "C2",
    },

    "ampuoles_broken": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "blood_soaked_bandages": {
        "category": "INFECTIOUS",
        "hazard": "HIGH",
        "bin": "BIOHAZARD BIN",
        "compartment": "C3",
    },

    "disinfectant_bottles": {
        "category": "CHEMICAL",
        "hazard": "HIGH",
        "bin": "CHEMICAL WASTE BIN",
        "compartment": "C4",
    },

    "episiotomy_scissors": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "expired_tablets": {
        "category": "PHARMACEUTICAL",
        "hazard": "MEDIUM",
        "bin": "PHARMACEUTICAL BIN",
        "compartment": "C5",
    },

    "forceps": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "general_organic_waste": {
        "category": "GENERAL",
        "hazard": "LOW",
        "bin": "GENERAL WASTE BIN",
        "compartment": "C6",
    },

    "hemostats": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "human_organs": {
        "category": "PATHOLOGICAL",
        "hazard": "CRITICAL",
        "bin": "PATHOLOGICAL WASTE BIN",
        "compartment": "C7",
    },

    "iv_bottles": {
        "category": "PLASTIC",
        "hazard": "MEDIUM",
        "bin": "PLASTIC MEDICAL WASTE BIN",
        "compartment": "C2",
    },

    "mayo_scissors": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "scalpels": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "stitch_removal_scissors": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "syrup_bottles": {
        "category": "PLASTIC",
        "hazard": "MEDIUM",
        "bin": "PLASTIC MEDICAL WASTE BIN",
        "compartment": "C2",
    },

    "tweezers": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "uncategorized_or_overlapping": {
        "category": "UNCLASSIFIED",
        "hazard": "MEDIUM",
        "bin": "MANUAL INSPECTION BIN",
        "compartment": "C8",
    },

    "used_masks": {
        "category": "INFECTIOUS",
        "hazard": "MEDIUM",
        "bin": "BIOHAZARD BIN",
        "compartment": "C3",
    },

    "used_medical_gloves": {
        "category": "INFECTIOUS",
        "hazard": "MEDIUM",
        "bin": "BIOHAZARD BIN",
        "compartment": "C3",
    },

    "used_medical_paper": {
        "category": "GENERAL",
        "hazard": "LOW",
        "bin": "GENERAL WASTE BIN",
        "compartment": "C6",
    },

    "used_syringes": {
        "category": "SHARPS",
        "hazard": "HIGH",
        "bin": "SHARPS CONTAINER",
        "compartment": "C1",
    },

    "vaccine_or_medicine_vials": {
        "category": "PHARMACEUTICAL",
        "hazard": "MEDIUM",
        "bin": "PHARMACEUTICAL BIN",
        "compartment": "C5",
    },

    "waterbottles": {
        "category": "PLASTIC",
        "hazard": "LOW",
        "bin": "PLASTIC RECYCLING BIN",
        "compartment": "C2",
    },
}


# ============================================================
# PROJECT PATH
# ============================================================

# main.py:
#
# project/
# ├── backend/
# │   ├── app/
# │   │   └── main.py       <-- this file
# │   └── runs/
# │       └── biomedical_classifier/
# │           └── weights/
# │               └── best.pt
#
# Therefore:
# __file__.parent       = backend/app
# .parent               = backend
# .parent.parent        = project
#
# We explicitly construct the CORRECT model path below.

PROJECT_DIR = Path(__file__).resolve().parents[2]

BACKEND_DIR = PROJECT_DIR / "backend"

MODEL_PATH = (
    BACKEND_DIR
    / "runs"
    / "biomedical_classifier"
    / "weights"
    / "best.pt"
)


# ============================================================
# MODEL
# ============================================================

model: Any = None


def load_model():
    """
    Load ONLY the trained biomedical waste model.

    IMPORTANT:
    We intentionally do NOT search for random .pt files.
    This prevents yolo11n-cls.pt / ImageNet models from
    accidentally being loaded.
    """

    global model

    print()
    print("=" * 70)
    print("SMART MEDICAL WASTE AI BACKEND")
    print("=" * 70)

    print(f"Project directory : {PROJECT_DIR}")
    print(f"Backend directory : {BACKEND_DIR}")
    print(f"Model path        : {MODEL_PATH}")
    print(f"Model exists      : {MODEL_PATH.exists()}")

    # --------------------------------------------------------
    # Ultralytics check
    # --------------------------------------------------------

    if YOLO is None:
        print()
        print("ERROR: Ultralytics is not installed.")
        print("Install using:")
        print("pip install ultralytics")
        print("=" * 70)
        return

    # --------------------------------------------------------
    # Model file check
    # --------------------------------------------------------

    if not MODEL_PATH.exists():
        print()
        print("ERROR: TRAINED MODEL NOT FOUND")
        print()
        print("Expected model:")
        print(MODEL_PATH)
        print()
        print("Make sure best.pt exists at:")
        print(
            "backend/runs/biomedical_classifier/"
            "weights/best.pt"
        )
        print("=" * 70)
        return

    # --------------------------------------------------------
    # Load trained model
    # --------------------------------------------------------

    try:
        model = YOLO(str(MODEL_PATH))

        print()
        print("TRAINED MODEL LOADED SUCCESSFULLY")
        print("-" * 70)

        print(f"Model file       : {MODEL_PATH}")
        print(f"Number of classes: {len(CLASS_NAMES)}")

        print()
        print("MODEL CLASSES:")
        print(model.names)

        # ----------------------------------------------------
        # Verify model classes
        # ----------------------------------------------------

        model_names = model.names

        if isinstance(model_names, dict):
            model_class_count = len(model_names)

            print()
            print(
                f"Model class count: {model_class_count}"
            )

            if model_class_count != 23:
                print()
                print(
                    "WARNING: The loaded model does not "
                    "contain exactly 23 classes."
                )

                print(
                    "Expected: 23"
                )

                print(
                    f"Actual:   {model_class_count}"
                )

        print("-" * 70)
        print("AI MODEL READY")
        print("=" * 70)

    except Exception as e:
        model = None

        print()
        print("ERROR: FAILED TO LOAD TRAINED MODEL")
        print(f"Reason: {e}")
        print("=" * 70)


# Load model when FastAPI starts
load_model()


# ============================================================
# ROOT
# ============================================================

@app.get("/")
def root():
    return {
        "status": "online",
        "service": "Smart Medical Waste AI",
        "model_loaded": model is not None,
        "model_path": str(MODEL_PATH),
        "classes": len(CLASS_NAMES),
    }


# ============================================================
# HEALTH
# ============================================================

@app.get("/health")
def health():
    return {
        "status": "healthy",
        "model_loaded": model is not None,
        "model_path": str(MODEL_PATH),
        "model_exists": MODEL_PATH.exists(),
        "number_of_classes": len(CLASS_NAMES),
    }


# ============================================================
# CLASSES
# ============================================================

@app.get("/classes")
def get_classes():
    return {
        "number_of_classes": len(CLASS_NAMES),
        "classes": CLASS_NAMES,
    }


# ============================================================
# UNKNOWN RESULT
# ============================================================

def unknown_response(message: str):
    return {
        "success": False,
        "message": message,
        "waste_type": "unknown",
        "waste_name": "Unknown",
        "class_id": -1,
        "confidence": 0.0,
        "confidence_percent": "0.0%",
        "category": "UNKNOWN",
        "hazard": "UNKNOWN",
        "bin": "MANUAL INSPECTION",
        "compartment": "C8",
        "action": "MANUAL INSPECTION",
    }


# ============================================================
# AI PREDICTION
# ============================================================

@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    """
    Receive an image from Flutter and classify the
    medical waste using the trained YOLO classification model.
    """

    # --------------------------------------------------------
    # MODEL CHECK
    # --------------------------------------------------------

    if model is None:
        raise HTTPException(
            status_code=500,
            detail=(
                "Trained biomedical waste AI model is not loaded. "
                f"Expected model at: {MODEL_PATH}"
            ),
        )

    # --------------------------------------------------------
    # FILE CHECK
    # --------------------------------------------------------

    if not file.filename:
        raise HTTPException(
            status_code=400,
            detail="No image file was uploaded.",
        )

    # --------------------------------------------------------
    # READ IMAGE
    # --------------------------------------------------------

    try:
        contents = await file.read()

        if not contents:
            raise ValueError(
                "Uploaded file is empty."
            )

        image = Image.open(
            io.BytesIO(contents)
        ).convert("RGB")

    except Exception as e:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid image: {e}",
        )

    # --------------------------------------------------------
    # MODEL INFERENCE
    # --------------------------------------------------------

    try:
        results = model.predict(
            source=image,
            verbose=False,
        )

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"AI inference failed: {e}",
        )

    # --------------------------------------------------------
    # CHECK RESULTS
    # --------------------------------------------------------

    if not results:
        return unknown_response(
            "AI returned no prediction."
        )

    result = results[0]

    best_class_id = None
    best_confidence = 0.0

    # ========================================================
    # CLASSIFICATION MODEL
    # ========================================================

    if (
        hasattr(result, "probs")
        and result.probs is not None
    ):

        try:
            best_class_id = int(
                result.probs.top1
            )

            best_confidence = float(
                result.probs.top1conf
            )

        except Exception as e:
            print(
                f"Classification result error: {e}"
            )

    # ========================================================
    # DETECTION MODEL FALLBACK
    # ========================================================

    elif (
        hasattr(result, "boxes")
        and result.boxes is not None
    ):

        boxes = result.boxes

        if len(boxes) > 0:

            confidences = boxes.conf.tolist()
            class_ids = boxes.cls.tolist()

            best_index = max(
                range(len(confidences)),
                key=lambda i: confidences[i],
            )

            best_confidence = float(
                confidences[best_index]
            )

            best_class_id = int(
                class_ids[best_index]
            )

    # --------------------------------------------------------
    # NO PREDICTION
    # --------------------------------------------------------

    if best_class_id is None:
        return unknown_response(
            "No waste object was detected."
        )

    # ========================================================
    # VALIDATE CLASS ID
    # ========================================================

    if best_class_id not in CLASS_NAMES:

        print()
        print(
            f"WARNING: Model returned unexpected "
            f"class ID: {best_class_id}"
        )

        return unknown_response(
            "AI returned an unknown waste class."
        )

    # ========================================================
    # WASTE TYPE
    # ========================================================

    waste_type = CLASS_NAMES[
        best_class_id
    ]

    # ========================================================
    # WASTE MANAGEMENT RULE
    # ========================================================

    waste_rule = WASTE_RULES.get(
        waste_type,
        WASTE_RULES[
            "uncategorized_or_overlapping"
        ],
    )

    # ========================================================
    # CONFIDENCE
    # ========================================================

    confidence_percent = round(
        best_confidence * 100,
        1,
    )

    # ========================================================
    # FRIENDLY NAME
    # ========================================================

    friendly_name = (
        waste_type
        .replace("_", " ")
        .title()
    )

    # ========================================================
    # LOG
    # ========================================================

    print()
    print("=" * 70)
    print("AI CLASSIFICATION")
    print("=" * 70)

    print(
        f"Waste Type  : {waste_type}"
    )

    print(
        f"Class ID    : {best_class_id}"
    )

    print(
        f"Confidence  : {confidence_percent}%"
    )

    print(
        f"Category    : {waste_rule['category']}"
    )

    print(
        f"Hazard      : {waste_rule['hazard']}"
    )

    print(
        f"Bin         : {waste_rule['bin']}"
    )

    print(
        f"Compartment : {waste_rule['compartment']}"
    )

    print("=" * 70)

    # ========================================================
    # RESPONSE
    # ========================================================

    return {
        "success": True,

        "waste_type": waste_type,

        "waste_name": friendly_name,

        "class_id": best_class_id,

        "confidence": round(
            best_confidence,
            4,
        ),

        "confidence_percent": (
            f"{confidence_percent:.1f}%"
        ),

        "category": waste_rule[
            "category"
        ],

        "hazard": waste_rule[
            "hazard"
        ],

        "bin": waste_rule[
            "bin"
        ],

        "compartment": waste_rule[
            "compartment"
        ],

        "action": (
            f"SEGREGATE INTO "
            f"{waste_rule['compartment']}"
        ),
    }


# ============================================================
# RUN SERVER
# ============================================================

if __name__ == "__main__":

    import uvicorn

    uvicorn.run(
        app,
        host="0.0.0.0",
        port=8000,
    )