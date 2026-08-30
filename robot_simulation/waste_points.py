from dataclasses import dataclass


@dataclass
class WastePoint:
    x: int
    y: int
    waste_type: str
    confidence: float

    def get_position(self):
        return (self.x, self.y)


def get_waste_points():
    """
    Returns simulated waste points.

    The confidence and class name act as a placeholder
    for the future YOLO11 model output.
    """

    return [
        # CASE 1: Normal waste
        WastePoint(
            x=5,
            y=3,
            waste_type="used_syringes",
            confidence=0.96
        ),

        # CASE 2: Low confidence waste
        WastePoint(
            x=10,
            y=5,
            waste_type="used_masks",
            confidence=0.68
        ),

        # Additional waste
        WastePoint(
            x=3,
            y=7,
            waste_type="expired_tablets",
            confidence=0.91
        )
    ]


def simulate_ai_detection(waste_point):
    """
    Placeholder for future YOLO11 integration.

    Future interface:
    The real YOLO11 model can return:
    {
        "class_name": "...",
        "confidence": 0.96
    }
    """

    return {
        "class_name": waste_point.waste_type,
        "confidence": waste_point.confidence
    }