# Сборка образов Linux - OrangePi

Нужна работающая плата OrangePi с Debian. Доступ к плате по SSH есть

Перед началом синхронизации на плате выполнить `sudo systemctl enable orangepi-resize-filesystem` и
не выключать/перезагружать систему!! Тем самым после заливки образа и первого запуска будет расширен корневой раздел на весь диск.

На рабочей машине с Debian нужен прошлый образ системы без сжатия, 10+ Гб. В нашем случае есть образ на 32 гига с именем *Mindvybe-gold-full-card.img*.

1. Монтируем образ в папку ~/mnt/: `sudo ./mount_img.sh Mindvybe-gold-full-card.img ~/mnt-gold-full-card/`
```
mesh@nas ~ % sudo ./PiShrink/mount_img.sh Mindvybe-gold-full-card.img mnt-gold-full-card     
Настройка loop-устройства...
Разделы найдены: /dev/loop0p1 и /dev/loop0p2
Монтирование root-раздела (/dev/loop0p2) в mnt-gold-full-card...
Монтирование boot-раздела (/dev/loop0p1) в mnt-gold-full-card/boot...
✅ Всё смонтировано успешно:
  /dev/loop0p2 → mnt-gold-full-card
  /dev/loop0p1 → mnt-gold-full-card/boot
```
2. Синхронизация с образа с удаленной платой по сети, SSH: `sudo rsync -avz --delete --exclude /dev --exclude /proc --exclude /sys --exclude /run --exclude /mnt --exclude /media -e  "ssh -p 65522" root@ip-address:/ ~/mnt-gold-full-card/`. Запуск с --dry-run просто покажет список изменений без реального изменения.
Обратить внимание на завершающие `/` в путях.

3. После синхронизации получаем img абсолютно одинаковый с платой. Остаётся его только отмонтировать и сжать.
4. Отмонтирование: `sudo ./PiShrink/umount_img.sh Mindvybe-gold-full-card.img`:
```
mesh@nas ~ % sudo ./PiShrink/umount_img.sh Mindvybe-gold-full-card.img 
Найдено loop-устройство: /dev/loop0
Размонтирование /dev/loop0p1 с /mnt/main/users/mesh/mnt-gold-full-card/boot...
✓ /dev/loop0p1 размонтирован.
Размонтирование /dev/loop0p2 с /mnt/main/users/mesh/mnt-gold-full-card...
✓ /dev/loop0p2 размонтирован.
Отключение /dev/loop0...
✓ /dev/loop0 отключено.
```

5. Сжатие образа: `sudo ./PiShrink/pishrink.sh -svn Mindvybe-gold-full-card.img Mindvybe-gold-shrink.img`
```
pishrink.sh: Copying Mindvybe-gold-full-card-tst.img to Mindvybe-gold-shrink.img...
pishrink.sh: Gathering data
pishrink.sh: Found GPT partition table
Skipping autoexpanding process...
pishrink.sh: Checking filesystem
opi_root: 154907/1823248 files (0.1% non-contiguous), 1313986/7287296 blocks
resize2fs 1.47.0 (5-Feb-2023)
pishrink.sh: Shrinking filesystem
resize2fs 1.47.0 (5-Feb-2023)
Resizing the filesystem on /dev/loop0 to 1658850 (4k) blocks.
Begin pass 2 (max = 732810)
Relocating blocks             XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
Begin pass 3 (max = 223)
Scanning inode table          XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
Begin pass 4 (max = 11120)
Updating inode references     XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
The filesystem on /dev/loop0 is now 1658850 (4k) blocks long.

pishrink.sh: Zeroing any free space left
pishrink.sh: Zeroed 1.7G
pishrink.sh: Shrinking partition
pishrink.sh: Truncating image
pishrink.sh: Repair GPT table
Warning! Disk size is smaller than the main header indicates! Loading
secondary header from the last sector of the disk! You should use 'v' to
verify disk integrity, and perhaps options on the experts' menu to repair
the disk.
Caution: invalid backup GPT header, but valid main header; regenerating
backup header from main header.

Warning! Error 25 reading partition table for CRC check!
Warning! One or more CRCs don't match. You should repair the disk!
Main header: OK
Backup header: ERROR
Main partition table: OK
Backup partition table: ERROR

****************************************************************************
Caution: Found protective or hybrid MBR and corrupt GPT. Using GPT, but disk
verification and recovery are STRONGLY recommended.
****************************************************************************
Warning: The kernel is still using the old partition table.
The new table will be used at the next reboot or after you
run partprobe(8) or kpartx(8)
The operation has completed successfully.
pishrink.sh: Shrunk Mindvybe-gold-shrink.img from 30G to 7.4G
```
Последние Warning не страшны, это потеряна таблица разметки диска GPT и её восстановление.
