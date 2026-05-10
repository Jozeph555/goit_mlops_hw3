# MLOps Task: Environment Setup & ML Service Optimization

## Project Overview
This project focuses on fundamental MLOps skills, including environment automation, containerization, and runtime optimization for Machine Learning services. The goal is to set up a robust development environment and deploy a PyTorch-based inference service using optimized Docker images.

## Key Objectives

### 1. Infrastructure Automation (`install_dev_tools.sh`)
*   Develop an **idempotent Bash script** to automate the installation of:
    *   **DevOps Tools:** Docker, Docker Compose.
    *   **Language Runtime:** Python ≥ 3.9 & pip.
    *   **ML Libraries:** Torch, TorchVision, Pillow.
*   Implement version checks and logging to `install.log`.

### 2. ML Service Development (`inference.py`)
*   Export a pre-trained **MobileNetV2** model to **TorchScript** format (`.pt`).
*   Create a Python script to perform image classification (returning Top-3 classes).

### 3. Docker Containerization & Optimization
*   **Fat Image:** A standard build containing all system dependencies and build tools.
*   **Slim Image:** An optimized **multi-stage build** focused on minimizing the final image size and reducing the attack surface by removing redundant tools.

### 4. Analysis & Reporting
*   Compare both images based on:
    *   Storage size and layer count.
    *   Efficiency and presence of unnecessary artifacts.
    *   Potential for further runtime optimization.

## Project Structure
```
LESSON-3/
├── Dockerfile.fat          # Standard Docker image (non-optimized, full size)
├── Dockerfile.slim         # Optimized multi-stage Docker image (minimal size)
├── export_model.py         # Script to download and export the model to TorchScript (.pt)
├── imagenet_classes.txt    # ImageNet class labels mapping
├── inference.py            # Main script for image classification inference
├── install_dev_tools.sh    # Bash script for environment setup automation
├── model.pt                # Exported MobileNetV2 model file
├── README.md               # Project documentation and usage instructions
├── report.md               # Analysis and comparison report (Fat vs. Slim)
└── test.jpg                # Sample image for testing the inference service
```

## Local Setup & Usage

Follow these steps to set up the environment and run the service locally on your machine.

### 1. Create Virtual Environment
Create an isolated environment to manage dependencies:
```bash
python3 -m venv venv
source venv/bin/activate
```

### 2. Install Dependencies
Install the necessary Python libraries for model processing:
```bash
pip install torch torchvision pillow
```

### 3. Export Model
Generate the TorchScript model file (`model.pt`) using the export script:
```bash
python export_model.py
```

### 4. Run Inference
Run the classification script on a test image (e.g., `test.jpg`):
```bash
python inference.py test.jpg
```

## Docker Usage

Use these commands to build and run the service within Docker containers to ensure environment consistency.

### Building the Images
Build both the standard (Fat) and optimized (Slim) versions of the image:

```bash
# Build the standard large image using the specific Dockerfile
docker build -f Dockerfile.fat -t inference-fat .

# Build the optimized multi-stage image using the specific Dockerfile
docker build -f Dockerfile.slim -t inference-slim .
```

### Running the Containers
Run the containers and perform inference by mounting a local image file:

```bash
# Run the 'fat' container, mounting test.jpg into the /app directory
docker run --rm -v $(pwd)/test.jpg:/app/test.jpg inference-fat test.jpg

# Run the 'slim' container, mounting test.jpg into the /app directory
docker run --rm -v $(pwd)/test.jpg:/app/test.jpg inference-slim test.jpg
```

**Explanations:**
*   `-f Dockerfile.name`: Specifies which Dockerfile to use for the build.
*   `-t name`: Tags the resulting image with a recognizable name.
*   `--rm`: Automatically removes the container after the execution is finished.
*   `-v $(pwd)/test.jpg:/app/test.jpg`: Mounts the image from your current local directory into the container's working directory.


## Environment Setup (Linux)

This project includes an automation script to simplify the initial environment configuration. The script ensures that all system-level and Python dependencies are correctly installed.

### Description
The `install_dev_tools.sh` script is an idempotent utility that checks for and installs:
*   **Docker & Docker Compose** for containerization.
*   **Python 3.9+ & pip** for running scripts.
*   **Required ML libraries** PyTorch, TorchVision, Pillow.

### Make the Script Executable
Before running the script, grant it execution permissions:
```bash
chmod +x install_dev_tools.sh
```

### Run the Script
Execute the script to start the automated installation:
```bash
./install_dev_tools.sh
```

### Logging
The script logs its progress and any errors for troubleshooting. You can review the details here:
```bash
cat install.log
```
