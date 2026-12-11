# Stage 1: Build the official Apache Iceberg Kafka Connect distribution
FROM eclipse-temurin:21-jdk AS iceberg-builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends git unzip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

RUN git clone --depth 1 --branch apache-iceberg-1.10.0 \
    https://github.com/apache/iceberg.git

WORKDIR /build/iceberg

RUN chmod +x ./gradlew \
    && ./gradlew -x test -x integrationTest clean build \
    && mkdir -p /output \
    && ZIP="$(find kafka-connect/kafka-connect-runtime/build/distributions -maxdepth 1 -type f -name '*.zip' ! -name '*hive*' -print -quit)" \
    && test -n "$ZIP" \
    && unzip -q "$ZIP" -d /output

# Stage 2: Independent Kafka Connect runtime
FROM apache/kafka:4.4.0

USER root

RUN mkdir -p /opt/kafka/plugins/iceberg

COPY --from=iceberg-builder /output/ /opt/kafka/plugins/iceberg/

ENV CONNECT_PLUGIN_PATH=/opt/kafka/plugins

WORKDIR /opt/kafka