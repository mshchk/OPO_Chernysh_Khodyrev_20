#!/usr/bin/env bash
set -u

RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RESET='\033[0m'

show_help() {
    echo -e "${YELLOW}Использование:${RESET} $0 [опции] <файл>"
    echo "  -h, --help     Показать справку"
    echo "  -a, --about    Информация о варианте, авторах и лицензии"
}

show_about() {
    echo -e "${GREEN}Вариант 20. Слова-анаграммы${RESET}"
    echo "Поиск слов-анаграмм в файле и вывод найденных пар."
    echo "Авторы: Ходырев Н.С., Черныш М.Р. Лицензия: MIT."
}

canonical_key() {
    local word="${1,,}"
    local -a chars=()
    local i j tmp len=${#word}

    for ((i = 0; i < len; i++)); do
        chars+=("${word:i:1}")
    done

    for ((i = 0; i < ${#chars[@]}; i++)); do
        for ((j = i + 1; j < ${#chars[@]}; j++)); do
            if [[ "${chars[i]}" > "${chars[j]}" ]]; then
                tmp="${chars[i]}"
                chars[i]="${chars[j]}"
                chars[j]="$tmp"
            fi
        done
    done

    local IFS=''
    printf '%s' "${chars[*]}"
}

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

if [[ -z "$file" ]]; then
    echo -e "${RED}Ошибка:${RESET} не указан входной файл" >&2
    show_help
    exit 1
fi

if [[ ! -f "$file" || ! -r "$file" ]]; then
    echo -e "${RED}Ошибка:${RESET} файл '$file' не существует или недоступен для чтения" >&2
    exit 1
fi

declare -A seen=()
declare -A groups=()

while IFS= read -r line; do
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

if (( found == 0 )); then
    echo -e "${YELLOW}Анаграммы не найдены.${RESET}"
fi
