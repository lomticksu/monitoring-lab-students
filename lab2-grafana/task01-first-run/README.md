# Задание 1. Grafana: первый запуск и источник данных

**Что делаем:** добавляем к Prometheus + node_exporter Grafana,
подключаем Prometheus как источник данных и делаем первый запрос
через Grafana.

**Зачем:** Prometheus хранит метрики и отвечает на запросы, но его
графики — черновые. Grafana — инструмент дашбордов: то, что повесят
на монитор в дежурной смене.

## Шаг 1. Запустите стек

`docker-compose.yml` — три сервиса: `prometheus`, `node-exporter`,
`grafana`. Два пропуска: тома для данных Prometheus и Grafana
(вспомните lab1: без тома история метрик и дашборды не переживают
пересоздание контейнера).

```bash
docker compose up -d
docker compose ps
```

## Шаг 2. Войдите в Grafana

http://localhost:3000 — логин и пароль по умолчанию **admin / admin**
(предложение поменять пароль можно пропустить — Skip).

## Шаг 3. Подключите источник данных

**Connections → Data sources → Add data source → Prometheus.**

Единственное поле — **Connection → URL**. Впишите адрес Prometheus.
Вопрос с подвохом: `http://localhost:9090` **не сработает** — из
контейнера Grafana `localhost` — это сама Grafana. Нужен адрес, по
которому Grafana найдёт контейнер Prometheus в общей сети compose.

**Save & test** — ждём зелёное «Successfully queried».

## Шаг 4. Проверьте данные

**Drilling → Metrics** (или **Explore** в левом меню), источник —
Prometheus, запрос:

```
up
```

Увидите значения 1 по всем целям. Всё, что вы считали PromQL-запросами
в lab1, теперь доступно Grafana.

## Шаг 5. Дашборды переживают перезапуск?

```bash
docker compose down
docker compose up -d
```

**Вопрос письменно:** зайдите снова в Grafana — источник данных
на месте? Какая строка compose-файла за это отвечает и что было бы
без неё?

## Результат

**В отчёт:** скриншот «Successfully queried», скриншот результата
запроса `up` в Explore, ответ на вопрос из шага 5.

**Стек оставьте запущенным** — он нужен во всех следующих заданиях.
