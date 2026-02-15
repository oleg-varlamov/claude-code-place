# Инструкция по установке и настройке

## 🎯 Цель

Настроить Claude Code для использования скиллов и плагинов из этого репозитория на любой машине (домашней или рабочей).

## 📋 Предварительные требования

- Установленный Claude Code
- Git
- Права администратора (для создания символических ссылок в Windows)

## 🚀 Пошаговая установка

### Шаг 1: Клонирование репозитория

#### На домашней машине:

```bash
# Выберите удобное место для репозитория
cd ~/projects  # Linux/macOS
# или
cd D:\github   # Windows

# Клонируйте репозиторий
git clone https://github.com/YOUR_USERNAME/claude-code-place.git
cd claude-code-place
```

#### На рабочей машине:

Повторите те же команды.

### Шаг 2: Установка скиллов

#### Windows (PowerShell от администратора)

```powershell
# Перейдите в директорию скиллов Claude
cd $env:USERPROFILE\.claude\skills

# Создайте символическую ссылку на скилл
New-Item -ItemType SymbolicLink -Path "ddd-clean-architecture-and-solid" `
  -Target "D:\github\claude-code-place\skills\ddd-clean-architecture-and-solid"

# Проверьте создание ссылки
Get-ChildItem -Path . -Name
```

#### Linux/macOS

```bash
# Перейдите в директорию скиллов Claude
cd ~/.claude/skills

# Создайте символическую ссылку на скилл
ln -s ~/projects/claude-code-place/skills/ddd-clean-architecture-and-solid \
  ddd-clean-architecture-and-solid

# Проверьте создание ссылки
ls -la
```

### Шаг 3: Проверка установки

1. Запустите Claude Code
2. В чате введите: `/help` или просто начните диалог
3. Упомяните скилл: `@skills/ddd-clean-architecture-and-solid`
4. Claude должен распознать и применить скилл

### Шаг 4: (Опционально) Автоматизация установки

#### Создайте скрипт установки для Windows

Создайте файл `install-windows.ps1`:

```powershell
# install-windows.ps1
$repo_path = "D:\github\claude-code-place"
$claude_skills = "$env:USERPROFILE\.claude\skills"

# Проверка существования репозитория
if (-not (Test-Path $repo_path)) {
    Write-Host "Клонирование репозитория..."
    git clone https://github.com/YOUR_USERNAME/claude-code-place.git $repo_path
}

# Создание символических ссылок
Write-Host "Создание символических ссылок для скиллов..."

$skills = @(
    "ddd-clean-architecture-and-solid"
)

foreach ($skill in $skills) {
    $target = Join-Path $repo_path "skills\$skill"
    $link = Join-Path $claude_skills $skill

    if (Test-Path $link) {
        Write-Host "Ссылка уже существует: $skill"
    } else {
        New-Item -ItemType SymbolicLink -Path $link -Target $target
        Write-Host "Создана ссылка: $skill"
    }
}

Write-Host "Готово! Перезапустите Claude Code."
```

Запуск:
```powershell
# Запустите PowerShell от администратора
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
.\install-windows.ps1
```

#### Создайте скрипт установки для Linux/macOS

Создайте файл `install-unix.sh`:

```bash
#!/bin/bash

REPO_PATH="$HOME/projects/claude-code-place"
CLAUDE_SKILLS="$HOME/.claude/skills"

# Проверка существования репозитория
if [ ! -d "$REPO_PATH" ]; then
    echo "Клонирование репозитория..."
    git clone https://github.com/YOUR_USERNAME/claude-code-place.git "$REPO_PATH"
fi

# Создание символических ссылок
echo "Создание символических ссылок для скиллов..."

SKILLS=(
    "ddd-clean-architecture-and-solid"
)

mkdir -p "$CLAUDE_SKILLS"

for skill in "${SKILLS[@]}"; do
    target="$REPO_PATH/skills/$skill"
    link="$CLAUDE_SKILLS/$skill"

    if [ -L "$link" ]; then
        echo "Ссылка уже существует: $skill"
    else
        ln -s "$target" "$link"
        echo "Создана ссылка: $skill"
    fi
done

echo "Готово! Перезапустите Claude Code."
```

Запуск:
```bash
chmod +x install-unix.sh
./install-unix.sh
```

## 🔄 Обновление скиллов

Благодаря использованию символических ссылок, обновление максимально просто:

```bash
cd /path/to/claude-code-place
git pull origin main
```

Claude Code автоматически увидит обновления при следующем запуске.

## 🛠️ Альтернативный метод: без символических ссылок

Если по каким-то причинам символические ссылки не работают:

### Копирование скиллов

```bash
# Windows
xcopy /E /I "D:\github\claude-code-place\skills\ddd-clean-architecture-and-solid" ^
  "%USERPROFILE%\.claude\skills\ddd-clean-architecture-and-solid"

# Linux/macOS
cp -r ~/projects/claude-code-place/skills/ddd-clean-architecture-and-solid \
  ~/.claude/skills/
```

### Скрипт синхронизации

Создайте `sync-skills.sh` (Linux/macOS) или `sync-skills.ps1` (Windows):

```bash
#!/bin/bash
rsync -av --delete \
  ~/projects/claude-code-place/skills/ \
  ~/.claude/skills/
```

```powershell
# PowerShell
robocopy "D:\github\claude-code-place\skills" "$env:USERPROFILE\.claude\skills" /MIR
```

Запускайте после каждого `git pull`.

## 🔍 Диагностика проблем

### Скилл не отображается в Claude Code

1. **Проверьте пути:**
   ```bash
   # Windows
   Get-ChildItem -Path $env:USERPROFILE\.claude\skills

   # Linux/macOS
   ls -la ~/.claude/skills
   ```

2. **Проверьте структуру скилла:**
   - Должен быть файл `SKILL.md`
   - В начале файла должен быть YAML frontmatter:
     ```yaml
     ---
     name: skill-name
     description: Description
     ---
     ```

3. **Перезапустите Claude Code**

### Символическая ссылка не создается

**Windows:**
- Запустите PowerShell от администратора
- Включите Developer Mode в настройках Windows

**Linux/macOS:**
- Проверьте права доступа к директориям
- Используйте полные пути, а не относительные

### Git pull не работает

```bash
# Проверьте статус репозитория
git status

# Отмените локальные изменения
git reset --hard origin/main

# Попробуйте снова
git pull
```

## 📚 Дополнительные настройки

### Настройка .gitignore

Убедитесь, что в репозитории есть `.gitignore`:

```gitignore
# OS
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/

# Claude temp files
*.tmp
.claude-temp/

# Node modules (если используются)
node_modules/

# Личные настройки (не для шаринга)
.env
.env.local
```

### Настройка Git для обеих машин

```bash
# Настройте Git credentials
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Настройте SSH ключи для GitHub (рекомендуется)
ssh-keygen -t ed25519 -C "your.email@example.com"
# Добавьте публичный ключ в GitHub Settings -> SSH Keys
```

## 🎓 Лучшие практики

1. **Всегда используйте ветки для экспериментов:**
   ```bash
   git checkout -b feature/new-skill
   # ... работа ...
   git checkout main
   git merge feature/new-skill
   ```

2. **Синхронизируйте изменения регулярно:**
   ```bash
   # Утром на работе
   cd /path/to/claude-code-place && git pull

   # Вечером дома
   cd /path/to/claude-code-place && git pull
   ```

3. **Делайте осмысленные коммиты:**
   ```bash
   git add skills/new-skill/
   git commit -m "feat: add skill for API documentation generation"
   git push origin main
   ```

## 🆘 Помощь

Если что-то не работает:

1. Проверьте логи Claude Code
2. Убедитесь, что версия Claude Code актуальна
3. Создайте issue в репозитории с описанием проблемы

---

**Готово! Теперь ваши скиллы синхронизированы между всеми машинами.**
