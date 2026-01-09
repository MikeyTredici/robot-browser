#!/bin/bash
# Robot Framework Test Runner (Bash version for Linux/Mac/CI)
#
# Usage:
#   ./run-tests.sh                          # Run all tests in dev environment (default)
#   ./run-tests.sh staging                  # Run all tests in staging environment
#   ./run-tests.sh dev authentication       # Run authentication suite in dev
#   ./run-tests.sh dev tests/ smoke        # Run only smoke-tagged tests in dev

# Default values
ENVIRONMENT=${1:-dev}
SUITE=${2:-tests/}
TAGS=${3:-}

# Validate environment
if [[ "$ENVIRONMENT" != "dev" && "$ENVIRONMENT" != "staging" ]]; then
    echo "Error: Environment must be 'dev' or 'staging'"
    echo "Usage: ./run-tests.sh [dev|staging] [suite] [tags]"
    exit 1
fi

# Configuration
OUTPUT_DIR="results/$ENVIRONMENT"

# Build robot command
# Note: ENVIRONMENT variable is used by common_imports.resource to load the correct YAML
ROBOT_CMD="robot --variable ENVIRONMENT:$ENVIRONMENT --outputdir $OUTPUT_DIR"

# Add tags if specified
if [ -n "$TAGS" ]; then
    ROBOT_CMD="$ROBOT_CMD --include $TAGS"
fi

# Add suite path
ROBOT_CMD="$ROBOT_CMD $SUITE"

# Display execution info
echo ""
echo "========================================"
echo "Robot Framework Test Execution"
echo "========================================"
echo "Environment : $ENVIRONMENT"
echo "Suite       : $SUITE"
if [ -n "$TAGS" ]; then
    echo "Tags        : $TAGS"
fi
echo "Output Dir  : $OUTPUT_DIR"
echo "========================================"
echo ""

# Execute the command
eval $ROBOT_CMD
EXIT_CODE=$?

# Display results summary
echo ""
echo "========================================"
if [ $EXIT_CODE -eq 0 ]; then
    echo "Tests PASSED"
    echo ""
    echo "View results:"
    echo "  Log    : $OUTPUT_DIR/log.html"
    echo "  Report : $OUTPUT_DIR/report.html"
else
    echo "Tests FAILED (Exit code: $EXIT_CODE)"
    echo ""
    echo "View results:"
    echo "  Log    : $OUTPUT_DIR/log.html"
    echo "  Report : $OUTPUT_DIR/report.html"
fi
echo "========================================"
echo ""

# Exit with the same code as robot
exit $EXIT_CODE
