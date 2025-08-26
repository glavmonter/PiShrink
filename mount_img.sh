#!/usr/bin/env bash

usage() {
    echo "Usage: $0 <image_file> <mount_point>"
    echo
    echo "Required arguments:"
    echo "  image_file   Image file"
    echo "  mount_point  Mount point"
    exit 1
}

cleanup() {
    echo "Очистка..."
    [[ -n "$BOOT_MOUNTED" ]] && umount "$MOUNT_POINT/boot" 2>/dev/null || true
    [[ -n "$ROOT_MOUNTED" ]] && umount "$MOUNT_POINT" 2>/dev/null || true
    [[ -n "$LOOP_DEV" ]] && losetup -d "$LOOP_DEV" 2>/dev/null || true
}
trap cleanup EXIT

if [[ $# -ne 2 ]]; then
    usage
fi

IMG_FILE="$1"
MOUNT_POINT="$2"

# Проверка аргументов
[[ -z "$IMG_FILE" || -z "$MOUNT_POINT" ]] && usage
[[ ! -f "$IMG_FILE" ]] && echo "Ошибка: файл '$IMG_FILE' не существует." && exit 1
[[ ! -d "$MOUNT_POINT" ]] && echo "Ошибка: папка '$MOUNT_POINT' не существует." && exit 1
[[ "$(ls -A "$MOUNT_POINT")" ]] && echo "Ошибка: папка '$MOUNT_POINT' не пуста." && exit 1


# Настройка loop-устройства
echo "Настройка loop-устройства..."
LOOP_DEV=$(losetup -fP --show "$IMG_FILE")
PART1="${LOOP_DEV}p1"
PART2="${LOOP_DEV}p2"

for try in {1..10}; do
    if [[ -e "$PART1" && -e "$PART2" ]]; then
        break
    fi
    sleep 0.2
done

# Проверка разделов
if [[ ! -e "$PART1" || ! -e "$PART2" ]]; then
    echo "Ошибка: отсутствуют $PART1 или $PART2"
    exit 1
fi
echo "Разделы найдены: $PART1 и $PART2"

# Монтируем root (PART2)
echo "Монтирование root-раздела ($PART2) в $MOUNT_POINT..."
mount "$PART2" "$MOUNT_POINT"
ROOT_MOUNTED=1

# Проверка boot-папки
BOOT_DIR="$MOUNT_POINT/boot"
if [[ ! -d "$BOOT_DIR" ]]; then
    echo "Ошибка: папка boot не найдена в $MOUNT_POINT"
    exit 1
fi

if [[ "$(ls -A "$BOOT_DIR")" ]]; then
    echo "Ошибка: папка $BOOT_DIR не пуста"
    exit 1
fi

# Монтируем boot (PART1)
echo "Монтирование boot-раздела ($PART1) в $BOOT_DIR..."
mount "$PART1" "$BOOT_DIR"
BOOT_MOUNTED=1

# Отключаем trap после успешного завершения
trap - EXIT
echo "✅ Всё смонтировано успешно:"
echo "  $PART2 → ${MOUNT_POINT}"
echo "  $PART1 → ${MOUNT_POINT}/boot"

exit 0
