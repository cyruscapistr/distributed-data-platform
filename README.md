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
SELECT * FROM pg_subscription;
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
SELECT * FROM pg_subscription;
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
cd kafka

Create and start containers
docker compose up -d

Check containers are running
docker compose ps
```

### Stop Docker containers
```
Stop and remove containers
docker compose down

Stop and remove containers and remove data volumes
docker compose down -v
```