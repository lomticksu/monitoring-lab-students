# Задание 2. PromQL: основы запросов

**Что делаем:** на живом Prometheus из задания 1 учимся читать метрики:
селекторы, лейблы, функции `rate`, `sum by`, `topk`.

**Зачем:** PromQL — главный рабочий инструмент с Prometheus: им вы
будете пользоваться и в Grafana, и в алертах, и при разборе инцидентов.

## Шаг 1. Поднимите Prometheus

Если контейнер из задания 1 остановлен — запустите его заново той же
командой. Откройте http://localhost:9090 → **Graph**.

## Шаг 2. Селекторы и лейблы

Выполните и сравните результаты:

```
prometheus_http_requests_total
```

```
prometheus_http_requests_total{handler="/metrics"}
```

```
prometheus_http_requests_total{handler=~"/api.*"}
```

**Вопрос письменно:** что означают фигурные скобки? Чем `=` отличается
от `=~`? Сколько рядов вернул первый запрос и почему столько?

## Шаг 3. Счётчики и rate

```
rate(prometheus_http_requests_total[5m])
```

```
sum by (handler) (rate(prometheus_http_requests_total[5m]))
```

```
topk(3, sum by (handler) (rate(prometheus_http_requests_total[5m])))
```

Перед запросами пару раз обновите http://localhost:9090/metrics
в браузере — иначе по handler `/metrics` будет ноль.

**Вопрос письменно:** что делает `sum by (handler)`? Что вернёт тот
же запрос без него?

## Шаг 4. Instant vs Range

Один и тот же запрос `up` выполните дважды:

- закладка **Table** — мгновенное значение (instant vector);
- закладка **Graph** — ряд во времени (range vector).

**Вопрос письменно:** чем отличаются два типа результата? Какой из
них нужен для графика, а какой — для алерта?

## Шаг 5. Приращение за период

```
increase(prometheus_http_requests_total{handler="/metrics"}[10m])
```

Сравните с `rate()` из шага 3: чем `increase` отличается от `rate`?

## Результат

**В отчёт:** скриншот результата запроса с `topk` и ответы на вопросы
из шагов 2–4.
