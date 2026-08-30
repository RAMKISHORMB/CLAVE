import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent / "backend"))

from ai_predict import predict_waste

print("=" * 60)
print(" REAL AI → ROBOT INTEGRATION TEST")
print("=" * 60)

image_folder = Path(__file__).parent.parent / "backend" / "Dataset" / "Raw" / "used_syringes"

images = list(image_folder.glob("*.jpg"))

if not images:
    print("ERROR: No image found.")
    exit()

image = images[0]

print("\n[IMAGE]")
print(image)

prediction = predict_waste(image)

print("\n--------------- AI RESULT ----------------")
print("Waste Type :", prediction["waste_type"])
print("Confidence :", prediction["confidence"])
print("Class ID   :", prediction["class_id"])

waste_type = prediction["waste_type"]

if waste_type in [
    "used_syringes",
    "scalpels",
    "forceps",
    "hemostats",
    "tweezers",
    "mayo_scissors",
    "episiotomy_scissors",
    "stitch_removal_scissors"
]:
    compartment = "C1"
    category = "SHARPS"

elif waste_type in [
    "used_medical_gloves",
    "used_masks",
    "blood_soaked_bandages",
    "used_medical_paper"
]:
    compartment = "C2"
    category = "INFECTIOUS"

elif waste_type in [
    "expired_tablets",
    "vaccine_or_medicine_vials",
    "ampoules_full",
    "ampuoles_broken",
    "syrup_bottles"
]:
    compartment = "C3"
    category = "PHARMACEUTICAL"

else:
    compartment = "C4"
    category = "GENERAL"

print("\n------------- ROBOT DECISION -------------")
print("Compartment:", compartment)
print("Category   :", category)
print("Action     :", f"SEGREGATE INTO {compartment}")

print("\n" + "=" * 60)
print(" REAL AI → ROBOT PIPELINE COMPLETE")
print("=" * 60)