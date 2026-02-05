#!/bin/bash
# Test script for OPA policies
# Runs conftest against all test fixtures

set -e

echo "========================================"
echo "OPA Policy Test Suite"
echo "========================================"
echo ""

# Check if conftest is installed
if ! command -v conftest &> /dev/null; then
    echo "❌ conftest not found. Please install it first:"
    echo ""
    echo "macOS:   brew install conftest"
    echo "Linux:   curl -L https://github.com/open-policy-agent/conftest/releases/download/v0.49.1/conftest_0.49.1_Linux_x86_64.tar.gz | tar xz"
    echo ""
    exit 1
fi

echo "✓ conftest found: $(conftest --version)"
echo ""

# Test each fixture
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

for plan in tests/*.json; do
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    filename=$(basename "$plan")

    echo "----------------------------------------"
    echo "Test: $filename"
    echo "----------------------------------------"

    if conftest test "$plan" -p policies/; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        echo "✅ Test passed"
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        echo "❌ Test failed (this may be expected for negative test cases)"
    fi
    echo ""
done

echo "========================================"
echo "Test Summary"
echo "========================================"
echo "Total tests:  $TOTAL_TESTS"
echo "Passed:       $PASSED_TESTS"
echo "Failed:       $FAILED_TESTS"
echo ""

# Note about expected failures
echo "Note: Some test files are designed to fail (negative tests)."
echo "Review test output to ensure failures match expected behavior."
