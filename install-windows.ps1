# Claude Code Personal Marketplace - Windows Installer
# Запустите этот скрипт от имени администратора

param(
    [string]$RepoPath = "D:\github\claude-code-place",
    [string]$GitHubRepo = "https://github.com/YOUR_USERNAME/claude-code-place.git"
)

Write-Host "=== Claude Code Personal Marketplace Installer ===" -ForegroundColor Cyan
Write-Host ""

# Проверка прав администратора
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "ОШИБКА: Этот скрипт требует прав администратора!" -ForegroundColor Red
    Write-Host "Запустите PowerShell от имени администратора и попробуйте снова." -ForegroundColor Yellow
    exit 1
}

# Пути
$claudeDir = "$env:USERPROFILE\.claude"
$claudeSkills = "$claudeDir\skills"

# Создание директорий Claude если не существуют
if (-not (Test-Path $claudeDir)) {
    Write-Host "Создание директории Claude Code: $claudeDir" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $claudeDir -Force | Out-Null
}

if (-not (Test-Path $claudeSkills)) {
    Write-Host "Создание директории для скиллов: $claudeSkills" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $claudeSkills -Force | Out-Null
}

# Клонирование или обновление репозитория
if (-not (Test-Path $RepoPath)) {
    Write-Host "Клонирование репозитория в: $RepoPath" -ForegroundColor Green
    Write-Host "Репозиторий: $GitHubRepo" -ForegroundColor Gray

    $parentPath = Split-Path -Parent $RepoPath
    if (-not (Test-Path $parentPath)) {
        New-Item -ItemType Directory -Path $parentPath -Force | Out-Null
    }

    git clone $GitHubRepo $RepoPath

    if ($LASTEXITCODE -ne 0) {
        Write-Host "ОШИБКА: Не удалось клонировать репозиторий!" -ForegroundColor Red
        Write-Host "Убедитесь, что Git установлен и URL репозитория правильный." -ForegroundColor Yellow
        exit 1
    }
} else {
    Write-Host "Репозиторий уже существует: $RepoPath" -ForegroundColor Green
    Write-Host "Обновление репозитория..." -ForegroundColor Yellow

    Push-Location $RepoPath
    git pull origin main
    Pop-Location
}

# Список скиллов для установки
$skills = @(
    "ddd-clean-architecture-and-solid"
)

Write-Host ""
Write-Host "Установка символических ссылок для скиллов..." -ForegroundColor Cyan

$installedCount = 0
$skippedCount = 0
$errorCount = 0

foreach ($skill in $skills) {
    $target = Join-Path $RepoPath "skills\$skill"
    $link = Join-Path $claudeSkills $skill

    # Проверка существования исходной папки
    if (-not (Test-Path $target)) {
        Write-Host "  [ПРОПУЩЕН] $skill - исходная папка не найдена" -ForegroundColor Yellow
        $skippedCount++
        continue
    }

    # Проверка существования ссылки
    if (Test-Path $link) {
        # Проверяем, является ли это символической ссылкой
        $item = Get-Item $link
        if ($item.LinkType -eq "SymbolicLink") {
            Write-Host "  [СУЩЕСТВУЕТ] $skill - символическая ссылка уже создана" -ForegroundColor Gray
            $skippedCount++
        } else {
            Write-Host "  [ОШИБКА] $skill - существует как обычная папка (не ссылка)" -ForegroundColor Red
            Write-Host "           Удалите или переименуйте: $link" -ForegroundColor Red
            $errorCount++
        }
        continue
    }

    # Создание символической ссылки
    try {
        New-Item -ItemType SymbolicLink -Path $link -Target $target -ErrorAction Stop | Out-Null
        Write-Host "  [УСТАНОВЛЕН] $skill" -ForegroundColor Green
        $installedCount++
    } catch {
        Write-Host "  [ОШИБКА] $skill - $_" -ForegroundColor Red
        $errorCount++
    }
}

# Итоги
Write-Host ""
Write-Host "=== Итоги установки ===" -ForegroundColor Cyan
Write-Host "Установлено: $installedCount" -ForegroundColor Green
Write-Host "Пропущено: $skippedCount" -ForegroundColor Yellow
Write-Host "Ошибок: $errorCount" -ForegroundColor Red

if ($installedCount -gt 0) {
    Write-Host ""
    Write-Host "УСПЕШНО! Скиллы установлены." -ForegroundColor Green
    Write-Host "Перезапустите Claude Code для применения изменений." -ForegroundColor Yellow
}

if ($errorCount -gt 0) {
    Write-Host ""
    Write-Host "Некоторые скиллы не удалось установить." -ForegroundColor Red
    Write-Host "Проверьте сообщения об ошибках выше." -ForegroundColor Yellow
}

# Проверка установленных скиллов
Write-Host ""
Write-Host "=== Установленные скиллы в Claude Code ===" -ForegroundColor Cyan
Get-ChildItem -Path $claudeSkills -Name | ForEach-Object {
    $item = Get-Item (Join-Path $claudeSkills $_)
    if ($item.LinkType -eq "SymbolicLink") {
        Write-Host "  ↪ $_" -ForegroundColor Green
    } else {
        Write-Host "  📁 $_" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "Готово! 🎉" -ForegroundColor Cyan
