#!/bin/bash
set -e

clickhouse client -n <<-EOSQL
    CREATE DATABASE yctest;
    CREATE TABLE yctest.source
    (
        key1 String,
        key2 String,
        subkey1 String,
        subkey2 String
    )
    ENGINE = Kafka()
    SETTINGS kafka_broker_list = 'kafka:9092',
            kafka_topic_list = 'clickhouse',
            kafka_group_name = 'clickhouse',
            kafka_format = 'JSONEachRow',
            kafka_skip_broken_messages = 1,
            kafka_num_consumers = 6;
    CREATE TABLE yctest.target
    (
        key1 String,
        key2 String,
        subkey1 String,
        subkey2 String
    )
    ENGINE = MergeTree()
    ORDER BY key1;
    CREATE MATERIALIZED VIEW yctest.source_view TO yctest.target AS
    SELECT * FROM yctest.source;
EOSQL