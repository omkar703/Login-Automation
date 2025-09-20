#!/bin/bash

# Website Login Automation - Automated Setup Script
# This script will automatically install everything needed to run the login automation

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# Banner
echo -e "${PURPLE}"
echo "=========================================="
echo "  Website Login Automation Setup"
echo "=========================================="
echo -e "${NC}"

# Check if running on supported OS
print_step "Checking operating system..."
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    print_status "Linux detected - proceeding with setup"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    print_error "macOS detected - this script is designed for Linux"
    print_warning "Please install dependencies manually and follow the README"
    exit 1
elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" ]]; then
    print_error "Windows detected - this script is designed for Linux"
    print_warning "Please use Windows Subsystem for Linux (WSL) or install dependencies manually"
    exit 1
else
    print_warning "Unknown operating system: $OSTYPE"
    print_status "Attempting to proceed anyway..."
fi

# Check if script is run from the correct directory
if [[ ! -f "login_automation.py" ]]; then
    print_error "login_automation.py not found in current directory"
    print_error "Please run this script from the login_test directory"
    exit 1
fi

# Update package list
print_step "Updating package list..."
if sudo apt update > /dev/null 2>&1; then
    print_status "Package list updated successfully"
else
    print_warning "Failed to update package list - continuing anyway"
fi

# Install Python3 and pip if not already installed
print_step "Checking Python3 installation..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
    print_status "Python3 is already installed (version: $PYTHON_VERSION)"
else
    print_step "Installing Python3..."
    if sudo apt install -y python3 python3-pip; then
        print_status "Python3 installed successfully"
    else
        print_error "Failed to install Python3"
        exit 1
    fi
fi

# Install pip if not available
print_step "Checking pip installation..."
if command -v pip3 &> /dev/null; then
    print_status "pip3 is already installed"
else
    print_step "Installing pip3..."
    if sudo apt install -y python3-pip; then
        print_status "pip3 installed successfully"
    else
        print_error "Failed to install pip3"
        exit 1
    fi
fi

# Install Google Chrome if not already installed
print_step "Checking Google Chrome installation..."
if command -v google-chrome &> /dev/null; then
    CHROME_VERSION=$(google-chrome --version 2>/dev/null | awk '{print $3}')
    print_status "Google Chrome is already installed (version: $CHROME_VERSION)"
else
    print_step "Installing Google Chrome..."
    
    # Download and install Chrome
    cd /tmp
    if wget -q -O google-chrome-stable_current_amd64.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb; then
        if sudo dpkg -i google-chrome-stable_current_amd64.deb; then
            print_status "Google Chrome installed successfully"
        else
            print_warning "Chrome installation had issues, trying to fix dependencies..."
            sudo apt --fix-broken install -y
        fi
        rm google-chrome-stable_current_amd64.deb
    else
        print_error "Failed to download Google Chrome"
        exit 1
    fi
    
    # Go back to project directory
    cd - > /dev/null
fi

# Install required Python packages
print_step "Installing Python packages..."
if pip3 install -r requirements.txt --user; then
    print_status "Python packages installed successfully"
else
    print_error "Failed to install Python packages"
    exit 1
fi

# Check if ChromeDriver exists and matches Chrome version
print_step "Checking ChromeDriver..."
CHROME_VERSION=$(google-chrome --version 2>/dev/null | awk '{print $3}')
CHROME_MAJOR_VERSION=$(echo $CHROME_VERSION | cut -d. -f1)

if [[ -f "chromedriver" ]]; then
    CHROMEDRIVER_VERSION=$(./chromedriver --version 2>/dev/null | awk '{print $2}' || echo "unknown")
    CHROMEDRIVER_MAJOR_VERSION=$(echo $CHROMEDRIVER_VERSION | cut -d. -f1)
    
    if [[ "$CHROME_MAJOR_VERSION" == "$CHROMEDRIVER_MAJOR_VERSION" ]]; then
        print_status "ChromeDriver version matches Chrome version"
    else
        print_warning "ChromeDriver version mismatch - downloading correct version..."
        rm -f chromedriver
    fi
else
    print_step "ChromeDriver not found - downloading..."
fi

# Download ChromeDriver if needed
if [[ ! -f "chromedriver" ]]; then
    print_step "Downloading ChromeDriver for Chrome version $CHROME_VERSION..."
    
    # Try to download the exact version, fallback to latest if not available
    DOWNLOAD_URL="https://storage.googleapis.com/chrome-for-testing-public/${CHROME_VERSION}/linux64/chromedriver-linux64.zip"
    
    if wget -q --spider "$DOWNLOAD_URL" 2>/dev/null; then
        print_status "Downloading ChromeDriver version $CHROME_VERSION"
        wget -O chromedriver-linux64.zip "$DOWNLOAD_URL"
    else
        print_warning "Exact version not found, trying latest stable..."
        # Get the latest version
        LATEST_VERSION=$(curl -s "https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions.json" | grep -o '"version":"[^"]*"' | head -1 | cut -d'"' -f4)
        DOWNLOAD_URL="https://storage.googleapis.com/chrome-for-testing-public/${LATEST_VERSION}/linux64/chromedriver-linux64.zip"
        wget -O chromedriver-linux64.zip "$DOWNLOAD_URL"
    fi
    
    # Extract ChromeDriver
    if unzip -q chromedriver-linux64.zip; then
        cp chromedriver-linux64/chromedriver .
        chmod +x chromedriver
        rm -rf chromedriver-linux64.zip chromedriver-linux64/
        print_status "ChromeDriver installed successfully"
    else
        print_error "Failed to extract ChromeDriver"
        exit 1
    fi
fi

# Create .env file if it doesn't exist
print_step "Setting up configuration..."
if [[ ! -f ".env" ]]; then
    if [[ -f ".env.example" ]]; then
        cp .env.example .env
        print_status "Configuration file created from template"
    else
        print_error ".env.example not found"
        exit 1
    fi
else
    print_status "Configuration file already exists"
fi

# Make the main script executable
chmod +x login_automation.py

# Final checks
print_step "Running final checks..."

# Check if all required files exist
REQUIRED_FILES=("login_automation.py" "requirements.txt" ".env" "chromedriver")
for file in "${REQUIRED_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        print_status "✓ $file exists"
    else
        print_error "✗ $file is missing"
        exit 1
    fi
done

# Test ChromeDriver
if ./chromedriver --version > /dev/null 2>&1; then
    CHROMEDRIVER_VERSION=$(./chromedriver --version | awk '{print $2}')
    print_status "✓ ChromeDriver working (version: $CHROMEDRIVER_VERSION)"
else
    print_error "✗ ChromeDriver test failed"
    exit 1
fi

# Test Python imports
if python3 -c "import selenium, dotenv; print('All Python packages imported successfully')" > /dev/null 2>&1; then
    print_status "✓ Python packages working"
else
    print_error "✗ Python package test failed"
    exit 1
fi

print_success "=========================================="
print_success "  Setup completed successfully! "
print_success "=========================================="

echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "1. Edit the .env file with your website details:"
echo "   nano .env"
echo ""
echo "2. Run the login automation:"
echo "   python3 login_automation.py"
echo ""
echo -e "${YELLOW}Important:${NC} Make sure to update the .env file with your actual"
echo "website URL, username, and password before running the automation."
echo ""
echo -e "${GREEN}For detailed instructions, check the README.md file.${NC}"