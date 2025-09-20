#!/bin/bash

# Test Setup Script - Verify everything is working

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Testing Login Automation Setup...${NC}"
echo ""

# Test 1: Check if all files exist
echo -e "${BLUE}Test 1: Checking required files...${NC}"
REQUIRED_FILES=("login_automation.py" "setup.sh" ".env" "chromedriver" "README_SIMPLE.md")
for file in "${REQUIRED_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        echo -e "${GREEN}✓ $file exists${NC}"
    else
        echo -e "${RED}✗ $file missing${NC}"
        exit 1
    fi
done

# Test 2: Check Python installation
echo -e "\n${BLUE}Test 2: Checking Python...${NC}"
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    echo -e "${GREEN}✓ Python installed: $PYTHON_VERSION${NC}"
else
    echo -e "${RED}✗ Python not found${NC}"
    exit 1
fi

# Test 3: Check Chrome installation
echo -e "\n${BLUE}Test 3: Checking Google Chrome...${NC}"
if command -v google-chrome &> /dev/null; then
    CHROME_VERSION=$(google-chrome --version)
    echo -e "${GREEN}✓ Chrome installed: $CHROME_VERSION${NC}"
else
    echo -e "${RED}✗ Chrome not found${NC}"
    exit 1
fi

# Test 4: Check ChromeDriver
echo -e "\n${BLUE}Test 4: Checking ChromeDriver...${NC}"
if ./chromedriver --version > /dev/null 2>&1; then
    CHROMEDRIVER_VERSION=$(./chromedriver --version)
    echo -e "${GREEN}✓ ChromeDriver working: $CHROMEDRIVER_VERSION${NC}"
else
    echo -e "${RED}✗ ChromeDriver not working${NC}"
    exit 1
fi

# Test 5: Check Python packages
echo -e "\n${BLUE}Test 5: Checking Python packages...${NC}"
if python3 -c "import selenium, dotenv" > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Python packages installed${NC}"
else
    echo -e "${RED}✗ Python packages missing${NC}"
    exit 1
fi

# Test 6: Check .env file format
echo -e "\n${BLUE}Test 6: Checking configuration...${NC}"
if grep -q "WEBSITE_URL=" .env && grep -q "USERNAME=" .env && grep -q "PASSWORD=" .env; then
    echo -e "${GREEN}✓ Configuration file format is correct${NC}"
else
    echo -e "${RED}✗ Configuration file has issues${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}   All tests passed! ${NC}"
echo -e "${GREEN}   Your setup is ready to use!${NC}"
echo -e "${GREEN}=========================================${NC}"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "1. Edit .env with your website details: nano .env"
echo "2. Run the automation: python3 login_automation.py"