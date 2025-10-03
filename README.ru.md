<!-- omit in toc -->
# pgbackrest formula

pgBackRest - утилита для резервного копирования БД PostgreSQL. Данная формула позволяет установить и настроить pgbackrest на кластер серверов PostgreSQL с выделенным сервером-репозиторием для хранения резервных копий.

* [Официальная документация](#официальная-документация)
* [Имеющиеся ограничения](#имеющиеся-ограничения)
* [Важная информация](#важная-информация)
* [Доступные стейты](#доступные-стейты)
  * [pgbackrest](#pgbackrest)
  * [pgbackrest.repo](#pgbackrestrepo)
  * [pgbackrest.install](#pgbackrestinstall)
  * [pgbackrest.package](#pgbackrestpackage)
  * [pgbackrest.package.pin](#pgbackrestpackagepin)
  * [pgbackrest.package.install](#pgbackrestpackageinstall)
  * [pgbackrest.package.clean](#pgbackrestpackageclean)
  * [pgbackrest.role.set](#pgbackrestroleset)
  * [pgbackrest.role.clean](#pgbackrestroleclean)
  * [pgbackrest.config](#pgbackrestconfig)
  * [pgbackrest.cron](#pgbackrestcron)

## Официальная документация

* [pgBackRest User Guide (Debian & Ubuntu)](https://pgbackrest.org/user-guide.html)
* [pgBackRest Configuration Reference](https://pgbackrest.org/configuration.html)
* [pgBackRest Command Reference](https://pgbackrest.org/command.html)

## Имеющиеся ограничения

Для работы требуется формула `users` данная формула используется для [настройки беспарольного ssh](https://pgbackrest.org/user-guide.html#repo-host/setup-ssh "pgBackRest User Guide - Setup Passwordless SSH") доступа между хостом с БД и хостом для хранения резервных копий. Так же для настройки официального репозитория postgresql требуется формула `postgresql`. Настройка PostgreSQL не входит в задачи данной роли и выполняется отдельно, [минимально необходимые параметры](https://pgbackrest.org/user-guide.html#quickstart/configure-archiving "pgBackRest User Guide - Configure Archiving") `postgresql.conf`:

```ini
archive_command = 'pgbackrest archive-push --stanza=demo %p'
archive_mode = on
listen_addresses = '*'
max_wal_senders = 3
# for pg >= 9.6
wal_level = replica
# for pg < 9.6
# wal_level = hot_standby
```

## Важная информация

Версия pgbackrest должна быть одинаковой на БД-сервере и сервере-репозитории. В случае если версия имеет даже минорное отличие, например 2.05 и 2.06 процесс резервного копирования нарушается, это приводит к тому, что диск на БД-сервере забивается wal файлами и БД перестает работать. Для предотвращения данной проблемы формула закрепляет версию `pgbackrest` используя _apt pinning_ - `/etc/apt/preferences.d/pgbackrest`, благодаря этому `pgbackrest` не будет обновляться при выполнении, к примеру, `apt-get upgrade`.

## Доступные стейты

### pgbackrest

Мета стейт, выполняет установку пакетов, создает конфигурацию и т.д.

### pgbackrest.repo

Фактически подключает стейт `postgresql.repo` который настроит официальный репозиторий PostgreSQL.

### pgbackrest.install

Запускает `pgbackrest.package`

### pgbackrest.package

Запускает `pgbackrest.package.pin`, `pgbackrest.package.install`

### pgbackrest.package.pin

Фиксирует версию `pgbackrest` используя apt pinning.

### pgbackrest.package.install

Выполняет установку пакетов. Помним о том, что версия на клиенте и сервере должна быть одинаковой, так что при изменении версии необходимо применить формулу на __все__ сервера где используется `pgbackrest`.

### pgbackrest.package.clean

Удаляет основные пакеты `pgbackrest`.

### pgbackrest.role.set

Добавляет `pgbackrest` в list grain `roles` что позволяет обращаться к миньонам с установленным `pgbackrest` используя gains targeting, например:

```bash
salt -G 'roles:pgbackrest' test.ping
salt -G 'roles:pgbackrest' state.sls pgbackrest.install
```

### pgbackrest.role.clean

Удаляет `pgbackrest` из list grain `roles`.

### pgbackrest.config

Создает каталоги для логов, репозитория, и для хранения временных и служебных файлов (spool).

### pgbackrest.cron

Создает `cron` задачи для выполнения full, diff, incremental резервных копий.
