from pathlib import Path
import random
import shutil

from ultralytics import YOLO


# ============================================================
# PATHS
# ============================================================

BASE_DIR = Path(__file__).resolve().parent

RAW_DIR = BASE_DIR / "Dataset" / "Raw"
PREPARED_DIR = BASE_DIR / "Dataset" / "YOLO"

TRAIN_DIR = PREPARED_DIR / "images" / "train"
VAL_DIR = PREPARED_DIR / "images" / "val"

MODEL_PATH = BASE_DIR / "yolo11n.pt"

# Number of images used for validation
VAL_RATIO = 0.20

# Reproducible split
RANDOM_SEED = 42


# ============================================================
# BIOMEDICAL WASTE CLASSES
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
# CREATE DIRECTORIES
# ============================================================

def create_directories():

    TRAIN_DIR.mkdir(parents=True, exist_ok=True)
    VAL_DIR.mkdir(parents=True, exist_ok=True)

    print("\nDirectories ready.")


# ============================================================
# PREPARE DATASET
# ============================================================

def prepare_dataset():

    print("\n==============================================")
    print("PREPARING BIOMEDICAL WASTE DATASET")
    print("==============================================")

    random.seed(RANDOM_SEED)

    total_train = 0
    total_val = 0

    for class_id, class_name in enumerate(CLASSES):

        source_dir = RAW_DIR / class_name

        if not source_dir.exists():

            print(f"\nWARNING: Missing folder: {class_name}")
            continue

        images = []

        for extension in ["*.jpg", "*.jpeg", "*.png"]:

            images.extend(source_dir.glob(extension))

        if not images:

            print(f"\nWARNING: No images found: {class_name}")
            continue

        random.shuffle(images)

        split_index = int(len(images) * (1 - VAL_RATIO))

        train_images = images[:split_index]
        val_images = images[split_index:]

        train_class_dir = TRAIN_DIR / class_name
        val_class_dir = VAL_DIR / class_name

        train_class_dir.mkdir(parents=True, exist_ok=True)
        val_class_dir.mkdir(parents=True, exist_ok=True)

        for image in train_images:

            destination = train_class_dir / image.name

            if not destination.exists():

                shutil.copy2(image, destination)

        for image in val_images:

            destination = val_class_dir / image.name

            if not destination.exists():

                shutil.copy2(image, destination)

        total_train += len(train_images)
        total_val += len(val_images)

        print(
            f"{class_name:<35} "
            f"Train: {len(train_images):4d} | "
            f"Val: {len(val_images):4d}"
        )

    print("\n----------------------------------------------")
    print(f"Total training images   : {total_train}")
    print(f"Total validation images : {total_val}")
    print(f"Total images            : {total_train + total_val}")
    print("----------------------------------------------")


# ============================================================
# CREATE DATA.YAML
# ============================================================

def create_yaml():

    yaml_path = PREPARED_DIR / "data.yaml"

    yaml_content = f"""path: {PREPARED_DIR.as_posix()}
train: images/train
val: images/val

nc: {len(CLASSES)}

names:
"""

    for index, class_name in enumerate(CLASSES):

        yaml_content += f"  {index}: {class_name}\n"

    yaml_path.write_text(
        yaml_content,
        encoding="utf-8"
    )

    print("\nCreated:")
    print(yaml_path)

    return yaml_path


# ============================================================
# TRAIN MODEL
# ============================================================

def train_model(yaml_path):

    print("\n==============================================")
    print("STARTING YOLO TRAINING")
    print("==============================================")

    print("\nLoading YOLO11 model...")

    model = YOLO(str(MODEL_PATH))

    results = model.train(

        data=str(yaml_path),

        epochs=30,

        imgsz=640,

        batch=8,

        device="cpu",

        workers=2,

        patience=10,

        project=str(BASE_DIR / "runs"),

        name="biomedical_waste",

        exist_ok=True,

        pretrained=True,

        verbose=True,
    )

    print("\n==============================================")
    print("TRAINING COMPLETED")
    print("==============================================")

    print("\nTraining results:")
    print(results)

    best_model = (
        BASE_DIR
        / "runs"
        / "biomedical_waste"
        / "weights"
        / "best.pt"
    )

    if best_model.exists():

        print("\nBEST MODEL:")
        print(best_model)

        print(
            "\nThis is the model we will use for "
            "biomedical waste detection."
        )

    else:

        print(
            "\nWARNING: best.pt was not found. "
            "Check the training output."
        )


# ============================================================
# MAIN
# ============================================================

def main():

    print("\n")
    print("================================================")
    print("   SMART MEDICAL WASTE - AI VISION TRAINING")
    print("================================================")

    print(f"\nDataset location:")
    print(RAW_DIR)

    print(f"\nNumber of classes: {len(CLASSES)}")

    create_directories()

    prepare_dataset()

    yaml_path = create_yaml()

    train_model(yaml_path)

    print("\n================================================")
    print("AI VISION TRAINING FINISHED")
    print("================================================")


if __name__ == "__main__":
    main()
    