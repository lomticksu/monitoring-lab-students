# Задание 7. Алертинг в Grafana

**Что делаем:** настраиваем правило алерта прямо в Grafana (без
Alertmanager из lab1) и наблюдаем, как оно срабатывает.

**Зачем:** у Grafana есть собственный алертинг поверх любых
источников — не только Prometheus. Это альтернатива (и надстройка)
связке Prometheus + Alertmanager.

## Шаг 1. Создайте правило

**Alerting → Alert rules → New alert rule**:

1. **Name:** `NodeDown`.
2. **Query:** источник Prometheus, запрос `up{job="node"}`.
3. **Reduce:** Last (последнее значение).
4. **Threshold:** IS BELOW 1 (т.е. цель не отвечает).
5. **Evaluation interval:** каждые 30s; **Pending period:** 1m.
6. Contact point не настраиваем — смотрим состояние в интерфейсе.

Save.

## Шаг 2. Спровоцируйте алерт

```bash
docker compose stop node-exporter
```

Следите за **Alerting → Alert rules**: `Normal` → `Pending`
(условие выполняется, но 1 минута ещё не вышла) → `Firing`.

## Шаг 3. (Опционально) Contact point

Если есть интернет: **Alerting → Contact points → Add contact point**,
тип **Webhook**, URL — ваш уникальный адрес с https://webhook.site.
Привяжите к правилу через notification policy и повторите шаг 2 —
увидите JSON алерта на webhook.site.

## Шаг 4. Почините

```bash
docker compose start node-exporter
```

Правило вернётся в `Normal` само.

**Вопросы письменно:**
1. Чем состояние Pending отличается от Firing?
2. В lab1/task10 алерт делали в Prometheus + Alertmanager, здесь —
   в Grafana. Чем подходы отличаются? Что будет с алертами Grafana,
   если пересоздать контейнер без тома?

## Результат

**В отчёт:** скриншот правила в состоянии Firing, ответы на вопросы.
