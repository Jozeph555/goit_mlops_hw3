#!/bin/bash

# Log file name
LOG_FILE="install.log"

# Function to log messages with timestamps
log_message() {
    local MESSAGE="$1"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $MESSAGE" | tee -a "$LOG_FILE"
}

log_message "=== Start checking Docker ==="

# Check, if docker is installed, if not - install it
if ! command -v docker &> /dev/null
then
    log_message "Docker is not found. Starting installation..."
    
    # Install Docker
    if curl -fsSL https://get.docker.com -o get-docker.sh 2> /dev/null; then
        log_message "Docker installation script downloaded successfully."
        
        sudo sh get-docker.sh >> "$LOG_FILE" 2>&1
        
        if [ $? -eq 0 ]; then
            log_message "Docker installation completed successfully."
        else
            log_message "ERROR: Failed to install Docker."
        fi

        # Remove the temporary script file
        rm get-docker.sh

    else 
        log_message "ERROR: Failed to download Docker installation script."
    fi
    
else
    log_message "Docker is already installed: $(docker --version)"
fi

log_message "=== Finish checking Docker ==="

log_message "=== Start checking Docker Compose ==="

if docker compose version &> /dev/null; then
    log_message "Docker Compose (V2) is already installed: $(docker compose version)"
elif command -v docker-compose &> /dev/null; then
    log_message "Docker Compose (V1) is already installed: $(docker-compose --version)"
else
    log_message "Docker Compose is not found. Starting installation..."

    DOCKER_CONFIG=${DOCKER_CONFIG:-$HOME/.docker}

    # Create the cli-plugins directory
    mkdir -p $DOCKER_CONFIG/cli-plugins >> "$LOG_FILE" 2>&1

    log_message "Downloading Docker Compose plugin..."

    if curl -SL https://github.com/docker/compose/releases/download/v5.1.2/docker-compose-linux-x86_64 -o $DOCKER_CONFIG/cli-plugins/docker-compose >> "$LOG_FILE" 2>&1; then
        log_message "Docker Compose plugin downloaded successfully."
        
        # Set execution permissions
        chmod +x $DOCKER_CONFIG/cli-plugins/docker-compose
    
        if docker compose version &> /dev/null; then
            log_message "Docker Compose plugin installed and verified successfully."
        else
            log_message "ERROR: Failed to verify Docker Compose plugin installation."
        fi
    else
        log_message "ERROR: Failed to download Docker Compose plugin."
    fi
fi

log_message "=== Finish checking Docker Compose ==="

log_message "=== Start checking Python ==="

# Function to install Python
install_python() {
    log_message "Updating package lists and installing Python 3.9..."
    sudo apt-get update >> "$LOG_FILE" 2>&1
    # Installing software-properties-common for add-apt-repository
    sudo apt-get install -y software-properties-common >> "$LOG_FILE" 2>&1
    # Adding repository with newer versions of Python
    sudo add-apt-repository -y ppa:deadsnakes/ppa >> "$LOG_FILE" 2>&1
    sudo apt-get update >> "$LOG_FILE" 2>&1
    sudo apt-get install -y python3.9 >> "$LOG_FILE" 2>&1
    
    if [ $? -eq 0 ]; then
        log_message "Python 3.9 installed successfully."
    else
        log_message "ERROR: Failed to install Python."
    fi
}

if command -v python3 &> /dev/null; then
    log_message "Python3 found. Checking version..."
    
    if python3 -c "import sys; sys.exit(0 if sys.version_info >= (3,9) else 1)"; then
        log_message "Version of Python is suitable: $(python3 --version)"
    else
        log_message "Version of Python is too old ($(python3 --version))."
        install_python
    fi
else
    log_message "Python3 not found."
    install_python
fi

log_message "=== Finish checking Python ==="

log_message "=== Start checking pip3 ==="

# Check if pip3 is installed, if not - install it
if command -v pip3 &> /dev/null
then
    log_message "pip3 is already installed: $(pip3 --version)"
else
    log_message "pip3 not found. Starting installation..."
    
    # Updating package lists before installation
    sudo apt-get update >> "$LOG_FILE" 2>&1
    
    # Installing python3-pip
    if sudo apt-get install -y python3-pip >> "$LOG_FILE" 2>&1; then
        log_message "pip3 installed successfully."
    else
        log_message "ERROR: Failed to install pip3 through apt-get."
    fi
fi

log_message "=== Finish checking pip3 ==="

# Declare an associative array: [Import_Key]="Pip_Name"
declare -A LIBRARIES
LIBRARIES=(
    ["torch"]="torch"
    ["torchvision"]="torchvision"
    ["PIL"]="pillow"
    ["django"]="django"
)


log_message "=== Start checking Python libraries ==="

for import_name in "${!LIBRARIES[@]}"; do
    pip_name=${LIBRARIES[$import_name]}

    log_message "Checking library: $import_name (пакет $pip_name)..."
    
    if python3 -c "import $import_name" &> /dev/null; then
        log_message "Library [$import_name]: Already installed."
    else
        log_message "Library [$import_name]: Not found. Starting installation..."
        
        # Installation through pip3
        if pip3 install "$pip_name" >> "$LOG_FILE" 2>&1; then
            log_message "Library [$import_name]: Installed successfully."
        else
            log_message "ERROR: Failed to install [$import_name]. Check the log."
        fi
    fi
done

log_message "=== Finish checking Python libraries ==="
