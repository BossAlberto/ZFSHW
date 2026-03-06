Домашняя работе по теме "Работа с ZFS"
Задание:
Определить алгоритм с наилучшим сжатием:
определить, какие алгоритмы сжатия поддерживает zfs (gzip, zle, lzjb, lz4);
создать 4 файловых системы, на каждой применить свой алгоритм сжатия;
для сжатия использовать либо текстовый файл, либо группу файлов.
Определить настройки пула.
С помощью команды zfs import собрать pool ZFS.
Командами zfs определить настройки:
размер хранилища;
тип pool;
значение recordsize;
какое сжатие используется;
какая контрольная сумма используется.
Работа со снапшотами:
скопировать файл из удаленной директории;
восстановить файл локально. zfs receive;
найти зашифрованное сообщение в файле secret_message.
Для выпоолнения буду исполтзовать ВМ Virtual Box с Ubuntu 24.04 с 8 виртуальными дисками по 512 Мб:
Проверяем диски, которые есть в ВМ:
lsblk
Устанаваливаем ZFS
sudo apt install zfsutils-linux
Создаём 4 пула, каждый из которых состояит из 2 длисков в режиме RAID 1:
zpool create otus1 mirror /dev/sdb /dev/sdc
zpool create otus2 mirror /dev/sdd /dev/sde
zpool create otus3 mirror /dev/sdf /dev/sdg
zpool create otus4 mirror /dev/sdh /dev/sdi
Проверяем пулы:
zpool list
Добавялем каждому пулу алгоритмы сжатия:
zfs set compression=lzjb user1
zfs set compression=lz4 user2
zfs set compression=gzip-9 user3
zfs set compression=zle user4
Потом проверяем наличие у пуллов установленные алгоритмы:
zfs get all | grep compression
Скачиваем в каждый пул файл и проверяем установленный файл в каждом пуле, посе чего смотрим процент сжатия:
ls -l /user*
zfs get all | grep compressratio | grep -v ref
После всех проверок можно сделать вывод: gzip-9 самый эффективный по методу сжатия
Скачиваем архив в домашний каталог и разрхивируем его:
wget -O archive.tar.gz --no-check-certificate 'https://drive.usercontent.google.com/download?id=1MvrcEp-WgAQe57aDEzxSRalPAwbNN1Bb&export=download' 
tar -xzvf archive.tar.gz
Импортируем каталог в пул:
zpool import -d zpoolexport/
Импорт пул к нам в ОС и потом проверяем результат:
zpool import -d zpoolexport/ otus
zpool status
Можем получить все параметры файловой системы:
zfs get all otus
Так же можно получить конкретный параметр:
zfs get available otus - по размеру
zfs get readonly otus - по типу
zfs get recordsize otus - по значению recordsize
zfs get compression otus - по типу сжатия
zfs get checksum otus - по типу контрольной суммы
Скачаем файл, указанный в задании:
wget -O otus_task2.file --no-check-certificate https://drive.usercontent.google.com/download?id=1wgxjih8YZ-cqLqaZVa0lA3h3Y029c3oI&export=download
Восстановим файловую систему из снапшота:
zfs receive otus/test@today < otus_task2.file
Далее, ищем в каталоге и смотри содержимое файла:
find /otus/test -name "secret_message"
/otus/test/task1/file_mess/secret_message
cat /otus/test/task1/file_mess/secret_message
https://otus.ru/lessons/linux-hl/
И мы тут видим ссылку на курс OTUS
На этом задание завершается
Теперь мы пишем скрпит Bash и Vagrantfile по условиям задания и наблюдаем как разворачивается ВМ с 8 дисками, применяющая наш скрип.
Конечно, не забываем выполнить скрипт через root, я использовал chmod в Vagrant.
