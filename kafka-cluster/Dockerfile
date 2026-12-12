# Stage 1: Build Apache Iceberg Kafka Connect Runtime
FROM eclipse-temurin:21-jdk AS iceberg-builder

RUN apt-get update && \
    apt-get install -y git unzip && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /build

ARG ICEBERG_VERSION=1.12.0

RUN git clone \
    --branch apache-iceberg-${ICEBERG_VERSION} \
    --depth 1 \
    https://github.com/apache/iceberg.git

WORKDIR /build/iceberg

# Build only the Kafka Connect runtime distribution
RUN ./gradlew \
    :iceberg-kafka-connect:iceberg-kafka-connect-runtime:distZip \
    -x test \
    -x integrationTest

# Stage 2: Debezium Connect
FROM quay.io/debezium/connect:3.7.1.Final

USER root

RUN microdnf install -y unzip && \
    microdnf clean all

# Copy generated distribution
COPY --from=iceberg-builder \
    /build/iceberg/kafka-connect/kafka-connect-runtime/build/distributions/ \
    /tmp/iceberg-dist/

# Install Iceberg as an isolated Kafka Connect plugin
RUN unzip -q /tmp/iceberg-dist/*.zip \
        -d /kafka/connect && \
    rm -rf /tmp/iceberg-dist && \
    chown -R kafka:kafka /kafka/connect

# Use Debezium plugin directory configuration
ENV KAFKA_CONNECT_PLUGINS_DIR=/kafka/connect

USER kafka