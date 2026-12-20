#!/usr/bin/env bash
# Скрипт поиска слов-анаграмм в текстовом файле (вариант 20).
# Авторы: Ходырев Н.С., Черныш М.Р. Лицензия: MIT.
set -u # Считать обращение к необъявленным переменным ошибкой.

# ANSI-коды цветов для подсветки вывода в терминале.
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RESET='\033[0m'

# Вывод справки по использованию и доступным флагам.
show_help() {
    echo -e "${YELLOW}Использование:${RESET} $0 [опции] <файл>"
    echo "  -h, --help     Показать справку"
    echo "  -a, --about    Информация о варианте, авторах и лицензии"
}

# Вывод метаданных проекта, авторов и лицензии.
show_about() {
    echo -e "${GREEN}Вариант 20. Слова-анаграммы${RESET}"
    echo "Поиск слов-анаграмм в файле и вывод найденных пар."
    echo "Авторы: Ходырев Н.С., Черныш М.Р. Лицензия: MIT."
}

# Строит канонический ключ слова: переводит в нижний регистр
# и сортирует символы по алфавиту (анаграммы получают одинаковый ключ).
canonical_key() {
    local word="${1,,}"
    local -a chars=()
    local i j tmp len=${#word}

    # Разбиваем слово на массив отдельных символов.
    for ((i = 0; i < len; i++)); do
        chars+=("${word:i:1}")
    done

    # Сортируем массив символов пузырьком.
    for ((i = 0; i < ${#chars[@]}; i++)); do
        for ((j = i + 1; j < ${#chars[@]}; j++)); do
            if [[ "${chars[i]}" > "${chars[j]}" ]]; then
                tmp="${chars[i]}"
                chars[i]="${chars[j]}"
                chars[j]="$tmp"
            fi
        done
    done

    # Склеиваем отсортированные символы обратно в строку-ключ.
    local IFS=''
    printf '%s' "${chars[*]}"
}

# Разбор аргументов командной строки.
file=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)
            show_help
            exit 0
            ;;
        -a|--about)
            show_about
            exit 0
            ;;
        -*)
            echo -e "${RED}Ошибка:${RESET} неизвестный параметр '$1'" >&2
            show_help
            exit 1
            ;;
        *)
            # Защита от передачи более одного входного файла.
            if [[ -n "$file" ]]; then
                echo -e "${RED}Ошибка:${RESET} ожидается только один входной файл" >&2
                show_help
                exit 1
            fi
            file="$1"
            ;;
    esac
    shift
done

# Проверяем, что путь к файлу передан.
if [[ -z "$file" ]]; then
    echo -e "${RED}Ошибка:${RESET} не указан входной файл" >&2
    show_help
    exit 1
fi

# Проверяем существование файла и права на чтение.
if [[ ! -f "$file" || ! -r "$file" ]]; then
    echo -e "${RED}Ошибка:${RESET} файл '$file' не существует или недоступен для чтения" >&2
    exit 1
fi

# Ассоциативные массивы: seen — защита от дублей слов, groups — слова по ключу-анаграмме.
declare -A seen=()
declare -A groups=()

# Читаем файл построчно и группируем нормализованные слова.
while IFS= read -r line || [[ -n "$line" ]]; do
    for raw in $line; do
        word="${raw,,}"
        word="${word//[^[:alpha:]]/}"
        [[ ${#word} -lt 2 ]] && continue
        [[ -n "${seen[$word]:-}" ]] && continue
        seen["$word"]=1

        key="$(canonical_key "$word")"
        if [[ -z "${groups[$key]:-}" ]]; then
            groups["$key"]="$word"
        else
            groups["$key"]+=" $word"
        fi
    done
done < "$file"

# Перебираем группы и печатаем все уникальные пары слов с одинаковым ключом.
found=0
for key in "${!groups[@]}"; do
    read -r -a words <<< "${groups[$key]}"
    if (( ${#words[@]} >= 2 )); then
        for ((i = 0; i < ${#words[@]}; i++)); do
            for ((j = i + 1; j < ${#words[@]}; j++)); do
                echo -e "${GREEN}${words[i]} ${words[j]}${RESET}"
                found=1
            done
        done
    fi
done

# Если ни одной пары не нашлось, сообщаем об этом.
if (( found == 0 )); then
    echo -e "${YELLOW}Анаграммы не найдены.${RESET}"
fi
