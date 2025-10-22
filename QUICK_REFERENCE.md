# Quick Reference - Copy & Paste Commands

## 🚀 Setup (First Time)

```bash
# 1. Install dependencies
npm install

# 2. Create test users
npm run seed

# 3. Start the application
npm run start:dev
```

Application runs at: `http://localhost:3000`

---

## 🔐 Test Credentials

```
Admin:     admin@example.com / admin123
Moderator: moderator@example.com / moderator123
User:      user@example.com / user123
```

---

## 📝 Quick Test Commands

### 1. Register New User
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "John",
    "lastName": "Doe",
    "email": "john@example.com",
    "password": "password123"
  }'
```

### 2. Login (Get Token)
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com",
    "password": "admin123"
  }'
```

**Save the `access_token` from response!**

### 3. Get Your Profile
```bash
curl -X GET http://localhost:3000/auth/profile \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 4. Get All Users (Admin/Moderator)
```bash
curl -X GET http://localhost:3000/users \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 5. Get User by ID
```bash
curl -X GET http://localhost:3000/users/USER_ID_HERE \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 6. Create User (Admin Only)
```bash
curl -X POST http://localhost:3000/users \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Jane",
    "lastName": "Smith",
    "email": "jane@example.com",
    "password": "password123",
    "role": "moderator"
  }'
```

### 7. Update User (Admin Only)
```bash
curl -X PATCH http://localhost:3000/users/USER_ID_HERE \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Updated Name",
    "role": "user"
  }'
```

### 8. Delete User (Admin Only)
```bash
curl -X DELETE http://localhost:3000/users/USER_ID_HERE \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

---

## 🎯 One-Line Test (Linux/Mac)

Login as admin and save token:
```bash
TOKEN=$(curl -s -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}' \
  | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)

echo "Token: $TOKEN"
```

Then use the token:
```bash
curl -X GET http://localhost:3000/users \
  -H "Authorization: Bearer $TOKEN"
```

---

## 📊 API Endpoints Summary

| Method | Endpoint | Role Required | Description |
|--------|----------|---------------|-------------|
| POST | /auth/register | Public | Register new user |
| POST | /auth/login | Public | Login and get token |
| GET | /auth/profile | Any Auth | Get current user |
| POST | /users | Admin | Create user |
| GET | /users | Admin/Mod | Get all users |
| GET | /users/:id | Any Auth | Get user by ID |
| PATCH | /users/:id | Admin | Update user |
| DELETE | /users/:id | Admin | Delete user |

---

## ⚡ Run Complete Test Suite

```bash
./TEST_COMMANDS.sh
```

---

## 🔧 Useful Scripts

```bash
npm run start:dev      # Start with hot reload
npm run build          # Build project
npm run seed           # Create test users
npm run lint           # Lint code
npm run format         # Format code
```

---

## 🐛 Troubleshooting

**MongoDB Connection Error:**
```bash
# Check .env file has correct MONGODB_URI
cat .env | grep MONGODB_URI
```

**Token Expired:**
```bash
# Just login again to get a new token
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}'
```

**Permission Denied (403):**
```bash
# Make sure you're using admin token for admin routes
# Login as admin and use that token
```

---

## 📱 Using Postman

1. Import `postman_collection.json`
2. Run "Login" request
3. Token auto-saves to collection variables
4. All other requests use token automatically

---

## 🎨 Response Format

All responses follow this structure:
```json
{
  "statusCode": 200,
  "message": "Success message",
  "data": { /* your data */ },
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/endpoint"
}
```

---

## 🔑 User Roles

- **admin** - Full access to everything
- **moderator** - Can view users, no create/update/delete
- **user** - Can only view own profile and single users

---

## ✅ Quick Validation Tests

### Test Invalid Email
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"firstName":"Test","lastName":"User","email":"invalid","password":"test123"}'
# Expected: 400 Bad Request
```

### Test Short Password
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"firstName":"Test","lastName":"User","email":"test@example.com","password":"123"}'
# Expected: 400 Bad Request
```

### Test Duplicate Email
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"firstName":"Test","lastName":"User","email":"admin@example.com","password":"test123"}'
# Expected: 409 Conflict
```

### Test No Token
```bash
curl -X GET http://localhost:3000/users
# Expected: 401 Unauthorized
```

### Test Wrong Role
```bash
# Login as user role first
USER_TOKEN=$(curl -s -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"user123"}' \
  | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)

# Try to create user (should fail)
curl -X POST http://localhost:3000/users \
  -H "Authorization: Bearer $USER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"firstName":"Test","lastName":"User","email":"test@example.com","password":"test123"}'
# Expected: 403 Forbidden
```

---

## 📖 More Information

- **Full Documentation**: `README.md`
- **Testing Guide**: `TESTING.md`
- **Architecture**: `ARCHITECTURE.md`
- **Quick Start**: `QUICKSTART.md`

---

**Happy Testing! 🎉**