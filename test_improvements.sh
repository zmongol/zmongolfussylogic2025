#!/bin/bash

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Testing Flutter Improvements${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Check Flutter installation
echo -e "${YELLOW}Step 1: Checking Flutter installation...${NC}"
if ! command -v flutter &> /dev/null; then
    echo -e "❌ Flutter not found!"
    echo -e "Please install Flutter from: https://docs.flutter.dev/get-started/install"
    exit 1
fi
echo -e "${GREEN}✓ Flutter found: $(flutter --version | head -1)${NC}\n"

# Get root dependencies
echo -e "${YELLOW}Step 2: Getting package dependencies...${NC}"
flutter pub get
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Package dependencies installed${NC}\n"
else
    echo -e "❌ Failed to get dependencies"
    exit 1
fi

# Run tests
echo -e "${YELLOW}Step 3: Running unit tests...${NC}"
flutter test
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ All unit tests passed!${NC}\n"
else
    echo -e "❌ Some tests failed"
    exit 1
fi

# Get example dependencies
echo -e "${YELLOW}Step 4: Setting up example app...${NC}"
cd example
flutter pub get
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Example app dependencies installed${NC}\n"
else
    echo -e "❌ Failed to get example dependencies"
    exit 1
fi

# Run example tests
echo -e "${YELLOW}Step 5: Running widget tests...${NC}"
flutter test
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ All widget tests passed!${NC}\n"
else
    echo -e "❌ Some widget tests failed"
    exit 1
fi

# Check for devices
echo -e "${YELLOW}Step 6: Checking for available devices...${NC}"
flutter devices

echo -e "\n${BLUE}========================================${NC}"
echo -e "${GREEN}✓ All tests passed successfully!${NC}"
echo -e "${BLUE}========================================${NC}\n"

echo -e "${YELLOW}To run the app:${NC}"
echo -e "  cd example"
echo -e "  flutter run ${NC}\n"

echo -e "${YELLOW}To test performance:${NC}"
echo -e "  1. Launch the app"
echo -e "  2. Wait for initialization"
echo -e "  3. Tap the 'Benchmark' button (bottom-right)"
echo -e "  4. Check console for performance results"
echo -e "  5. Tap 'Benchmark' again to see cached performance${NC}\n"

echo -e "${YELLOW}To test real-time search:${NC}"
echo -e "  1. Type words slowly: 'h' 'e' 'l' 'l' 'o'"
echo -e "  2. Type words quickly: 'hello' (fast)"
echo -e "  3. Notice the smooth debounced behavior${NC}\n"

echo -e "${GREEN}Happy testing! 🚀${NC}\n"
