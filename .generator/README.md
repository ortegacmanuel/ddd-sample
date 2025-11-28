# DDD Slice Generator for Laravel/PHP

This Yeoman generator creates complete skeletons for both **STATE_CHANGE** and **STATE_VIEW** slices following DDD (Domain-Driven Design) and Hexagonal Architecture patterns.

## Features

✅ **Generates STATE_CHANGE slices** (Commands/Entities)
- Domain Layer: Entities, Value Objects, Events, Repository Interfaces
- Application Layer: Commands, Command Handlers
- Infrastructure Layer: Repositories, Mappers, Models, Migrations
- HTTP Layer: Actions, Requests, **DTOs**, Controller, **Routes** (auto-registered)
- Tests: Action Tests + Handler Tests

✅ **Generates STATE_VIEW slices** (Queries/ReadModels)
- Domain Layer: ReadModels
- Application Layer: Queries, Query Handlers, Projections
- HTTP Layer: Query Actions, Query Requests, **DTOs**, Controller, **Routes** (auto-registered)
- Tests: Action Tests + Handler Tests

✅ **Follows project patterns**
- DDD + Hexagonal Architecture
- CQRS (Command Query Responsibility Segregation)
- Action-Request-Dto-Res HTTP pattern
- Event-driven architecture
- Complete test coverage

## Installation

### Prerequisites

- Node.js 18+ installed
- Yeoman installed globally

```bash
npm install -g yo
```

### Setup

```bash
cd .generator
npm install
```

## Usage

### Running the Generator

From the project root:

```bash
cd /workspace
yo ./.generator/app
```

Or using the `gen` command (in Docker):

```bash
gen ./.generator/app
```

### Interactive Prompts

The generator will ask you:

1. **Which type of slice?**
   - STATE_CHANGE (Commands/Entities)
   - STATE_VIEW (Queries/ReadModels)

2. **Which slice from config.json?**
   - Shows all slices filtered by the selected type

3. **Which commands/readmodels to generate?**
   - For STATE_CHANGE: Select commands to generate
   - For STATE_VIEW: Select read models to generate

### Example Session

```bash
$ gen ./.generator/app

? Which type of slice do you want to generate? STATE_CHANGE (Commands/Entities)
? Which slice should be generated? Archive Restaurant (Restaurant Management )
? Which commands should be generated? Archive Restaurant

   create src/Core/Restaurant/Domain/Entities/Restaurant.php
   create src/Core/Restaurant/Domain/ValueObjects/RestaurantId.php
   create src/Core/Restaurant/Domain/Events/RestaurantArchivedEvent.php
   create src/Core/Restaurant/Domain/Repositories/RestaurantRepositoryInterface.php
   create src/Core/Restaurant/Application/Commands/ArchiveRestaurant/ArchiveRestaurantCommand.php
   create src/Core/Restaurant/Application/Commands/ArchiveRestaurant/ArchiveRestaurantCommandHandler.php
   create src/Core/Restaurant/Infrastructure/Persistence/RestaurantRepository.php
   create src/Core/Restaurant/Infrastructure/Persistence/RestaurantMapper.php
   create src/Core/Restaurant/Infrastructure/Persistence/RestaurantModel.php
   create database/migrations/2025_11_24_123456_create_restaurants_table.php
   create app/Http/Actions/Core/Restaurant/ArchiveRestaurant/ArchiveRestaurantAction.php
   create app/Http/Actions/Core/Restaurant/ArchiveRestaurant/ArchiveRestaurantRequest.php
   create app/Http/Actions/Core/Restaurant/ArchiveRestaurant/ArchiveRestaurantDto.php
   create tests/Feature/Src/Core/Restaurant/RestaurantMother.php
   create tests/Feature/Apps/Api/Restaurant/ArchiveRestaurantActionTest.php
```

## Generated File Structure

### STATE_CHANGE Slice

```
src/{BoundedContext}/{Aggregate}/
├── Domain/
│   ├── Entities/
│   │   └── {Entity}.php
│   ├── ValueObjects/
│   │   ├── {Entity}Id.php
│   │   └── {CustomVO}.php
│   ├── Events/
│   │   └── {Event}Event.php
│   └── Repositories/
│       └── {Entity}RepositoryInterface.php
├── Application/
│   └── Commands/
│       └── {CommandName}/
│           ├── {Command}Command.php
│           └── {Command}CommandHandler.php
└── Infrastructure/
    └── Persistence/
        ├── {Entity}Repository.php
        ├── {Entity}Mapper.php
        └── {Entity}Model.php

app/Http/Actions/{BoundedContext}/{Aggregate}/{CommandName}/
├── {Command}Action.php
├── {Command}Request.php
└── {Command}Dto.php

database/migrations/
└── {timestamp}_create_{table}_table.php

tests/Feature/
├── Apps/Api/{BoundedContext}/
│   └── {Action}Test.php           # HTTP endpoint feature test
└── Src/{ContextPackage}/{BoundedContext}/
    └── {Entity}Mother.php         # Test data factory
```

### STATE_VIEW Slice

```
src/{BoundedContext}/{Aggregate}/
├── Domain/
│   └── ReadModels/
│       └── {ReadModel}.php
└── Application/
    ├── Queries/
    │   └── {Query}/
    │       ├── {Query}Query.php
    │       └── {Query}QueryHandler.php
    └── Projections/
        └── {Entity}Projection.php

app/Http/Actions/{BoundedContext}/{Aggregate}/{QueryName}/
├── {Query}Action.php
└── {Query}Request.php

tests/Feature/
├── Apps/Api/{BoundedContext}/
│   └── {Action}Test.php           # Action feature test
└── Src/{ContextPackage}/{BoundedContext}/Application/Queries/{Verb}/
    └── {Handler}Test.php          # Handler feature test
```

## What Gets Generated

### Domain Layer
- **Entities**: Business entities with `create()`, `update()`, and transition methods
- **Value Objects**: Immutable value objects (IDs, custom VOs)
- **Events**: Domain events that record state changes
- **Repository Interfaces**: Ports for data access
- **ReadModels**: DTOs for query results

### Application Layer
- **Commands**: Write operation requests
- **Command Handlers**: Execute commands, update entities, publish events
- **Queries**: Read operation requests
- **Query Handlers**: Fetch read models
- **Projections**: Event handlers that update read models

### Infrastructure Layer
- **Repositories**: Eloquent-based implementations
- **Mappers**: Hydrate entities from models, extract data for storage
- **Models**: Eloquent models for database tables
- **Migrations**: Database table definitions

### HTTP Layer
- **Actions**: HTTP endpoint handlers (framework-agnostic)
- **Requests**: Parse HTTP input to DTOs
- **DTOs**: Transfer objects for HTTP layer
- **Routes**: Auto-registered in `routes/api.php` (POST for commands, GET for queries)

### Tests
- **Action Tests**: Feature tests for HTTP Actions (similar to `RestaurantClientCreatedActionTest`)
  - Located: `tests/Feature/Apps/Api/{BoundedContext}/{ActionName}Test.php`
  - Test the action directly with DTOs
  - Verify database state with `assertDatabaseHas`
  - Extends `CoverTestCase`
  
- **Handler Tests**: Feature tests for Command/Query Handlers (similar to `UpdateRestaurantClientHandlerTest`)
  - Located: `tests/Feature/Src/{ContextPackage}/{BoundedContext}/Application/Commands/{Verb}/{HandlerName}Test.php`
  - Test handlers by dispatching commands via `CommandBusInterface`
  - Use repository to verify results
  - Test business logic and exceptions
  - Extends `TestCase`

## Patterns Used

### DDD Patterns
- **Entities**: Business objects with identity
- **Value Objects**: Immutable descriptive objects
- **Repositories**: Abstraction for persistence
- **Domain Events**: Record state changes
- **Aggregates**: Entity + related value objects

### Hexagonal Architecture
- **Ports**: Interfaces in Domain layer
- **Adapters**: Implementations in Infrastructure layer
- **Framework-agnostic**: Domain logic independent of Laravel

### CQRS
- **Commands**: Write operations (void return)
- **Queries**: Read operations (return DTOs)
- **Separate models**: Write entities vs Read models

### Event Sourcing (Partial)
- Events recorded on state changes
- Published after persistence
- Used for audit and integration

## Configuration

The generator reads from `config.json` in the project root. This file is synced from your Event Modeling platform and contains:

- Slices (STATE_CHANGE, STATE_VIEW)
- Commands with fields and dependencies
- Events with fields
- Read models with fields and dependencies
- Bounded contexts
- **codeGen** configuration (optional, will prompt if missing)

### codeGen Configuration

The `codeGen` section in `config.json` configures path and namespace generation:

```json
{
  "codeGen": {
    "application": "Apps/Api",
    "rootPackage": "CoverManager",
    "contextPackage": "Core"
  }
}
```

**Configuration values:**

- **application**: Base path for HTTP layer (Actions, Requests, DTOs)
  - Example: `Apps/Api` → generates files in `Apps/Api/{BoundedContext}/{Aggregate}/...`
  - Default if missing: `app/Http/Actions`

- **rootPackage**: Root namespace for your application
  - Example: `CoverManager` → generates `CoverManager\Core\{BoundedContext}\...`
  - Default if missing: `App`

- **contextPackage**: Package name for bounded contexts (between root and context)
  - Example: `Core` → generates `CoverManager\Core\{BoundedContext}\...`
  - Default if missing: `Core`

**Note**: If any values are missing, the generator will prompt you interactively.

## After Generation

1. **Review generated code** - The generator creates skeleton code with TODOs
2. **Implement business logic** - Fill in entity validation, transitions
3. **Implement query logic** - Connect read models to projections or database
4. **Run tests** - `php artisan test`
5. **Add routes** - Register controller methods in `routes/api.php`
6. **Run migrations** - `php artisan migrate`

### Controller Generation

The generator automatically creates or updates a `{BoundedContext}Controller.php` file:

- **First generation**: Creates the controller with the first action method
- **Subsequent generations**: Adds new methods to the existing controller
- **Smart updates**: Only adds methods that don't already exist

**Example Controller Structure:**

```php
// Apps/Api/RestaurantClient/RestaurantClientController.php
final readonly class RestaurantClientController
{
    public function create(CreateClientRequest $request, CreateClientAction $action): JsonResponse
    {
        $result = $action($request->getDto());
        return response()->json($result, 201);
    }
    
    public function update(UpdateClientRequest $request, UpdateClientAction $action): JsonResponse
    {
        $result = $action($request->getDto());
        return response()->json($result, 200);
    }
}
```

## Smart Updates

The generator intelligently updates existing files instead of overwriting them in key scenarios.

### Smart Updated Files

These files are intelligently updated when they exist:

- ✅ **Entity** - Adds new transition methods
- ✅ **Controller** - Adds new action methods  
- ✅ **Model** - Adds new fields to `$fillable`
- ✅ **Routes** - Adds new routes to `routes/api.php`

### 1. Entity (Domain Layer) ✅

**When**: Generating any command

**Logic**:
- Checks if entity file exists
- If exists:
  - Adds new transition method with verb from command title
  - Automatically adds `use` statement for event if needed
  - Skips if method already exists
- If doesn't exist:
  - Generates full entity file with the method

**Example**:
```bash
# First time - entity doesn't exist
gen ./.generator/app
? Command: Create Restaurant
✓ Created Restaurant

# Later - entity exists, adds archive() method
gen ./.generator/app  
? Command: Archive Restaurant
✓ Added method archive() to Restaurant

# Even later - entity exists, adds activate() method
gen ./.generator/app  
? Command: Activate Restaurant
✓ Added method activate() to Restaurant
```

### 2. Controller (HTTP Layer) ✅

**When**: Generating any command or query

**Logic**:
- Checks if controller file exists
- If exists:
  - Adds new action method if it doesn't exist
  - Adds `use` statements for Action and Request classes
  - Skips if method already exists
- If doesn't exist:
  - Generates full controller file

**Example**:
```bash
# First time
gen ./.generator/app
? Command: Create Restaurant
✓ Created RestaurantController

# Later - adds update() method
gen ./.generator/app
? Command: Update Restaurant
✓ Added method update() to RestaurantController
```

### 3. Routes (HTTP Layer) ✅

**When**: Generating any command or query

**Logic**:
- Checks if `routes/api.php` exists
- If controller use statement doesn't exist, adds it
- Adds route with appropriate HTTP method:
  - **POST** for commands (STATE_CHANGE)
  - **GET** for queries (STATE_VIEW)
- Organizes routes by bounded context with comment headers
- Skips if route already exists

**Example**:
```bash
# First time
gen ./.generator/app
? Command: Create Restaurant
✓ Added use statement for RestaurantController
✓ Added route /restaurant/create to RestaurantController::create

# Later - adds another route
gen ./.generator/app
? Command: Archive Restaurant
✓ Added route /restaurant/archive to RestaurantController::archive
```

### 4. Model (Infrastructure Layer) ✅

**When**: Generating with fields

**Logic**:
- Checks if model file exists
- If exists:
  - Adds new fields to `$fillable` array if missing
  - Adds new `@property` annotations to PHPDoc if missing
  - Reports if already up to date
- If doesn't exist:
  - Generates full model file

**Example**:
```bash
# First time
gen ./.generator/app
? Command: Create Restaurant (with fields: id, name)
✓ Created RestaurantModel

# Later - adds status field
gen ./.generator/app
? Command: Update Restaurant (with fields: id, name, status)
✓ Updated RestaurantModel with new fields
```

### 5. Infrastructure Files (Auto-Skip) ✅

**When**: Generating any command when infrastructure already exists

**Files affected**:
- Repository Interface
- Repository Implementation
- Mapper

**Logic**:
- Checks if file exists
- If exists: Skips generation entirely (no prompt!)
- If doesn't exist: Generates the file

**Example**:
```bash
# First time - creates all infrastructure
gen ./.generator/app
? Command: Create Restaurant
✓ Created RestaurantRepositoryInterface
✓ Created RestaurantRepository
✓ Created RestaurantMapper
✓ Created RestaurantModel

# Later - skips all infrastructure
gen ./.generator/app
? Command: Archive Restaurant
⚠ RestaurantRepositoryInterface already exists, skipping
⚠ RestaurantRepository already exists, skipping
⚠ RestaurantMapper already exists, skipping
✓ Added method archive() to Restaurant
✓ Created ArchiveRestaurantCommand
✓ Created ArchiveRestaurantHandler
```

**Why**: Infrastructure files contain the basic CRUD operations needed for all commands. They don't need to be regenerated for each new command.

### Files That Always Generate New

These files are unique per command/query and always create new files:

- ❌ **Commands/Queries** - Each is unique
- ❌ **Command Handlers/Query Handlers** - Each is unique  
- ❌ **Actions/Requests/DTOs** - Each endpoint is unique
- ❌ **Events** - Immutable snapshots
- ❌ **Value Objects** - Immutable
- ❌ **Tests** - Specific to each endpoint
- ❌ **Migrations** - Immutable history

### Files That Regenerate Completely

These files are safe to regenerate (simple logic):

- 🔄 **Mapper** - Simple field mapping
- 🔄 **Repository** - Basic CRUD operations
- 🔄 **RepositoryInterface** - Basic method signatures

**⚠️ Warning**: If you've customized these, back them up before regenerating.

## Tips

- **Start with STATE_CHANGE slices** to define your write model
- **Then generate STATE_VIEW slices** for read models
- **Use AI to fill in TODOs** - The skeleton provides structure, AI fills logic
- **Run tests frequently** - Generated tests provide a starting point
- **Follow the patterns** - The generated code follows project conventions

## Troubleshooting

### Generator not found
```bash
npm install -g yo
cd .generator && npm install
```

### Config.json not found
Make sure you're running from the project root (`/workspace`)

### Template errors
Check that all fields in `config.json` have required properties (name, type, etc.)

## Development

### Generator Structure
```
.generator/
├── app/
│   ├── index.js           # Main generator logic
│   └── templates/
│       ├── domain/        # Domain layer templates
│       ├── application/   # Application layer templates
│       ├── infrastructure/# Infrastructure layer templates
│       ├── http/          # HTTP layer templates
│       └── tests/         # Test templates
├── package.json
└── README.md
```

### Template Syntax

Templates use EJS (Embedded JavaScript):

```ejs
<?php

namespace CoverManager\<%= boundedContext %>\<%= aggregate %>\Domain\Entities;

final class <%= entityName %> extends BaseEntity
{
<% fields.forEach(function(field, index) { -%>
    public <%= phpType(field.type) %> $<%= field.name %>;
<% }); -%>
}
```

### Adding New Templates

1. Create `.tpl` file in appropriate `templates/` subdirectory
2. Add write method in `index.js` (e.g., `writeEntity()`)
3. Call method from `writeStateChangeSlice()` or `writeStateViewSlice()`

## Related Documentation

- [Architecture](../ai_docs/architecture.md) - DDD & Hexagonal Architecture
- [Development Workflow](../ai_docs/development-workflow.md) - Implementation phases
- [HTTP Layer Patterns](../ai_docs/http-layer-patterns.md) - Action-Request-Dto-Res
- [Critical Rules](../ai_docs/critical-rules.md) - Must-follow rules

## Support

For issues or questions:
1. Check existing code patterns in `src/`
2. Review `ai_docs/` documentation
3. Ask the team

---

**Happy Generating! 🚀**

