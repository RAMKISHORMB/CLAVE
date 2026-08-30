import os
import random
import shutil
from pathlib import Path

from ultralytics import YOLO


# ============================================================
# SMART MEDICAL WASTE
# AI VISION - CLASSIFICATION TRAINING
# ============================================================

BASE_DIR = Path(__file__).resolve().parent

RAW_DIR = BASE_DIR / "Dataset" / "Raw"
CLASSIFICATION_DIR = BASE_DIR / "Dataset" / "Classification"

TRAIN_DIR = CLASSIFICATION_DIR / "train"
VAL_DIR = CLASSIFICATION_DIR / "val"

MODEL_FILE = BASE_DIR / "yolo11n-cls.pt"

# Number of validation images
VAL_RATIO = 0.20

# Reproducibility
RANDOM_SEED = 42

# Training settings
EPOCHS = 30
IMAGE_SIZE = 224
BATCH_SIZE = 32
WORKERS = 2


# ============================================================
# 23 BIOMEDICAL WASTE CLASSES
# ============================================================

CLASSES = [
    "ampoules_full",
    "ampuoles_broken",
    "blood_soaked_bandages",
    "disinfectant_bottles",
    "episiotomy_scissors",
    "expired_tablets",
    "forceps",
    "general_organic_waste",
    "hemostats",
    "human_organs",
    "iv_bottles",
    "mayo_scissors",
    "scalpels",
    "stitch_removal_scissors",
    "syrup_bottles",
    "tweezers",
    "uncategorized_or_overlapping",
    "used_masks",
    "used_medical_gloves",
    "used_medical_paper",
    "used_syringes",
    "vaccine_or_medicine_vials",
    "waterbottles",
]


# ============================================================
# SUPPORTED IMAGE EXTENSIONS
# ============================================================

IMAGE_EXTENSIONS = {
    ".jpg",
    ".jpeg",
    ".png",
    ".bmp",
    ".webp",
}


# ============================================================
# PRINT HEADER
# ============================================================

def print_header():
    print()
    print("=" * 60)
    print("   SMART MEDICAL WASTE - AI VISION CLASSIFIER")
    print("=" * 60)
    print()
    print("Dataset:")
    print(RAW_DIR)
    print()
    print("Number of classes:", len(CLASSES))
    print()


# ============================================================
# CHECK DATASET
# ============================================================

def check_dataset():
    print("=" * 60)
    print("CHECKING DATASET")
    print("=" * 60)

    if not RAW_DIR.exists():
        print()
        print("ERROR: Dataset/Raw folder not found.")
        print()
        print("Expected:")
        print(RAW_DIR)
        print()
        raise SystemExit(1)

    missing = []

    for class_name in CLASSES:
        class_dir = RAW_DIR / class_name

        if not class_dir.exists():
            missing.append(class_name)
            continue

        images = [
            f for f in class_dir.iterdir()
            if f.is_file() and f.suffix.lower() in IMAGE_EXTENSIONS
        ]

        print(f"{class_name:35} {len(images):5} images")

    if missing:
        print()
        print("ERROR: Missing class folders:")
        for name in missing:
            print(" -", name)

        raise SystemExit(1)

    print()
    print("Dataset check completed successfully.")
    print()


# ============================================================
# CREATE TRAIN / VALIDATION DATASET
# ============================================================

def prepare_dataset():

    print("=" * 60)
    print("PREPARING CLASSIFICATION DATASET")
    print("=" * 60)

    random.seed(RANDOM_SEED)

    # Create directories
    TRAIN_DIR.mkdir(parents=True, exist_ok=True)
    VAL_DIR.mkdir(parents=True, exist_ok=True)

    total_train = 0
    total_val = 0

    for class_name in CLASSES:

        source_dir = RAW_DIR / class_name

        train_class_dir = TRAIN_DIR / class_name
        val_class_dir = VAL_DIR / class_name

        train_class_dir.mkdir(parents=True, exist_ok=True)
        val_class_dir.mkdir(parents=True, exist_ok=True)

        # Find images
        images = [
            f for f in source_dir.iterdir()
            if f.is_file() and f.suffix.lower() in IMAGE_EXTENSIONS
        ]

        # Shuffle
        random.shuffle(images)

        # Validation count
        val_count = int(len(images) * VAL_RATIO)

        val_images = images[:val_count]
        train_images = images[val_count:]

        # Copy training images
        for image in train_images:

            destination = train_class_dir / image.name

            if not destination.exists():
                shutil.copy2(image, destination)

        # Copy validation images
        for image in val_images:

            destination = val_class_dir / image.name

            if not destination.exists():
                shutil.copy2(image, destination)

        total_train += len(train_images)
        total_val += len(val_images)

        print(
            f"{class_name:35} "
            f"Train: {len(train_images):4} | "
            f"Val: {len(val_images):4}"
        )

    print()
    print("-" * 60)
    print(f"Total training images   : {total_train}")
    print(f"Total validation images : {total_val}")
    print(f"Total images            : {total_train + total_val}")
    print("-" * 60)
    print()

    print("Classification dataset created:")
    print(CLASSIFICATION_DIR)
    print()


# ============================================================
# TRAIN MODEL
# ============================================================

def train_model():

    print("=" * 60)
    print("STARTING AI CLASSIFICATION TRAINING")
    print("=" * 60)
    print()

    # Download/load pretrained YOLO classification model
    print("Loading YOLO11 classification model...")

    model = YOLO("yolo11n-cls.pt")

    print()
    print("Model loaded successfully.")
    print()

    print("Training configuration:")
    print("--------------------------------------------")
    print("Classes       :", len(CLASSES))
    print("Epochs        :", EPOCHS)
    print("Image size    :", IMAGE_SIZE)
    print("Batch size    :", BATCH_SIZE)
    print("Device        : CPU")
    print("--------------------------------------------")
    print()

    results = model.train(

        data=str(CLASSIFICATION_DIR),

        epochs=EPOCHS,

        imgsz=IMAGE_SIZE,

        batch=BATCH_SIZE,

        workers=WORKERS,

        device="cpu",

        project=str(BASE_DIR / "runs"),

        name="biomedical_classifier",

        pretrained=True,

        patience=8,

        save=True,

        plots=True,

        verbose=True,

    )

    print()
    print("=" * 60)
    print("TRAINING COMPLETED")
    print("=" * 60)
    print()

    print("Training results:")
    print(results)

    print()
    print("Your trained model should be available at:")
    print(
        BASE_DIR
        / "runs"
        / "biomedical_classifier"
        / "weights"
        / "best.pt"
    )

    print()


# ============================================================
# VERIFY TRAINED MODEL
# ============================================================

def verify_model():

    best_model = (
        BASE_DIR
        / "runs"
        / "biomedical_classifier"
        / "weights"
        / "best.pt"
    )

    print("=" * 60)
    print("VERIFYING TRAINED MODEL")
    print("=" * 60)
    print()

    if best_model.exists():

        print("SUCCESS!")
        print()
        print("Trained AI model found:")
        print(best_model)
        print()

        print("This model can now be connected to:")
        print()
        print("📷 Live Robot Camera")
        print("       ↓")
        print("🧠 AI Vision Classifier")
        print("       ↓")
        print("🏷 Waste Classification")
        print("       ↓")
        print("🤖 Robot Segregation Decision")
        print()

    else:

        print("WARNING:")
        print("Trained model was not found at:")
        print(best_model)
        print()


# ============================================================
# MAIN
# ============================================================

def main():

    print_header()

    check_dataset()

    prepare_dataset()

    train_model()

    verify_model()


if __name__ == "__main__":
    main()