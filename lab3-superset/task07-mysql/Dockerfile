# Эталон для сверки: финальный Dockerfile после задания 7.
# Ваш Dockerfile из задания 1 должен выглядеть так же:
# драйвер PostgreSQL (был) + драйвер MySQL и конфиг-шим (добавили).
FROM apache/superset:5.0.0

USER root
RUN uv pip install --python /app/.venv/bin/python psycopg2-binary PyMySQL
# Superset при старте читает /app/pythonpath/superset_config.py
COPY superset_config.py /app/pythonpath/superset_config.py
USER superset
