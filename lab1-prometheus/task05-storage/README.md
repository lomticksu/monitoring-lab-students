# Задание 5. Хранение: тома и retention

**Что делаем:** настраиваем долговременное хранение метрик: том для
данных, срок хранения (retention), смотрим, как Prometheus раскладывает
данные на диске.

**Зачем:** Prometheus без тома теряет всю историю при пересоздании
контейнера (вы видели это в задании 1). А без retention диск
когда-нибудь кончится.

## Шаг 1. Включите хранение в compose

Возьмите `docker-compose.yml` из этой папки — это стек задания 3
плюс две новые строки у сервиса `prometheus`:

```yaml
    command:
      - --config.file=/etc/prometheus/prometheus.yml
      - --storage.tsdb.retention.time=<ВПИШИТЕ срок хранения, например 7d>
```

Заполните пропуск и поднимите стек:

```bash
docker compose up -d
```

## Шаг 2. Проверьте, что retention применился

Откройте http://localhost:9090 → **Status → Runtime & Build Information**
(или сразу http://localhost:9090/status). Найдите поле
`storageRetention` — там ваше значение.

## Шаг 3. Загляните внутрь хранилища

```bash
docker compose exec prometheus ls -l /prometheus
```

Увидите каталоги `chunks_head`, `wal` и блоки вида `01K...` —
Prometheus пишет данные блоками по два часа.

**Вопрос письменно:** зачем нужен WAL (write-ahead log), если данные
и так пишутся в блоки?

## Шаг 4. Пересоздание ничего не ломает

Погоняйте стек пару минут, потом:

```bash
docker compose down
docker compose up -d
```

Откройте график `up` за последний час: история на месте, потому что
данные лежат в томе `prometheus-data`. А теперь:

```bash
docker compose down -v
docker compose up -d
```

История пропала. **Вопрос письменно:** что сделал флаг `-v` и почему
в «боевом» окружении его боятся?

## Результат

**В отчёт:** скриншот поля `storageRetention`, вывод `ls /prometheus`,
ответы на вопросы из шагов 3 и 4.
