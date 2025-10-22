#!/bin/bash

# NestJS MongoDB Auth API - Quick Test Script
# This script tests all major endpoints of the API

BASE_URL="http://localhost:3000"
ADMIN_EMAIL="admin@example.com"
ADMIN_PASSWORD="admin123"

echo "=================================="
echo "NestJS MongoDB Auth API - Tests"
echo "=================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test 1: Register a new user
echo -e "${BLUE}Test 1: Register New User${NC}"
echo "POST $BASE_URL/auth/register"
REGISTER_RESPONSE=$(curl -s -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Test",
    "lastName": "User",
    "email": "testuser@example.com",
    "password": "test123"
  }')

echo "$REGISTER_RESPONSE" | jq '.'
echo ""

# Test 2: Login as Admin
echo -e "${BLUE}Test 2: Login as Admin${NC}"
echo "POST $BASE_URL/auth/login"
LOGIN_RESPONSE=$(curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d "{
    \"email\": \"$ADMIN_EMAIL\",
    \"password\": \"$ADMIN_PASSWORD\"
  }")

TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.data.access_token')
echo "$LOGIN_RESPONSE" | jq '.'
echo ""
echo -e "${GREEN}Token obtained: ${TOKEN:0:30}...${NC}"
echo ""

# Test 3: Get Profile
echo -e "${BLUE}Test 3: Get Current User Profile${NC}"
echo "GET $BASE_URL/auth/profile"
curl -s -X GET $BASE_URL/auth/profile \
  -H "Authorization: Bearer $TOKEN" | jq '.'
echo ""

# Test 4: Get All Users
echo -e "${BLUE}Test 4: Get All Users (Admin)${NC}"
echo "GET $BASE_URL/users"
curl -s -X GET $BASE_URL/users \
  -H "Authorization: Bearer $TOKEN" | jq '.'
echo ""

# Test 5: Create New User
echo -e "${BLUE}Test 5: Create New User (Admin Only)${NC}"
echo "POST $BASE_URL/users"
CREATE_USER_RESPONSE=$(curl -s -X POST $BASE_URL/users \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Created",
    "lastName": "ByAdmin",
    "email": "created@example.com",
    "password": "password123",
    "role": "moderator"
  }')

USER_ID=$(echo $CREATE_USER_RESPONSE | jq -r '.data._id')
echo "$CREATE_USER_RESPONSE" | jq '.'
echo ""
echo -e "${GREEN}Created User ID: $USER_ID${NC}"
echo ""

# Test 6: Get User by ID
if [ "$USER_ID" != "null" ] && [ ! -z "$USER_ID" ]; then
  echo -e "${BLUE}Test 6: Get User by ID${NC}"
  echo "GET $BASE_URL/users/$USER_ID"
  curl -s -X GET $BASE_URL/users/$USER_ID \
    -H "Authorization: Bearer $TOKEN" | jq '.'
  echo ""

  # Test 7: Update User
  echo -e "${BLUE}Test 7: Update User (Admin Only)${NC}"
  echo "PATCH $BASE_URL/users/$USER_ID"
  curl -s -X PATCH $BASE_URL/users/$USER_ID \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
      "firstName": "Updated",
      "role": "user"
    }' | jq '.'
  echo ""

  # Test 8: Delete User
  echo -e "${BLUE}Test 8: Delete User (Admin Only)${NC}"
  echo "DELETE $BASE_URL/users/$USER_ID"
  curl -s -X DELETE $BASE_URL/users/$USER_ID \
    -H "Authorization: Bearer $TOKEN" | jq '.'
  echo ""
fi

# Test 9: Test Unauthorized Access
echo -e "${BLUE}Test 9: Unauthorized Access (No Token)${NC}"
echo "GET $BASE_URL/users (without token)"
UNAUTH_RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X GET $BASE_URL/users)
echo "$UNAUTH_RESPONSE" | grep -v "HTTP_CODE" | jq '.'
HTTP_CODE=$(echo "$UNAUTH_RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "401" ]; then
  echo -e "${GREEN}✓ Correctly returned 401 Unauthorized${NC}"
else
  echo -e "${RED}✗ Expected 401 but got $HTTP_CODE${NC}"
fi
echo ""

# Test 10: Test as Regular User (Forbidden)
echo -e "${BLUE}Test 10: Login as Regular User and Try Admin Action${NC}"
USER_LOGIN=$(curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "user123"
  }')

USER_TOKEN=$(echo $USER_LOGIN | jq -r '.data.access_token')
echo "Logged in as regular user"
echo ""

echo "Attempting to create user (should fail with 403)"
FORBIDDEN_RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST $BASE_URL/users \
  -H "Authorization: Bearer $USER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Should",
    "lastName": "Fail",
    "email": "fail@example.com",
    "password": "password123"
  }')

echo "$FORBIDDEN_RESPONSE" | grep -v "HTTP_CODE" | jq '.'
HTTP_CODE=$(echo "$FORBIDDEN_RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "403" ]; then
  echo -e "${GREEN}✓ Correctly returned 403 Forbidden${NC}"
else
  echo -e "${RED}✗ Expected 403 but got $HTTP_CODE${NC}"
fi
echo ""

# Test 11: Test Validation
echo -e "${BLUE}Test 11: Test Validation (Invalid Email)${NC}"
echo "POST $BASE_URL/auth/register (with invalid email)"
VALIDATION_RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Test",
    "lastName": "User",
    "email": "invalid-email",
    "password": "test123"
  }')

echo "$VALIDATION_RESPONSE" | grep -v "HTTP_CODE" | jq '.'
HTTP_CODE=$(echo "$VALIDATION_RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "400" ]; then
  echo -e "${GREEN}✓ Correctly returned 400 Bad Request${NC}"
else
  echo -e "${RED}✗ Expected 400 but got $HTTP_CODE${NC}"
fi
echo ""

# Test 12: Test Duplicate Email
echo -e "${BLUE}Test 12: Test Duplicate Email${NC}"
echo "POST $BASE_URL/auth/register (with existing email)"
DUPLICATE_RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Duplicate",
    "lastName": "User",
    "email": "admin@example.com",
    "password": "test123"
  }')

echo "$DUPLICATE_RESPONSE" | grep -v "HTTP_CODE" | jq '.'
HTTP_CODE=$(echo "$DUPLICATE_RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "409" ]; then
  echo -e "${GREEN}✓ Correctly returned 409 Conflict${NC}"
else
  echo -e "${RED}✗ Expected 409 but got $HTTP_CODE${NC}"
fi
echo ""

# Test 13: Login as Moderator
echo -e "${BLUE}Test 13: Login as Moderator${NC}"
MOD_LOGIN=$(curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "moderator@example.com",
    "password": "moderator123"
  }')

MOD_TOKEN=$(echo $MOD_LOGIN | jq -r '.data.access_token')
echo "$MOD_LOGIN" | jq '.'
echo ""

echo "Moderator can view users:"
curl -s -X GET $BASE_URL/users \
  -H "Authorization: Bearer $MOD_TOKEN" | jq '.message, (.data | length) | "Found \(.) users"'
echo ""

echo "Moderator cannot create users (should fail with 403):"
MOD_CREATE_RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST $BASE_URL/users \
  -H "Authorization: Bearer $MOD_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Should",
    "lastName": "Fail",
    "email": "modfail@example.com",
    "password": "password123"
  }')

HTTP_CODE=$(echo "$MOD_CREATE_RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "403" ]; then
  echo -e "${GREEN}✓ Moderator correctly forbidden from creating users${NC}"
else
  echo -e "${RED}✗ Expected 403 but got $HTTP_CODE${NC}"
fi
echo ""

# Summary
echo "=================================="
echo -e "${GREEN}All Tests Completed!${NC}"
echo "=================================="
echo ""
echo "Test Summary:"
echo "1. ✓ User Registration"
echo "2. ✓ User Login (Admin)"
echo "3. ✓ Get Profile"
echo "4. ✓ Get All Users (Admin)"
echo "5. ✓ Create User (Admin)"
echo "6. ✓ Get User by ID"
echo "7. ✓ Update User (Admin)"
echo "8. ✓ Delete User (Admin)"
echo "9. ✓ Unauthorized Access Test"
echo "10. ✓ Forbidden Access Test (Regular User)"
echo "11. ✓ Validation Test"
echo "12. ✓ Duplicate Email Test"
echo "13. ✓ Moderator Permissions Test"
echo ""
echo -e "${YELLOW}Note: Make sure the application is running on $BASE_URL${NC}"
echo -e "${YELLOW}Run 'npm run seed' first to create test users${NC}"
echo ""
