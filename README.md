# CLAVE — Autonomous Mobile Robot (AMR)

### AI-Based Medical Waste Detection, Intelligent Navigation & Autonomous Collection

**CLAVE** is an Autonomous Mobile Robot (AMR) project designed for smart
healthcare waste management, combining computer vision, intelligent
decision-making, and autonomous collection workflows.
<div align="center">
  <img src="docs/assets/clave-banner.svg" alt="CLAVE — Intelligent Medical Waste Management" width="100%" />

  <p><strong>AI-assisted medical-waste classification · Mobile collection concept · Software robot simulation</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Computer_Vision-YOLO-7C3AED?style=for-the-badge" alt="Computer Vision" />
    <img src="https://img.shields.io/badge/API-FastAPI-009688?style=for-the-badge" alt="FastAPI" />
    <img src="https://img.shields.io/badge/Web-React-61DAFB?style=for-the-badge" alt="React" />
    <img src="https://img.shields.io/badge/Mobile-Flutter-02569B?style=for-the-badge" alt="Flutter" />
    <img src="https://img.shields.io/badge/Simulation-Python-3776AB?style=for-the-badge" alt="Python" />
  </p>

  <p><a href="#overview">Overview</a> · <a href="#system-architecture">Architecture</a> · <a href="#computer-vision">Computer Vision</a> · <a href="#robot-simulation">Robot Simulation</a> · <a href="#run-locally">Run Locally</a> · <a href="#roadmap">Roadmap</a></p>
</div>

---

## Overview

**CLAVE** is a software-focused prototype for intelligent medical-waste identification and collection workflows. The repository brings together a Python API and model-inference code, a React web client, a Flutter mobile application, and a Python hospital-environment robot simulation.

The intended workflow is to identify a waste item, associate the predicted class with a handling/compartment decision, and represent collection and segregation as a robot mission. The current repository contains these components at different levels of integration; it should be treated as a prototype, not a validated clinical or production robot system.

## At a glance

| Area | What is in this repository | Current evidence |
|---|---|---|
| Computer vision | Ultralytics model loading and image classification helpers; trained `best.pt` weights | `backend/ai_predict.py`, `backend/ai_robot_bridge.py`, `backend/runs/biomedical_classifier/weights/best.pt` |
| API | FastAPI service with health, class-list and image-prediction routes | `backend/app/main.py` |
| Web | React + Vite client; currently displays backend health status | `frontend/src/App.jsx` |
| Mobile | Flutter application with camera/image-picker and HTTP dependencies; mission-state UI | `mobile/lib/` |
| Robot simulation | Grid-based hospital map, A* path planning, obstacle-avoidance logic, robot state and segregation simulation | `robot_simulation/` |
| Demo | Project automation video | [`CLAVE AUTOMATION VIDEO.mp4`](CLAVE%20AUTOMATION%20VIDEO.mp4) |

## System architecture

![CLAVE system architecture](docs/assets/clave-architecture.svg)

The diagram describes the repository's software components and the intended data flow. It does **not** imply that all components currently communicate end-to-end or that the simulation controls physical hardware.

### Workflow concept

![Classification and mission workflow](docs/assets/clave-workflow.svg)

1. An image is supplied to the prediction component/API.
2. The model returns a predicted class and confidence (subject to the model task and available weights).
3. Waste-mapping logic associates supported classes with a compartment or a safety hold.
4. The robot simulation demonstrates navigation, obstacle handling and segregation logic in a virtual hospital grid.

## Computer vision

Relevant implementation:

- `backend/ai_predict.py` — loads the trained Ultralytics model and exposes an image prediction helper.
- `backend/ai_robot_bridge.py` — model inference and a confidence-based robot decision helper.
- `backend/app/main.py` — API-side class definitions, model loading and `/predict` route.
- `backend/train_model.py`, `backend/train_classifier.py`, `backend/prepare_dataset.py` — dataset preparation/training workflows.
- `backend/runs/biomedical_classifier/weights/best.pt` — included trained model weights.

The API source declares **23 class labels**. A declared class count is not the same as verified model accuracy. Add measured precision, recall, mAP, a confusion matrix and a held-out test-set description only after running and recording a reproducible evaluation.

## Robot simulation

The `robot_simulation/` module is a Python software simulation. Its documented components include:

- `hospital_map.py` — grid-based hospital environment.
- `astar.py` — A* path search using Manhattan distance for four-direction movement.
- `obstacle_avoidance.py` — simulated front/left/right distance decisions.
- `random_navigation.py` — exploration behavior.
- `robot.py` and `robot_state.py` — robot position, battery and state representation.
- `waste_points.py` and `segregation.py` — simulated waste points and compartment decisions.
- `main.py` — simulation orchestration; imports the backend prediction helper.

**Scope note:** the simulation README explicitly describes software simulation only. The repository does not establish real motor, LiDAR, camera, servo, ROS 2 or Nav2 hardware integration. Those should be documented as future work unless separately implemented and demonstrated.

## Applications

### Web client

The current React entry screen requests `http://127.0.0.1:8000/health` and displays the backend status. It is a minimal connectivity/status view, not yet a full operational dashboard.

### Mobile client

The Flutter application includes image/camera-related dependencies and a mission-state interface. Review `mobile/lib/main.dart` and `mobile/lib/ai_classifier.dart` for implementation details and configure the API endpoint for the target environment before testing on a device.

## Repository layout

```text
CLAVE/
├── backend/                 # FastAPI, inference, training and mapping
│   ├── app/                 # API application
│   ├── integration/         # Mission controller integration
│   └── runs/                # Model weights
├── frontend/                # React + Vite web client
├── mobile/                  # Flutter application
├── robot_simulation/        # Python hospital robot simulation
├── docs/assets/             # README banner and architecture diagrams
└── CLAVE AUTOMATION VIDEO.mp4
```

## Run locally

### 1. Backend API

From the repository root (Windows Command Prompt):

```cmd
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Then open `http://127.0.0.1:8000/docs` for the interactive API documentation. Model inference requires the dependencies and weights configured by the backend. If installation fails, check the Python version and package compatibility in `backend/requirements.txt`.

### 2. Web client

Open a second terminal:

```cmd
cd frontend
npm ci
npm run dev
```

The current client expects the API health endpoint at `http://127.0.0.1:8000/health`.

### 3. Mobile client

Install Flutter and an available device/emulator, then:

```cmd
cd mobile
flutter pub get
flutter run
```

For a physical phone, `127.0.0.1` refers to the phone itself; configure the API base URL to the development machine's reachable LAN address and ensure both devices can communicate.

### 4. Robot simulation

The simulation imports `backend/ai_predict.py` and expects model/data assets in the paths referenced by its code. From the repository root:

```cmd
python robot_simulation\main.py
```

Install the backend's required Python packages first. The simulation's real-image path expects a dataset directory that may not be included in this repository; if it is absent, supply a valid test image or adjust the configured path before running.

## Demo

Watch the repository's demonstration video: [CLAVE AUTOMATION VIDEO.mp4](CLAVE%20AUTOMATION%20VIDEO.mp4).

> Add selected, genuine screenshots from the running web client, Flutter app, model prediction output and simulation here as they are captured. Avoid using illustrative stock imagery as evidence of implemented functionality.

## Engineering status and known limitations

- The repository has separate backend, web, mobile and simulation components; end-to-end integration needs verification.
- `backend/integration/mission_controller.py` imports `analyze_waste` from `ai_robot_bridge.py`, while the inspected bridge currently defines `predict_waste` and `robot_decision`. The mission-controller import therefore needs reconciliation before that integration can be considered runnable.
- Waste-to-compartment mappings differ between `backend/app/main.py`, `backend/ai_robot_bridge.py` and `backend/waste_mapping.py`. Establish one authoritative mapping and add tests before relying on physical segregation decisions.
- The simulation documentation describes simulated sensors and software-only behavior. Do not represent these as real sensor/hardware measurements.
- No verified model evaluation metrics are published in this README yet.

## Roadmap

- [ ] Establish a single source of truth for all waste-class/compartment mappings.
- [ ] Repair and test the mission-controller ↔ AI bridge interface.
- [ ] Add unit tests for prediction response handling, confidence thresholds and mapping fallbacks.
- [ ] Add reproducible model evaluation results and sample predictions.
- [ ] Capture authentic web, mobile and simulation screenshots.
- [ ] Add CI checks for Python, frontend and Flutter components.
- [ ] Document deployment configuration and API environment variables.
- [ ] Evaluate ROS 2 / Nav2 / sensor integration as a separately scoped hardware milestone.

## Contributing

Issues and pull requests are welcome. For proposed changes, include the affected component, setup steps, test evidence and screenshots/logs where relevant.

## Disclaimer

CLAVE is an engineering prototype for demonstration and development. It is not certified medical-waste handling equipment and must not be used to make real clinical, infection-control or waste-disposal decisions without appropriate expert validation, regulatory review and hardware safety testing.

---

<div align="center">
  <sub>CLAVE · Intelligent Medical Waste Management Prototype · Built with computer vision, software engineering and robotics simulation</sub>
</div>
