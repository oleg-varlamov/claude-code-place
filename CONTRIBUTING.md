# 🤝 Contributing to Claude Code Personal Marketplace

Спасибо за интерес к улучшению этого marketplace! Это руководство поможет вам добавлять новые скиллы, плагины и улучшения.

## 📋 Содержание

- [Структура репозитория](#структура-репозитория)
- [Добавление нового скилла](#добавление-нового-скилла)
- [Добавление нового плагина](#добавление-нового-плагина)
- [Стандарты кода](#стандарты-кода)
- [Процесс контрибьюции](#процесс-контрибьюции)

## 📁 Структура репозитория

```
claude-code-place/
├── .github/                    # GitHub Actions workflows (опционально)
│   └── workflows/
│       └── validate.yml        # CI/CD для валидации
├── .claude/                    # Настройки Claude Code
│   ├── settings.json          # Общие настройки
│   └── settings.local.json    # Локальные настройки (не для шаринга)
├── .claude-plugin/            # Метаданные marketplace
│   └── marketplace.json       # Описание marketplace
├── skills/                    # Директория со скиллами
│   └── {skill-name}/
│       ├── SKILL.md          # Основной файл скилла (обязательно)
│       ├── README.md         # Документация скилла (опционально)
│       └── references/       # Справочные материалы (опционально)
├── plugins/                  # Директория с плагинами
│   └── {plugin-name}/
│       ├── .claude-plugin/
│       │   └── plugin.json   # Метаданные плагина
│       ├── README.md         # Документация плагина
│       ├── commands/         # Команды плагина
│       ├── skills/           # Скиллы плагина
│       └── agents/           # Агенты плагина
├── README.md                 # Главная документация
├── QUICKSTART.md            # Быстрый старт
├── SETUP.md                 # Детальная установка
├── USAGE.md                 # Примеры использования
├── PUBLISH.md               # Публикация на GitHub
├── CONTRIBUTING.md          # Это руководство
├── install-windows.ps1      # Скрипт установки для Windows
├── install-unix.sh          # Скрипт установки для Linux/macOS
├── .gitignore               # Игнорируемые файлы
└── .gitattributes           # Настройки Git
```

## ➕ Добавление нового скилла

### Шаг 1: Создайте структуру

```bash
# Создайте директорию для скилла
mkdir -p skills/my-new-skill/references

# Создайте основной файл
touch skills/my-new-skill/SKILL.md
```

### Шаг 2: Напишите SKILL.md

Используйте следующий шаблон:

```markdown
---
name: short-name
description: Brief description of what this skill does (1-2 sentences)
---

# My New Skill

## Purpose

Clearly explain what this skill does and when to use it.

## When to Use

- Bullet point 1
- Bullet point 2
- Bullet point 3

## Instructions

Detailed instructions for Claude on how to apply this skill.

### Section 1

Explanation...

### Section 2

Explanation...

## Examples

### Example 1: Description

```language
// Code example
```

### Example 2: Description

```language
// Code example
```

## Best Practices

- Practice 1
- Practice 2
- Practice 3

## References

Links to external resources or internal reference files.
```

### Шаг 3: (Опционально) Добавьте справочные материалы

```bash
# Создайте справочные файлы
touch skills/my-new-skill/references/topic1.md
touch skills/my-new-skill/references/topic2.md
```

Структура справочного файла:

```markdown
# Topic Name

## Overview

Brief overview of the topic.

## Details

Detailed explanation...

## Examples

Code examples...

## Common Patterns

Patterns and best practices...
```

### Шаг 4: Создайте README для скилла (опционально)

```bash
touch skills/my-new-skill/README.md
```

```markdown
# My New Skill

## Description

What this skill does...

## Installation

This skill is part of the claude-code-place marketplace.

## Usage

Examples of how to use this skill...

## Configuration

Any configuration options...

## Contributing

How to contribute to this skill...

## License

MIT
```

### Шаг 5: Обновите установочные скрипты

Добавьте новый скилл в список устанавливаемых:

**install-windows.ps1:**
```powershell
$skills = @(
    "ddd-clean-architecture-and-solid",
    "my-new-skill"  # Добавьте сюда
)
```

**install-unix.sh:**
```bash
SKILLS=(
    "ddd-clean-architecture-and-solid"
    "my-new-skill"  # Добавьте сюда
)
```

### Шаг 6: Протестируйте скилл

```bash
# Запустите установку
.\install-windows.ps1  # Windows
./install-unix.sh      # Linux/macOS

# Откройте Claude Code и попробуйте скилл
@skills/my-new-skill
```

### Шаг 7: Закоммитьте изменения

```bash
git add skills/my-new-skill/
git add install-windows.ps1 install-unix.sh
git commit -m "feat: add my-new-skill for [purpose]"
git push origin main
```

## 🔌 Добавление нового плагина

### Шаг 1: Создайте структуру плагина

```bash
mkdir -p plugins/my-plugin/.claude-plugin
mkdir -p plugins/my-plugin/commands
mkdir -p plugins/my-plugin/skills
mkdir -p plugins/my-plugin/agents
```

### Шаг 2: Создайте plugin.json

```json
{
  "name": "my-plugin",
  "version": "1.0.0",
  "description": "Description of my plugin",
  "author": "Your Name",
  "commands": {
    "my-command": {
      "description": "Description of the command",
      "file": "commands/my-command.md"
    }
  },
  "skills": {
    "my-skill": {
      "description": "Description of the skill",
      "file": "skills/my-skill/SKILL.md"
    }
  },
  "agents": {
    "my-agent": {
      "description": "Description of the agent",
      "file": "agents/my-agent.md"
    }
  }
}
```

### Шаг 3: Создайте команды, скиллы, агенты

Следуйте структуре существующих плагинов в репозитории.

### Шаг 4: Добавьте README

```markdown
# My Plugin

## Description

What this plugin does...

## Features

- Feature 1
- Feature 2

## Installation

Included in claude-code-place marketplace.

## Usage

How to use the plugin...
```

## 📝 Стандарты кода

### Naming Conventions

- **Скиллы:** `kebab-case` (например: `api-testing`, `code-review`)
- **Плагины:** `kebab-case-plugin` (например: `deployment-plugin`)
- **Файлы:** `kebab-case.md` (например: `best-practices.md`)

### Markdown Style

- Используйте ATX-style заголовки (`#`, `##`, `###`)
- Добавляйте пустую строку перед и после заголовков
- Используйте fenced code blocks с указанием языка
- Добавляйте таблицы содержания для длинных документов

### Commit Messages

Следуйте Conventional Commits:

- `feat:` - новая функциональность
- `fix:` - исправление ошибки
- `docs:` - изменения в документации
- `refactor:` - рефакторинг кода
- `test:` - добавление тестов
- `chore:` - рутинные задачи

Примеры:
```
feat: add API testing skill
fix: correct installation script for macOS
docs: update README with new examples
refactor: reorganize skill references
```

### YAML Frontmatter

Всегда включайте YAML frontmatter в SKILL.md:

```yaml
---
name: skill-short-name
description: Brief description (required)
author: Your Name (optional)
version: 1.0.0 (optional)
tags: [tag1, tag2] (optional)
---
```

## 🔄 Процесс контрибьюции

### Для личного использования

1. Создайте feature branch:
   ```bash
   git checkout -b feature/my-new-feature
   ```

2. Внесите изменения

3. Протестируйте локально

4. Закоммитьте:
   ```bash
   git add .
   git commit -m "feat: add new feature"
   ```

5. Смержите в main:
   ```bash
   git checkout main
   git merge feature/my-new-feature
   git push origin main
   ```

### Для публичного marketplace (если решите открыть источник)

1. Fork репозитория

2. Клонируйте свой fork:
   ```bash
   git clone https://github.com/YOUR_USERNAME/claude-code-place.git
   ```

3. Создайте feature branch:
   ```bash
   git checkout -b feature/amazing-skill
   ```

4. Внесите изменения

5. Протестируйте

6. Закоммитьте:
   ```bash
   git add .
   git commit -m "feat: add amazing skill for X"
   ```

7. Запушьте в свой fork:
   ```bash
   git push origin feature/amazing-skill
   ```

8. Откройте Pull Request в оригинальный репозиторий

## ✅ Чеклист перед коммитом

- [ ] SKILL.md содержит YAML frontmatter
- [ ] Добавлены примеры использования
- [ ] Обновлены установочные скрипты (если нужно)
- [ ] Протестировано в Claude Code
- [ ] Добавлена документация (README.md)
- [ ] Commit message следует Conventional Commits
- [ ] Нет секретов или конфиденциальной информации
- [ ] Обновлён .gitignore (если добавлены новые типы файлов)

## 🐛 Сообщение об ошибках

Если нашли ошибку:

1. Проверьте, что ошибка воспроизводится
2. Создайте issue с описанием:
   - Что ожидалось
   - Что произошло на самом деле
   - Шаги для воспроизведения
   - Версия Claude Code
   - ОС и версия

## 💡 Предложения улучшений

Хотите предложить улучшение?

1. Создайте issue с описанием:
   - Проблема, которую решает улучшение
   - Предлагаемое решение
   - Альтернативы (если есть)

2. Или сразу создайте Pull Request с реализацией

## 📚 Ресурсы

- [Claude Code Documentation](https://docs.anthropic.com/claude-code)
- [Markdown Guide](https://www.markdownguide.org/)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Git Best Practices](https://git-scm.com/book/en/v2)

## 📄 Лицензия

MIT License - свободно используйте для личных и коммерческих целей.

---

**Спасибо за вклад в развитие marketplace! 🎉**
