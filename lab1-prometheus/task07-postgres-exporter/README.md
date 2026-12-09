# Задание 7. Метрики PostgreSQL: postgres_exporter

**Что делаем:** поднимаем PostgreSQL с базой магазина и подключаем к
ней exporter — Prometheus начинает собирать метрики самой СУБД:
соединения, размер базы, транзакции.

**Зачем:** паттерн «у каждого сервиса — свой exporter» вы уже видели
на node_exporter. Теперь то же самое для базы данных — это самый
частый exporter в реальной практике.

## Шаг 1. Посмотрите на стек

`docker-compose.yml` — три сервиса:

- `db` — PostgreSQL 16, при первом старте выполнит `init.sql`
  (та же база магазина, что в лабораторной по Superset);
- `postgres-exporter` — exporter, который ходит в PostgreSQL по
  строке подключения `DATA_SOURCE_NAME`;
- `prometheus`.

В compose-файле два пропуска: пароль PostgreSQL — в **двух** местах
(у самой базы и в строке подключения exporter'а — они обязаны
совпадать) и цель в `prometheus.yml`.

## Шаг 2. Запустите

```bash
docker compose up -d
docker compose ps
```

## Шаг 3. Проверьте цель и метрики

Target health: цель `postgres` — **UP**. Если DOWN — смотрите логи
exporter'а: `docker compose logs postgres-exporter` (чаще всего —
не совпал пароль или база ещё инициализируется).

Запросы в Prometheus:

```
pg_up
```

```
pg_stat_activity_count
```

```
pg_database_size_bytes{datname="shop"}
```

## Шаг 4. Сгенерируйте нагрузку

```bash
docker compose exec db psql -U postgres -d shop \
  -c "SELECT count(*), sum(amount) FROM order_items;"
```

Выполните несколько раз и посмотрите, как растёт счётчик транзакций:

```
rate(pg_stat_database_xact_commit{datname="shop"}[1m])
```

**Вопросы письменно:**
1. Exporter подключается к PostgreSQL **как клиент**, по сети. Чем
   это принципиально отличается от node_exporter?
2. Что вернёт `pg_up`, если остановить контейнер `db`
   (`docker compose stop db`)? Проверьте — и не забудьте запустить
   обратно.

## Результат

**В отчёт:** скриншот Target health с тремя целями UP, значение
`pg_database_size_bytes` для базы shop, ответы на вопросы из шага 4.
