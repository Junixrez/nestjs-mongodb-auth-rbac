<div align="center">

# nestjs-mongodb-auth-rbac

[![NestJS](https://img.shields.io/badge/nestjs-%23E0234E.svg?style=for-the-badge&logo=nestjs&logoColor=white)](https://nestjs.com/)
[![MongoDB](https://img.shields.io/badge/MongoDB-%234ea94b.svg?style=for-the-badge&logo=mongodb&logoColor=white)](https://www.mongodb.com/)
[![TypeScript](https://img.shields.io/badge/typescript-%23007ACC.svg?style=for-the-badge&logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
[![JWT](https://img.shields.io/badge/JWT-black?style=for-the-badge&logo=JSON%20web%20tokens)](https://jwt.io/)
[![Passport](https://img.shields.io/badge/Passport-34E27A?style=for-the-badge&logo=passport&logoColor=white)](http://www.passportjs.org/)
[![Node.js](https://img.shields.io/badge/node.js-6DA55F?style=for-the-badge&logo=node.js&logoColor=white)](https://nodejs.org/)

🚀 **Complete NestJS REST API with MongoDB (Mongoose), JWT authentication, role-based access control, DTOs validation, and global response interceptor.**

Includes user CRUD operations, guards, decorators, and comprehensive testing documentation.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](http://makeapullrequest.com)
[![Maintained](https://img.shields.io/badge/Maintained%3F-yes-green.svg)](https://github.com/yourusername/nestjs-mongodb-auth-rbac/graphs/commit-activity)

[Features](#features) • [Installation](#installation) • [API Documentation](#api-documentation) • [Testing](#testing) • [License](#license)

</div>

---

## ✨ Features

- 🔐 **JWT Authentication** - Secure authentication with JSON Web Tokens
- 👥 **User Management** - Complete CRUD operations for users
- 🛡️ **Role-Based Access Control** - Admin, Moderator, and User roles
- 🔒 **Guards** - JWT and Roles guards for route protection
- ✅ **Validation** - Request validation using class-validator and DTOs
- 🎯 **Global Response Interceptor** - Consistent API response structure
- 🗄️ **MongoDB Integration** - Using Mongoose ODM
- 🔑 **Environment Variables** - Secure configuration management
- 🔐 **Password Hashing** - bcrypt for secure password storage

## 🛠️ Tech Stack

- **Framework**: NestJS 11
- **Database**: MongoDB (Mongoose)
- **Authentication**: Passport.js with JWT
- **Validation**: class-validator & class-transformer
- **Password Hashing**: bcrypt

## 📋 Prerequisites

- Node.js (v16 or higher)
- MongoDB Atlas account or local MongoDB instance
- npm or yarn

## 🚀 Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/nestjs-mongodb-auth-rbac.git
cd nestjs-mongodb-auth-rbac
```

2. **Install dependencies**
```bash
npm install
```

3. **Configure environment variables**
```bash
cp .env.example .env
```

4. **Update the `.env` file with your MongoDB credentials and JWT secret**
```env
MONGODB_URI=mongodb+srv://your-username:your-password@cluster.mongodb.net/?retryWrites=true&w=majority&appName=YourAppName
DATABASE_NAME=nest-lab2
JWT_SECRET=your-super-secret-jwt-key
JWT_EXPIRATION=1d
PORT=3000
NODE_ENV=development
```

## 🏃 Running the Application

### Development mode
```bash
npm run start:dev
```

### Production mode
```bash
npm run build
npm run start:prod
```

The application will start on `http://localhost:3000`

## 📚 API Documentation

### Global Response Format

All API responses follow this structure:

```json
{
  "statusCode": 200,
  "message": "Success message",
  "data": { /* response data */ },
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/endpoint"
}
```

### 🔐 Authentication Endpoints

#### Register a New User
```http
POST /auth/register
Content-Type: application/json

{
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@example.com",
  "password": "password123",
  "role": "user" // Optional: "user" | "moderator" | "admin"
}
```

**Response:**
```json
{
  "statusCode": 201,
  "message": "Registration successful",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": "65abc123def456789",
      "email": "john.doe@example.com",
      "firstName": "John",
      "lastName": "Doe",
      "role": "user"
    }
  }
}
```

#### Login
```http
POST /auth/login
Content-Type: application/json

{
  "email": "john.doe@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "statusCode": 200,
  "message": "Login successful",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": "65abc123def456789",
      "email": "john.doe@example.com",
      "firstName": "John",
      "lastName": "Doe",
      "role": "user"
    }
  }
}
```

#### Get Profile (Protected)
```http
GET /auth/profile
Authorization: Bearer <your-jwt-token>
```

**Response:**
```json
{
  "statusCode": 200,
  "message": "Profile retrieved successfully",
  "data": {
    "id": "65abc123def456789",
    "email": "john.doe@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "role": "user"
  }
}
```

### 👥 User Management Endpoints

All user endpoints require authentication. Use the JWT token in the Authorization header:
```
Authorization: Bearer <your-jwt-token>
```

#### Create User (Admin Only)
```http
POST /users
Authorization: Bearer <admin-jwt-token>
Content-Type: application/json

{
  "firstName": "Jane",
  "lastName": "Smith",
  "email": "jane.smith@example.com",
  "password": "password123",
  "role": "moderator",
  "isActive": true
}
```

#### Get All Users (Admin & Moderator)
```http
GET /users
Authorization: Bearer <jwt-token>
```

**Response:**
```json
{
  "statusCode": 200,
  "message": "Success",
  "data": [
    {
      "_id": "65abc123def456789",
      "firstName": "John",
      "lastName": "Doe",
      "email": "john.doe@example.com",
      "role": "user",
      "isActive": true,
      "createdAt": "2024-01-01T00:00:00.000Z",
      "updatedAt": "2024-01-01T00:00:00.000Z"
    }
  ]
}
```

#### Get User by ID (All authenticated users)
```http
GET /users/:id
Authorization: Bearer <jwt-token>
```

#### Update User (Admin Only)
```http
PATCH /users/:id
Authorization: Bearer <admin-jwt-token>
Content-Type: application/json

{
  "firstName": "Updated Name",
  "role": "moderator",
  "isActive": false
}
```

#### Delete User (Admin Only)
```http
DELETE /users/:id
Authorization: Bearer <admin-jwt-token>
```

**Response:**
```json
{
  "statusCode": 200,
  "message": "User with ID 65abc123def456789 has been successfully deleted",
  "data": {
    "message": "User with ID 65abc123def456789 has been successfully deleted"
  }
}
```

## 🛡️ Role-Based Access Control

### Available Roles

- **USER**: Basic user access
- **MODERATOR**: Can view users and moderate content
- **ADMIN**: Full system access including user management

### Endpoint Permissions

| Endpoint | USER | MODERATOR | ADMIN |
|----------|------|-----------|-------|
| POST /auth/register | ✅ | ✅ | ✅ |
| POST /auth/login | ✅ | ✅ | ✅ |
| GET /auth/profile | ✅ | ✅ | ✅ |
| POST /users | ❌ | ❌ | ✅ |
| GET /users | ❌ | ✅ | ✅ |
| GET /users/:id | ✅ | ✅ | ✅ |
| PATCH /users/:id | ❌ | ❌ | ✅ |
| DELETE /users/:id | ❌ | ❌ | ✅ |

## 📁 Project Structure

```
lab-2/
├── src/
│   ├── auth/
│   │   ├── dto/
│   │   │   ├── login.dto.ts
│   │   │   └── register.dto.ts
│   │   ├── guards/
│   │   │   ├── jwt-auth.guard.ts
│   │   │   ├── local-auth.guard.ts
│   │   │   └── roles.guard.ts
│   │   ├── strategies/
│   │   │   ├── jwt.strategy.ts
│   │   │   └── local.strategy.ts
│   │   ├── auth.controller.ts
│   │   ├── auth.module.ts
│   │   └── auth.service.ts
│   ├── users/
│   │   ├── dto/
│   │   │   ├── create-user.dto.ts
│   │   │   └── update-user.dto.ts
│   │   ├── schemas/
│   │   │   └── user.schema.ts
│   │   ├── users.controller.ts
│   │   ├── users.module.ts
│   │   └── users.service.ts
│   ├── common/
│   │   ├── decorators/
│   │   │   └── roles.decorator.ts
│   │   └── interceptors/
│   │       └── response.interceptor.ts
│   ├── app.controller.ts
│   ├── app.module.ts
│   ├── app.service.ts
│   └── main.ts
├── .env
├── .env.example
├── package.json
└── README.md
```

## 🔑 Key Features Implementation

### 1. Mongoose Integration

The application uses Mongoose for MongoDB object modeling:

```typescript
@Schema({ timestamps: true })
export class User extends Document {
  @Prop({ required: true, unique: true })
  email: string;
  // ... more fields
}
```

### 2. DTOs and Validation

All requests are validated using class-validator:

```typescript
export class CreateUserDto {
  @IsNotEmpty()
  @IsEmail()
  email: string;

  @MinLength(6)
  password: string;
}
```

### 3. Guards

- **JwtAuthGuard**: Validates JWT tokens
- **RolesGuard**: Checks user roles against required roles

```typescript
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.ADMIN)
@Delete(':id')
remove(@Param('id') id: string) {
  return this.usersService.remove(id);
}
```

### 4. Global Response Interceptor

Provides consistent response format across all endpoints:

```typescript
{
  statusCode: 200,
  message: "Success",
  data: { /* your data */ },
  timestamp: "2024-01-01T00:00:00.000Z",
  path: "/api/endpoint"
}
```

## ⚠️ Error Handling

The API returns standardized error responses:

```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "error": "Bad Request"
}
```

Common HTTP Status Codes:
- `200` - Success
- `201` - Created
- `400` - Bad Request (validation errors)
- `401` - Unauthorized (authentication required)
- `403` - Forbidden (insufficient permissions)
- `404` - Not Found
- `409` - Conflict (e.g., email already exists)

## 🧪 Testing with cURL

### Register a new user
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

### Login
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

### Get all users (with token)
```bash
curl -X GET http://localhost:3000/users \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## 🔧 Environment Variables Reference

| Variable | Description | Example |
|----------|-------------|---------|
| MONGODB_URI | MongoDB connection string | mongodb+srv://user:pass@cluster.mongodb.net/ |
| DATABASE_NAME | Database name | nest-lab2 |
| JWT_SECRET | Secret key for JWT signing | your-secret-key |
| JWT_EXPIRATION | JWT token expiration time | 1d, 7d, 24h |
| PORT | Application port | 3000 |
| NODE_ENV | Environment mode | development, production |

## 🔒 Security Best Practices

1. **Never commit `.env` file** - It's already in `.gitignore`
2. **Use strong JWT secrets** - Generate random, long secrets for production
3. **Password hashing** - Passwords are automatically hashed using bcrypt
4. **CORS enabled** - Configure properly for production
5. **Validation** - All inputs are validated using DTOs
6. **Role-based access** - Endpoints are protected by role guards

## 👤 Creating an Admin User

Since user creation requires admin privileges, you need to create the first admin user directly in MongoDB or temporarily disable the guard.

**Option 1: Use register endpoint (creates user role by default)**
```bash
# Register a regular user
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Admin",
    "lastName": "User",
    "email": "admin@example.com",
    "password": "admin123",
    "role": "admin"
  }'
```

**Option 2: Update role in MongoDB directly**
```javascript
db.users.updateOne(
  { email: "user@example.com" },
  { $set: { role: "admin" } }
)
```

## 🐛 Troubleshooting

### MongoDB Connection Issues
- Verify MongoDB URI is correct
- Check network access in MongoDB Atlas
- Ensure IP address is whitelisted

### JWT Token Issues
- Verify JWT_SECRET matches in .env
- Check token expiration
- Ensure Bearer token format in Authorization header

### Validation Errors
- Check request body matches DTO schema
- Verify all required fields are provided
- Ensure data types are correct

## 📄 License

This project is licensed under the [MIT License](LICENSE).

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

Feel free to check the [issues page](https://github.com/yourusername/nestjs-mongodb-auth-rbac/issues).

## 👨‍💻 Author

**Your Name**

- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your Name](https://linkedin.com/in/yourprofile)

## ⭐ Show your support

Give a ⭐️ if this project helped you!

## 📝 Additional Resources

- [Full Testing Guide](TESTING.md)
- [Architecture Documentation](ARCHITECTURE.md)
- [Quick Start Guide](QUICKSTART.md)
- [Quick Reference](QUICK_REFERENCE.md)

---

<div align="center">

**Built with ❤️ using NestJS**

[![NestJS](https://img.shields.io/badge/Made%20with-NestJS-E0234E?style=flat-square&logo=nestjs)](https://nestjs.com/)

</div>