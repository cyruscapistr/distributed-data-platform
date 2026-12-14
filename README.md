# SENG 691 Final Project

## PostgreSQL

### Create network in Docker
```
Only do this one time.
docker network create final-network
```

### Create Docker containers
```
cd postgresql

Create and start containers
docker compose up -d

Check containers are running
docker compose ps
```

### Connect to postgres-primary
```
docker exec -it postgres-primary psql -U postgres -d postgres
```

### List all tables
```
\dt
```

### Check number of records in each table
```
SELECT 'activities' AS table_name, COUNT(*) FROM activities
UNION ALL
SELECT 'female_time_all' AS table_name, COUNT(*) FROM female_time_all
UNION ALL
SELECT 'male_time_all' AS table_name, COUNT(*) FROM male_time_all
UNION ALL
SELECT 'female_time_weekday' AS table_name, COUNT(*) FROM female_time_weekday
UNION ALL
SELECT 'male_time_weekday' AS table_name, COUNT(*) FROM male_time_weekday
UNION ALL
SELECT 'female_time_weekend' AS table_name, COUNT(*) FROM female_time_weekend
UNION ALL
SELECT 'male_time_weekend' AS table_name, COUNT(*) FROM male_time_weekend;
```

### Verify publication was created in postgres-primary
```
SELECT * FROM pg_publication;
```

### Confirm all tables are included for logical replication
```
SELECT * FROM pg_publication_tables;
```

### Exist postgres
```
\q
```

### Connect to postgres-replica-1
```
docker exec -it postgres-replica-1 psql -U postgres -d postgres
```

### Verify subscription was created in postgres-replica-1
```
SELECT subname, subenabled FROM pg_subscription;
```

### Exist postgres
```
\q
```

### Connect to postgres-replica-2
```
docker exec -it postgres-replica-2 psql -U postgres -d postgres
```

### Verify subscription was created in postgres-replica-2
```
SELECT subname, subenabled FROM pg_subscription;
```

### Verify logical replication is working
```
Connect to postgres-primary
docker exec -it postgres-primary psql -U postgres -d postgres

Insert a record in the activities table
INSERT INTO activities (actcode_code, actcode_text) VALUES (600080, 'test');

Exist postgres
\q

Connect to postgres-replica-1
docker exec -it postgres-replica-1 psql -U postgres -d postgres

Verify data was replicated by subscriber (postgres-replica-1)
SELECT * FROM activities WHERE actcode_code = 600080;

Exist postgres
\q

Connect to postgres-primary
docker exec -it postgres-primary psql -U postgres -d postgres

Delete the previously created record from the activities table
DELETE FROM activities WHERE actcode_code = 600080;

Exist postgres
\q

Connect to postgres-replica-2
docker exec -it postgres-replica-2 psql -U postgres -d postgres

Verify data was replicated by subscriber (postgres-replica-2)
SELECT * FROM activities WHERE actcode_code = 600080;

Exist postgres
\q
```

## Kafka Cluster

### Create Docker containers
```
cd ..
cd kafka-cluster

Build the custom debezium-connect image one time
docker compose build debezium-connect

Create and start containers
docker compose up -d

Check containers are running
docker compose ps
```

### Verify the brokers in kafka cluster
```
docker exec kafka-1 /opt/kafka/bin/kafka-cluster.sh api-versions --bootstrap-server kafka-1:19092

There should be broker information for all three brokers.
```

### List all topics
```
docker compose exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:19092 --list

There should be no topics related to postgres.
```

### Register the connector for postgres
```
curl.exe -X POST -H "Content-Type: application/json" --data @postgres-connector.json http://localhost:8083/connectors
```

### Verify the connector is running
```
curl.exe http://localhost:8083/connectors/postgres-connector/status
```
### List all topics
```
docker compose exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:19092 --list

There should be seven topics related to postgres.
```

### Describe the postgres.public.female_time_all topic
```
docker exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:19092 --describe --topic postgres.public.female_time_all
```

### Test CDC
```
Start a Kafka consumer for postgres.public.activities
docker exec -it kafka-1 /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server kafka-1:19092 --topic postgres.public.activities --from-beginning

Connect to postgres-primary in a new terminal
docker exec -it postgres-primary psql -U postgres -d postgres

Insert a record in the activities table
INSERT INTO activities (actcode_code, actcode_text) VALUES (600080, 'test');

In the consumer terminal, a JSON message appear. Look for "op" value, which should be "c" for create.

Update the created record in the activities table
UPDATE activities SET actcode_text = 'cdc test' WHERE actcode_code = 600080;

In the consumer terminal, a JSON message appear. Look for for "op" value, which should be "u" for update.

Delete the created record in the activities table
DELETE FROM activities WHERE actcode_code = 600080;

In the consumer terminal, a JSON message appear. Look for for "op" value, which should be "d" for delete.
```

## Minio
### Create Docker containers
```
cd ..
cd minio

Create and start containers
docker compose up -d

Check containers are running
docker compose ps
```

### Create a minio client
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest alias set local http://minio-lb:9000 minio p@ssword
```

### Check minio cluster information
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest admin info local
```
## To enable versioning:
**We can enable versioning when creating a bucket in the RustFS Browser**
1. Open Buckets and select Create Bucket.
2. Enter the bucket name.
3. Enable Version.
4. Select Create.

### Create the warehouse bucket
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest mb local/warehouse
```

### Enable versioning on the bucket
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest version enable local/warehouse
```

## Apache Iceberg

### Create Docker containers
```
cd ..
cd apache-iceberg

Create and start containers
docker compose up -d

Check containers are running
docker compose ps
```

### Get the token to create the catalog
```
curl.exe -s -X POST http://localhost:8181/api/catalog/v1/oauth/tokens -u root:p@ssword -d "grant_type=client_credentials" -d "scope=PRINCIPAL_ROLE:ALL"
```

### Set the token as an environment variable
```
$env:TOKEN=add_token_value_here
```

### Create the polaris-catalog
```
curl.exe -s -X POST http://localhost:8181/api/management/v1/catalogs -H "Authorization: Bearer $env:TOKEN" -H "Content-Type: application/json" -d "@create-catalog.json"
```

### Create the namespace (bronze) for polaris-catalog
```
curl.exe -s -X POST http://localhost:8181/api/catalog/v1/polaris-catalog/namespaces -H "Authorization: Bearer $env:TOKEN" -H "Content-Type: application/json" -d '{\"namespace\": [\"bronze\"], \"properties\": {}}'
```

### Verify catalog was created
```
curl.exe -s http://localhost:8181/api/management/v1/catalogs -H "Authorization: Bearer $env:TOKEN" -H "Polaris-Realm: POLARIS"
```

### Verify IcebergSinkConnector exists
```
cd ..
cd kafka-cluster

Look for org.apache.iceberg.connect.IcebergSinkConnector
curl.exe -s http://localhost:8083/connector-plugins
```

### Register the connector for kafka
```
curl.exe -X POST -H "Content-Type: application/json" --data "@iceberg-sink.json" http://localhost:8083/connectors
```
## Test partitioning in RustFS
```
Check containers are running
docker compose ps

There should be four running RustFS containers (node-1 - node-4).
```
**Upload any file(s) to a bucket.**

Inspect the data stored on each RustFS node (node-1 - node-4):
```
docker exec container_name ls -R /data

Ex: docker exec node-1 ls -R /data
Ex: docker exec node-2 ls -R /data
```

Verify that the uploaded data are distributed across all nodes


### Verify the connector is running
```
curl.exe http://localhost:8083/connectors/postgres-connector/status
```

## Trino

### Create Docker containers
```
cd ..
cd trino

Create and start containers
docker compose up -d

Check containers are running
docker compose ps
```

### Connect to trino cli
```
docker exec -it trino trino
```

### Test trino
```
SHOW CATALOGS;
SHOW SCHEMAS FROM iceberg;
SHOW TABLES FROM iceberg.bronze;
SELECT * FROM iceberg.bronze.activities LIMIT 5;
SELECT payload.actcode_code, payload.actcode_text FROM iceberg.bronze.activities LIMIT 5;
exit
```

## dbt

```
cd ..
cd dbt

Build the custom dbt-trino image one time
docker compose build dbt
```

### Create silver and gold iceberg tables
```
docker compose run --rm dbt run
```

### Test trino
```
SELECT * FROM iceberg.silver_silver.activities LIMIT 10;
SELECT * FROM iceberg.silver_silver.time_spent LIMIT 10;
SELECT * FROM iceberg.silver_gold.activity_summary LIMIT 5;
```

### Stop Docker containers
```
Stop and remove containers
docker compose down

Stop and remove containers and remove data volumes
docker compose down -v
```