# Задание 5. Вторая база: MySQL

**Что делаем:** добавляем в стек MySQL с данными о доставках, учим
Superset понимать MySQL (спойлер: драйвер придётся доустановить) и
строим чарт по второй базе.

**Зачем:** реальные данные редко лежат в одной базе. Заодно вы
на собственном опыте повторите урок Docker: `pip install` внутри
живого контейнера — до первого пересоздания, а правильное решение —
свой образ.

## Шаг 1. Добавьте MySQL в стек

Откройте `docker-compose.yml` из **задания 1** и добавьте сервис:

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

Не забудьте том `mysql-data` в секции `volumes:` внизу файла. Файл
`mysql-init.sql` возьмите из этой папки задания (скопируйте рядом
с compose-файлом) — он создаст таблицу доставок.

Поднимите:

```bash
docker compose up -d
```

MySQL инициализируется 1–3 минуты (вы это уже проходили).

## Шаг 2. Попробуйте подключить — и получите ошибку

Superset → **Settings → Database Connections → + Database → MySQL**,
URI:

```
mysql://root:<пароль>@mysql:3306/delivery
```

**Test Connection** — ошибка `No module named 'MySQLdb'` (или про
отсутствующий драйвер). Superset умеет разговаривать с MySQL только
через Python-драйвер, которого в официальном образе нет.

## Шаг 3. Быстрое (но временное) лечение

Пакет нужно поставить в Python-окружение Superset — в образе оно живёт
в виртуальном окружении `/app/.venv`, а ставить туда может только root.
Плюс нужен конфиг-шим: у Superset 5 модуль MySQL внутри импортирует
`MySQLdb` даже когда драйвер подключения — PyMySQL, поэтому подкладываем
`superset_config.py` (лежит в этой папке), который включает у PyMySQL
режим совместимости:

```bash
docker compose exec -u root superset \
  uv pip install --python /app/.venv/bin/python PyMySQL
docker cp superset_config.py \
  $(docker compose ps -q superset):/app/pythonpath/superset_config.py
docker compose restart superset
```

(Обычный `pip install` не сработает: `pip` в образе принадлежит
системному Python, а Superset работает в своём venv — проверьте сами,
если интересно, и сравните `which python` и `which pip` в контейнере.)

Снова **Test Connection** с URI:

```
mysql+pymysql://root:<пароль>@mysql:3306/delivery
```

Подключение пройдёт — но обязательно проверьте данные: создайте
dataset по таблице `deliveries` и откройте его. Только тогда видно,
что запросы к MySQL действительно работают (test connection проверяет
только само подключение).

Теперь всё работает. **Но:** выполните `docker compose up -d
--force-recreate` — и снова ошибка драйвера. Почему?

**Вопрос письменно:** почему установленный пакет исчез? Какая часть
контейнера живёт в образе, а какая — нет?

## Шаг 4. Правильное лечение: дописываем свой образ

В задании 1 мы уже собираем свой образ Superset из `Dockerfile`
(драйвер PostgreSQL). Откройте тот `Dockerfile` из папки задания 1 и
добавьте драйвер MySQL и конфиг-шим (сам файл `superset_config.py`
скопируйте из этой папки рядом с Dockerfile):

```dockerfile
RUN uv pip install --python /app/.venv/bin/python psycopg2-binary PyMySQL
COPY superset_config.py /app/pythonpath/superset_config.py
```

(в этой папке лежит эталонный `Dockerfile` для сверки). Пересоберите
и поднимите:

```bash
docker compose up -d --build
```

Теперь драйвер зашит в образ и переживёт любые пересоздания.
Подключение `mysql+pymysql://...` — Connect.

**Вопрос письменно:** что означает `+pymysql` в строке подключения?

## Шаг 5. Чарт по второй базе

Создайте dataset по таблице `deliveries` (база MySQL) и постройте
чарт `08 — Доставки по районам`: столбцы, `district` по оси X,
`SUM(orders_count)` как метрика. Добавьте его на дашборд из задания 5 —
теперь на одном экране данные из **двух разных СУБД**.

## Результат

**В отчёт:** скриншот ошибки из шага 2, скриншот чарта по MySQL на
дашборде, ответы на вопросы из шагов 3 и 4.
