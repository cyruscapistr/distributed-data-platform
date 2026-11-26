-- create subscription for replica 1
CREATE SUBSCRIPTION my_subscription_1
  CONNECTION 'host=postgres-primary port=5432 dbname=postgres user=replicator password=p@ssword'
  PUBLICATION my_publication;