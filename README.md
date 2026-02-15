# Claude Code Personal Marketplace

Персональный репозиторий плагинов, скиллов и настроек для Claude Code, которые можно использовать дома и на работе.

## 🎯 Назначение

Этот репозиторий предназначен для:
- Централизованного хранения пользовательских скиллов и плагинов Claude Code
- Синхронизации настроек между разными машинами
- Упрощения деплоя рабочего окружения
- Версионирования изменений в конфигурации

## 📦 Структура

```
claude-code-place/
├── skills/                    # Пользовательские скиллы
│   └── ddd-clean-architecture-and-solid/
│       ├── SKILL.md          # Основной файл скилла
│       └── references/       # Справочные материалы
├── plugins/                  # Пользовательские плагины
└── .claude/                  # Настройки и конфигурация
```

## 🚀 Быстрый старт

### Вариант 1: Первая установка (репозиторий ещё не на GitHub)

Если вы впервые настраиваете этот marketplace:

1. **Локальная установка:** Следуйте инструкциям в [QUICKSTART.md](QUICKSTART.md)
2. **Публикация на GitHub:** Следуйте инструкциям в [PUBLISH.md](PUBLISH.md)

### Вариант 2: Установка с готового GitHub репозитория

Если репозиторий уже опубликован на GitHub:

```bash
# Клонируйте репозиторий в удобное место
git clone https://github.com/YOUR_USERNAME/claude-code-place.git
cd claude-code-place

# Запустите скрипт установки
# Windows (PowerShell от администратора):
.\install-windows.ps1

# Linux/macOS:
chmod +x install-unix.sh
./install-unix.sh
```

### 2. Установка скиллов

Есть несколько способов использовать скиллы из этого репозитория:

#### Вариант А: Символические ссылки (рекомендуется)

```bash
# Windows (запустите PowerShell от администратора)
cd $env:USERPROFILE\.claude\skills
New-Item -ItemType SymbolicLink -Path "ddd-clean-architecture-and-solid" -Target "D:\github\claude-code-place\skills\ddd-clean-architecture-and-solid"

# Linux/macOS
cd ~/.claude/skills
ln -s /path/to/claude-code-place/skills/ddd-clean-architecture-and-solid ddd-clean-architecture-and-solid
```

#### Вариант Б: Копирование

```bash
# Windows
xcopy /E /I "D:\github\claude-code-place\skills\ddd-clean-architecture-and-solid" "%USERPROFILE%\.claude\skills\ddd-clean-architecture-and-solid"

# Linux/macOS
cp -r /path/to/claude-code-place/skills/ddd-clean-architecture-and-solid ~/.claude/skills/
```

#### Вариант В: Git Submodule в .claude/skills

```bash
cd ~/.claude/skills
git init  # если еще не git-репозиторий
git submodule add https://github.com/YOUR_USERNAME/claude-code-place.git marketplace
ln -s marketplace/skills/ddd-clean-architecture-and-solid ddd-clean-architecture-and-solid
```

### 3. Проверка установки

Запустите Claude Code и проверьте, что скилл доступен:

```bash
# В Claude Code должен быть доступен скилл:
# - ddd-clean-architecture-and-solid
```

## 📚 Доступные скиллы

### ddd-clean-architecture-and-solid

**Описание:** Трансформирует код junior-уровня в код senior-инженера через SOLID принципы, TDD, clean code практики и профессиональный дизайн ПО.

**Когда использовать:**
- Написание любого кода (фичи, исправления, утилиты)
- Рефакторинг существующего кода
- Планирование или проектирование архитектуры
- Ревью качества кода
- Отладка проблем
- Создание тестов

**Основные возможности:**
- ✅ TDD (Test-Driven Development) с Red-Green-Refactor циклом
- ✅ SOLID принципы (Single Responsibility, Open/Closed, Liskov Substitution, Interface Segregation, Dependency Inversion)
- ✅ Clean Code практики (именование, структура, читаемость)
- ✅ Object Calisthenics (чистый объектно-ориентированный дизайн)
- ✅ Обнаружение и исправление Code Smells
- ✅ Design Patterns (когда уместно)
- ✅ Управление сложностью (YAGNI, KISS, DRY)
- ✅ Стратегии тестирования (Unit, Integration, E2E)

**Использование:**

```typescript
// Claude автоматически применит скилл при написании кода
// или явно вызовите: /solid

// Пример: создание Value Objects вместо примитивов
public record UserId(string Value);
public record Email(string Value);
public record Money(decimal Amount, string Currency);

// Вместо: void CreateOrder(string userId, string email)
// Используйте: void CreateOrder(UserId userId, Email email)
```

**Справочные материалы:**
- `references/tdd.md` - Test-Driven Development
- `references/solid-principles.md` - SOLID принципы
- `references/clean-code.md` - Чистый код
- `references/object-design.md` - Дизайн объектов
- `references/complexity.md` - Управление сложностью
- `references/architecture.md` - Архитектура
- `references/code-smells.md` - Запахи кода
- `references/design-patterns.md` - Паттерны проектирования
- `references/testing.md` - Стратегии тестирования

## 🔄 Синхронизация изменений

### Обновление локальной копии

```bash
cd /path/to/claude-code-place
git pull origin main
```

### Добавление своих изменений

```bash
# 1. Создайте новый скилл или плагин в соответствующей папке
# 2. Закоммитьте изменения
git add .
git commit -m "feat: add new skill/plugin"
git push origin main
```

## 🛠️ Создание нового скилла

1. Создайте папку в `skills/`:
   ```bash
   mkdir skills/my-new-skill
   ```

2. Создайте файл `SKILL.md`:
   ```markdown
   ---
   name: my-skill
   description: Short description of what this skill does
   ---

   # My Skill

   Detailed instructions for Claude...
   ```

3. (Опционально) Добавьте справочные материалы в `references/`

4. Закоммитьте и запушьте

## 📋 Лучшие практики

1. **Используйте осмысленные имена** для скиллов и плагинов
2. **Документируйте** каждый скилл с примерами использования
3. **Версионируйте** изменения через git с понятными commit messages
4. **Тестируйте** скиллы перед коммитом
5. **Используйте символические ссылки** для автоматической синхронизации

## 🤝 Контрибьюция

Если вы хотите поделиться своими скиллами:

1. Fork этого репозитория
2. Создайте feature branch (`git checkout -b feature/amazing-skill`)
3. Закоммитьте изменения (`git commit -m 'feat: add amazing skill'`)
4. Запушьте в branch (`git push origin feature/amazing-skill`)
5. Откройте Pull Request

## 📝 Лицензия

MIT License - используйте свободно для личных и коммерческих целей.

## 🆘 Помощь

Если у вас возникли проблемы:

1. Проверьте, что пути к скиллам правильные
2. Убедитесь, что Claude Code перезапущен после установки
3. Проверьте логи Claude Code
4. Создайте issue в этом репозитории

## 🔗 Полезные ссылки

- [Claude Code Documentation](https://docs.anthropic.com/claude-code)
- [Claude Agent SDK](https://github.com/anthropics/claude-agent-sdk)
- [MCP Servers](https://github.com/modelcontextprotocol/servers)

---

**Создано с ❤️ для эффективной работы с Claude Code**
