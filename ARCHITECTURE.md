# Application Architecture

## Overview

This NestJS application implements a modern, scalable architecture with MongoDB integration, JWT-based authentication, and role-based access control.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLIENT LAYER                             │
│  (Browser, Mobile App, Postman, cURL, etc.)                     │
└──────────────────────────┬──────────────────────────────────────┘
                           │
                           │ HTTP/HTTPS Requests
                           │
┌──────────────────────────▼──────────────────────────────────────┐
│                      NEST.JS CORE                                │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │              Global Exception Filter                        │ │
│  └────────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │              Global Validation Pipe                         │ │
│  └────────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │              Response Interceptor (Global)                  │ │
│  │              Formats all responses consistently             │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────┬──────────────────────────────────────┘
                           │
            ┌──────────────┴──────────────┐
            │                             │
┌───────────▼────────────┐    ┌───────────▼────────────┐
│   AUTH CONTROLLER      │    │   USERS CONTROLLER     │
│  /auth/*               │    │   /users/*             │
│                        │    │                        │
│ • POST /register       │    │ • POST /              │
│ • POST /login          │    │ • GET /               │
│ • GET /profile         │    │ • GET /:id            │
│                        │    │ • PATCH /:id          │
│                        │    │ • DELETE /:id         │
└───────────┬────────────┘    └───────────┬────────────┘
            │                             │
            │    ┌────────────────────┐   │
            └────►   GUARDS LAYER     ◄───┘
                 │                    │
                 │ • JwtAuthGuard     │
                 │ • RolesGuard       │
                 │                    │
                 └────────┬───────────┘
                          │
            ┌─────────────┴─────────────┐
            │                           │
┌───────────▼────────────┐  ┌───────────▼────────────┐
│   AUTH SERVICE         │  │   USERS SERVICE        │
│                        │  │                        │
│ • validateUser()       │  │ • create()             │
│ • login()              │  │ • findAll()            │
│ • register()           │  │ • findOne()            │
│                        │  │ • findByEmail()        │
│                        │  │ • update()             │
│                        │  │ • remove()             │
│                        │  │ • validatePassword()   │
└───────────┬────────────┘  └───────────┬────────────┘
            │                           │
            │      JWT SERVICE          │
            │      (Sign/Verify)        │
            │                           │
            └───────────┬───────────────┘
                        │
                        │ Mongoose ODM
                        │
            ┌───────────▼────────────────┐
            │   MONGODB DATABASE         │
            │                            │
            │  ┌──────────────────────┐  │
            │  │   users collection   │  │
            │  │                      │  │
            │  │  • _id               │  │
            │  │  • firstName         │  │
            │  │  • lastName          │  │
            │  │  • email (indexed)   │  │
            │  │  • password (hashed) │  │
            │  │  • role              │  │
            │  │  • isActive          │  │
            │  │  • createdAt         │  │
            │  │  • updatedAt         │  │
            │  └──────────────────────┘  │
            └────────────────────────────┘
```

## Request Flow

### 1. Authentication Flow (Register/Login)

```
┌─────────┐         ┌──────────────┐         ┌──────────────┐         ┌──────────┐
│ Client  │────────►│   Auth       │────────►│    Users     │────────►│ MongoDB  │
│         │  POST   │   Controller │  create │    Service   │  save   │          │
│         │ /login  │              │  user   │              │         │          │
└─────────┘         └──────────────┘         └──────────────┘         └──────────┘
     ▲                      │                        │                      │
     │                      │                        │                      │
     │                      ▼                        ▼                      │
     │              ┌──────────────┐         ┌──────────────┐              │
     │              │   Validation │         │    bcrypt    │              │
     │              │     Pipe     │         │   (hash pwd) │              │
     │              └──────────────┘         └──────────────┘              │
     │                      │                        │                      │
     │                      ▼                        ▼                      │
     │              ┌──────────────┐         ┌──────────────┐              │
     │              │     Auth     │◄────────│   Created    │◄─────────────┘
     │              │    Service   │  return │     User     │
     │              └──────────────┘         └──────────────┘
     │                      │
     │                      ▼
     │              ┌──────────────┐
     │              │ JWT Service  │
     │              │  sign token  │
     │              └──────────────┘
     │                      │
     │                      ▼
     │              ┌──────────────┐
     │◄─────────────│  Response    │
     │   JWT Token  │ Interceptor  │
     │              └──────────────┘
```

### 2. Protected Route Flow (with Guards)

```
┌─────────┐         ┌──────────────┐         ┌──────────────┐
│ Client  │────────►│   Users      │────────►│ JWT Auth     │
│         │  GET    │   Controller │  check  │   Guard      │
│         │ /users  │              │  auth   │              │
└─────────┘         └──────────────┘         └──────────────┘
     ▲                      │                        │
     │                      │                        ▼
     │                      │                 ┌──────────────┐
     │                      │                 │ JWT Strategy │
     │                      │                 │ verify token │
     │                      │                 └──────────────┘
     │                      │                        │
     │                      │                        ▼
     │                      │                 ┌──────────────┐
     │                      │                 │ Roles Guard  │
     │                      │                 │ check role   │
     │                      │                 └──────────────┘
     │                      │                        │
     │                      ▼                        ▼
     │              ┌──────────────┐         ┌──────────────┐
     │              │    Users     │────────►│   MongoDB    │
     │              │   Service    │  query  │              │
     │              └──────────────┘         └──────────────┘
     │                      │                        │
     │                      │◄───────────────────────┘
     │                      │        users data
     │                      ▼
     │              ┌──────────────┐
     │              │  Response    │
     │◄─────────────│ Interceptor  │
     │              └──────────────┘
```

## Module Architecture

### App Module (Root)
```
AppModule
├── Imports
│   ├── ConfigModule (Global)
│   ├── MongooseModule
│   ├── AuthModule
│   └── UsersModule
├── Controllers
│   └── AppController
├── Providers
│   ├── AppService
│   ├── APP_INTERCEPTOR (ResponseInterceptor)
│   └── APP_PIPE (ValidationPipe)
```

### Auth Module
```
AuthModule
├── Imports
│   ├── UsersModule
│   ├── PassportModule
│   └── JwtModule (Async)
├── Controllers
│   └── AuthController
│       ├── POST /auth/register
│       ├── POST /auth/login
│       └── GET /auth/profile
├── Providers
│   ├── AuthService
│   ├── JwtStrategy
│   └── LocalStrategy
├── Exports
│   └── AuthService
```

### Users Module
```
UsersModule
├── Imports
│   └── MongooseModule.forFeature([User])
├── Controllers
│   └── UsersController
│       ├── POST /users (Admin)
│       ├── GET /users (Admin/Moderator)
│       ├── GET /users/:id (All authenticated)
│       ├── PATCH /users/:id (Admin)
│       └── DELETE /users/:id (Admin)
├── Providers
│   └── UsersService
├── Exports
│   └── UsersService
```

## Data Flow Layers

### 1. Controller Layer
- **Responsibility**: Handle HTTP requests and responses
- **Components**: Controllers with route decorators
- **Features**:
  - Request routing
  - Guard application
  - DTO binding
  - Response formatting

### 2. Service Layer
- **Responsibility**: Business logic and data manipulation
- **Components**: Services with @Injectable decorator
- **Features**:
  - CRUD operations
  - Business rules
  - Data validation
  - Password hashing

### 3. Data Access Layer
- **Responsibility**: Database operations
- **Components**: Mongoose models and schemas
- **Features**:
  - Query execution
  - Document mapping
  - Indexes
  - Timestamps

## Security Layers

```
┌──────────────────────────────────────────┐
│  1. CORS Protection                       │
│     • Origin validation                   │
│     • Credentials handling                │
└──────────────────────────────────────────┘
                  │
┌──────────────────▼──────────────────────┐
│  2. Input Validation                     │
│     • DTO validation                     │
│     • Type checking                      │
│     • Whitelist/forbidNonWhitelisted    │
└──────────────────────────────────────────┘
                  │
┌──────────────────▼──────────────────────┐
│  3. Authentication (JWT Guard)           │
│     • Token validation                   │
│     • User identification                │
│     • Session management                 │
└──────────────────────────────────────────┘
                  │
┌──────────────────▼──────────────────────┐
│  4. Authorization (Roles Guard)          │
│     • Role verification                  │
│     • Permission checking                │
│     • Access control                     │
└──────────────────────────────────────────┘
                  │
┌──────────────────▼──────────────────────┐
│  5. Password Security                    │
│     • bcrypt hashing                     │
│     • Salt generation                    │
│     • Secure comparison                  │
└──────────────────────────────────────────┘
                  │
┌──────────────────▼──────────────────────┐
│  6. Environment Security                 │
│     • .env file isolation                │
│     • Secret management                  │
│     • Config validation                  │
└──────────────────────────────────────────┘
```

## Authentication Strategy

### Passport.js Integration

```
┌─────────────────────────────────────────────────┐
│              Passport Strategies                 │
├─────────────────────────────────────────────────┤
│                                                  │
│  ┌────────────────┐      ┌─────────────────┐   │
│  │ Local Strategy │      │  JWT Strategy   │   │
│  │                │      │                 │   │
│  │ Used for:      │      │ Used for:       │   │
│  │ • Login        │      │ • Auth routes   │   │
│  │ • Initial auth │      │ • Token verify  │   │
│  └────────────────┘      └─────────────────┘   │
│         │                         │             │
│         ▼                         ▼             │
│  ┌────────────────┐      ┌─────────────────┐   │
│  │ Validate       │      │ Validate JWT    │   │
│  │ email/password │      │ & extract user  │   │
│  └────────────────┘      └─────────────────┘   │
│         │                         │             │
│         └─────────┬───────────────┘             │
│                   ▼                             │
│         ┌──────────────────┐                    │
│         │  Attach user to  │                    │
│         │  request object  │                    │
│         └──────────────────┘                    │
└─────────────────────────────────────────────────┘
```

## Guard Execution Order

```
Incoming Request
      │
      ▼
┌─────────────────┐
│ JwtAuthGuard    │ ──► Validates JWT token
└────────┬────────┘     Adds user to request
         │
         ▼
┌─────────────────┐
│ RolesGuard      │ ──► Checks user.role
└────────┬────────┘     Verifies permissions
         │
         ▼
┌─────────────────┐
│ Route Handler   │ ──► Execute controller method
└─────────────────┘
```

## Interceptor Pipeline

```
Request  ──►  Validation Pipe  ──►  Guards  ──►  Route Handler
                                                      │
                                                      ▼
Response ◄── Response Interceptor ◄── Return Value ◄──┘

Response Interceptor transforms:
{
  statusCode: 200,
  message: "Success",
  data: { ...response },
  timestamp: "ISO-8601",
  path: "/endpoint"
}
```

## Database Schema Design

### User Schema
```
User {
  _id: ObjectId (auto)
  firstName: String (required)
  lastName: String (required)
  email: String (required, unique, indexed, lowercase)
  password: String (required, hashed)
  role: Enum['admin', 'moderator', 'user'] (default: 'user')
  isActive: Boolean (default: true)
  createdAt: Date (auto)
  updatedAt: Date (auto)
}

Indexes:
- email: 1 (unique index)
```

## Environment Configuration Flow

```
┌──────────────┐
│   .env file  │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ ConfigModule │ (Global)
└──────┬───────┘
       │
       ├──────► MongooseModule (MONGODB_URI)
       │
       ├──────► JwtModule (JWT_SECRET, JWT_EXPIRATION)
       │
       └──────► Main.ts (PORT, NODE_ENV)
```

## Error Handling Flow

```
Exception Thrown
      │
      ▼
┌─────────────────────┐
│ Built-in Exception  │
│ Filter              │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│ Format Error        │
│ Response            │
│                     │
│ {                   │
│   statusCode: 4xx   │
│   message: "..."    │
│   error: "..."      │
│ }                   │
└──────────┬──────────┘
           │
           ▼
    Return to Client
```

## Scalability Considerations

### Horizontal Scaling
- Stateless JWT authentication (no server sessions)
- MongoDB connection pooling
- Each instance independent

### Performance Optimizations
- Database indexes on frequently queried fields
- Password hashing with appropriate bcrypt rounds
- Mongoose lean queries for read operations
- Response caching ready (can be added)

### Future Enhancements
- Redis for caching and sessions
- Rate limiting middleware
- Request logging and monitoring
- API versioning
- GraphQL layer
- Microservices architecture

## Technology Stack

```
┌─────────────────────────────────────┐
│         Frontend Layer              │
│  (Any client: React, Angular, etc.) │
└─────────────────┬───────────────────┘
                  │ HTTP/REST
┌─────────────────▼───────────────────┐
│      Application Layer              │
│  • NestJS Framework                 │
│  • TypeScript                       │
│  • Express.js                       │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│    Authentication Layer             │
│  • Passport.js                      │
│  • JWT (jsonwebtoken)               │
│  • bcrypt                           │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│      Data Access Layer              │
│  • Mongoose ODM                     │
│  • class-validator                  │
│  • class-transformer                │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│       Database Layer                │
│  • MongoDB (Atlas/Local)            │
└─────────────────────────────────────┘
```

## Design Patterns Used

### 1. Module Pattern
- Encapsulation of related functionality
- Clear boundaries between features

### 2. Dependency Injection
- Loose coupling
- Easy testing
- Inversion of Control

### 3. Decorator Pattern
- Metadata attachment (@Injectable, @Controller, etc.)
- Clean separation of concerns

### 4. Strategy Pattern
- Passport strategies (Local, JWT)
- Pluggable authentication methods

### 5. Interceptor Pattern
- Response transformation
- Logging (can be added)
- Caching (can be added)

### 6. Guard Pattern
- Authorization logic
- Reusable protection

### 7. DTO Pattern
- Data validation
- Type safety
- API contract

## Deployment Architecture

```
┌─────────────────────────────────────────────┐
│            Load Balancer                     │
│         (Nginx/AWS ELB)                     │
└──────────┬──────────────────────────────────┘
           │
     ┌─────┴─────┐
     │           │
┌────▼───┐  ┌────▼───┐  ┌────────┐
│ App    │  │ App    │  │ App    │
│ Server │  │ Server │  │ Server │
│ (PM2)  │  │ (PM2)  │  │ (PM2)  │
└────┬───┘  └────┬───┘  └────┬───┘
     │           │            │
     └───────────┴────────────┘
                 │
        ┌────────▼────────┐
        │   MongoDB       │
        │   Replica Set   │
        └─────────────────┘
```

## Summary

This architecture provides:
- ✅ Scalable and maintainable structure
- ✅ Clear separation of concerns
- ✅ Robust security measures
- ✅ Type-safe development
- ✅ Easy testing capabilities
- ✅ Production-ready foundation