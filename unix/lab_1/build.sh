#!/bin/sh

if [ -z "$1" ]; then
    echo "Ошибка: не указан исходный файл"
    echo "Использование: $0 <файл>"
    exit 1  
fi

SRC="$1"

echo "Попытка сборки файла: $SRC"

if [ ! -f "$SRC" ]; then
    echo "Ошибка: файл '$SRC' не найден"
    exit 2 
fi

echo "Анализ файла: $SRC"

OUT=$(grep -i "^[[:space:]]*\(//\|/\*\|%\|#\)[[:space:]]*Output:" "$SRC" | head -1 | sed 's|.*Output:[[:space:]]*||')

if [ -z "$OUT" ]; then
    echo "Ошибка: не найден комментарий 'Output:' в файле '$SRC'"
    echo "Добавьте комментарий: Output: имя_файла"
    exit 3  
fi

echo "Найдено имя выходного файла: $OUT"

TMP_DIR=$(mktemp -d)

if [ ! -d "$TMP_DIR" ]; then
    echo "Ошибка: не удалось создать временный каталог"
    exit 4 
fi

exit_handler() {
    local rc=$?
    trap - EXIT
    rm -rf -- "$TMP_DIR"
    exit $rc
}

trap exit_handler EXIT INT TERM HUP QUIT PIPE

echo "Создан временный каталог: $TMP_DIR"

SRC_DIR=$(cd "$(dirname "$SRC")" && pwd)
SRC_NAME=$(basename "$SRC")

echo "Исходный файл находится в: $SRC_DIR"

cp "$SRC" "$TMP_DIR/"

cd "$TMP_DIR" || exit 4 

EXT="${SRC_NAME##*.}"

echo "Определено расширение: .$EXT"

case "$EXT" in
    c)
        echo "Компиляция C-программы..."
        cc -o "$OUT" "$SRC_NAME" 2> build.log
        BUILD_RC=$?
        ;;
    cpp|cxx|cc)
        echo "Компиляция C++ программы..."
        c++ -o "$OUT" "$SRC_NAME" 2> build.log
        BUILD_RC=$?
        ;;
    tex)
        echo "Компиляция TeX-документа..."
        pdflatex -interaction=nonstopmode -jobname="$OUT" "$SRC_NAME" > build.log 2>&1
        BUILD_RC=$?
        case "$OUT" in
            *.pdf) ;;
            *) OUT="$OUT.pdf" ;;
        esac
        ;;
    *)
        echo "Ошибка: неизвестный тип файла '.$EXT'"
        echo "Поддерживаются: .c, .cpp, .cxx, .cc, .tex"
        exit 5 
        ;;
esac

if [ "$BUILD_RC" -ne 0 ]; then
    echo "Ошибка: компиляция завершилась с кодом $BUILD_RC"
    echo "--- Лог сборки ---"
    cat build.log
    echo "------------------"
    exit 6 
fi

if [ ! -f "$OUT" ]; then
    echo "Ошибка: компилятор не создал выходной файл '$OUT'"
    exit 7 
fi

cp "$OUT" "$SRC_DIR/"

echo "Успешно! Файл '$OUT' создан рядом с исходным файлом: $SRC_DIR/$OUT"
