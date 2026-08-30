# SMART MOBILE MEDICAL-WASTE COLLECTION & SEGREGATION ROBOT

## Robot Simulation and Autonomous Navigation Module

## 1. Project Purpose

This project is a lightweight Python software simulation of an autonomous mobile robot designed for medical-waste collection and segregation inside a hospital environment.

The simulation demonstrates:

* Random exploration of a hospital environment
* Detection of simulated waste points
* Navigation to known destinations
* A* path planning
* Obstacle detection and avoidance
* Waste collection
* AI classification placeholder
* Waste segregation
* Robot state management
* Battery monitoring
* Return-to-base behavior

This is a **software simulation only**. It does not control any real hardware such as motors, sensors, cameras, servos, or robotic components.

---

## 2. Folder Structure

```text
robot_simulation/
│
├── main.py
├── robot.py
├── random_navigation.py
├── astar.py
├── obstacle_avoidance.py
├── hospital_map.py
├── waste_points.py
├── segregation.py
├── robot_state.py
└── README.md
```

---

## 3. Robot Architecture

The simulation is divided into independent and modular components.

### `main.py`

Controls the complete simulation and demonstrates the robot mission.

### `robot.py`

Contains the `Robot` class and manages:

* Robot position
* Orientation
* Speed
* Battery
* Current state
* Current target
* Collected waste
* Movement
* Battery consumption
* Return to base

### `robot_state.py`

Contains the robot state machine.

### `hospital_map.py`

Creates the simulated grid-based hospital environment.

### `random_navigation.py`

Controls semi-random exploration when the robot does not have a known destination.

### `astar.py`

Implements A* path planning for navigation to known destinations.

### `obstacle_avoidance.py`

Simulates obstacle detection and avoidance using sensor-distance values.

### `waste_points.py`

Creates simulated waste locations and provides an AI classification placeholder.

### `segregation.py`

Maps classified waste to the correct compartment based on waste type and confidence.

---

## 4. Random Exploration Algorithm

Random exploration is used when the robot does not know the location of its next destination.

The robot does not choose completely random coordinates across the entire hospital map.

Instead, it:

1. Checks the current position.
2. Finds nearby valid neighboring cells.
3. Avoids walls and obstacles.
4. Prefers locations that have not been visited.
5. Selects a valid nearby direction.
6. Revisits locations only when necessary.

This creates a semi-random exploration strategy that simulates the robot searching the hospital environment for waste.

---

## 5. A* Path Planning Algorithm

A* is used when the robot knows its destination.

Examples include:

* Known waste locations
* Charging station
* Base location
* Assigned collection points

The A* implementation uses:

* Open set
* Closed/visited set
* G cost
* H heuristic
* F cost where `F = G + H`
* Parent tracking
* Path reconstruction

The simulation uses Manhattan distance as the heuristic because the hospital map uses four-direction movement:

* Up
* Down
* Left
* Right

A* avoids blocked cells and generates a safe path between the start and goal positions.

Example path:

```text
[(1, 1), (2, 1), (3, 1), (3, 2), (3, 3)]
```

---

## 6. Obstacle Avoidance

Obstacle avoidance has priority over normal navigation.

The simulation uses virtual sensor distances:

* Front distance
* Left distance
* Right distance

The configurable rules are:

| Distance            | Robot Action   |
| ------------------- | -------------- |
| Less than 0.30 m    | EMERGENCY STOP |
| 0.30 m to 0.60 m    | AVOID          |
| 0.60 m to 1.00 m    | SLOW DOWN      |
| Greater than 1.00 m | CLEAR          |

When an obstacle blocks the robot:

1. The robot detects the obstacle.
2. The robot stops.
3. Left and right distances are checked.
4. A safer direction is selected.
5. The robot avoids the obstacle.
6. The mission can continue.

The robot must never continue blindly through an obstacle.

---

## 7. Waste-Point System

The hospital contains simulated waste points.

Each waste point contains:

* X position
* Y position
* Waste type
* Classification confidence

Example:

```python
WastePoint(
    x=5,
    y=3,
    waste_type="used_syringes",
    confidence=0.96
)
```

The waste points are used only for simulation purposes.

---

## 8. AI Classification Placeholder

This project does not implement YOLO11.

Instead, a placeholder function simulates the future AI model output:

```python
{
    "class_name": "used_syringes",
    "confidence": 0.96
}
```

The real YOLO11 model can later replace this placeholder through a simple interface.

The robot simulation therefore remains independent of the machine-learning training project.

---

## 9. Waste Segregation System

The simulation maps medical waste to four compartments.

### C1_SHARPS

Examples:

* used_syringes
* scalpels
* episiotomy_scissors
* forceps
* hemostats
* mayo_scissors
* stitch_removal_scissors
* tweezers

### C2_INFECTIOUS

Examples:

* used_medical_gloves
* blood_soaked_bandages
* used_masks
* used_medical_paper

### C3_PHARMACEUTICAL

Examples:

* expired_tablets
* vaccine_or_medicine_vials
* ampoules_full
* ampuoles_broken
* syrup_bottles
* disinfectant_bottles

### C4_GENERAL_OTHER

Examples:

* iv_bottles
* general_organic_waste
* waterbottles
* human_organs
* uncategorized_or_overlapping

---

## 10. Confidence Rules

The classification confidence determines whether waste is automatically segregated.

| Confidence    | Action    |
| ------------- | --------- |
| 0.80 or above | ACCEPT    |
| 0.60 to 0.79  | RE-SCAN   |
| Below 0.60    | UNCERTAIN |

Low-confidence waste is not automatically segregated.

The servo mechanism is simulated using console output only.

---

## 11. Robot State Machine

The robot can operate in the following states:

* IDLE
* EXPLORING
* NAVIGATING
* APPROACHING_WASTE
* SCANNING
* CLASSIFIED
* LOW_CONFIDENCE
* OBSTACLE_DETECTED
* AVOIDING
* SEGREGATING
* MISSION_COMPLETE
* RETURNING
* LOW_BATTERY
* EMERGENCY_STOP
* ERROR

State changes are displayed in the terminal during the simulation.

Example:

```text
[STATE] EXPLORING -> SCANNING
```

---

## 12. Battery Simulation

The robot begins with a simulated battery level.

Battery power is consumed as the robot moves.

When the battery becomes low, the robot:

1. Detects the low battery condition.
2. Changes to the `LOW_BATTERY` state.
3. Changes to the `RETURNING` state.
4. Calculates a path to the base.
5. Uses A* to return to its starting location.

---

## 13. Required Demonstration Cases

### CASE 1 — Normal Waste

Input:

```text
Waste: used_syringes
Confidence: 0.96
```

Expected result:

```text
ACCEPT
C1_SHARPS
```

---

### CASE 2 — Low Confidence

Input:

```text
Waste: used_masks
Confidence: 0.68
```

Expected result:

```text
RE-SCAN
```

The waste is not automatically segregated.

---

### CASE 3 — Obstacle

Input:

```text
Front obstacle distance: 0.25 m
```

Expected result:

```text
EMERGENCY STOP
Obstacle avoidance
```

The robot stops and selects a safe direction.

---

### CASE 4 — A* Navigation

The robot receives a known destination.

Expected result:

```text
A* calculates a safe path.
Robot follows the path.
Robot reaches the destination.
```

---

## 14. ASCII Hospital Map

The hospital environment is displayed in the terminal.

Legend:

```text
# = Wall or obstacle
. = Free space
R = Robot
W = Waste point
```

Example:

```text
###############
#R.....#......#
#.###..#.###..#
#...#W.....#..#
###############
```

---

## 15. Important Navigation Logic

The final robot uses both Random Exploration and A* Path Planning.

### Random Exploration

Answers:

```text
Where should the robot search next when no target is known?
```

Used when the robot is searching the hospital environment.

### A* Path Planning

Answers:

```text
How should the robot reach a known target?
```

Used when the destination is known.

### Obstacle Avoidance

Answers:

```text
What should the robot do if something blocks its path?
```

Obstacle avoidance has priority over normal movement.

### Waste Segregation

Answers:

```text
Which compartment should receive the waste?
```

The segregation system uses the AI classification result and confidence level.

---

## 16. Future YOLO11 Integration

The future trained YOLO11 model can connect to this simulation by replacing the AI placeholder.

The expected interface is:

```python
{
    "class_name": detected_waste_class,
    "confidence": classification_confidence
}
```

The robot simulation can then:

1. Receive the predicted waste class.
2. Receive the confidence score.
3. Check the confidence.
4. Select the correct compartment.
5. Segregate the waste when confidence is sufficient.

### System Responsibility

**YOLO11 answers:**

```text
WHAT IS THE WASTE?
```

**A* answers:**

```text
HOW SHOULD THE ROBOT REACH THE TARGET?
```

**Obstacle Avoidance answers:**

```text
WHAT SHOULD THE ROBOT DO IF SOMETHING BLOCKS ITS PATH?
```

**Segregation answers:**

```text
WHICH COMPARTMENT SHOULD RECEIVE THE WASTE?
```

---

## 17. Running the Simulation

Open the terminal inside the `robot_simulation` folder and run:

```bash
python main.py
```

The simulation will demonstrate:

* Robot initialization
* Hospital map visualization
* Random exploration
* Waste detection
* AI placeholder classification
* Waste segregation
* Low-confidence handling
* Obstacle detection
* Obstacle avoidance
* A* navigation
* Battery monitoring
* Return to base
* Mission completion

---

## 18. External Dependencies

No external dependencies are required.

The project uses only standard Python libraries.

The project does not require:

* YOLO
* PyTorch
* OpenCV
* ROS
* NumPy
* Pygame
* Autodesk Fusion API

---

## 19. Project Independence

This robot simulation module is independent of the machine-learning training project.

It does not require access to:

* YOLO11 training files
* Dataset files
* Training runs
* Model-training code
* CAD or Autodesk Fusion files

The module is designed to connect to the main project later through simple interfaces.

---

## 20. Final Output

A successful simulation ends with output similar to:

```text
============================================================
MISSION COMPLETE
============================================================

[STATE] RETURNING -> MISSION_COMPLETE

Final Robot Position: (1, 1)

Collected Waste:
['used_syringes', 'expired_tablets']

Simulation completed successfully.
```

# END OF README
