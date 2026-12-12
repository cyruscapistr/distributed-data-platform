# SENG 691 Final Project

## PostgreSQL

### Create Docker containers
```
cd postgresql

Create and start containers
docker compose up -d

Check containers are running
docker compose ps
```

### Create network in Docker
```
docker network create final-network

NOTE: Only do this once.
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

### Build the custom image
```
docker compose build debezium-connect
this is for kafka sink connector (kafka->apache iceberg -> minio)
```

### Create Docker containers
```
cd ..
cd kafka-cluster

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

### Register the connector
```
curl.exe -X POST -H "Content-Type: application/json" --data @postgres-connector.json http://localhost:8083/connectors
```

### Verify the connector is running
```
curl http://localhost:8083/connectors/postgres-connector/status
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

### Start a Kafka consumer for postgres.public.activities
```
docker exec -it kafka-1 /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server kafka-1:19092 --topic postgres.public.activities --from-beginning

This command connects to Kafka and subscribes to the postgres.public.activities topic, displaying all messages as they arrive.
```

### Test CDC
```
Connect to postgres-primary in a new terminal
docker exec -it postgres-primary psql -U postgres -d postgres

Insert a record in the activities table
INSERT INTO activities (actcode_code, actcode_text) VALUES (600080, 'test');

In the consumer terminal, a JSON message appear. Look for "op" value, which should be "c" for create, and the "after" object, which is the new state of the row in the message.

Update the created record in the activities table
UPDATE activities SET actcode_text = 'cdc test' WHERE actcode_code = 600080;

In the consumer terminal, a JSON message appear. Look for for "op" value, which should be "u" for update, and the "after" object, which is the new state of the row in the message.

Delete the created record in the activities table
DELETE FROM activities WHERE actcode_code = 600080;

In the consumer terminal, a JSON message appear. Look for for "op" value, which should be "d" for delete, and the "after" object, which should be null.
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

### Enable versioning
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest version enable local/warehouse
```

the following test related and may be deleted later
### Create the bronze bucket
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest mb lakehouse/bronze
```

### Enable versioning
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest version enable lakehouse/bronze
```

### Upload test.txt file into bronze bucket
```
echo "Hello World!" | docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc -i cgr.dev/chainguard/minio-client:latest pipe lakehouse/bronze/test.txt
```

### Get stats about the object
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest stat lakehouse/bronze/test.txt

Verify version and encryption
```

### Download test.txt file from bronze bucket
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest cat lakehouse/bronze/test.txt
```

### Check minio cluster information again
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest admin info lakehouse

There should be one object in the bucket.
```

### Create the silver bucket
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest mb lakehouse/silver

Enable versioning
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest version enable lakehouse/silver
```

### Create the gold bucket
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest mb lakehouse/gold

Enable versioning
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest version enable lakehouse/gold
```

### List all buckets
```
docker run --rm --network final-network -v "$PWD/mc:/tmp/mc" -e MC_CONFIG_DIR=/tmp/mc cgr.dev/chainguard/minio-client:latest ls lakehouse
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
docker compose ps -a
bootstrap should exit with 0
```

### check health
```
curl.exe -s http://localhost:8182/q/health
```

### List of schema
```
docker compose exec polaris-db psql -U polaris -d polaris -c "\dn"
```

### get the token
```
curl.exe -s -X POST http://localhost:8181/api/catalog/v1/oauth/tokens -u root:p@ssword -d "grant_type=client_credentials" -d "scope=PRINCIPAL_ROLE:ALL"
```

### set the token
```
$env:TOKEN=add_token_value_here
```

### Create the catalog
```
curl.exe -s -X POST http://localhost:8181/api/management/v1/catalogs -H "Authorization: Bearer $env:TOKEN" -H "Content-Type: application/json" -d "@create-catalog.json"
```

### Create the namespace (bronze) for bronze
```
curl.exe -s -X POST http://localhost:8181/api/catalog/v1/polaris-catalog/namespaces -H "Authorization: Bearer $env:TOKEN" -H "Content-Type: application/json" -d '{\"namespace\": [\"bronze\"], \"properties\": {}}'
```

## Sink data into minio from kafka
```
Connect kafka cluster with apache iceberg
```


### Verify iceberg conntector exists
```
kafka containers are already running at this point

curl.exe -s http://localhost:8083/connector-plugins
Look for {"class":"org.apache.iceberg.connect.IcebergSinkConnector","type":"sink","version":"..."}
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


### Stop Docker containers
```
Stop and remove containers
docker compose down

Stop and remove containers and remove data volumes
docker compose down -v
```