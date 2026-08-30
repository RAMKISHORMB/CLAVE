from ultralytics import YOLO
from pathlib import Path

# Load trained model
MODEL_PATH = Path(__file__).parent / "runs" / "biomedical_classifier" / "weights" / "best.pt"

model = YOLO(str(MODEL_PATH))

print("==========================================")
print(" SMART MEDICAL WASTE AI CLASSIFIER")
print("==========================================")
print("Model loaded successfully!")
print(f"Number of classes: {len(model.names)}")
print("Classes:")
print(model.names)


def predict_waste(image_path):
    """
    Classify a medical-waste image using the trained YOLO classification model.
    """

    results = model.predict(
        source=image_path,
        imgsz=224,
        verbose=False
    )

    result = results[0]

    predicted_class_id = int(result.probs.top1)
    confidence = float(result.probs.top1conf)
    predicted_class = model.names[predicted_class_id]

    return {
        "waste_type": predicted_class,
        "confidence": round(confidence, 4),
        "class_id": predicted_class_id
    }


if __name__ == "__main__":

    # CHANGE THIS to an actual image path when testing
    image_path = Path(__file__).parent / "Dataset" / "Raw" / "used_syringes"

    # Pick the first image from the folder
    image_files = list(image_path.glob("*.jpg"))

    if not image_files:
        print("No JPG image found for testing.")
        print(f"Checked: {image_path}")
    else:
        test_image = image_files[0]

        print("\nTesting image:")
        print(test_image)

        prediction = predict_waste(test_image)

        print("\n========== AI RESULT ==========")
        print(f"Waste type : {prediction['waste_type']}")
        print(f"Confidence : {prediction['confidence']}")
        print(f"Class ID   : {prediction['class_id']}")
        print("===============================")