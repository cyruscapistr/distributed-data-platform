FROM python:3.11-slim
RUN pip install dbt-trino
WORKDIR /app

FROM python:3.12-slim
RUN pip install --no-cache-dir "dbt-trino==1.12.0"
WORKDIR /dbt
ENTRYPOINT ["dbt"]