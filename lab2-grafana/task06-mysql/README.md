# Задание 6. Третий источник: MySQL

**Что делаем:** добавляем в стек MySQL с данными службы доставки,
подключаем к Grafana и собираем дашборд, где данные идут из трёх
разных источников.

**Зачем:** в реальной системе метрики — в Prometheus, заказы — в
PostgreSQL, а что-то ещё — в MySQL. Grafana сходится над всеми.

## Шаг 1. Добавьте MySQL в стек

Допишите в compose-файл из задания 5 сервис `mysql` (файл
`mysql-init.sql` уже в этой папке — скопируйте рядом с compose-файлом
задания 5):

```yaml
  mysql:
    image: mysql:8.0
    environment:
      MYSQL_ROOT_PASSWORD: <придумайте пароль>
      MYSQL_DATABASE: delivery
    volumes:
      - ./mysql-init.sql:/docker-entrypoint-initdb.d/mysql-init.sql
      - mysql-data:/var/lib/mysql
```

и том `mysql-data` в секцию `volumes:`. Поднимите:

```bash
docker compose up -d
```

## Шаг 2. Подключите источник

**Connections → Data sources → Add data source → MySQL**:

- **Host:** `mysql:3306`;
- **Database:** `delivery`;
- **User:** `root`, **Password:** ваш пароль.

**Save & test**.

## Шаг 3. Панель из MySQL

Новый дашборд `Сводный`. Панель 1 (источник MySQL, тип Bar chart):

```sql
SELECT district, SUM(orders_count) AS orders
FROM deliveries
GROUP BY district
ORDER BY orders DESC;
```

## Шаг 4. Один дашборд — три источника

Добавьте на тот же дашборд:

- панель 2 (источник **Prometheus**): `up` — тип Stat;
- панель 3 (источник **PostgreSQL**): средний чек по городам
  (запрос из lab3/task06 или свой).

У каждой панели свой источник — выбирается в выпадающем списке
над запросом.

**Вопрос письменно:** чем такой сводный дашборд в Grafana отличается
от дашборда в Superset (lab3)? Когда какой инструмент уместнее?

## Результат

**В отчёт:** скриншот дашборда `Сводный` с тремя панелями, ответ
на вопрос.
