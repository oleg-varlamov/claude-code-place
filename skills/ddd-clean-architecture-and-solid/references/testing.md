# Testing Strategy

## The Testing Pyramid

```
       /\
      /  \        E2E Tests (Few)
     /----\       - Full system
    /      \      - Slow, brittle
   /--------\
  /          \    Integration Tests (Some)
 /------------\   - Multiple components
/              \  - Medium speed
----------------
      Unit Tests (Many)
      - Single unit
      - Fast, isolated
```

## Test Types

### Unit Tests

Test ONE class or function in isolation.

**Characteristics:**
- Fast (milliseconds)
- No external dependencies (mocked)
- Most of your tests should be unit tests

```csharp
public class OrderTests {
    [Fact]
    public void CalculatesTotalCorrectly() {
        var order = new Order();
        order.AddItem(new Item { Price = 100 });
        order.AddItem(new Item { Price = 50 });

        Assert.Equal(150, order.CalculateTotal());
    }
}
```

### Integration Tests

Test multiple components together.

**Characteristics:**
- Slower (may use real DB)
- Test boundaries between components
- Fewer than unit tests

```csharp
public class OrderServiceIntegrationTests : IAsyncLifetime {
    private Database _db;
    private OrderService _service;

    public async Task InitializeAsync() {
        _db = await Database.ConnectAsync();
        _service = new OrderService(new PostgresOrderRepo(_db));
    }

    public Task DisposeAsync() => Task.CompletedTask;

    [Fact]
    public async Task SavesAndRetrievesAnOrder() {
        var order = Order.Create(new { CustomerId = "123" });
        await _service.SaveAsync(order);

        var retrieved = await _service.FindByIdAsync(order.Id);
        Assert.Equal(order, retrieved);
    }
}
```

### E2E / Acceptance Tests

Test the entire system from user perspective.

**Characteristics:**
- Slowest
- Most brittle (many moving parts)
- Test critical paths only

```csharp
public class CheckoutFlowTests {
    [Fact]
    public async Task UserCanCompletePurchase() {
        await Page.GotoAsync("/products");
        await Page.ClickAsync("[data-testid=\"add-to-cart\"]");
        await Page.ClickAsync("[data-testid=\"checkout\"]");
        await Page.FillAsync("[name=\"card\"]", "4242424242424242");
        await Page.ClickAsync("[data-testid=\"pay\"]");

        var header = await Page.TextContentAsync("h1");
        Assert.Equal("Order Confirmed", header);
    }
}
```

---

## Arrange-Act-Assert (AAA)

Structure EVERY test this way:

```csharp
[Fact]
public void AppliesDiscountToPremiumUsers() {
    // ARRANGE - Set up the test world
    var user = new User { IsPremium = true };
    var cart = new Cart(user);
    cart.AddItem(new Item { Price = 100 });

    // ACT - Execute the behavior under test
    var total = cart.CalculateTotal();

    // ASSERT - Verify the expected outcome
    Assert.Equal(80, total); // 20% discount
}
```

### Writing AAA Backwards

Sometimes easier to write in reverse:

1. **Assert first** - What do you want to verify?
2. **Act** - What action produces that result?
3. **Arrange** - What setup is needed?

---

## Test Naming

### Bad: Abstract, Technical

```csharp
// BAD: Abstract, Technical
[Fact] public void ShouldWorkCorrectly() { }
[Fact] public void HandlesTheEdgeCase() { }
[Fact] public void SetsTheDataProperty() { }

// GOOD: Concrete Examples, Domain Language
[Fact] public void Calculates20PercentDiscountForPremiumUsers() { }
[Fact] public void ReturnsErrorWhenCartIsEmpty() { }
[Fact] public void RecognizesRacecarAsAPalindrome() { }

// Format options
// Option 1: Should + Behavior
[Fact] public void ShouldApplyTaxBasedOnShippingState() { }

// Option 2: When + Then (Behavior Driven)
[Fact] public void WhenAdding2Plus3_ThenReturns5() { }

// Option 3: Nested/Context (using nested classes in xUnit or similar)
public class GivenAPremiumUser {
    public class WhenTheyCheckout {
        [Fact] public void ThenTheyReceive20PercentDiscount() { /*...*/ }
    }
}
```

### Good: Concrete Examples, Domain Language

```typescript
it('calculates 20% discount for premium users')
it('returns error when cart is empty')
it('recognizes "racecar" as a palindrome')
```

### Format

```typescript
// Option 1: should + behavior
it('should apply tax based on shipping state')

// Option 2: when + then
it('when adding 2 + 3, then returns 5')

// Option 3: Given-When-Then (for complex scenarios)
describe('given a premium user', () => {
  describe('when they checkout', () => {
    it('then they receive 20% discount', () => { ... });
  });
});
```

---

## Test Doubles

### Dummy

Object passed but never used.

```csharp
// Dummy
var dummyLogger = Mock.Of<ILogger>();
new UserService(realRepo, dummyLogger);

// Stub
var stubRepo = new Mock<IUserRepo>();
stubRepo.Setup(r => r.FindById(It.IsAny<string>())).ReturnsAsync(new User { Name = "Test" });
stubRepo.Setup(r => r.Save(It.IsAny<User>())).Returns(Task.CompletedTask);

// Spy (Manual)
public class EmailSpy {
    public List<string> SentEmails { get; } = new List<string>();
    public void Send(string to, string message) {
        SentEmails.Add(to);
    }
}
// Later
Assert.Contains("user@example.com", emailSpy.SentEmails);

// Mock (Verification)
var mockRepo = new Mock<IUserRepo>();
mockRepo.Setup(r => r.Save(It.IsAny<User>())).Returns(Task.CompletedTask);

// After test
mockRepo.Verify(r => r.Save(expectedUser), Times.Once);

// Fake
public class InMemoryUserRepo : IUserRepo {
    private readonly Dictionary<string, User> _users = new Dictionary<string, User>();

    public Task SaveAsync(User user) {
        _users[user.Id] = user;
        return Task.CompletedTask;
    }

    public Task<User?> FindByIdAsync(string id) {
        return Task.FromResult(_users.ContainsKey(id) ? _users[id] : null);
    }
}
```

### Stub

Returns predefined values.

```typescript
const stubRepo: UserRepo = {
  findById: () => Promise.resolve(new User({ name: 'Test' })),
  save: () => Promise.resolve(),
};
```

### Spy

Records how it was called.

```typescript
const emailSpy = {
  sentEmails: [] as string[],
  send(to: string, message: string) {
    this.sentEmails.push(to);
  }
};

// Later
expect(emailSpy.sentEmails).toContain('user@example.com');
```

### Mock

Verifies expected interactions.

```typescript
const mockRepo = jest.fn<UserRepo>();
mockRepo.save.mockResolvedValue(undefined);

// After test
expect(mockRepo.save).toHaveBeenCalledWith(expectedUser);
```

### Fake

Working implementation (simplified).

```typescript
class InMemoryUserRepo implements UserRepo {
  private users: Map<string, User> = new Map();

  async save(user: User): Promise<void> {
    this.users.set(user.id, user);
  }

  async findById(id: string): Promise<User | null> {
    return this.users.get(id) || null;
  }
}
```

---

## Testing Strategies by Layer

### Domain Layer (Most Tests)

- Unit tests with no mocks
- Test business rules, value objects, entities
- Fast, comprehensive

```csharp
// Domain Layer
public class MoneyTests {
    [Fact]
    public void AddsAmountsWithSameCurrency() {
        var a = Money.Dollars(10);
        var b = Money.Dollars(20);
        Assert.Equal(Money.Dollars(30), a.Add(b));
    }

    [Fact]
    public void ThrowsWhenAddingDifferentCurrencies() {
        var usd = Money.Dollars(10);
        var eur = Money.Euros(10);
        Assert.Throws<CurrencyMismatchException>(() => usd.Add(eur));
    }
}

// Application Layer
public class CreateOrderUseCaseTests {
    [Fact]
    public async Task CreatesOrderAndSendsConfirmation() {
        var orderRepo = new InMemoryOrderRepo();
        var emailService = new Mock<IEmailService>();
        var useCase = new CreateOrderUseCase(orderRepo, emailService.Object);

        await useCase.ExecuteAsync(new CreateOrderRequest { CustomerId = "123", Items = /*...*/ });

        Assert.Equal(1, orderRepo.Count());
        emailService.Verify(x => x.Send(It.IsAny<string>(), It.IsAny<string>()), Times.Once);
    }
}

// Infrastructure Layer
public class PostgresOrderRepoTests : IAsyncLifetime {
    private PostgresOrderRepo _repo;

    public async Task InitializeAsync() {
        _repo = new PostgresOrderRepo(TestDb);
    }

    public Task DisposeAsync() => Task.CompletedTask;

    [Fact]
    public async Task PersistsAndRetrievesOrder() {
        var order = Order.Create(/*...*/);
        await _repo.SaveAsync(order);

        var found = await _repo.FindByIdAsync(order.Id);
        Assert.Equal(order, found);
    }
}
```

### Application Layer

- Integration tests with mocked infrastructure
- Test use case orchestration

```typescript
describe('CreateOrderUseCase', () => {
  it('creates order and sends confirmation', async () => {
    const orderRepo = new InMemoryOrderRepo();
    const emailService = { send: jest.fn() };
    const useCase = new CreateOrderUseCase(orderRepo, emailService);

    await useCase.execute({ customerId: '123', items: [...] });

    expect(orderRepo.count()).toBe(1);
    expect(emailService.send).toHaveBeenCalled();
  });
});
```

### Infrastructure Layer

- Integration tests with real dependencies
- Test database, API integrations

```typescript
describe('PostgresOrderRepo', () => {
  let repo: PostgresOrderRepo;

  beforeAll(async () => {
    repo = new PostgresOrderRepo(testDb);
  });

  it('persists and retrieves order', async () => {
    const order = Order.create({ ... });
    await repo.save(order);

    const found = await repo.findById(order.id);
    expect(found).toEqual(order);
  });
});
```

---

## High-Value Integration Tests

Focus integration tests on:

1. **Boundaries** - Where systems meet
2. **Critical paths** - Money, security, core features
3. **Complex queries** - Database operations

### Contract Tests

Verify implementations match interfaces.

```csharp
// Shared contract test (Abstract Validation Class)
public abstract class UserRepoContractTests {
    protected abstract IUserRepo CreateRepo();

    [Fact]
    public async Task SavesAndRetrievesUser() {
        var repo = CreateRepo();
        var user = User.Create(new { Name = "Test" });
        await repo.SaveAsync(user);
        var found = await repo.FindByIdAsync(user.Id);
        Assert.Equal(user, found);
    }

    [Fact]
    public async Task ReturnsNullForMissingUser() {
        var repo = CreateRepo();
        var found = await repo.FindByIdAsync("nonexistent");
        Assert.Null(found);
    }
}

// Apply to all implementations
public class InMemoryUserRepoTests : UserRepoContractTests {
    protected override IUserRepo CreateRepo() => new InMemoryUserRepo();
}

public class PostgresUserRepoTests : UserRepoContractTests {
    protected override IUserRepo CreateRepo() => new PostgresUserRepo(TestDb);
}
```

---

## Test Builders

Create test objects easily.

```csharp
public class OrderBuilder {
    private OrderProps _props = new OrderProps {
        Id = "order-1",
        CustomerId = "cust-1",
        Items = new List<Item>(),
        Status = "pending"
    };

    public OrderBuilder WithId(string id) {
        _props.Id = id;
        return this;
    }

    public OrderBuilder WithItems(List<Item> items) {
        _props.Items = items;
        return this;
    }

    public OrderBuilder Paid() {
        _props.Status = "paid";
        return this;
    }

    public Order Build() {
        return Order.Create(_props);
    }
}

// Usage
var order = new OrderBuilder()
    .WithItems(new List<Item> { new Item { Sku = "ABC", Price = 100 } })
    .Paid()
    .Build();
```

---

## Common Testing Mistakes

| Mistake | Problem | Solution |
|---------|---------|----------|
| Testing implementation | Brittle tests | Test behavior only |
| Too many mocks | Tests prove nothing | Use real objects when possible |
| Shared state | Flaky tests | Isolate each test |
| No assertions | False confidence | Always assert something meaningful |
| Testing trivial code | Wasted effort | Focus on logic and edge cases |
| Slow tests | Reduced feedback | Optimize, use unit tests |
