# 📝 Шпаргалка по Claude Code Marketplace

Быстрый справочник по командам и операциям.

## 🚀 Установка

### Первая установка

```bash
# Windows (PowerShell от администратора)
cd D:\github\claude-code-place
.\install-windows.ps1

# Linux/macOS
cd ~/projects/claude-code-place
chmod +x install-unix.sh
./install-unix.sh
```

### Проверка установки

```bash
# Windows
Get-ChildItem -Path $env:USERPROFILE\.claude\skills

# Linux/macOS
ls -la ~/.claude/skills
```

## 🔄 Git операции

### Синхронизация

```bash
# Получить изменения с GitHub
git pull origin main

# Отправить изменения на GitHub
git add .
git commit -m "feat: your message"
git push origin main
```

### Быстрые коммиты

```bash
# Добавить все и закоммитить
git add . && git commit -m "feat: message"

# Закоммитить и запушить
git add . && git commit -m "feat: message" && git push
```

### Просмотр истории

```bash
# Последние 10 коммитов
git log --oneline -10

# Граф коммитов
git log --oneline --graph --all

# Что изменилось в последнем коммите
git show
```

### Отмена изменений

```bash
# Отменить незакоммиченные изменения
git restore <file>

# Отменить последний коммит (сохранив изменения)
git reset --soft HEAD~1

# Отменить последний коммит (удалив изменения)
git reset --hard HEAD~1

# Отменить коммит (безопасно)
git revert HEAD
```

## 📚 Использование скиллов

### В Claude Code

```bash
# Явный вызов скилла
@skills/ddd-clean-architecture-and-solid

# Скилл применяется автоматически при:
# - Написании кода
# - Рефакторинге
# - Проектировании архитектуры
```

### Проверка доступных скиллов

```bash
# Windows
Get-ChildItem $env:USERPROFILE\.claude\skills | Where-Object { $_.LinkType -eq "SymbolicLink" }

# Linux/macOS
ls -la ~/.claude/skills | grep "^l"
```

## ➕ Добавление нового скилла

```bash
# 1. Создайте структуру
mkdir -p skills/my-skill/references

# 2. Создайте SKILL.md
cat > skills/my-skill/SKILL.md << 'EOF'
---
name: my-skill
description: What this skill does
---

# My Skill

Instructions for Claude...
EOF

# 3. Обновите скрипты установки
# Добавьте "my-skill" в массив $skills в install-windows.ps1
# Добавьте "my-skill" в массив SKILLS в install-unix.sh

# 4. Закоммитьте
git add skills/my-skill/
git add install-*.ps1 install-*.sh
git commit -m "feat: add my-skill"
git push
```

## 🔌 Управление символическими ссылками

### Создание

```bash
# Windows (PowerShell от администратора)
New-Item -ItemType SymbolicLink `
  -Path "$env:USERPROFILE\.claude\skills\skill-name" `
  -Target "D:\github\claude-code-place\skills\skill-name"

# Linux/macOS
ln -s ~/projects/claude-code-place/skills/skill-name \
  ~/.claude/skills/skill-name
```

### Удаление

```bash
# Windows
Remove-Item "$env:USERPROFILE\.claude\skills\skill-name"

# Linux/macOS
rm ~/.claude/skills/skill-name
```

### Проверка ссылок

```bash
# Windows
(Get-Item "$env:USERPROFILE\.claude\skills\skill-name").Target

# Linux/macOS
readlink ~/.claude/skills/skill-name
```

## 🐛 Диагностика проблем

### Скилл не работает

```bash
# 1. Проверьте символическую ссылку
ls -la ~/.claude/skills/skill-name  # Unix
Get-Item ~/.claude/skills/skill-name  # Windows

# 2. Проверьте SKILL.md
cat ~/.claude/skills/skill-name/SKILL.md | head -10

# 3. Проверьте YAML frontmatter
# Должно быть:
# ---
# name: skill-name
# description: ...
# ---

# 4. Перезапустите Claude Code
```

### Git проблемы

```bash
# Конфликты при pull
git status
# Разрешите конфликты вручную, затем:
git add <resolved-files>
git commit

# Отменить незавершённый merge
git merge --abort

# Сбросить к удалённой версии
git fetch origin
git reset --hard origin/main
```

### SSH не работает

```bash
# Проверьте SSH ключ
ssh -T git@github.com

# Должно вывести: "Hi USERNAME! You've successfully authenticated"

# Если ошибка, проверьте ключ:
ls -la ~/.ssh/id_*

# Добавьте ключ в ssh-agent
ssh-add ~/.ssh/id_ed25519
```

## 📊 Полезные алиасы Git

Добавьте в `~/.gitconfig`:

```ini
[alias]
    # Короткие команды
    st = status
    co = checkout
    br = branch
    ci = commit

    # Удобные логи
    lg = log --oneline --graph --all --decorate
    last = log -1 HEAD --stat

    # Синхронизация
    sync = !git pull origin main && git push origin main

    # Откат
    undo = reset --soft HEAD~1

    # Список алиасов
    alias = config --get-regexp ^alias\\.
```

Использование:

```bash
git st      # вместо git status
git lg      # красивый граф
git sync    # pull и push одной командой
git undo    # отменить последний коммит
```

## 🎯 Типичные сценарии

### Утро на работе

```bash
cd /path/to/claude-code-place
git pull origin main
# Продолжайте работу
```

### Вечер (конец рабочего дня)

```bash
cd /path/to/claude-code-place
git status
git add .
git commit -m "feat: add improvements from work"
git push origin main
```

### Дома (следующий день)

```bash
cd /path/to/claude-code-place
git pull origin main
# Изменения с работы применены!
```

### Добавил новый скилл

```bash
# 1. Создайте скилл
mkdir -p skills/new-skill
# ... создайте SKILL.md ...

# 2. Обновите скрипты установки
# ... добавьте в install-*.ps1 и install-*.sh ...

# 3. Закоммитьте
git add skills/new-skill/ install-*
git commit -m "feat: add new-skill for X"
git push

# 4. Переустановите на текущей машине
.\install-windows.ps1  # или ./install-unix.sh

# 5. На другой машине
git pull
.\install-windows.ps1  # или ./install-unix.sh
```

## 🔧 Обслуживание

### Очистка репозитория

```bash
# Удалить неотслеживаемые файлы (осторожно!)
git clean -fd

# Оптимизировать репозиторий
git gc --aggressive
```

### Обновление .gitignore

```bash
# После обновления .gitignore удалите кешированные файлы
git rm -r --cached .
git add .
git commit -m "chore: update gitignore"
```

### Размер репозитория

```bash
# Узнать размер
du -sh .git  # Unix
# или
(Get-ChildItem .git -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB  # Windows PowerShell
```

## 📱 Быстрые ссылки

- [README](README.md) - Главная документация
- [QUICKSTART](QUICKSTART.md) - Быстрый старт
- [SETUP](SETUP.md) - Детальная установка
- [USAGE](USAGE.md) - Примеры использования
- [PUBLISH](PUBLISH.md) - Публикация на GitHub
- [CONTRIBUTING](CONTRIBUTING.md) - Добавление скиллов

## 💡 Советы

1. **Всегда делайте `git pull` перед началом работы**
2. **Коммитьте часто** - маленькие коммиты лучше больших
3. **Используйте осмысленные commit messages**
4. **Тестируйте скиллы локально** перед коммитом
5. **Создавайте branches для экспериментов**
6. **Не коммитьте секреты** - проверяйте .gitignore
7. **Делайте резервные копии** важных скиллов
8. **Документируйте изменения** в SKILL.md

## ⚡ Горячие клавиши Claude Code

- `Ctrl+L` / `Cmd+L` - Очистить чат
- `Ctrl+K` / `Cmd+K` - Новый чат
- `Ctrl+Shift+P` - Палитра команд
- `/help` - Справка
- `/clear` - Очистить историю

## 🆘 Экстренная помощь

### Всё сломалось

```bash
# 1. Сбросьте к последнему рабочему состоянию
git reflog  # Найдите хороший коммит
git reset --hard <commit-hash>

# 2. Переустановите скиллы
.\install-windows.ps1  # или ./install-unix.sh

# 3. Перезапустите Claude Code
```

### Потеряли изменения

```bash
# Git хранит всё! Проверьте reflog
git reflog
git checkout <commit-hash>

# Восстановите файл из коммита
git show <commit-hash>:path/to/file > file
```

### GitHub отклоняет push

```bash
# Обновите локальную версию
git pull --rebase origin main

# Разрешите конфликты, затем
git push origin main

# Если всё равно не работает (ОПАСНО - перезапишет удалённую версию!)
git push origin main --force
```

---

**Держите эту шпаргалку под рукой! 📌**
