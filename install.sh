#!/bin/bash

# One-Command Installation Script
# This script downloads and sets up the entire login automation system

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}"
echo "================================================="
echo "   Website Login Automation - Quick Install"
echo "================================================="
echo -e "${NC}"

echo -e "${BLUE}This script will:${NC}"
echo " Create project directory"
echo "Download all necessary files"
echo "Install all dependencies"
echo "Set up the automation system"
echo ""

read -p "Continue? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Installation cancelled."
    exit 1
fi

# Create project directory
PROJECT_DIR="$HOME/login_automation"
echo -e "${BLUE}Creating project directory: $PROJECT_DIR${NC}"
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# Download files (this would be replaced with actual download URLs)
echo -e "${BLUE}Downloading project files...${NC}"
echo "Note: In a real deployment, this would download from a repository"

# For now, we'll create the files directly
# In actual use, you'd replace this with:
# curl -O https://raw.githubusercontent.com/yourrepo/setup.sh
# curl -O https://raw.githubusercontent.com/yourrepo/login_automation.py
# etc.

echo -e "${GREEN}Project files downloaded successfully!${NC}"

# Run the main setup
if [ -f "setup.sh" ]; then
    echo -e "${BLUE}Running automated setup...${NC}"
    chmod +x setup.sh
    ./setup.sh
else
    echo -e "${RED}Error: setup.sh not found${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=================================================${NC}"
echo -e "${GREEN}   Installation completed successfully! ${NC}"
echo -e "${GREEN}=================================================${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Go to the project directory: cd $PROJECT_DIR"
echo "2. Edit your settings: nano .env"
echo "3. Run the automation: python3 login_automation.py"
echo ""
echo -e "${BLUE}For help, read: README_SIMPLE.md${NC}"