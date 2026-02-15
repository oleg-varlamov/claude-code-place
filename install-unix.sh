#!/bin/bash

# Claude Code Personal Marketplace - Unix Installer
# Работает на Linux и macOS

set -e

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
GRAY='\033[0;37m'
NC='\033[0m' # No Color

# Параметры (можно переопределить через переменные окружения)
REPO_PATH="${REPO_PATH:-$HOME/projects/claude-code-place}"
GITHUB_REPO="${GITHUB_REPO:-https://github.com/YOUR_USERNAME/claude-code-place.git}"

echo -e "${CYAN}=== Claude Code Personal Marketplace Installer ===${NC}"
echo ""

# Пути
CLAUDE_DIR="$HOME/.claude"
CLAUDE_SKILLS="$CLAUDE_DIR/skills"

# Создание директорий Claude если не существуют
if [ ! -d "$CLAUDE_DIR" ]; then
    echo -e "${YELLOW}Создание директории Claude Code: $CLAUDE_DIR${NC}"
    mkdir -p "$CLAUDE_DIR"
fi

if [ ! -d "$CLAUDE_SKILLS" ]; then
    echo -e "${YELLOW}Создание директории для скиллов: $CLAUDE_SKILLS${NC}"
    mkdir -p "$CLAUDE_SKILLS"
fi

# Клонирование или обновление репозитория
if [ ! -d "$REPO_PATH" ]; then
    echo -e "${GREEN}Клонирование репозитория в: $REPO_PATH${NC}"
    echo -e "${GRAY}Репозиторий: $GITHUB_REPO${NC}"

    # Создаем родительскую директорию если не существует
    PARENT_PATH=$(dirname "$REPO_PATH")
    mkdir -p "$PARENT_PATH"

    if ! git clone "$GITHUB_REPO" "$REPO_PATH"; then
        echo -e "${RED}ОШИБКА: Не удалось клонировать репозиторий!${NC}"
        echo -e "${YELLOW}Убедитесь, что Git установлен и URL репозитория правильный.${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}Репозиторий уже существует: $REPO_PATH${NC}"
    echo -e "${YELLOW}Обновление репозитория...${NC}"

    cd "$REPO_PATH"
    git pull origin main
    cd - > /dev/null
fi

# Список скиллов для установки
SKILLS=(
    "ddd-clean-architecture-and-solid"
)

echo ""
echo -e "${CYAN}Установка символических ссылок для скиллов...${NC}"

INSTALLED_COUNT=0
SKIPPED_COUNT=0
ERROR_COUNT=0

for skill in "${SKILLS[@]}"; do
    target="$REPO_PATH/skills/$skill"
    link="$CLAUDE_SKILLS/$skill"

    # Проверка существования исходной папки
    if [ ! -d "$target" ]; then
        echo -e "  ${YELLOW}[ПРОПУЩЕН] $skill - исходная папка не найдена${NC}"
        ((SKIPPED_COUNT++))
        continue
    fi

    # Проверка существования ссылки
    if [ -e "$link" ] || [ -L "$link" ]; then
        # Проверяем, является ли это символической ссылкой
        if [ -L "$link" ]; then
            echo -e "  ${GRAY}[СУЩЕСТВУЕТ] $skill - символическая ссылка уже создана${NC}"
            ((SKIPPED_COUNT++))
        else
            echo -e "  ${RED}[ОШИБКА] $skill - существует как обычная папка (не ссылка)${NC}"
            echo -e "           ${RED}Удалите или переименуйте: $link${NC}"
            ((ERROR_COUNT++))
        fi
        continue
    fi

    # Создание символической ссылки
    if ln -s "$target" "$link" 2>/dev/null; then
        echo -e "  ${GREEN}[УСТАНОВЛЕН] $skill${NC}"
        ((INSTALLED_COUNT++))
    else
        echo -e "  ${RED}[ОШИБКА] $skill - не удалось создать символическую ссылку${NC}"
        ((ERROR_COUNT++))
    fi
done

# Итоги
echo ""
echo -e "${CYAN}=== Итоги установки ===${NC}"
echo -e "${GREEN}Установлено: $INSTALLED_COUNT${NC}"
echo -e "${YELLOW}Пропущено: $SKIPPED_COUNT${NC}"
echo -e "${RED}Ошибок: $ERROR_COUNT${NC}"

if [ $INSTALLED_COUNT -gt 0 ]; then
    echo ""
    echo -e "${GREEN}УСПЕШНО! Скиллы установлены.${NC}"
    echo -e "${YELLOW}Перезапустите Claude Code для применения изменений.${NC}"
fi

if [ $ERROR_COUNT -gt 0 ]; then
    echo ""
    echo -e "${RED}Некоторые скиллы не удалось установить.${NC}"
    echo -e "${YELLOW}Проверьте сообщения об ошибках выше.${NC}"
fi

# Проверка установленных скиллов
echo ""
echo -e "${CYAN}=== Установленные скиллы в Claude Code ===${NC}"
for item in "$CLAUDE_SKILLS"/*; do
    if [ -L "$item" ]; then
        echo -e "  ${GREEN}↪ $(basename "$item")${NC}"
    elif [ -d "$item" ]; then
        echo -e "  ${GRAY}📁 $(basename "$item")${NC}"
    fi
done

echo ""
echo -e "${CYAN}Готово! 🎉${NC}"
