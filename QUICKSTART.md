# Quick Start Guide

## 🚀 Get Started in 5 Minutes

This NestJS application features MongoDB integration, JWT authentication, role-based access control, and a complete user management system.

## Prerequisites

- Node.js (v16+)
- MongoDB Atlas account or local MongoDB
- npm or yarn

## Installation

```bash
# 1. Install dependencies
npm install

# 2. Configure environment variables
cp .env.example .env
# Edit .env with your MongoDB credentials

# 3. Create test users
npm run seed

# 4. Start the application
npm run start:dev
```

The API will be available at `http://localhost:3000`

## Test Credentials

After running `npm run seed`, you'll have:

| Role      | Email                    | Password      |
|-----------|--------------------------|---------------|
| Admin     | admin@example.com        | admin123      |
| Moderator | moderator@example.com    | moderator123  |
| User      | user@example.com         | user123       |

## Quick API Test

### 1. Login
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}'
```

Save the `access_token` from the response.

### 2. Get Your Profile
```bash
curl -X GET http://localhost:3000/auth/profile \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### 3. Get All Users (Admin/Moderator only)
```bash
curl -X GET http://localhost:3000/users \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

## API Endpoints Overview

### Authentication (Public)
- `POST /auth/register` - Register new user
- `POST /auth/login` - Login and get JWT token
- `GET /auth/profile` - Get current user profile (Protected)

### Users (Protected)
- `POST /users` - Create user (Admin only)
- `GET /users` - Get all users (Admin/Moderator)
- `GET /users/:id` - Get user by ID (All authenticated)
- `PATCH /users/:id` - Update user (Admin only)
- `DELETE /users/:id` - Delete user (Admin only)

## Features Implemented

✅ **MongoDB Integration**
- Mongoose ODM with schemas
- Connection pooling
- Indexes for performance

✅ **Authentication & Authorization**
- JWT-based authentication
- Refresh token ready architecture
- Password hashing with bcrypt

✅ **Role-Based Access Control**
- Three roles: Admin, Moderator, User
- Custom guards for route protection
- Role decorator for easy implementation

✅ **Validation**
- DTOs for all requests
- class-validator integration
- Automatic validation pipe

✅ **Global Response Format**
- Consistent API responses
- Response interceptor
- Error handling

✅ **Security Best Practices**
- Environment variables
- CORS enabled
- Password hashing
- JWT expiration

## Project Structure

```
lab-2/
├── src/
│   ├── auth/               # Authentication module
│   │   ├── dto/           # Login & Register DTOs
│   │   ├── guards/        # JWT & Roles guards
│   │   └── strategies/    # Passport strategies
│   ├── users/             # User management module
│   │   ├── dto/           # User DTOs
│   │   └── schemas/       # Mongoose schemas
│   ├── common/            # Shared resources
│   │   ├── decorators/    # Custom decorators
│   │   └── interceptors/  # Response interceptor
│   └── main.ts            # Application entry point
├── scripts/
│   └── create-admin.ts    # Seed script
├── .env                   # Environment variables
├── postman_collection.json # Postman collection
└── README.md              # Full documentation
```

## Environment Variables

```env
# MongoDB
MONGODB_URI=mongodb+srv://user:pass@cluster.mongodb.net/
DATABASE_NAME=nest-lab2

# JWT
JWT_SECRET=your-secret-key
JWT_EXPIRATION=1d

# App
PORT=3000
NODE_ENV=development
```

## Role Permissions Matrix

| Action              | Admin | Moderator | User |
|---------------------|-------|-----------|------|
| Register/Login      | ✅    | ✅        | ✅   |
| View Profile        | ✅    | ✅        | ✅   |
| Create Users        | ✅    | ❌        | ❌   |
| View All Users      | ✅    | ✅        | ❌   |
| View Single User    | ✅    | ✅        | ✅   |
| Update Users        | ✅    | ❌        | ❌   |
| Delete Users        | ✅    | ❌        | ❌   |

## Testing

### Using Postman
Import `postman_collection.json` for a complete test suite with:
- All endpoints pre-configured
- Automatic token management
- Test scenarios included

### Using cURL
See `TESTING.md` for comprehensive testing guide with cURL examples.

### Manual Testing Flow
1. Register a new user
2. Login with credentials
3. Use returned token in Authorization header
4. Test different endpoints based on role

## Common Use Cases

### Create an Admin User
```bash
# Method 1: Use register endpoint
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "New",
    "lastName": "Admin",
    "email": "newadmin@example.com",
    "password": "secure123",
    "role": "admin"
  }'
```

### Change User Role
```bash
# Login as admin first, then:
curl -X PATCH http://localhost:3000/users/USER_ID \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"role": "moderator"}'
```

### Deactivate User
```bash
curl -X PATCH http://localhost:3000/users/USER_ID \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"isActive": false}'
```

## Response Format

All API responses follow this structure:

```json
{
  "statusCode": 200,
  "message": "Success message",
  "data": {
    // Response data here
  },
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/endpoint"
}
```

## Error Codes

| Code | Meaning                  | Common Causes                    |
|------|--------------------------|----------------------------------|
| 400  | Bad Request             | Validation errors                |
| 401  | Unauthorized            | Missing/invalid token            |
| 403  | Forbidden               | Insufficient permissions         |
| 404  | Not Found               | Resource doesn't exist           |
| 409  | Conflict                | Duplicate email                  |
| 500  | Internal Server Error   | Server/database error            |

## Development Commands

```bash
# Development
npm run start:dev          # Start with hot reload

# Production
npm run build              # Build the project
npm run start:prod         # Run production build

# Database
npm run seed               # Create test users

# Testing
npm run test               # Run unit tests
npm run test:e2e          # Run e2e tests

# Code Quality
npm run lint               # Lint code
npm run format             # Format code
```

## Troubleshooting

### MongoDB Connection Failed
- Verify MONGODB_URI in `.env`
- Check IP whitelist in MongoDB Atlas
- Ensure network connectivity

### Token Expired/Invalid
- Login again to get fresh token
- Check JWT_SECRET matches
- Verify token format: `Bearer <token>`

### Permission Denied (403)
- Check user role matches required role
- Login with appropriate user (admin for admin routes)

### Validation Errors (400)
- Verify request body matches DTO
- Check required fields are present
- Ensure correct data types

## Next Steps

1. **Production Setup**
   - Change JWT_SECRET to strong random value
   - Configure proper CORS origins
   - Set up MongoDB replica set
   - Enable rate limiting
   - Add logging service

2. **Feature Additions**
   - Email verification
   - Password reset flow
   - Refresh tokens
   - File upload
   - Pagination for user list

3. **Testing**
   - Write unit tests
   - Add integration tests
   - Implement E2E tests
   - Load testing

## Documentation

- `README.md` - Full project documentation
- `TESTING.md` - Complete testing guide
- `postman_collection.json` - Postman collection
- `.env.example` - Environment variables template

## Support

For detailed information:
- Check `README.md` for complete API documentation
- See `TESTING.md` for testing examples
- Review code comments for implementation details

## Tech Stack Summary

- **Framework**: NestJS 11
- **Database**: MongoDB with Mongoose
- **Authentication**: JWT with Passport.js
- **Validation**: class-validator
- **Security**: bcrypt, CORS
- **Language**: TypeScript

---

**🎉 You're all set! Start building amazing features on this solid foundation.**