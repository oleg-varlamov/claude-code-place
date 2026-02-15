# Руководство по использованию

## 🎯 Как использовать скиллы из marketplace

### Базовое использование

После установки скиллы автоматически доступны в Claude Code. Есть несколько способов их использовать:

#### 1. Явный вызов скилла

```bash
# В чате Claude Code используйте @ для вызова скилла
@skills/ddd-clean-architecture-and-solid
```

#### 2. Автоматическое применение

Claude автоматически применяет релевантные скиллы, когда:
- Вы пишете код
- Просите отрефакторить код
- Проектируете архитектуру
- Создаёте тесты

#### 3. Использование через команды

```bash
# Некоторые скиллы имеют короткие команды
/solid  # для ddd-clean-architecture-and-solid
```

## 📚 Примеры использования скилла ddd-clean-architecture-and-solid

### Пример 1: Создание новой фичи с TDD

**Запрос пользователя:**
```
Создай сервис для обработки платежей. Используй TDD подход.
```

**Что сделает Claude:**

1. **Напишет тест первым (RED):**
```csharp
[Fact]
public void WhenProcessingValidPayment_ShouldReturnSuccess()
{
    // Arrange
    var service = new PaymentService();
    var payment = new Payment(
        new PaymentId("pay_123"),
        new Money(100.00m, "USD"),
        new UserId("user_456")
    );

    // Act
    var result = service.Process(payment);

    // Assert
    Assert.True(result.IsSuccess);
}
```

2. **Создаст минимальную реализацию (GREEN):**
```csharp
public class PaymentService
{
    public Result Process(Payment payment)
    {
        return Result.Success();
    }
}

// Value Objects
public record PaymentId(string Value);
public record Money(decimal Amount, string Currency);
public record UserId(string Value);

public record Payment(PaymentId Id, Money Amount, UserId UserId);
```

3. **Отрефакторит код (REFACTOR):**
- Добавит валидацию в конструкторы Value Objects
- Разделит ответственности
- Применит SOLID принципы

### Пример 2: Рефакторинг legacy кода

**Запрос пользователя:**
```
Отрефактори этот код:

public void CreateOrder(string userId, string email, decimal total, string currency)
{
    if (string.IsNullOrEmpty(userId) || string.IsNullOrEmpty(email))
    {
        throw new Exception("Invalid input");
    }

    var order = new Order();
    order.UserId = userId;
    order.Email = email;
    order.Total = total;
    order.Currency = currency;

    if (total > 0)
    {
        _repository.Save(order);
        SendEmail(email, "Order created");
    }
    else
    {
        throw new Exception("Invalid total");
    }
}
```

**Что сделает Claude:**

1. **Обнаружит Code Smells:**
- Primitive Obsession (string, decimal вместо Value Objects)
- Long Parameter List
- Magic strings
- Shotgun Surgery (mixed responsibilities)
- Feature Envy

2. **Создаст Value Objects:**
```csharp
public record UserId(string Value)
{
    public UserId
    {
        if (string.IsNullOrWhiteSpace(Value))
            throw new ArgumentException("UserId cannot be empty");
    }
}

public record Email(string Value)
{
    public Email
    {
        if (!IsValidEmail(Value))
            throw new ArgumentException("Invalid email format");
    }

    private static bool IsValidEmail(string email) =>
        !string.IsNullOrWhiteSpace(email) && email.Contains("@");
}

public record Money(decimal Amount, string Currency)
{
    public Money
    {
        if (Amount <= 0)
            throw new ArgumentException("Amount must be positive");
        if (string.IsNullOrWhiteSpace(Currency))
            throw new ArgumentException("Currency is required");
    }
}
```

3. **Применит Single Responsibility Principle:**
```csharp
// Command для создания заказа
public record CreateOrderCommand(UserId UserId, Email Email, Money Total);

// Service для бизнес-логики
public class OrderService
{
    private readonly IOrderRepository _repository;
    private readonly IEmailService _emailService;

    public OrderService(IOrderRepository repository, IEmailService emailService)
    {
        _repository = repository;
        _emailService = emailService;
    }

    public Result<OrderId> CreateOrder(CreateOrderCommand command)
    {
        var order = Order.Create(command.UserId, command.Email, command.Total);

        _repository.Save(order);
        _emailService.SendOrderCreated(command.Email);

        return Result.Success(order.Id);
    }
}

// Entity с инкапсулированным поведением
public class Order
{
    public OrderId Id { get; private set; }
    public UserId UserId { get; private set; }
    public Email Email { get; private set; }
    public Money Total { get; private set; }

    private Order() { } // Для ORM

    public static Order Create(UserId userId, Email email, Money total)
    {
        return new Order
        {
            Id = OrderId.New(),
            UserId = userId,
            Email = email,
            Total = total
        };
    }
}
```

4. **Добавит тесты:**
```csharp
public class OrderServiceTests
{
    [Fact]
    public void WhenCreatingOrderWithValidData_ShouldSucceed()
    {
        // Arrange
        var repository = new FakeOrderRepository();
        var emailService = new FakeEmailService();
        var service = new OrderService(repository, emailService);

        var command = new CreateOrderCommand(
            new UserId("user_123"),
            new Email("test@example.com"),
            new Money(100.00m, "USD")
        );

        // Act
        var result = service.CreateOrder(command);

        // Assert
        Assert.True(result.IsSuccess);
        Assert.Single(repository.SavedOrders);
        Assert.Single(emailService.SentEmails);
    }
}
```

### Пример 3: Проектирование новой архитектуры

**Запрос пользователя:**
```
Помоги спроектировать систему уведомлений. Нужна поддержка Email, SMS, Push.
```

**Что сделает Claude:**

1. **Применит Dependency Inversion Principle:**
```csharp
// Абстракция
public interface INotificationChannel
{
    Task<Result> Send(Notification notification);
    bool CanHandle(NotificationType type);
}

// Domain модель
public record Notification(
    NotificationId Id,
    UserId RecipientId,
    NotificationType Type,
    NotificationContent Content
);

public enum NotificationType
{
    Email,
    SMS,
    Push
}
```

2. **Создаст конкретные реализации (Open/Closed Principle):**
```csharp
public class EmailChannel : INotificationChannel
{
    private readonly IEmailProvider _provider;

    public EmailChannel(IEmailProvider provider)
    {
        _provider = provider;
    }

    public bool CanHandle(NotificationType type) => type == NotificationType.Email;

    public async Task<Result> Send(Notification notification)
    {
        // Email-specific logic
        return await _provider.SendEmail(/* ... */);
    }
}

public class SmsChannel : INotificationChannel
{
    private readonly ISmsProvider _provider;

    public SmsChannel(ISmsProvider provider)
    {
        _provider = provider;
    }

    public bool CanHandle(NotificationType type) => type == NotificationType.SMS;

    public async Task<Result> Send(Notification notification)
    {
        // SMS-specific logic
        return await _provider.SendSms(/* ... */);
    }
}
```

3. **Добавит координатор (Strategy Pattern):**
```csharp
public class NotificationService
{
    private readonly IEnumerable<INotificationChannel> _channels;

    public NotificationService(IEnumerable<INotificationChannel> channels)
    {
        _channels = channels;
    }

    public async Task<Result> Send(Notification notification)
    {
        var channel = _channels.FirstOrDefault(c => c.CanHandle(notification.Type));

        if (channel == null)
            return Result.Failure($"No channel for {notification.Type}");

        return await channel.Send(notification);
    }
}
```

4. **Добавит тесты:**
```csharp
public class NotificationServiceTests
{
    [Fact]
    public async Task WhenSendingEmail_ShouldUseEmailChannel()
    {
        // Arrange
        var emailChannel = new FakeEmailChannel();
        var service = new NotificationService(new[] { emailChannel });

        var notification = new Notification(
            NotificationId.New(),
            new UserId("user_123"),
            NotificationType.Email,
            new NotificationContent("Test")
        );

        // Act
        var result = await service.Send(notification);

        // Assert
        Assert.True(result.IsSuccess);
        Assert.Single(emailChannel.SentNotifications);
    }
}
```

## 🎓 Лучшие практики

### 1. Всегда упоминайте контекст

**Плохо:**
```
Создай функцию для обработки данных
```

**Хорошо:**
```
Создай сервис для обработки заказов в интернет-магазине.
Используй TDD подход и SOLID принципы.
```

### 2. Просите конкретные улучшения

**Плохо:**
```
Улучши этот код
```

**Хорошо:**
```
Отрефактори этот код, применив:
1. Value Objects вместо примитивов
2. Single Responsibility Principle
3. Добавь unit-тесты
```

### 3. Указывайте язык программирования

```
Создай сервис аутентификации на TypeScript с использованием SOLID принципов
```

### 4. Просите объяснения

```
Объясни, какие SOLID принципы нарушены в этом коде и как их исправить
```

### 5. Запрашивайте примеры тестов

```
Создай Calculator class с TDD. Начни с тестов для операции сложения.
```

## 🔍 Чеклист использования скилла

Перед написанием кода убедитесь, что:

- [ ] Вы описали требования (acceptance criteria)
- [ ] Вы знаете, какой тест напишете первым
- [ ] Вы понимаете, какой паттерн применить (Entity, Service, Repository, etc.)
- [ ] Вы определили Value Objects для доменных концепций
- [ ] Вы планируете применить TDD (Red-Green-Refactor)

Во время написания кода проверяйте:

- [ ] Класс имеет одну ответственность (SRP)
- [ ] Зависимости инвертированы (DIP)
- [ ] Нет примитивов в публичном API (используйте Value Objects)
- [ ] Методы короткие (< 10 строк)
- [ ] Нет вложенных if/else (используйте early returns)
- [ ] Имена понятны и соответствуют домену

После написания кода:

- [ ] Все тесты проходят
- [ ] Нет дублирования кода
- [ ] Имена актуальны
- [ ] Код можно понять без комментариев
- [ ] Junior разработчик поймёт код через 6 месяцев

## 📊 Метрики качества

Скилл помогает достичь:

- **Test Coverage:** > 80%
- **Cyclomatic Complexity:** < 10
- **Method Length:** < 10 lines
- **Class Cohesion:** High (LCOM4)
- **Coupling:** Low (использование интерфейсов)
- **Code Smells:** 0

## 🚀 Быстрый старт

### Шаг 1: Установите marketplace

Следуйте инструкциям в [SETUP.md](SETUP.md)

### Шаг 2: Попробуйте базовый пример

```
@skills/ddd-clean-architecture-and-solid

Создай калькулятор с операциями +, -, *, /
Используй TDD подход, начни с тестов для сложения.
```

### Шаг 3: Изучите результат

Обратите внимание, как Claude:
- Создал тесты первыми
- Использовал Value Objects
- Применил паттерны
- Написал чистый код

### Шаг 4: Применяйте в реальных проектах

Используйте скилл для:
- Новых фич
- Рефакторинга legacy кода
- Code review
- Проектирования архитектуры

## 🆘 Часто задаваемые вопросы

**Q: Когда применять этот скилл?**
A: Всегда при написании кода. Скилл применяется автоматически.

**Q: Можно ли отключить скилл?**
A: Да, просто удалите символическую ссылку из `~/.claude/skills/`

**Q: Скилл подходит для всех языков?**
A: Да, SOLID принципы универсальны. Скилл адаптирует примеры под ваш язык.

**Q: Что делать, если скилл применяет слишком много паттернов?**
A: Скажите Claude: "Упрости решение, используй минимум абстракций"

**Q: Как добавить свои правила в скилл?**
A: Отредактируйте `skills/ddd-clean-architecture-and-solid/SKILL.md` в вашем marketplace

## 📚 Дополнительные ресурсы

- [Clean Code by Robert Martin](https://www.amazon.com/Clean-Code-Handbook-Software-Craftsmanship/dp/0132350882)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)
- [Test-Driven Development](https://en.wikipedia.org/wiki/Test-driven_development)
- [Design Patterns: Elements of Reusable Object-Oriented Software](https://en.wikipedia.org/wiki/Design_Patterns)

---

**Счастливого кодирования! 🎉**
