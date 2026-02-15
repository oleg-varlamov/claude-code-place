# Software Architecture

## The Goal of Architecture

Enable the development team to:
1. **Add** features with minimal friction
2. **Change** existing features safely
3. **Remove** features cleanly
4. **Test** features in isolation
5. **Deploy** independently when possible

## Architectural Principles

### 1. Vertical Boundaries (Features/Slices)

Organize by **feature**, not by technical layer.

```
BAD: Layer-first
src/
  Controllers/
    UserController.cs
    OrderController.cs
  Services/
    UserService.cs
    OrderService.cs
  Repositories/
    UserRepository.cs
    OrderRepository.cs

GOOD: Feature-first
src/
  Features/
    Users/
      UserController.cs
      UserService.cs
      UserRepository.cs
    Orders/
      OrderController.cs
      OrderService.cs
      OrderRepository.cs
```

**Why:** Changes to "users" feature stay in `users/`. High cohesion within features.

### 2. Horizontal Boundaries (Layers)

Separate concerns into layers with clear dependencies.

```
┌──────────────────────────────────────┐
│           Presentation               │  UI, Controllers, CLI
├──────────────────────────────────────┤
│           Application                │  Use Cases, Orchestration
├──────────────────────────────────────┤
│             Domain                   │  Business Logic, Entities
├──────────────────────────────────────┤
│          Infrastructure              │  Database, APIs, External
└──────────────────────────────────────┘
```

### 3. The Dependency Rule

**Dependencies point INWARD.**

```
Infrastructure → Application → Domain
      ↓               ↓            ↓
   (outer)        (middle)      (inner)
```

- Inner layers know NOTHING about outer layers
- Domain has zero dependencies on infrastructure
- Use interfaces to invert dependencies

```csharp
// Domain defines the interface (inner)
public interface IUserRepository {
    Task SaveAsync(User user);
    Task<User?> FindByIdAsync(UserId id);
}

// Infrastructure implements it (outer)
public class PostgresUserRepository : IUserRepository {
    public async Task SaveAsync(User user) {
        // SQL here
    }
    public async Task<User?> FindByIdAsync(UserId id) {
        // Implementation
        return null;
    }
}

// Domain service uses the interface
public class UserService {
    private readonly IUserRepository _repo;
    public UserService(IUserRepository repo) {
        _repo = repo; // Depends on abstraction
    }
}
```

### 4. Contracts

Interfaces define boundaries between components.

```csharp
// The contract
public interface IPaymentGateway {
    Task<ChargeResult> ChargeAsync(Money amount, CardDetails card);
    Task<RefundResult> RefundAsync(string chargeId);
}

// Multiple implementations possible
public class StripeGateway : IPaymentGateway { /* ... */ }
public class PayPalGateway : IPaymentGateway { /* ... */ }
public class MockGateway : IPaymentGateway { /* ... */ } // For tests
```

### 5. Cross-Cutting Concerns

Concerns that span multiple features: logging, auth, validation, error handling.

**Options:**
- Middleware/interceptors
- Decorators
- Aspect-oriented approaches
- Base classes (use sparingly)

```csharp
// Middleware approach (ASP.NET Core style)
public class LoggingMiddleware {
    private readonly RequestDelegate _next;

    public LoggingMiddleware(RequestDelegate next) {
        _next = next;
    }

    public async Task InvokeAsync(HttpContext context) {
        Console.WriteLine($"Request: {context.Request.Path}");
        await _next(context);
        Console.WriteLine($"Response: {context.Response.StatusCode}");
    }
}
```

### 6. Conway's Law

> "Organizations design systems that mirror their communication structure."

**Implication:** Team structure affects architecture. Align both intentionally.

---

## Common Architectural Styles

### Layered Architecture

Traditional layers: Presentation → Business → Persistence

**Pros:** Simple, well-understood
**Cons:** Can become a "big ball of mud" without discipline

### Hexagonal Architecture (Ports & Adapters)

Domain at center, adapters around the edges.

```
        ┌─────────────────────┐
        │     HTTP Adapter    │
        └─────────┬───────────┘
                  │
┌─────────────────▼─────────────────┐
│              DOMAIN                │
│   ┌─────────────────────────┐     │
│   │      Business Logic      │     │
│   │      Use Cases           │     │
│   └─────────────────────────┘     │
└─────────────────┬─────────────────┘
                  │
        ┌─────────▼───────────┐
        │   Database Adapter   │
        └─────────────────────┘
```

**Ports:** Interfaces defined by the domain
**Adapters:** Implementations that connect to the outside world

### Clean Architecture

Similar to Hexagonal, with explicit layers:

1. **Entities** - Enterprise business rules
2. **Use Cases** - Application business rules
3. **Interface Adapters** - Controllers, Presenters, Gateways
4. **Frameworks & Drivers** - Web, DB, External interfaces

---

## Feature-Driven Structure (Frontend)

```
src/
  Features/
    Auth/
      Components/
        LoginForm.razor
        SignupForm.razor
      Services/
        AuthService.cs
        AuthStateProvider.cs
      Models/
        AuthModels.cs
    Checkout/
      Components/
      Services/
      Models/
  Shared/
    Components/  // Truly shared UI
    Services/    // Truly shared services
    Utils/       // Truly shared utilities
```

---

## Feature-Driven Structure (Backend)

```
src/
  Modules/
    Users/
      Domain/
        User.cs
        IUserRepository.cs  // Interface
      Application/
        CreateUserCommand.cs      // Use case
        GetUserQuery.cs           // Use case
      Infrastructure/
        PostgresUserRepository.cs
      Presentation/
        UserController.cs
        UserDto.cs
    Orders/
      Domain/
      Application/
      Infrastructure/
      Presentation/
  Shared/
    Domain/        // Shared value objects
    Infrastructure/ // Shared infra utilities
```

---

## The Walking Skeleton

Start with a minimal end-to-end slice:

1. **Thinnest possible feature** that touches all layers
2. **Deployable** from day one
3. **Proves the architecture** works

Example walking skeleton for e-commerce:
- User can view ONE product (hardcoded)
- User can add it to cart
- User can "checkout" (just logs)

From there, flesh out each feature fully.

---

## Testing Architecture

```
┌────────────────────────────────────────────┐
│            E2E / Acceptance Tests          │  Few, slow, high confidence
├────────────────────────────────────────────┤
│            Integration Tests               │  Some, medium speed
├────────────────────────────────────────────┤
│              Unit Tests                    │  Many, fast, isolated
└────────────────────────────────────────────┘
```

**Test by layer:**
- **Domain:** Unit tests (most tests here)
- **Application:** Integration tests with mocked infra
- **Infrastructure:** Integration tests with real dependencies
- **E2E:** Critical paths only

---

## Architecture Decision Records (ADRs)

Document significant decisions:

```markdown
# ADR 001: Use PostgreSQL for persistence

## Status
Accepted

## Context
We need a database. Options: PostgreSQL, MongoDB, MySQL

## Decision
PostgreSQL for:
- ACID compliance
- Team familiarity
- JSON support for flexibility

## Consequences
- Need PostgreSQL expertise
- Schema migrations required
- Excellent query capabilities
```

---

## Architectural Anti-Patterns

### 1. Pinball Architecture (The Event Spaghetti)

**Symptom:** A linear business process is implemented purely through events.
- Client -> Service A (Publish `UserCreated`)
- Handler B -> (Publish `EmailPrepared`)
- Handler C -> (Publish `EmailSent`)
- Handler D -> (Publish `LogWritten`)

**Problem:** You cannot see the flow. Debugging "what happened?" requires tracing logs across 4 services. The control flow is implicit and scattered.

**Solution: Orchestration vs. Choreography**

| Criteria | Orchestration (Coordinator) | Choreography (Events) |
|----------|-----------------------------|-----------------------|
| **Control** | Centralized in a Service/Saga | Decentralized |
| **Coupling** | Tighter (Coordinator knows steps) | Looser (Emitters don't know listeners) |
| **Use When** | Steps are dependent, order matters, rollback needed | Steps are independent side-effects |
| **Example** | `OrderProcessor` calls Payment, then Inventory | `OrderPlaced` event triggers Email & Analytics |

**Rule of Thumb:**
- If Step B **MUST** happen after Step A, use **Orchestration** (explicit method calls or a Process Manager).
- If Step B **MIGHT** happen purely as a reaction (side effect), use **Events**.

```csharp
// BAD: Pinball (Control flow via events)
// UserService.cs
public void CreateUser() {
    _bus.Publish(new UserCreatedEvent()); // Hopes someone handles it
}

// EmailService.cs
public void Handle(UserCreatedEvent e) {
    _bus.Publish(new SendWelcomeEmailCommand()); // Chain reaction
}

// GOOD: Orchestration (Explicit flow)
// OnboardingService.cs
public async Task OnboardUserAsync() {
    var user = await _userService.CreateUserAsync();
    await _emailService.SendWelcomeEmailAsync(user.Email);
    await _crmService.AddToLeadsAsync(user.Id);
}
```

### 2. Violation of Aggregate Boundaries

**Symptom:** A single transaction updates multiple Aggregates.

**The Golden Rule:** **"One Transaction = One Aggregate"**

If you find yourself needing to update `Order`, `Customer`, and `Product` in a single ACID transaction, your boundaries are wrong.

**Why?**
- **Locking contention:** Locking 3 disjoint resources kills scalability.
- **Design flaw:** These concepts are likely tightly coupled and should be one Aggregate, OR they are loosely coupled and shouldn't share a transaction.

**Solution:**
1. **Merge Aggregates:** If they *must* change together, they are likely the same Aggregate.
2. **Eventual Consistency:** Update the first Aggregate, publish an Event, and update the others asynchronously.

```csharp
// BAD: Mega-transaction spanning boundaries
using (var scope = new TransactionScope()) {
    _orderRepo.Save(order);
    _customerRepo.Save(customer); // Breaking boundary
    _inventoryRepo.Save(inventory); // Breaking boundary
    scope.Complete();
}

// GOOD: Eventual Consistency
// 1. Save Order (Atomic)
_orderRepo.Save(order);

// 2. Publish Event (Side effects handled separately)
// Handlers will update Customer and Inventory in their own transactions
_domainEvents.Publish(new OrderPlacedEvent(order));
```

### 3. Distributed Monolith

**Symptom:** Microservices that are tightly coupled by synchronous HTTP calls.
- Service A calls Service B, which calls Service C.
- If Service C is down, Service A fails.

**Solution:**
- **Vertical Slicing:** A feature should own its data.
- **Async Communication:** Use queues/outbox for updates.
- **Data Replication:** Cache necessary data from Service C inside Service A's boundary.

---

## Red Flags in Architecture

- **Circular dependencies** between modules
- **Domain depending on infrastructure**
- **Framework code in business logic**
- **No clear boundaries** between features
- **Shared mutable state** across modules
- **"Util" or "Common" packages** that grow forever
- **Database schema driving domain model**
