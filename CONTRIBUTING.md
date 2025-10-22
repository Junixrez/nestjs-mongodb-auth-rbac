# Contributing to nestjs-mongodb-auth-rbac

First off, thank you for considering contributing to this project! 🎉

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Pull Request Process](#pull-request-process)
- [Coding Standards](#coding-standards)
- [Commit Message Guidelines](#commit-message-guidelines)

## 📜 Code of Conduct

This project and everyone participating in it is governed by our Code of Conduct. By participating, you are expected to uphold this code. Please report unacceptable behavior to the project maintainers.

## 🤝 How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the existing issues to avoid duplicates. When creating a bug report, include as many details as possible:

- **Use a clear and descriptive title**
- **Describe the exact steps to reproduce the problem**
- **Provide specific examples**
- **Describe the behavior you observed and what you expected**
- **Include screenshots if relevant**
- **Include your environment details** (OS, Node version, MongoDB version)

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion:

- **Use a clear and descriptive title**
- **Provide a detailed description of the suggested enhancement**
- **Explain why this enhancement would be useful**
- **List some examples of how it would be used**

### Your First Code Contribution

Unsure where to begin? You can start by looking through issues tagged with:

- `good-first-issue` - Issues suitable for beginners
- `help-wanted` - Issues that need assistance

### Pull Requests

1. Fork the repository
2. Create a new branch from `main`
3. Make your changes
4. Write or update tests as needed
5. Ensure all tests pass
6. Update documentation
7. Submit a pull request

## 🛠️ Development Setup

### Prerequisites

- Node.js (v16 or higher)
- MongoDB Atlas account or local MongoDB
- npm or yarn

### Setup Steps

1. **Fork and clone the repository**
```bash
git clone https://github.com/your-username/nestjs-mongodb-auth-rbac.git
cd nestjs-mongodb-auth-rbac
```

2. **Install dependencies**
```bash
npm install
```

3. **Set up environment variables**
```bash
cp .env.example .env
# Edit .env with your configuration
```

4. **Create test users**
```bash
npm run seed
```

5. **Start development server**
```bash
npm run start:dev
```

6. **Run tests**
```bash
npm run test
npm run test:e2e
```

## 🔄 Pull Request Process

1. **Update documentation** for any changed functionality
2. **Add tests** for new features or bug fixes
3. **Ensure all tests pass** (`npm run test`)
4. **Follow the coding standards** (see below)
5. **Update the CHANGELOG.md** with details of changes
6. **Request review** from maintainers
7. **Address review comments** promptly

### PR Title Format

Use conventional commit format:
```
type(scope): subject

Examples:
feat(auth): add refresh token support
fix(users): resolve email validation issue
docs(readme): update installation instructions
```

## 📝 Coding Standards

### TypeScript Style

- Use TypeScript for all code
- Enable strict mode
- Provide types for all functions and variables
- Avoid `any` type unless absolutely necessary

### NestJS Conventions

- Use decorators appropriately (`@Injectable()`, `@Controller()`, etc.)
- Follow dependency injection patterns
- Keep controllers thin, services fat
- Use DTOs for all request/response objects
- Apply validation decorators to DTOs

### File Organization

```
src/
├── module-name/
│   ├── dto/
│   ├── entities/ or schemas/
│   ├── module-name.controller.ts
│   ├── module-name.service.ts
│   ├── module-name.module.ts
│   └── module-name.controller.spec.ts
```

### Naming Conventions

- **Files**: `kebab-case.ts` (e.g., `user-profile.service.ts`)
- **Classes**: `PascalCase` (e.g., `UserProfileService`)
- **Interfaces**: `PascalCase` with `I` prefix (e.g., `IUserProfile`)
- **Functions/Methods**: `camelCase` (e.g., `getUserProfile()`)
- **Constants**: `UPPER_SNAKE_CASE` (e.g., `MAX_LOGIN_ATTEMPTS`)
- **Environment Variables**: `UPPER_SNAKE_CASE` (e.g., `JWT_SECRET`)

### Code Formatting

- Use Prettier for formatting
- Run `npm run format` before committing
- 2 spaces for indentation
- Single quotes for strings
- Trailing commas in multiline objects/arrays

### ESLint

- Run `npm run lint` to check for issues
- Fix issues with `npm run lint -- --fix`
- All code must pass linting before merging

## 📋 Commit Message Guidelines

We follow the [Conventional Commits](https://www.conventionalcommits.org/) specification.

### Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- `feat`: A new feature
- `fix`: A bug fix
- `docs`: Documentation only changes
- `style`: Code style changes (formatting, missing semicolons, etc.)
- `refactor`: Code change that neither fixes a bug nor adds a feature
- `perf`: Performance improvement
- `test`: Adding or updating tests
- `chore`: Changes to build process or auxiliary tools
- `ci`: Changes to CI configuration files

### Examples

```bash
feat(auth): add email verification

Implement email verification flow with token generation
and email sending functionality.

Closes #123

---

fix(users): correct password hashing

Password was not being hashed before saving to database
in the update user endpoint.

Fixes #456

---

docs(readme): update API endpoints section

Add missing PATCH endpoint documentation and fix
outdated response examples.
```

## 🧪 Testing Guidelines

### Writing Tests

- Write unit tests for all services
- Write integration tests for controllers
- Write e2e tests for critical flows
- Aim for >80% code coverage
- Test both success and error cases

### Test Structure

```typescript
describe('UserService', () => {
  describe('create', () => {
    it('should create a new user', async () => {
      // Arrange
      const createUserDto = { ... };
      
      // Act
      const result = await service.create(createUserDto);
      
      // Assert
      expect(result).toBeDefined();
      expect(result.email).toBe(createUserDto.email);
    });

    it('should throw ConflictException for duplicate email', async () => {
      // Test error case
    });
  });
});
```

### Running Tests

```bash
# Unit tests
npm run test

# E2E tests
npm run test:e2e

# Test coverage
npm run test:cov

# Watch mode
npm run test:watch
```

## 📚 Documentation

- Update README.md for user-facing changes
- Add JSDoc comments to public APIs
- Update ARCHITECTURE.md for structural changes
- Keep TESTING.md current with test procedures
- Update API documentation for endpoint changes

### JSDoc Example

```typescript
/**
 * Creates a new user in the system
 * @param createUserDto - The user data transfer object
 * @returns Promise resolving to the created user
 * @throws {ConflictException} If email already exists
 * @throws {BadRequestException} If validation fails
 */
async create(createUserDto: CreateUserDto): Promise<User> {
  // Implementation
}
```

## 🏷️ Issue Labels

- `bug` - Something isn't working
- `enhancement` - New feature or request
- `documentation` - Improvements to documentation
- `good-first-issue` - Good for newcomers
- `help-wanted` - Extra attention needed
- `question` - Further information requested
- `wontfix` - This will not be worked on
- `duplicate` - This issue already exists
- `invalid` - This doesn't seem right

## ❓ Questions?

Feel free to:
- Open an issue with the `question` label
- Reach out to maintainers
- Check existing documentation

## 🎉 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- Project documentation

Thank you for contributing! 🚀