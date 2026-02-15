# 🚀 Быстрый старт

## За 2 минуты до работы

### Windows

```powershell
# 1. Откройте PowerShell от администратора
# 2. Перейдите в директорию с репозиторием
cd D:\github\claude-code-place

# 3. Запустите установку
.\install-windows.ps1

# 4. Перезапустите Claude Code
```

### Linux/macOS

```bash
# 1. Откройте терминал
# 2. Перейдите в директорию с репозиторием
cd ~/projects/claude-code-place

# 3. Сделайте скрипт исполняемым и запустите
chmod +x install-unix.sh
./install-unix.sh

# 4. Перезапустите Claude Code
```

## Проверка установки

Откройте Claude Code и попробуйте:

```
@skills/ddd-clean-architecture-and-solid

Создай простой калькулятор с методом Add
```

Если Claude ответил и применил TDD подход - всё работает! ✅

## Синхронизация между машинами

### На первой машине (например, домашней):

```bash
# Создайте GitHub репозиторий и запушьте код
cd /path/to/claude-code-place
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/claude-code-place.git
git push -u origin main
```

### На второй машине (например, рабочей):

```bash
# Клонируйте репозиторий
git clone https://github.com/YOUR_USERNAME/claude-code-place.git

# Запустите установку
cd claude-code-place
# Windows: .\install-windows.ps1
# Linux/macOS: ./install-unix.sh
```

## Обновление

```bash
cd /path/to/claude-code-place
git pull
# Символические ссылки автоматически обновятся
# Перезапустите Claude Code
```

## Что дальше?

- 📖 Читайте [README.md](README.md) для полного понимания
- 🛠️ Смотрите [SETUP.md](SETUP.md) для детальной установки
- 📚 Изучите [USAGE.md](USAGE.md) для примеров использования

---

**Готово! Теперь ваши скиллы синхронизированы между всеми машинами.** 🎉
