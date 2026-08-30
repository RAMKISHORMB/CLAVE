import os
import shutil
import random

SOURCE_DIR = "Dataset/Raw"
OUTPUT_DIR = "Dataset/Processed"

TRAIN_RATIO = 0.8
RANDOM_SEED = 42

random.seed(RANDOM_SEED)

IMAGE_EXTENSIONS = {
    ".jpg",
    ".jpeg",
    ".png",
    ".webp",
}

train_dir = os.path.join(OUTPUT_DIR, "train")
val_dir = os.path.join(OUTPUT_DIR, "val")

os.makedirs(train_dir, exist_ok=True)
os.makedirs(val_dir, exist_ok=True)

classes = [
    d for d in os.listdir(SOURCE_DIR)
    if os.path.isdir(os.path.join(SOURCE_DIR, d))
]

classes.sort()

print("=" * 60)
print("BIOMEDICAL WASTE DATASET PREPARATION")
print("=" * 60)

print(f"\nClasses found: {len(classes)}")

total_train = 0
total_val = 0

for class_name in classes:

    source_class = os.path.join(
        SOURCE_DIR,
        class_name
    )

    train_class = os.path.join(
        train_dir,
        class_name
    )

    val_class = os.path.join(
        val_dir,
        class_name
    )

    os.makedirs(train_class, exist_ok=True)
    os.makedirs(val_class, exist_ok=True)

    images = [
        f
        for f in os.listdir(source_class)
        if os.path.splitext(f)[1].lower()
        in IMAGE_EXTENSIONS
    ]

    random.shuffle(images)

    split_index = int(
        len(images) * TRAIN_RATIO
    )

    train_images = images[:split_index]
    val_images = images[split_index:]

    for image in train_images:

        shutil.copy2(
            os.path.join(
                source_class,
                image
            ),
            os.path.join(
                train_class,
                image
            )
        )

    for image in val_images:

        shutil.copy2(
            os.path.join(
                source_class,
                image
            ),
            os.path.join(
                val_class,
                image
            )
        )

    total_train += len(train_images)
    total_val += len(val_images)

    print(
        f"{class_name:<35} "
        f"Train: {len(train_images):4d} "
        f"Val: {len(val_images):4d}"
    )

print("\n" + "=" * 60)

print(f"Total training images   : {total_train}")
print(f"Total validation images : {total_val}")
print(f"Total images            : {total_train + total_val}")

print("=" * 60)
print("\nDataset preparation completed!")
