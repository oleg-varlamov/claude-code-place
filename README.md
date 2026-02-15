# Claude Code Personal Marketplace

Персональный репозиторий скиллов и плагинов для Claude Code.

## Структура

```
claude-code-place/
├── skills/          # Пользовательские скиллы
├── plugins/         # Пользовательские плагины
└── .claude/         # Настройки
```

## Доступные скиллы

### ddd-clean-architecture-and-solid

SOLID принципы, TDD, clean code практики и профессиональный дизайн ПО.

**Использование:** `@skills/ddd-clean-architecture-and-solid`

## Установка

Создайте символические ссылки на скиллы:

**Windows (PowerShell от администратора):**
```powershell
New-Item -ItemType SymbolicLink `
  -Path "$env:USERPROFILE\.claude\skills\ddd-clean-architecture-and-solid" `
  -Target "D:\github\claude-code-place\skills\ddd-clean-architecture-and-solid"
```

**Linux/macOS:**
```bash
ln -s ~/path/to/claude-code-place/skills/ddd-clean-architecture-and-solid \
  ~/.claude/skills/ddd-clean-architecture-and-solid
```

## Синхронизация

```bash
# Получить изменения
git pull origin main

# Отправить изменения
git add .
git commit -m "feat: описание изменений"
git push origin main
```
