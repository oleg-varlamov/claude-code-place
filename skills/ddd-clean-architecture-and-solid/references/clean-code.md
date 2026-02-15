# Clean Code Practices

## What is Clean Code?

Code that is:
- **Easy to understand** - reveals intent clearly
- **Easy to change** - modifications are localized
- **Easy to test** - dependencies are injectable
- **Simple** - no unnecessary complexity

## The Human-Centered Approach

Code has THREE consumers:
1. **Users** - get their needs met
2. **Customers** - make or save money
3. **Developers** - must maintain it

Design for all three, but remember: **developers read code 10x more than they write it.**

## Naming Principles

### 1. Consistency & Uniqueness (HIGHEST PRIORITY)
Same concept = same name everywhere. One name per concept.

```csharp
// BAD: Inconsistent names for same concept
GetUserById(id);
FetchCustomerById(id);
RetrieveClientById(id);

// GOOD: Consistent
GetUser(id);
GetOrder(id);
GetProduct(id);
```

### 2. Understandability
Use domain language, not technical jargon.

```csharp
// BAD: Technical
var arr = users.Where(u => u.IsActive).ToList();

// GOOD: Domain language
var activeCustomers = users.Where(user => user.IsActive).ToList();
```

### 3. Specificity
Avoid vague names: `data`, `info`, `manager`, `handler`, `processor`, `utils`

```csharp
// BAD: Vague
class DataManager { }
void ProcessInfo(object data) { }

// GOOD: Specific
class OrderRepository { }
void ValidatePayment(Payment payment) { }
```

### 4. Brevity (but not at cost of clarity)
Short names are good only if meaning is preserved.

```csharp
// BAD: Too cryptic
var usrLst = GetUsrs();

// BAD: Unnecessarily long
var listOfAllActiveUsersInTheSystem = GetActiveUsers();

// GOOD: Brief but clear
var activeUsers = GetActiveUsers();
```

### 5. Searchability
Names should be unique enough to grep/search.

```csharp
// BAD: Common word, hard to search
var data = Fetch();

// GOOD: Unique, searchable
var orderSummary = FetchOrderSummary();
```

### 6. Pronounceability
You should be able to say it in conversation.

```csharp
// BAD
var genymdhms = GenerateYearMonthDayHourMinuteSecond();

// GOOD
var timestamp = GenerateTimestamp();
```

### 7. Austerity
Avoid unnecessary filler words.

```csharp
// BAD: Redundant
var userData = user; // 'Data' adds nothing
class UserClass { }    // 'Class' adds nothing

// GOOD
var user = user;
class User { }
```

---

## Object Calisthenics (9 Rules)

Exercises to improve OO design. Follow strictly during practice, relax slightly in production.

### 1. One Level of Indentation per Method

```csharp
// BAD: Multiple levels
void Process(List<Order> orders) {
    foreach (var order in orders) {
        if (order.IsValid()) {
            foreach (var item in order.Items) {
                if (item.InStock) {
                    // process...
                }
            }
        }
    }
}

// GOOD: Extract methods
void Process(List<Order> orders) {
    orders.Where(o => o.IsValid()).ToList().ForEach(ProcessOrder);
}

void ProcessOrder(Order order) {
    order.Items.Where(i => i.InStock).ToList().ForEach(ProcessItem);
}
```

### 2. Don't Use the ELSE Keyword

Use early returns, guard clauses, or polymorphism.

```csharp
// BAD: else
int GetDiscount(User user) {
    if (user.IsPremium) {
        return 20;
    } else {
        return 0;
    }
}

// GOOD: Early return
int GetDiscount(User user) {
    if (user.IsPremium) return 20;
    return 0;
}
```

### 3. Wrap All Primitives and Strings

Primitives should be wrapped in domain objects when they have meaning.

```csharp
// BAD: Primitive obsession
void CreateUser(string email, int age) { }

// GOOD: Value objects
public class Email {
    private readonly string _value;
    public Email(string value) {
        if (!IsValid(value)) throw new ArgumentException("Invalid email");
        _value = value;
    }
    private bool IsValid(string email) { /* ... */ return true; }
}

public class Age {
    private readonly int _value;
    public Age(int value) {
        if (value < 0 || value > 150) throw new ArgumentException("Invalid age");
        _value = value;
    }
}

void CreateUser(Email email, Age age) { }
```

### 4. First-Class Collections

Any class with a collection should have no other instance variables.

```csharp
// BAD: Collection mixed with other state
class Order {
    public List<OrderItem> Items { get; set; } = new List<OrderItem>();
    public string CustomerId { get; set; }
    public decimal Total { get; set; }
}

// GOOD: Collection is its own class
class OrderItems {
    private readonly List<OrderItem> _items;
    
    public OrderItems(List<OrderItem> items = null) {
        _items = items ?? new List<OrderItem>();
    }

    public void Add(OrderItem item) { /* ... */ }
    public Money Total() { /* ... */ return new Money(0); }
    public bool IsEmpty() { /* ... */ return _items.Count == 0; }
}

class Order {
    private readonly OrderItems _items;
    private readonly CustomerId _customerId;
    
    public Order(OrderItems items, CustomerId customerId) {
        _items = items;
        _customerId = customerId;
    }
}
```

### 5. One Dot per Line (Law of Demeter)

Don't chain through object graphs.

```csharp
// BAD: Train wreck
var city = order.Customer.Address.City;

// GOOD: Tell, don't ask
var city = order.GetShippingCity();
```

### 6. Don't Abbreviate

If a name is too long to type, the class is doing too much.

```csharp
// BAD
var custRepo = new CustRepo();
var ord = new Ord();

// GOOD
var customerRepository = new CustomerRepository();
var order = new Order();
```

### 7. Keep All Entities Small

- Classes: < 50 lines
- Methods: < 10 lines
- Files: < 100 lines

If larger, it's probably doing too much. Split it.

### 8. No Classes with More Than Two Instance Variables

Forces small, focused classes.

```csharp
// BAD: Too many variables
class Order {
    public string Id { get; set; }
    public string CustomerId { get; set; }
    public List<Item> Items { get; set; }
    public decimal Total { get; set; }
    public string Status { get; set; }
}

// GOOD: Composed of smaller objects
class Order {
    private readonly OrderId _id;
    private readonly OrderDetails _details;

    public Order(OrderId id, OrderDetails details) {
        _id = id;
        _details = details;
    }
}

class OrderDetails {
    private readonly Customer _customer;
    private readonly LineItems _lineItems;

    public OrderDetails(Customer customer, LineItems lineItems) {
        _customer = customer;
        _lineItems = lineItems;
    }
}
```

### 9. No Getters/Setters/Properties

Objects should have behavior, not just data. Tell objects what to do.

```csharp
// BAD: Data bag with getters
class Account {
    public decimal Balance { get; set; }
}

// Caller does the work
if (account.Balance >= amount) {
    account.Balance -= amount;
}

// GOOD: Behavior-rich object
class Account {
    private decimal _balance;

    public WithdrawResult Withdraw(Money amount) {
        if (!CanWithdraw(amount)) {
            return WithdrawResult.InsufficientFunds();
        }
        _balance -= amount.Value;
        return WithdrawResult.Success();
    }
    
    private bool CanWithdraw(Money amount) => _balance >= amount.Value;
}

// Caller tells, object decides
var result = account.Withdraw(amount);
```

---

## Comments

### When to Write Comments

**Only write comments to explain WHY, not WHAT or HOW.**

Code explains what and how. Comments explain business reasons, non-obvious decisions, or warnings.

```csharp
// BAD: Explains what (redundant)
// Add 1 to counter
counter++;

// GOOD: Explains why
// Compensate for 0-based indexing in legacy API
counter++;
```

### Prefer Self-Documenting Code

Instead of commenting, rename to make intent clear.

```csharp
// BAD: Comment needed
// Check if user can access premium features
if (user.SubscriptionLevel >= 2 && !user.IsBanned) { }

// GOOD: Self-documenting
if (user.CanAccessPremiumFeatures()) { }
```

---

## Formatting

### Vertical Spacing
- Related code together
- Blank lines between concepts
- Most important/public at top

### Horizontal Spacing
- Consistent indentation
- Space around operators
- Max line length ~80-120 characters

### Storytelling
Code should read top-to-bottom like a story. High-level at top, details below.

```csharp
public class OrderProcessor {
    // Public API first
    public ProcessResult Process(Order order) {
        Validate(order);
        CalculateTotals(order);
        return Save(order);
    }

    // Supporting methods below, in order of appearance
    private void Validate(Order order) { /* ... */ }
    private void CalculateTotals(Order order) { /* ... */ }
    private ProcessResult Save(Order order) { /* ... */ return new ProcessResult(); }
}
```
