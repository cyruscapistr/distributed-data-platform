-- create replication user
CREATE USER replicator WITH LOGIN REPLICATION PASSWORD 'p@ssword';

-- Allow replication user to connect to db
GRANT CONNECT ON DATABASE postgres TO replicator;

-- Allow access to the public schema
GRANT USAGE ON SCHEMA public TO replicator;

-- Allow SELECT on all existing tables
GRANT SELECT ON ALL TABLES IN SCHEMA public TO replicator;

-- create publication
CREATE PUBLICATION my_publication FOR ALL TABLES;