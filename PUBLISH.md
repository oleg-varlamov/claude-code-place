# 📤 Публикация marketplace на GitHub

## Шаг 1: Создайте репозиторий на GitHub

1. Перейдите на [github.com](https://github.com)
2. Нажмите на **"+"** → **"New repository"**
3. Заполните:
   - **Repository name:** `claude-code-place` (или любое другое имя)
   - **Description:** "Personal Claude Code marketplace with skills and plugins"
   - **Visibility:**
     - ✅ **Private** - если хотите использовать только для себя
     - ✅ **Public** - если хотите поделиться с сообществом
   - **Initialize this repository:** Не выбирайте ничего (у нас уже есть локальный репозиторий)
4. Нажмите **"Create repository"**

## Шаг 2: Подключите локальный репозиторий к GitHub

### Вариант A: HTTPS (проще для начала)

```bash
cd D:\github\claude-code-place  # Windows
# или
cd ~/projects/claude-code-place  # Linux/macOS

# Добавьте remote
git remote add origin https://github.com/YOUR_USERNAME/claude-code-place.git

# Переименуйте ветку в main (если нужно)
git branch -M main

# Запушьте код
git push -u origin main
```

При первом push вас попросят авторизоваться. Используйте **Personal Access Token** вместо пароля:

1. GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)
2. Generate new token (classic)
3. Выберите scope: `repo` (Full control of private repositories)
4. Скопируйте токен и используйте его вместо пароля

### Вариант B: SSH (рекомендуется для постоянного использования)

#### 1. Создайте SSH ключ (если его нет)

```bash
# Проверьте наличие ключа
ls -la ~/.ssh

# Создайте новый ключ
ssh-keygen -t ed25519 -C "your.email@example.com"

# Нажмите Enter для сохранения в ~/.ssh/id_ed25519
# Введите пароль (можно оставить пустым для удобства)
```

#### 2. Добавьте SSH ключ в ssh-agent

**Windows (PowerShell):**
```powershell
# Запустите ssh-agent
Start-Service ssh-agent

# Добавьте ключ
ssh-add $env:USERPROFILE\.ssh\id_ed25519
```

**Linux/macOS:**
```bash
# Запустите ssh-agent
eval "$(ssh-agent -s)"

# Добавьте ключ
ssh-add ~/.ssh/id_ed25519
```

#### 3. Добавьте SSH ключ в GitHub

```bash
# Скопируйте публичный ключ в буфер обмена

# Windows
type $env:USERPROFILE\.ssh\id_ed25519.pub | clip

# macOS
pbcopy < ~/.ssh/id_ed25519.pub

# Linux
cat ~/.ssh/id_ed25519.pub | xclip -selection clipboard
# или просто выведите и скопируйте вручную
cat ~/.ssh/id_ed25519.pub
```

Затем:
1. GitHub → Settings → SSH and GPG keys → New SSH key
2. Title: "My Work Laptop" или "Home PC"
3. Key: Вставьте скопированный ключ
4. Add SSH key

#### 4. Подключите репозиторий по SSH

```bash
cd D:\github\claude-code-place  # Windows
# или
cd ~/projects/claude-code-place  # Linux/macOS

# Добавьте remote
git remote add origin git@github.com:YOUR_USERNAME/claude-code-place.git

# Переименуйте ветку в main (если нужно)
git branch -M main

# Запушьте код
git push -u origin main
```

## Шаг 3: Проверьте публикацию

Откройте в браузере:
```
https://github.com/YOUR_USERNAME/claude-code-place
```

Вы должны увидеть:
- ✅ README.md с описанием
- ✅ Папки `skills/` и `plugins/`
- ✅ Скрипты установки
- ✅ Документацию

## Шаг 4: Настройте вторую машину

### На рабочей машине (или домашней - второй)

```bash
# Клонируйте репозиторий
git clone https://github.com/YOUR_USERNAME/claude-code-place.git

# Windows
cd claude-code-place
.\install-windows.ps1

# Linux/macOS
cd claude-code-place
chmod +x install-unix.sh
./install-unix.sh
```

## Шаг 5: Workflow для ежедневной работы

### Утром (начало работы)

```bash
cd /path/to/claude-code-place
git pull origin main
```

### Вечером (конец работы, если что-то изменили)

```bash
cd /path/to/claude-code-place

# Проверьте изменения
git status

# Добавьте изменённые файлы
git add .

# Создайте коммит
git commit -m "feat: add new skill for API testing"

# Запушьте на GitHub
git push origin main
```

### На второй машине (следующий день)

```bash
cd /path/to/claude-code-place
git pull origin main
# Изменения автоматически применятся через символические ссылки
```

## Шаг 6: (Опционально) Настройте автоматическую синхронизацию

### Windows Task Scheduler

Создайте `sync-marketplace.ps1`:

```powershell
# sync-marketplace.ps1
Set-Location "D:\github\claude-code-place"
git pull origin main

# Логируем результат
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path "sync.log" -Value "$timestamp - Synced marketplace"
```

Создайте задачу в Task Scheduler:
- Trigger: При входе в систему
- Action: `powershell.exe -File "D:\github\claude-code-place\sync-marketplace.ps1"`

### Linux/macOS cron

```bash
# Откройте crontab
crontab -e

# Добавьте строку (синхронизация каждый час)
0 * * * * cd ~/projects/claude-code-place && git pull origin main >> ~/claude-sync.log 2>&1
```

## Шаг 7: (Опционально) Добавьте GitHub Actions для CI/CD

Создайте `.github/workflows/validate.yml`:

```yaml
name: Validate Skills

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Check SKILL.md files exist
        run: |
          for skill_dir in skills/*/; do
            if [ ! -f "${skill_dir}SKILL.md" ]; then
              echo "Missing SKILL.md in ${skill_dir}"
              exit 1
            fi
          done

      - name: Validate YAML frontmatter
        run: |
          for skill_file in skills/*/SKILL.md; do
            if ! head -n 5 "$skill_file" | grep -q "^---$"; then
              echo "Invalid frontmatter in ${skill_file}"
              exit 1
            fi
          done

      - name: Check for broken links in README
        uses: gaurav-nelson/github-action-markdown-link-check@v1
        with:
          use-quiet-mode: 'yes'

      - name: Summary
        run: |
          echo "✅ All skills validated successfully"
```

Создайте директорию и файл:

```bash
mkdir -p .github/workflows
# Скопируйте содержимое выше в .github/workflows/validate.yml
```

Закоммитьте и запушьте:

```bash
git add .github/
git commit -m "ci: add GitHub Actions validation"
git push origin main
```

## Полезные команды Git

### Просмотр истории

```bash
# Посмотреть историю коммитов
git log --oneline --graph

# Посмотреть изменения в последнем коммите
git show
```

### Откат изменений

```bash
# Отменить незакоммиченные изменения
git restore <file>

# Вернуться к предыдущему коммиту (создаст новый коммит)
git revert HEAD

# Сбросить к определённому коммиту (ОПАСНО!)
git reset --hard <commit-hash>
```

### Ветки

```bash
# Создать новую ветку для экспериментов
git checkout -b feature/new-skill

# Вернуться в main
git checkout main

# Слить изменения из ветки
git merge feature/new-skill

# Удалить ветку
git branch -d feature/new-skill
```

### Разрешение конфликтов

```bash
# Если git pull создал конфликты:
# 1. Откройте конфликтные файлы
# 2. Найдите маркеры <<<<<<< ======= >>>>>>>
# 3. Разрешите конфликты вручную
# 4. Добавьте файлы
git add <resolved-files>

# 5. Завершите merge
git commit
```

## Troubleshooting

### Ошибка: "remote origin already exists"

```bash
# Удалите существующий remote
git remote remove origin

# Добавьте заново
git remote add origin <URL>
```

### Ошибка: "Permission denied (publickey)"

```bash
# Проверьте SSH ключ
ssh -T git@github.com

# Должно вывести: "Hi USERNAME! You've successfully authenticated..."
```

### Ошибка: "Updates were rejected"

```bash
# Сначала получите изменения с GitHub
git pull origin main --rebase

# Затем запушьте
git push origin main
```

### Большие файлы случайно закоммичены

```bash
# Удалите файл из истории (требует force push)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch path/to/large/file" \
  --prune-empty --tag-name-filter cat -- --all

git push origin --force --all
```

## Безопасность

### Не коммитьте:
- ❌ Пароли и токены
- ❌ API ключи
- ❌ Приватные SSH ключи
- ❌ `.env` файлы с секретами
- ❌ Базы данных

### Проверьте `.gitignore`:

Убедитесь, что эти файлы игнорируются:
```gitignore
.env
.env.local
*.key
*.pem
secrets/
```

### Если случайно закоммитили секреты:

1. **Немедленно отзовите** скомпрометированные токены/ключи
2. Удалите из истории Git (см. выше)
3. Сгенерируйте новые секреты

## Готово! 🎉

Теперь ваш marketplace:
- ✅ Опубликован на GitHub
- ✅ Доступен с любой машины
- ✅ Версионируется
- ✅ Синхронизируется автоматически

**Используйте и наслаждайтесь!**
