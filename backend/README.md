When starting a new **NestJS project**, the most important thing is to establish a clean architecture, consistent coding standards, and good development practices from the beginning.

NestJS gives you a lot of structure out of the box, but it's easy to overcomplicate things or put business logic in the wrong places.

# **1. Start with a good project structure**

NestJS uses a modular architecture. Organize your application by **business features (modules)** rather than putting all controllers, services, and entities into separate global folders.


# **2. Follow the Single Responsibility Principle**

Understand the responsibility of each NestJS component.

| Component   | Responsibility                              |
| ----------- | ------------------------------------------- |
| Controller  | Handle HTTP requests and responses          |
| Service     | Handle business logic                       |
| Module      | Organize related components                 |
| DTO         | Define and validate input data              |
| Guard       | Handle authorization/authentication         |
| Pipe        | Validate and transform input                |
| Interceptor | Handle cross-cutting request/response logic |
| Filter      | Handle exceptions                           |

For example:

**Bad practice — putting business logic in controllers:**

```typescript
@Post()
async createUser(@Body() body: any) {
  const user = await this.prisma.user.create({
    data: body,
  });

  return user;
}
```

**Better practice — delegate to a service:**

Controller:

```typescript
@Post()
createUser(@Body() dto: CreateUserDto) {
  return this.usersService.create(dto);
}
```

Service:

```typescript
@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async create(dto: CreateUserDto) {
    return this.prisma.user.create({
      data: dto,
    });
  }
}
```

Keep controllers thin and services responsible for business operations.

# **3. Always use DTOs**

DTOs (Data Transfer Objects) define what data your API accepts.

Avoid using `any` or passing raw request bodies directly into your database.

Install:

```bash
npm install class-validator class-transformer
```

Example:

```typescript
import {
  IsEmail,
  IsNotEmpty,
  IsString,
  MinLength,
} from 'class-validator';

export class CreateUserDto {
  @IsString()
  @IsNotEmpty()
  name: string;

  @IsEmail()
  email: string;

  @IsString()
  @MinLength(8)
  password: string;
}
```

Enable global validation in `main.ts`:

```typescript
app.useGlobalPipes(
  new ValidationPipe({
    whitelist: true,
    forbidNonWhitelisted: true,
    transform: true,
  }),
);
```

These options:

- `whitelist`: Removes properties without validation decorators.
- `forbidNonWhitelisted`: Rejects unexpected properties.
- `transform`: Converts incoming values to expected DTO types where possible.

This is one of the most important things to configure early.

# **4. Set up environment configuration properly**

Never hardcode database credentials, API keys, JWT secrets, or other sensitive configuration.

Install:

```bash
npm install @nestjs/config
```

In `app.module.ts`:

```typescript
import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
    }),
  ],
})
export class AppModule {}
```

Access environment variables through `ConfigService`:

```typescript
constructor(private configService: ConfigService) {}

const databaseUrl = this.configService.get<string>('DATABASE_URL');
```

Recommended environment files:

```plaintext
.env
.env.development
.env.test
.env.production
```

Also:

- Add `.env` to `.gitignore`.
- Commit an `.env.example` with placeholder values.
- Validate required environment variables at startup.
- Never expose secrets through API responses.

For new projects, consider Zod for configuration validation.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.nestjs.com\&sz=32)

NestJS - A progressive Node.js framework+1



# **5. Use dependency injection instead of manually creating instances**

NestJS has a powerful dependency injection system. Take advantage of it.

**Avoid:**

```typescript
const usersService = new UsersService();
```

**Prefer:**

```typescript
@Injectable()
export class OrdersService {
  constructor(
    private readonly usersService: UsersService,
  ) {}
}
```

Register and export providers through modules when another module needs them.

```typescript
@Module({
  providers: [UsersService],
  exports: [UsersService],
})
export class UsersModule {}
```

Then import `UsersModule` where needed.

Benefits:

- Easier unit testing.
- Easier mocking.
- Better separation of concerns.
- Less tightly coupled code.

Avoid making everything global. Export only what other modules actually need.

# **6. Establish API response and error conventions**

Keep your API responses consistent.

For example:

```json
{
  "success": true,
  "message": "User retrieved successfully",
  "data": {
    "id": 1,
    "name": "John"
  }
}
```

For errors, use NestJS built-in HTTP exceptions:

```typescript
import {
  NotFoundException,
  Injectable,
} from '@nestjs/common';

@Injectable()
export class UsersService {
  async findOne(id: number) {
    const user = await this.prisma.user.findUnique({
      where: { id },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    return user;
  }
}
```

Common exceptions:

| Exception                      | HTTP status |
| ------------------------------ | ----------- |
| `BadRequestException`          | 400         |
| `UnauthorizedException`        | 401         |
| `ForbiddenException`           | 403         |
| `NotFoundException`            | 404         |
| `ConflictException`            | 409         |
| `InternalServerErrorException` | 500         |

**Important:** Don't expose internal database errors, stack traces, or sensitive information to clients.

You can introduce a global exception filter or response interceptor later if your application needs a consistent API response format.

# **7. Take security seriously from day one**

Security should not be something you add at the end.

My recommended baseline:

| Practice                 | Recommended tool                |
| ------------------------ | ------------------------------- |
| Authentication           | Passport / JWT                  |
| Authorization            | Guards and roles                |
| Password hashing         | Argon2 or bcrypt                |
| Input validation         | class-validator                 |
| Rate limiting            | `@nestjs/throttler`             |
| Security headers         | Helmet                          |
| CORS                     | NestJS CORS configuration       |
| SQL injection prevention | Prisma or parameterized queries |

Example:

```bash
npm install helmet @nestjs/throttler
```

In `main.ts`:

```typescript
import helmet from 'helmet';

app.use(helmet());

app.enableCors({
  origin: process.env.FRONTEND_URL,
  credentials: true,
});
```

For production:

- Never store plain-text passwords.
- Never trust user-provided roles.
- Validate authorization on the server.
- Restrict CORS to trusted origins.
- Apply rate limiting to sensitive endpoints.
- Avoid logging passwords, tokens, or sensitive personal information.

# **8. Use a database abstraction properly**

If you're using PostgreSQL, I'd recommend considering:

- Prisma — excellent developer experience and type safety.
- TypeORM — integrates naturally with NestJS and supports entity-based patterns.

For example, with Prisma:

```plaintext
modules/
└── users/
    ├── users.module.ts
    ├── users.controller.ts
    ├── users.service.ts
    └── dto/
        ├── create-user.dto.ts
        └── update-user.dto.ts

database/
├── prisma.module.ts
└── prisma.service.ts
```

Best practices:

- Keep database access out of controllers.
- Use migrations rather than manually modifying production databases.
- Use transactions when multiple database operations must succeed together.
- Add indexes for frequently queried columns.
- Avoid returning internal database fields unnecessarily.
- Don't expose ORM models directly as your public API contract.

# **9. Write tests from the beginning**

Don't wait until the project becomes large.

NestJS supports several testing approaches:

| Test type         | What it tests                                  |
| ----------------- | ---------------------------------------------- |
| Unit tests        | Individual services and functions              |
| Integration tests | Interaction between components and database    |
| E2E tests         | Actual HTTP endpoints and application behavior |

Example unit test:

```typescript
describe('UsersService', () => {
  let service: UsersService;

  const mockPrisma = {
    user: {
      findUnique: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module = await Test.createTestingModule({
      providers: [
        UsersService,
        {
          provide: PrismaService,
          useValue: mockPrisma,
        },
      ],
    }).compile();

    service = module.get<UsersService>(UsersService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
```

Test important business rules, authorization, validation, and failure cases—not just whether a service exists.

See the [official NestJS testing documentation](https://docs.nestjs.com/fundamentals/testing?utm_source=chatgpt.com).

# **10. Use pagination, filtering, and sorting**

Avoid returning thousands of records from a single endpoint.

Instead of:

```typescript
@Get()
findAll() {
  return this.usersService.findAll();
}
```

Use pagination:

```typescript
@Get()
findAll(@Query() query: PaginationDto) {
  return this.usersService.findAll(query);
}
```

Example DTO:

```typescript
export class PaginationDto {
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page = 1;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit = 10;
}
```

A typical response:

```json
{
  "data": [],
  "meta": {
    "page": 1,
    "limit": 10,
    "total": 100,
    "totalPages": 10
  }
}
```

Also consider:

- Search
- Filtering
- Sorting
- Maximum page size
- Database indexes

# **11. Document your API**

Use Swagger so frontend developers and other backend developers can understand your API without reading all your source code.

Install:

```bash
npm install @nestjs/swagger
```

Configure it in `main.ts`:

```typescript
const config = new DocumentBuilder()
  .setTitle('My API')
  .setDescription('API documentation')
  .setVersion('1.0')
  .addBearerAuth()
  .build();

const document = SwaggerModule.createDocument(app, config);

SwaggerModule.setup('api/docs', app, document);
```

Add decorators to your controllers and DTOs:

```typescript
@ApiTags('Users')
@Controller('users')
export class UsersController {
  // endpoints
}
```

Your API documentation will be available at:

```plaintext
http://localhost:3000/api/docs
```

# **12. Establish coding standards**

Consistency becomes extremely important when multiple developers work on the same project.

My recommendations:

| Area         | Recommendation                      |
| ------------ | ----------------------------------- |
| TypeScript   | Enable strict mode                  |
| Naming       | camelCase for variables and methods |
| Classes      | PascalCase                          |
| Constants    | UPPER_SNAKE_CASE where appropriate  |
| Formatting   | Prettier                            |
| Linting      | ESLint                              |
| Git commits  | Conventional Commits                |
| Dependencies | Avoid unnecessary packages          |

Some important rules:

1. Avoid `any`; use proper types.
2. Avoid unnecessary `@Global()` modules.
3. Avoid circular dependencies and `forwardRef()` where possible.
4. Keep functions small and focused.
5. Avoid deeply nested business logic.
6. Don't create abstractions before you need them.
7. Use async/await consistently.
8. Keep TypeScript strict mode enabled.

# **13. Prepare for production**

Before deploying, consider these things:

- Structured logging.
- Health check endpoints.
- Graceful shutdown.
- Database connection management.
- Environment-specific configuration.
- Docker support.
- CI/CD pipelines.
- Monitoring and error tracking.
- Database backup strategy.

Useful NestJS packages:

| Package             | Purpose           |
| ------------------- | ----------------- |
| `@nestjs/terminus`  | Health checks     |
| `@nestjs/throttler` | Rate limiting     |
| `@nestjs/swagger`   | API documentation |
| `@nestjs/config`    | Configuration     |
| `@nestjs/bullmq`    | Background jobs   |
| `@nestjs/schedule`  | Scheduled tasks   |

See the [official NestJS documentation](https://docs.nestjs.com/?utm_source=chatgpt.com) for the full package ecosystem.

# **My recommended architecture**

For most business applications, I'd start with this:

**HTTP Layer**

Controllers · DTOs · Guards · Pipes

**Business Layer**

Services · Business rules · Domain logic

**Data Access Layer**

Repositories (when useful) · Prisma / TypeORM

**Database**

PostgreSQL / MySQL

This is a good starting point without introducing unnecessary complexity.

## **One final recommendation**

Don't try to implement every enterprise pattern immediately. Start with a modular monolith, keep boundaries clean, write tests, and introduce additional architectural patterns when the requirements justify them.
# Driver endpoints (Switch & Save)

The Grab Driver app already signs drivers in, so these routes have no login of their own. Each request names the driver in an `X-Driver-Id` header.

> **Prototype only.** The header is not verified: anyone who can reach the API can read or change any driver's data. Use seeded fake drivers, locally or in a closed demo. Before real data, replace it with a signed token from the Grab app.

| Method | Path | Returns |
| --- | --- | --- |
| GET | `/drivers/me/home` | `rating`, `isOnline` |
| GET | `/drivers/me/grab-info` | `name`, `khmerName`, `vehicleModel`, `vehicleType`, `fuelType`, `kmPerDay`, `fuelSpendPerDay`, `earningsPerDay` |
| POST | `/drivers/me/consents/switch-save` | `consentedAt` (the first consent is kept) |
| GET | `/drivers/me/savings-estimate` | `vehicleType`, `fuelType`, `kmPerDay`, `earnedPerDay`, `fuelPerDay`, `chargingPerDay`. 403 before consent, 409 for a driver who already has an EV |
| PATCH | `/drivers/me/status` | Body `{ "isOnline": true }` |

Errors: no header is 401, a header that isn't a UUID is 400, an unknown driver is 404.

Set up the table and the fake driver:

```bash
npm run db:deploy   # applies the migrations
npm run db:seed     # adds Sok Dara, id 0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60
```

Try it:

```bash
curl -H "X-Driver-Id: 0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60" http://localhost:3000/drivers/me/grab-info
```

EV charging costs per km are in `src/modules/drivers/charging-costs.ts`.

# Partner companies (admin portal)

For signed-in Grab staff, both `ADMIN` and `SUPER_ADMIN`. Send the token from `POST /auth/login` as `Authorization: Bearer <token>`.

| Method | Path | Does |
| --- | --- | --- |
| GET | `/partner-companies` | Lists all companies with their vehicles, by name |
| POST | `/partner-companies` | Adds a company: `{ "name": "BYD" }` |
| PATCH | `/partner-companies/:id` | Renames a company |
| POST | `/partner-companies/:id/vehicles` | Adds a vehicle. `name`, `type`, `priceUsd` and `rangeKm` are required |
| PATCH | `/vehicles/:id` | Changes only the fields sent. Null clears an optional field |

- `code` is the ID the driver app uses. It is made from the first name and never changes.
- `discountUsd` and `discountEndsOn` (`YYYY-MM-DD`, the last day in Phnom Penh) go together. Send null for both to remove the discount. A discount that has ended stays saved, so check the date before showing it.

Errors: a value that breaks a rule or an ID that isn't a UUID is 400, an unknown ID is 404, a duplicate name is 409. Editing a vehicle at the same moment as someone else is also 409.
