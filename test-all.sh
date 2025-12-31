#!/bin/bash

# Pastebin Lite - Comprehensive Test Script
# This script tests all functionality of your deployed application

# ANSI color codes for pretty output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
BASE_URL="${1:-http://localhost:3000}"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Pastebin Lite - Test Suite${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "Testing URL: ${YELLOW}${BASE_URL}${NC}\n"

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

# Helper function to print test result
print_result() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ PASSED${NC}: $2"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ FAILED${NC}: $2"
        ((TESTS_FAILED++))
    fi
}

# Helper function to check JSON response
check_json() {
    echo "$1" | jq . > /dev/null 2>&1
    return $?
}

echo -e "${BLUE}Test 1: Health Check${NC}"
HEALTH_RESPONSE=$(curl -s "${BASE_URL}/api/healthz")
check_json "$HEALTH_RESPONSE"
JSON_VALID=$?
echo "$HEALTH_RESPONSE" | grep -q '"ok":true'
HEALTH_OK=$?
if [ $JSON_VALID -eq 0 ] && [ $HEALTH_OK -eq 0 ]; then
    print_result 0 "Health check returns valid JSON with ok:true"
else
    print_result 1 "Health check failed or invalid JSON"
fi
echo ""

echo -e "${BLUE}Test 2: Create Simple Paste${NC}"
CREATE_RESPONSE=$(curl -s -X POST "${BASE_URL}/api/pastes" \
    -H "Content-Type: application/json" \
    -d '{"content":"Hello, World!"}')
PASTE_ID=$(echo "$CREATE_RESPONSE" | jq -r '.id')
PASTE_URL=$(echo "$CREATE_RESPONSE" | jq -r '.url')
if [ -n "$PASTE_ID" ] && [ "$PASTE_ID" != "null" ]; then
    print_result 0 "Create paste returns valid ID: $PASTE_ID"
else
    print_result 1 "Failed to create paste"
fi
echo ""

echo -e "${BLUE}Test 3: Fetch Paste via API${NC}"
FETCH_RESPONSE=$(curl -s "${BASE_URL}/api/pastes/${PASTE_ID}")
CONTENT=$(echo "$FETCH_RESPONSE" | jq -r '.content')
if [ "$CONTENT" = "Hello, World!" ]; then
    print_result 0 "Fetch returns correct content"
else
    print_result 1 "Fetch returned incorrect content: $CONTENT"
fi
echo ""

echo -e "${BLUE}Test 4: View Paste via HTML${NC}"
HTML_RESPONSE=$(curl -s "${BASE_URL}/p/${PASTE_ID}")
if echo "$HTML_RESPONSE" | grep -q "Hello, World!"; then
    print_result 0 "HTML page contains paste content"
else
    print_result 1 "HTML page missing paste content"
fi
echo ""

echo -e "${BLUE}Test 5: Create Paste with TTL${NC}"
TTL_CREATE=$(curl -s -X POST "${BASE_URL}/api/pastes" \
    -H "Content-Type: application/json" \
    -d '{"content":"TTL Test","ttl_seconds":60}')
TTL_PASTE_ID=$(echo "$TTL_CREATE" | jq -r '.id')
TTL_FETCH=$(curl -s "${BASE_URL}/api/pastes/${TTL_PASTE_ID}")
EXPIRES_AT=$(echo "$TTL_FETCH" | jq -r '.expires_at')
if [ "$EXPIRES_AT" != "null" ] && [ -n "$EXPIRES_AT" ]; then
    print_result 0 "Paste with TTL has expires_at: $EXPIRES_AT"
else
    print_result 1 "Paste with TTL missing expires_at"
fi
echo ""

echo -e "${BLUE}Test 6: Create Paste with Max Views${NC}"
VIEWS_CREATE=$(curl -s -X POST "${BASE_URL}/api/pastes" \
    -H "Content-Type: application/json" \
    -d '{"content":"View Limit Test","max_views":2}')
VIEWS_PASTE_ID=$(echo "$VIEWS_CREATE" | jq -r '.id')

# First fetch
FIRST_FETCH=$(curl -s "${BASE_URL}/api/pastes/${VIEWS_PASTE_ID}")
REMAINING_1=$(echo "$FIRST_FETCH" | jq -r '.remaining_views')
if [ "$REMAINING_1" = "1" ]; then
    print_result 0 "First fetch: remaining_views = 1"
else
    print_result 1 "First fetch: expected remaining_views=1, got $REMAINING_1"
fi

# Second fetch
SECOND_FETCH=$(curl -s "${BASE_URL}/api/pastes/${VIEWS_PASTE_ID}")
REMAINING_2=$(echo "$SECOND_FETCH" | jq -r '.remaining_views')
if [ "$REMAINING_2" = "0" ]; then
    print_result 0 "Second fetch: remaining_views = 0"
else
    print_result 1 "Second fetch: expected remaining_views=0, got $REMAINING_2"
fi

# Third fetch should return 404
THIRD_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/api/pastes/${VIEWS_PASTE_ID}")
if [ "$THIRD_STATUS" = "404" ]; then
    print_result 0 "Third fetch returns 404 (view limit exceeded)"
else
    print_result 1 "Third fetch should return 404, got $THIRD_STATUS"
fi
echo ""

echo -e "${BLUE}Test 7: Invalid Input Handling${NC}"
INVALID_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "${BASE_URL}/api/pastes" \
    -H "Content-Type: application/json" \
    -d '{"content":""}')
if [ "$INVALID_RESPONSE" = "400" ]; then
    print_result 0 "Empty content returns 400"
else
    print_result 1 "Empty content should return 400, got $INVALID_RESPONSE"
fi

INVALID_TTL=$(curl -s -o /dev/null -w "%{http_code}" -X POST "${BASE_URL}/api/pastes" \
    -H "Content-Type: application/json" \
    -d '{"content":"Test","ttl_seconds":-1}')
if [ "$INVALID_TTL" = "400" ]; then
    print_result 0 "Negative TTL returns 400"
else
    print_result 1 "Negative TTL should return 400, got $INVALID_TTL"
fi
echo ""

echo -e "${BLUE}Test 8: Non-existent Paste${NC}"
NOT_FOUND=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/api/pastes/nonexistent123")
if [ "$NOT_FOUND" = "404" ]; then
    print_result 0 "Non-existent paste returns 404"
else
    print_result 1 "Non-existent paste should return 404, got $NOT_FOUND"
fi
echo ""

echo -e "${BLUE}Test 9: Combined Constraints (TTL + Max Views)${NC}"
COMBINED_CREATE=$(curl -s -X POST "${BASE_URL}/api/pastes" \
    -H "Content-Type: application/json" \
    -d '{"content":"Combined Test","ttl_seconds":3600,"max_views":1}')
COMBINED_ID=$(echo "$COMBINED_CREATE" | jq -r '.id')

# First fetch should work
COMBINED_FETCH=$(curl -s "${BASE_URL}/api/pastes/${COMBINED_ID}")
COMBINED_CONTENT=$(echo "$COMBINED_FETCH" | jq -r '.content')
if [ "$COMBINED_CONTENT" = "Combined Test" ]; then
    print_result 0 "Combined constraints: first fetch succeeds"
else
    print_result 1 "Combined constraints: first fetch failed"
fi

# Second fetch should return 404 (view limit)
COMBINED_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/api/pastes/${COMBINED_ID}")
if [ "$COMBINED_STATUS" = "404" ]; then
    print_result 0 "Combined constraints: second fetch returns 404"
else
    print_result 1 "Combined constraints: should return 404, got $COMBINED_STATUS"
fi
echo ""

echo -e "${BLUE}Test 10: Paste with Max Views = 1${NC}"
ONE_VIEW_CREATE=$(curl -s -X POST "${BASE_URL}/api/pastes" \
    -H "Content-Type: application/json" \
    -d '{"content":"One View Test","max_views":1}')
ONE_VIEW_ID=$(echo "$ONE_VIEW_CREATE" | jq -r '.id')

# First API fetch
ONE_VIEW_FIRST=$(curl -s -w "\nHTTP_STATUS:%{http_code}" "${BASE_URL}/api/pastes/${ONE_VIEW_ID}")
FIRST_STATUS=$(echo "$ONE_VIEW_FIRST" | grep "HTTP_STATUS" | cut -d':' -f2)
if [ "$FIRST_STATUS" = "200" ]; then
    print_result 0 "Max views=1: first API fetch returns 200"
else
    print_result 1 "Max views=1: first fetch should return 200, got $FIRST_STATUS"
fi

# Second API fetch should be 404
ONE_VIEW_SECOND=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/api/pastes/${ONE_VIEW_ID}")
if [ "$ONE_VIEW_SECOND" = "404" ]; then
    print_result 0 "Max views=1: second API fetch returns 404"
else
    print_result 1 "Max views=1: second fetch should return 404, got $ONE_VIEW_SECOND"
fi
echo ""

# Summary
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Test Summary${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}Tests Passed: ${TESTS_PASSED}${NC}"
echo -e "${RED}Tests Failed: ${TESTS_FAILED}${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 All tests passed! Your application is ready for submission.${NC}"
    exit 0
else
    echo -e "${RED}⚠️  Some tests failed. Please review and fix the issues.${NC}"
    exit 1
fi
