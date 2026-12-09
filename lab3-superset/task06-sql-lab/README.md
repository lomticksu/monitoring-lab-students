# Задание 6. SQL Lab: свои запросы и virtual dataset

**Что делаем:** пишем SQL-запросы прямо в Superset (раздел SQL Lab)
и превращаем результат запроса в dataset для чарта.

**Зачем:** до этого мы строили чарты по готовому view. Аналитик часто
начинает с исследования данных руками — и удачный запрос хочется
сразу превратить в чарт, не прося администратора создать view в базе.

## Шаг 1. Исследуйте данные

**SQL Lab → SQL Editor**. Слева выберите: Database — ваша PostgreSQL,
Schema — `public`, таблица — `orders`.

Выполните по очереди три запроса (кнопка **Run**):

```sql
-- 1. Выручка по месяцам
SELECT date_trunc('month', o.order_date) AS month,
       SUM(o.quantity * p.price)         AS revenue
FROM orders o
JOIN products p ON p.id = o.product_id
GROUP BY 1
ORDER BY 1;
```

```sql
-- 2. Топ-5 товаров по выручке
SELECT p.name,
       SUM(o.quantity * p.price) AS revenue
FROM orders o
JOIN products p ON p.id = o.product_id
GROUP BY p.name
ORDER BY revenue DESC
LIMIT 5;
```

```sql
-- 3. Средний чек по городам
SELECT o.city,
       ROUND(AVG(o.quantity * p.price), 2) AS avg_check
FROM orders o
JOIN products p ON p.id = o.product_id
GROUP BY o.city
ORDER BY avg_check DESC;
```

**Вопрос письменно:** запрос 3 считает `AVG(quantity * price)` — среднее
по строкам заказов. Чем это отличается от «средний чек» в магазинном
смысле, и как переписать запрос, чтобы получить настоящий средний чек
на один заказ?

## Шаг 2. Virtual dataset из запроса

Вернитесь к запросу 1 (выручка по месяцам), выполните его и нажмите
**Save → Save dataset** (или стрелка рядом с Run → сохранить как
dataset). Имя: `monthly_revenue`.

## Шаг 3. Чарт по virtual dataset

Постройте чарт `07 — Выручка по месяцам (SQL)`: dataset
`monthly_revenue`, тип **Bar Chart** (временной), X-axis `month`,
метрика `SUM(revenue)`. Добавьте на дашборд рядом с чартом 02.

Сравните с чартом 02 из задания 3 — данные те же, но один построен
по view в базе, а другой — по запросу, сохранённому внутри Superset.

**Вопрос письменно:** в чём разница между dataset по view (задание 2)
и virtual dataset (это задание)? Кому принадлежит каждый из них —
базе данных или Superset?

## Результат

**В отчёт:** скриншот результата запроса 3 в SQL Lab, скриншот чарта 07
на дашборде, ответы на вопросы из шагов 1 и 3.
