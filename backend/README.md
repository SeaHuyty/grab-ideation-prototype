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
| GET | `/drivers/me/home` | `rating`, `isOnline`, `vehicleType`, `fuelType` |
| GET | `/drivers/me/grab-info` | `name`, `khmerName`, `vehicleModel`, `vehicleType`, `fuelType`, `kmPerDay`, `fuelSpendPerDay`, `earningsPerDay` |
| GET | `/drivers/me/savings-estimate` | `vehicleType`, `fuelType`, `kmPerDay`, `earnedPerDay`, `fuelPerDay`, `chargingPerDay`. 409 for a driver who already has an EV |
| PATCH | `/drivers/me/status` | Body `{ "isOnline": true }` |
| PATCH | `/drivers/me/fuel-spend` | Body `{ "fuelSpendPerDay": 7.5 }`. Returns the new savings estimate. 409 for an EV driver |
| GET | `/drivers/me/vehicles/:vehicleId/payment-options` | `earningsPerDay`, `affordableSharePercent`, `suggested` (or null) and `options`, each with `type`, `lender`, `deposit` (null if unknown), `dailyCost`, `sharePercent`, `keepPerDay`, `affordable`. 404 for an unknown vehicle |

**Suggested way to pay.** Daily auto-loans, auto-loans and rent are compared by cost a day (monthly ÷ 30). One fits when it costs at most `AFFORDABLE_SHARE_PERCENT` (default 25) of the driver's earnings a day. The suggestion is the cheapest loan that fits; if none fits, the cheapest rent that does; otherwise none. Buying is never suggested. The rules are in `src/modules/drivers/payment-options.ts`.

### Test each suggestion

`npm run db:deploy && npm run db:seed` adds these demo drivers and offers. Each row shows one case:

| Case | Driver (earnings a day) | `DRIVER_ID` | Vehicle | You should see |
| --- | --- | --- | --- | --- |
| Daily auto-loan | Sok Dara ($22) | `0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60` | WEGO | **Daily auto-loan · $3 / day**, 14% of $22 |
| Auto-loan | Sok Dara ($22) | `0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60` | VinFast Evo | **Auto-loan · $25 / month**, about $0.83 a day |
| Start by renting | Keo Sophea ($11) | `5e1a9c42-7b3d-4f6e-9a8c-2d4f6b8a0c13` | WEGO | **Rent · $70 / month**, about $2.33 a day |
| Nothing fits | Mao Rithy ($8) | `8d2b4f61-3a5c-4e7d-8b9f-6c1e3a5d7f24` | WEGO | No suggestion; every way is listed |
| Car driver | Chan Vanna ($45) | `3c8d2a71-5e4f-4b9a-8c6d-1f2e3a4b5c62` | Changan EADO EV | **Daily auto-loan · $8 / day**, 18% of $45 (BYD M6 and GAC Aion: no suggestion) |

VinFast Evo's $25-a-month auto-loan is demo data (see the end of `prisma/seed.sql`), so the auto-loan case can be shown.

**In the app:** run it as the driver, then open Get started → the vehicle:

```bash
flutter run -d chrome --web-port 8080 --dart-define=DRIVER_ID=<DRIVER_ID>
```

Without `--dart-define=DRIVER_ID`, the app runs as Sok Dara. After changing the driver, restart the app (not hot reload).

**With the API:**

```bash
curl -H "X-Driver-Id: <DRIVER_ID>" http://localhost:3000/drivers/me/vehicles/<vehicle>/payment-options
```

Vehicles are `wego`, `vinfast_evo`, `changan_eado`, `byd_m6`, … `suggested` is the chosen way (or `null`), and each entry in `options` has `dailyCost`, `sharePercent` and `affordable`, to see why. The same call works in Swagger at `/api/docs` → Drivers.

**To try other earnings**, change a driver's `earnings_per_day` in the database (Prisma Studio: `npx prisma studio`) and call the API again. For WEGO: $12 or more → daily auto-loan; $9.33–$11.99 → rent; under $9.33 → nothing. `npm run db:seed` puts the demo drivers back.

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
| GET | `/partner-companies` | Lists all companies with their vehicles and showrooms, by name |
| POST | `/partner-companies` | Adds a company: `{ "name": "BYD" }` |
| PATCH | `/partner-companies/:id` | Renames a company |
| POST | `/partner-companies/:id/vehicles` | Adds a vehicle. `name`, `type`, `priceUsd` and `rangeKm` are required |
| PATCH | `/vehicles/:id` | Changes only the fields sent. Null clears an optional field |
| POST | `/partner-companies/:id/showrooms` | Adds a showroom where drivers collect vehicles: `{ "name": "WEGO shop, Toul Kork", "address": "…" }` |
| PATCH | `/showrooms/:id` | Changes a showroom's name and address |
| DELETE | `/showrooms/:id` | Removes a showroom. 409 while an application collects from it |

- `code` is the ID the driver app uses. It is made from the first name and never changes.
- `discountUsd` and `discountEndsOn` (`YYYY-MM-DD`, the last day in Phnom Penh) go together. Send null for both to remove the discount. A discount that has ended stays saved, so check the date before showing it.

Errors: a value that breaks a rule or an ID that isn't a UUID is 400, an unknown ID is 404, a duplicate name is 409. Editing a vehicle at the same moment as someone else is also 409.

# Loan applications (daily auto-loan)

A driver applies for a vehicle's daily auto-loan from the app. Grab staff review it in the admin portal (**Loan applications**), with the driver's documents from Grab, then approve or reject it with a reason the driver sees. Approving arranges where and when the driver collects the vehicle, at one of the partner's showrooms; staff mark the day it's picked up, and the loan starts the next day.

| Who | Method | Path | What |
| --- | --- | --- | --- |
| Driver (`X-Driver-Id`) | POST | `/drivers/me/loan-applications` | Body `{ "vehicleId": "wego" }`. Applies with today's terms. 404 if the vehicle has no daily auto-loan, 409 if an application is waiting or one was approved (one daily auto-loan per driver; after a rejection they can apply again) |
| Driver (`X-Driver-Id`) | GET | `/drivers/me/loan-applications/latest` | The newest application: `status` (`pending`, `approved`, `rejected`), `rejection` (`reason`, `document`, `note`), `pickup` (`on`, `showroom`), `pickedUpOn`, vehicle and terms. 404 before applying |
| Staff (signed in) | GET | `/loan-applications?status=PENDING` | Applications, newest first. `status` is optional |
| Staff (signed in) | GET | `/loan-applications/:id` | One application, with the driver's earnings, the share of them the loan takes, and their Grab documents (expired or unchecked ones are flagged) |
| Staff (signed in) | POST | `/loan-applications/:id/approve` | Body `{ "pickupOn": "2027-01-04", "showroomId": "…" }`. Approves a waiting application and arranges the pickup: today or later, at one of the vehicle's partner showrooms (400 otherwise). 409 if already decided |
| Staff (signed in) | PATCH | `/loan-applications/:id/pickup` | Same body. Changes the pickup. 409 once picked up |
| Staff (signed in) | POST | `/loan-applications/:id/picked-up` | Body `{ "pickedUpOn": "2027-01-04" }`, between the approval and today. Starts the loan the next day. 409 if not approved or already picked up |
| Staff (signed in) | POST | `/loan-applications/:id/reject` | Body `{ "code": "DOCUMENT_EXPIRED", "document": "DRIVING_LICENCE", "note": "…" }`. Rejects a waiting application. 409 if already decided |

**Rejection reasons.** Staff pick a reason; the app shows a message for it in the driver's language, then the optional note as written:

| `code` | Needs | The driver is told |
| --- | --- | --- |
| `DOCUMENT_EXPIRED` | `document` | Their document has expired; renew it in the Grab app, then apply again |
| `DOCUMENT_NOT_VERIFIED` | `document` | Grab couldn't check their document; update it, then apply again |
| `PAYMENT_TOO_HIGH` | — | The daily payment is too high for their earnings; try a cheaper vehicle or renting |
| `NOT_ENOUGH_HISTORY` | — | They need more time driving with Grab first |
| `OTHER` | `note` | Only the note |

The terms are copied when the driver applies, so later changes to an offer don't change an application. Driver documents stand in for Grab's records (`driver_documents`, read-only). `npm run db:seed` adds documents for the demo drivers (Mao Rithy's licence has expired) and two example applications: Keo Sophea's is waiting, Mao Rithy's was rejected.

# Loan repayments (daily auto-loan)

A loan starts the day after the driver picks up the vehicle. The total is the daily payment for every day of the term (30 days a month). The driver taps **Pay** in the app; it's taken from their Grab earnings in the prototype, so no real money moves.

| Who | Method | Path | What |
| --- | --- | --- | --- |
| Driver (`X-Driver-Id`) | GET | `/drivers/me/loan` | The loan: `paidDays`, `missedDays`, `pausedDays`, `payNowAmount`, `paidOff`. 404 with no loan |
| Driver (`X-Driver-Id`) | POST | `/drivers/me/loan/payments` | Pays today and the oldest missed day. 409 if nothing is due |
| Driver (`X-Driver-Id`) | PATCH | `/drivers/me/loan/auto-pay` | Body `{ "on": true }`. Turns auto-pay on (from today) or off |
| Staff (signed in) | GET | `/loans` | Every loan, with each day `PAID` or `MISSED`, reminders, the agreed plan and the last call |
| Staff (signed in) | POST | `/loans/:id/calls` | Body `{ "result": "REACHED", "note": "…", "plan": { "type": "CATCH_UP" } }` or a `PAUSE` with `days` (1–7) and `reason` (`ILLNESS`, `REPAIR`); `NO_ANSWER` has no plan |
| Staff (signed in) | POST | `/loans/:id/reminders` | Reminds the driver in the app, once a day |

**Rules** (`src/modules/loans/loan-days.ts`, with unit tests):
- A past day without a payment is **missed**; today is missed only once it ends.
- One tap on Pay covers today and the oldest missed day: at most two daily payments a day, so catching up takes one missed day a day.
- A catch-up plan lasts as many days as were missed. A pause starts on the day of the call; its days are never missed.
- Once every day is paid, the loan is paid off.
- **Auto-pay** (on by default) takes each day's payment from the driver's earnings by itself, from the day it was turned on; it always succeeds in the prototype. Days missed before stay missed until the driver pays them. With auto-pay off, the driver taps Pay, and a forgotten day is missed.

`npm run db:seed` adds demo loans for the admin portal (Nhem Sophal, Vann Dina, Pich Sambath with a pause, Mao Sokha, Chhay Bora, Chan Vuthy), who pay by hand, with dates relative to today; running it again brings their paid days up to date.
