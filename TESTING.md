# Testing Guide

This guide will walk you through testing all the features of the NestJS MongoDB Authentication API.

## Prerequisites

Before testing, ensure:
1. MongoDB connection is configured in `.env`
2. Dependencies are installed: `npm install`
3. Seed data is created: `npm run seed`
4. Application is running: `npm run start:dev`

## Test Users

The seed script creates three test users with different roles:

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@example.com | admin123 |
| Moderator | moderator@example.com | moderator123 |
| User | user@example.com | user123 |

## Testing with cURL

### 1. Authentication Tests

#### Register a New User
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Test",
    "lastName": "User",
    "email": "test@example.com",
    "password": "test123"
  }'
```

**Expected Response (201):**
```json
{
  "statusCode": 201,
  "message": "Registration successful",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": "...",
      "email": "test@example.com",
      "firstName": "Test",
      "lastName": "User",
      "role": "user"
    }
  },
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/auth/register"
}
```

#### Login as Admin
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com",
    "password": "admin123"
  }'
```

**Save the access_token from the response for subsequent requests!**

#### Get Profile (Protected Route)
```bash
# Replace YOUR_TOKEN with the actual token from login
curl -X GET http://localhost:3000/auth/profile \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### 2. User Management Tests (Admin Role)

First, login as admin and save the token:
```bash
# Login and extract token (Linux/Mac)
TOKEN=$(curl -s -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}' \
  | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)

echo "Token: $TOKEN"
```

#### Get All Users
```bash
curl -X GET http://localhost:3000/users \
  -H "Authorization: Bearer $TOKEN"
```

#### Create a New User (Admin Only)
```bash
curl -X POST http://localhost:3000/users \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "New",
    "lastName": "User",
    "email": "newuser@example.com",
    "password": "password123",
    "role": "moderator"
  }'
```

#### Get User by ID
```bash
# Replace USER_ID with actual ID from previous response
curl -X GET http://localhost:3000/users/USER_ID \
  -H "Authorization: Bearer $TOKEN"
```

#### Update User
```bash
curl -X PATCH http://localhost:3000/users/USER_ID \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Updated",
    "isActive": false
  }'
```

#### Delete User
```bash
curl -X DELETE http://localhost:3000/users/USER_ID \
  -H "Authorization: Bearer $TOKEN"
```

### 3. Role-Based Access Control Tests

#### Test 1: Moderator Can View Users
```bash
# Login as moderator
MOD_TOKEN=$(curl -s -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"moderator@example.com","password":"moderator123"}' \
  | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)

# Get all users (should work)
curl -X GET http://localhost:3000/users \
  -H "Authorization: Bearer $MOD_TOKEN"
```

**Expected:** 200 OK with user list

#### Test 2: Moderator Cannot Create Users
```bash
# Try to create user as moderator (should fail)
curl -X POST http://localhost:3000/users \
  -H "Authorization: Bearer $MOD_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Test",
    "lastName": "User",
    "email": "test2@example.com",
    "password": "password123"
  }'
```

**Expected:** 403 Forbidden

#### Test 3: Regular User Cannot View All Users
```bash
# Login as regular user
USER_TOKEN=$(curl -s -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"user123"}' \
  | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)

# Try to get all users (should fail)
curl -X GET http://localhost:3000/users \
  -H "Authorization: Bearer $USER_TOKEN"
```

**Expected:** 403 Forbidden

#### Test 4: Regular User Can View Own Profile
```bash
curl -X GET http://localhost:3000/auth/profile \
  -H "Authorization: Bearer $USER_TOKEN"
```

**Expected:** 200 OK with user profile

### 4. Validation Tests

#### Test Invalid Email Format
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Test",
    "lastName": "User",
    "email": "invalid-email",
    "password": "password123"
  }'
```

**Expected:** 400 Bad Request with validation errors

#### Test Password Too Short
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Test",
    "lastName": "User",
    "email": "test@example.com",
    "password": "12345"
  }'
```

**Expected:** 400 Bad Request (password must be at least 6 characters)

#### Test Missing Required Fields
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com"
  }'
```

**Expected:** 400 Bad Request with missing field errors

#### Test Duplicate Email
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Duplicate",
    "lastName": "User",
    "email": "admin@example.com",
    "password": "password123"
  }'
```

**Expected:** 409 Conflict (email already exists)

### 5. Authentication Tests

#### Test Invalid Credentials
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com",
    "password": "wrongpassword"
  }'
```

**Expected:** 401 Unauthorized

#### Test Access Without Token
```bash
curl -X GET http://localhost:3000/users
```

**Expected:** 401 Unauthorized

#### Test Invalid Token
```bash
curl -X GET http://localhost:3000/users \
  -H "Authorization: Bearer invalid_token_here"
```

**Expected:** 401 Unauthorized

#### Test Expired Token
(Wait for token to expire based on JWT_EXPIRATION setting, or manually create an expired token)

**Expected:** 401 Unauthorized

### 6. Global Response Format Tests

All successful responses should follow this format:
```json
{
  "statusCode": 200,
  "message": "Success message",
  "data": { /* response data */ },
  "timestamp": "ISO-8601 timestamp",
  "path": "/endpoint/path"
}
```

Verify this format in any successful request.

## Testing with Postman

1. Import the `postman_collection.json` file into Postman
2. The collection includes:
   - All authentication endpoints
   - All user management endpoints
   - Test scenarios for validation and authorization
   - Auto-save of access tokens

### Using the Postman Collection

1. **Start with Authentication folder:**
   - Run "Login" request (admin account)
   - Token is automatically saved to collection variables
   - All subsequent requests will use this token

2. **Test Role-Based Access:**
   - Login as different users (admin, moderator, user)
   - Try accessing various endpoints
   - Observe permission differences

3. **Test Validation:**
   - Use "Test Scenarios" folder
   - Contains pre-configured invalid requests
   - Verify proper error responses

## Testing Checklist

### Authentication ✓
- [ ] User can register with valid data
- [ ] User cannot register with invalid email
- [ ] User cannot register with short password
- [ ] User cannot register with duplicate email
- [ ] User can login with valid credentials
- [ ] User cannot login with invalid credentials
- [ ] Authenticated user can access profile
- [ ] Unauthenticated user cannot access profile

### User Management ✓
- [ ] Admin can create users
- [ ] Admin can view all users
- [ ] Admin can view single user
- [ ] Admin can update users
- [ ] Admin can delete users
- [ ] Moderator can view users
- [ ] Moderator cannot create users
- [ ] Regular user cannot view all users
- [ ] Regular user can view single user

### Authorization ✓
- [ ] JWT token is required for protected routes
- [ ] Invalid token is rejected
- [ ] Expired token is rejected
- [ ] Role guard enforces permissions correctly
- [ ] Admin can access admin-only routes
- [ ] Moderator can access moderator routes
- [ ] Regular user cannot access admin routes

### Validation ✓
- [ ] Email validation works
- [ ] Password length validation works
- [ ] Required fields validation works
- [ ] Enum validation works (role field)
- [ ] Whitelist validation removes extra fields

### Response Format ✓
- [ ] All responses include statusCode
- [ ] All responses include message
- [ ] All responses include data
- [ ] All responses include timestamp
- [ ] All responses include path
- [ ] Error responses follow consistent format

## Common Issues and Solutions

### Issue 1: "Cannot connect to MongoDB"
**Solution:** 
- Check MONGODB_URI in `.env`
- Verify network access in MongoDB Atlas
- Ensure IP address is whitelisted

### Issue 2: "401 Unauthorized"
**Solution:**
- Verify token is valid and not expired
- Check Authorization header format: `Bearer <token>`
- Login again to get fresh token

### Issue 3: "403 Forbidden"
**Solution:**
- Check user role has required permissions
- Login as admin for admin-only routes
- Verify role decorator on endpoint

### Issue 4: "400 Bad Request"
**Solution:**
- Check request body matches DTO schema
- Verify all required fields are present
- Ensure data types are correct
- Check validation rules (email format, password length, etc.)

### Issue 5: "409 Conflict"
**Solution:**
- Email already exists in database
- Use different email or delete existing user

## Performance Testing

### Load Testing with Apache Bench
```bash
# Test login endpoint
ab -n 1000 -c 10 -p login.json -T application/json http://localhost:3000/auth/login

# Create login.json file:
echo '{"email":"user@example.com","password":"user123"}' > login.json
```

### Stress Testing
```bash
# Increase concurrent connections
ab -n 5000 -c 50 -p login.json -T application/json http://localhost:3000/auth/login
```

## Security Testing

### Test SQL Injection Prevention
```bash
# MongoDB is naturally protected, but test anyway
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com\" OR \"1\"=\"1",
    "password": "anything"
  }'
```

**Expected:** 401 Unauthorized (not a vulnerability)

### Test JWT Tampering
1. Login and get valid token
2. Modify the payload in the JWT
3. Try to use modified token
4. Should be rejected with 401

### Test Password Hashing
1. Check database - passwords should be hashed
2. Never see plain text passwords
3. bcrypt hashes should start with `$2b$`

## Automated Testing Script

Create a bash script to run all tests:

```bash
#!/bin/bash
# save as test-api.sh

BASE_URL="http://localhost:3000"

echo "=== Testing NestJS Auth API ==="

# Test 1: Register
echo -e "\n1. Testing Registration..."
REGISTER_RESPONSE=$(curl -s -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{"firstName":"Auto","lastName":"Test","email":"autotest@example.com","password":"test123"}')
echo $REGISTER_RESPONSE | jq '.'

# Test 2: Login
echo -e "\n2. Testing Login..."
LOGIN_RESPONSE=$(curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}')
TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.data.access_token')
echo "Token obtained: ${TOKEN:0:20}..."

# Test 3: Get Profile
echo -e "\n3. Testing Get Profile..."
curl -s -X GET $BASE_URL/auth/profile \
  -H "Authorization: Bearer $TOKEN" | jq '.'

# Test 4: Get All Users
echo -e "\n4. Testing Get All Users..."
curl -s -X GET $BASE_URL/users \
  -H "Authorization: Bearer $TOKEN" | jq '.'

echo -e "\n=== Tests Complete ==="
```

Run with:
```bash
chmod +x test-api.sh
./test-api.sh
```

## Conclusion

This testing guide covers:
- ✅ All authentication flows
- ✅ Complete CRUD operations
- ✅ Role-based access control
- ✅ Input validation
- ✅ Error handling
- ✅ Security features
- ✅ Global response format

For production deployment, also consider:
- Integration tests with Jest
- E2E tests with Supertest
- Load testing
- Security audits
- Monitoring and logging