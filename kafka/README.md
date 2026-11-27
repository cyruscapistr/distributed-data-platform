# SENG 691 Final Project

## Apache Kafka

### Open the folder containing docker-compose.yml
```
cd folder_containing_docker-compose.yml

Create and start container:
docker compose up -d

Start container:
docker compose start

Check container is running:
docker compose ps
```

### Check Kafka Topics

```
docker compose exec kafka1 kafka-topics --bootstrap-server kafka1:9092 --list


When Debezium Kafka Conenct starts, the three topics below will be automatically created to store the connectors(MySQL/PostgreSQL/etc.) configs, offsets, and statuses:

'debezium_connect_configs'
'debezium_connect_offsets'
'debezium_connect_statuses'

When you access 'Kafka UI' via web browser, you can find the three topics within the 'Topics' tab
```

### Register Debezium connector
```
curl.exe -i -X POST -H "Content-Type: application/json" http://localhost:8083/connectors -d "@postgres-connector.json"
```
#### The docker command above registers the Debezium connector using the 'postgres-connector.json' which should be in the same folder as the 'docker-.compose.yml'

#### The 'postgres-connector.json' file has the connector's configuration which includes:
*PostgreSQL database connection details
*The database to monitor
*Kafka topic settings


#### If you recieved an error_409: connector....already exists, you don't need to run this code again to register debezium connector.


### Check if Debezium connector is functioning
```
Lists the registered connectors:

curl.exe http://localhost:8083/connectors

Check the connection status:
curl.exe http://localhost:8083/connectors/SENG691PostgreSQLConnector/status
OR
curl.exe http://localhost:8083/connectors/name-of-connector/status


where 'name-of-connector' is replaced with the actual name. 
```
### To Delete a Debezium connector
```
curl.exe -i -X DELETE http://localhost:8083/connectors/name-of-connector

See the section above this to access the list of registered connectors.
```

### Access Kafka UI
#### Open in your web browser:
```
http://localhost:8080
```
#### Kafka UI allows us to view the Kafka topics and messages.


