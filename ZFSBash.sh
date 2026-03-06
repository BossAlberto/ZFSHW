#!/bin/bash
set -e  # Прерывать выполнение при ошибке

# Проверка root
if [[ $EUID -ne 0 ]]; then
    echo "Ошибка: скрипт должен запускаться от root" >&2
    exit 1
fi

echo "=== Установка ZFS ==="
apt update
apt install -y zfsutils-linux

# Проверка наличия дополнительных дисков (sdb-sdi)
for disk in /dev/sdb /dev/sdc /dev/sdd /dev/sde /dev/sdf /dev/sdg /dev/sdh /dev/sdi; do
    if [ ! -b "$disk" ]; then
        echo "Ошибка: диск $disk не найден. Убедитесь, что в системе есть 8 дисков по 512 МБ." >&2
        exit 1
    fi
done

echo "=== Очистка предыдущих пулов (если существуют) ==="
for pool in otus1 otus2 otus3 otus4 otus; do
    if zpool list "$pool" &>/dev/null; then
        zpool destroy "$pool"
        echo "Пул $pool удалён"
    fi
done

echo "=== Создание 4 пулов в режиме mirror ==="
zpool create otus1 mirror /dev/sdb /dev/sdc
zpool create otus2 mirror /dev/sdd /dev/sde
zpool create otus3 mirror /dev/sdf /dev/sdg
zpool create otus4 mirror /dev/sdh /dev/sdi

echo "=== Установка разных алгоритмов сжатия ==="
zfs set compression=lzjb otus1
zfs set compression=lz4 otus2
zfs set compression=gzip-9 otus3
zfs set compression=zle otus4

echo "=== Проверка установленных методов сжатия ==="
zfs get compression otus1 otus2 otus3 otus4

echo "=== Скачивание тестового файла во все пулы ==="
for i in {1..4}; do
    wget -q -P /otus$i https://gutenberg.org/cache/epub/2600/pg2600.converter.log
done

echo "=== Размеры файлов в пулах ==="
ls -lh /otus*/pg2600.converter.log

echo "=== Коэффициенты сжатия ==="
zfs get compressratio otus1 otus2 otus3 otus4 | grep -v ref

echo "=== Часть 2: импорт пула из предоставленного архива ==="
cd /root
wget -q -O archive.tar.gz --no-check-certificate 'https://drive.usercontent.google.com/download?id=1MvrcEp-WgAQe57aDEzxSRalPAwbNN1Bb&export=download'
tar -xzf archive.tar.gz

echo "=== Информация о пуле для импорта ==="
zpool import -d zpoolexport/

# Если пул otus уже существует (например, остался от предыдущих шагов), удалим его
if zpool list otus &>/dev/null; then
    zpool destroy otus
fi

echo "=== Импорт пула с именем otus ==="
zpool import -d zpoolexport/ otus

echo "=== Определение параметров импортированного пула ==="
zpool get size otus
zfs get available otus
zfs get readonly otus
zfs get recordsize otus
zfs get compression otus
zfs get checksum otus

echo "=== Часть 3: восстановление снапшота и поиск секретного сообщения ==="
cd /root
wget -q -O otus_task2.file --no-check-certificate 'https://drive.usercontent.google.com/download?id=1wgxjih8YZ-cqLqaZVa0lA3h3Y029c3oI&export=download'

echo "=== Восстановление файловой системы из снапшота ==="
zfs receive otus/test@today < otus_task2.file

echo "=== Поиск файла secret_message ==="
secret_file=$(find /otus/test -name "secret_message" 2>/dev/null | head -n1)
if [[ -f "$secret_file" ]]; then
    echo "Секретное сообщение найдено в: $secret_file"
    echo "Содержимое:"
    cat "$secret_file"
else
    echo "Файл secret_message не найден!"
    exit 1
fi

echo "=== Домашнее задание успешно выполнено ==="