# Задание 5. Второй источник: PostgreSQL

**Что делаем:** добавляем в стек PostgreSQL с базой магазина и
подключаем его к Grafana как источник данных — теперь панели строятся
прямо из SQL-запросов.

**Зачем:** Grafana умеет не только метрики: источником может быть
обычная база данных. Один дашборд может смешивать метрики
(Prometheus) и данные (SQL).

## Шаг 1. Добавьте PostgreSQL в стек

Возьмите `docker-compose.yml` из этой папки — к стеку из задания 1
добавился сервис `db` с базой `shop` (тот же `init.sql`, что в других
лабораторных; файл уже здесь). Пропуск один — пароль PostgreSQL.

```bash
docker compose up -d
```

## Шаг 2. Подключите источник

**Connections → Data sources → Add data source → PostgreSQL**:

- **Host:** `db:5432` (имя сервиса! не localhost);
- **Database:** `shop`;
- **User:** `postgres`, **Password:** ваш пароль из compose;
- **TLS/SSL Mode:** `disable`.

**Save & test**.

## Шаг 3. Панель из SQL: выручка по месяцам

Новая панель на дашборде, источник — PostgreSQL, режим **Code**
(не Builder). Запрос для time series обязан вернуть колонку `time`:

```sql
SELECT date_trunc('month', order_date) AS time,
       SUM(quantity * price)           AS revenue
FROM orders o
JOIN products p ON p.id = o.product_id
GROUP BY 1
ORDER BY 1;
```

Тип панели — **Time series**.

## Шаг 4. Панель-таблица: топ товаров

Вторая панель, тип **Table**:

```sql
SELECT p.name AS product, SUM(o.quantity * p.price) AS revenue
FROM orders o JOIN products p ON p.id = o.product_id
GROUP BY p.name ORDER BY revenue DESC LIMIT 10;
```

## Шаг 5. Импортируйте дашборд из задания 4

Теперь, когда источник PostgreSQL подключён, импортируйте дашборд
postgres exporter'а по ID из задания 4... стоп — тот дашборд ждёт
данные **Prometheus** (метрики `pg_*` от postgres_exporter из
lab1/task07), а не SQL-источник.

**Вопрос письменно (с подвохом):** в чём разница между «PostgreSQL
как источник данных Grafana» и «postgres_exporter → Prometheus →
Grafana»? Что из этого мониторинг, а что — аналитика?

## Результат

**В отчёт:** скриншот панели из шага 3, ответ на вопрос из шага 5.
