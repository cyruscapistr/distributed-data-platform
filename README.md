# SENG 691 Final Project

## PostgreSQL

### Create and start Docker containers
```
cd postgresql

Create and start container
docker compose up -d

Start container
docker compose start

Check container is running
docker compose ps
```

### Connect to PostgreSQL
```
docker exec -it pg psql -U postgres -d postgres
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

### Exist postgres
```
\q
```

### Stop and remove Docker containers
```
Stop container
docker compose stop

Stop and remove container
docker compose down

Stop and remove container and remove data
docker compose down -v
```