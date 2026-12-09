# Свой образ Superset: официальный образ не содержит драйверов
# внешних баз данных, поэтому добавляем драйвер PostgreSQL.
# Python в образе живёт в venv /app/.venv, пакеты ставим туда через uv.
FROM apache/superset:5.0.0

USER root
RUN uv pip install --python /app/.venv/bin/python psycopg2-binary
USER superset
