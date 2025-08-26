#!/bin/bash

set -e

IMG_FILE="$1"

if [[ -z "$IMG_FILE" ]]; then
    echo "Ошибка: укажите файл образа как аргумент."
    echo "Пример: $0 disk.img"
    exit 1
fi

if [[ ! -f "$IMG_FILE" ]]; then
    echo "Ошибка: файл '$IMG_FILE' не существует."
    exit 1
fi

# Получаем loop-устройство, связанное с образом
LOOP_DEV=$(losetup -j "$IMG_FILE" | awk -F: '{print $1}')

if [[ -z "$LOOP_DEV" ]]; then
    echo "Ошибка: файл '$IMG_FILE' не подключён к loop-устройству."
    exit 1
fi

echo "Найдено loop-устройство: $LOOP_DEV"

PART1="${LOOP_DEV}p1"
PART2="${LOOP_DEV}p2"

# Функция размонтирования, если смонтировано
unmount_if_mounted() {
    local dev="$1"
    local mountpoint

    if mountpoint=$(findmnt -n -o TARGET "$dev" 2>/dev/null); then
        echo "Размонтирование $dev с $mountpoint..."
        umount "$dev" && echo "✓ $dev размонтирован."
    else
        echo "✗ $dev не смонтирован — пропущено."
    fi
}

# Размонтируем оба раздела
unmount_if_mounted "$PART1"
unmount_if_mounted "$PART2"

# Удаляем loop-устройство
echo "Отключение $LOOP_DEV..."
losetup -d "$LOOP_DEV" && echo "✓ $LOOP_DEV отключено."

echo "✅ Готово."
