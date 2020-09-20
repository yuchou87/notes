#!/bin/bash
set -e

clickhouse client -n <<-EOSQL
    CREATE DATABASE yctest;
    CREATE TABLE yctest.source
    (
        ts DateTime,
        tag String,
        message String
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
        ts DateTime,
        tag String,
        message String
    )
    ENGINE = MergeTree()
    PARTITION BY toYYYYMM(ts)
    ORDER BY tag;
    CREATE MATERIALIZED VIEW yctest.source_view TO yctest.target AS
    SELECT
        ts,
        tag,
        message
    FROM yctest.source;
EOSQL