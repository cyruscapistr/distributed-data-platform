-- create subscription for replica 2
CREATE SUBSCRIPTION my_subscription_2
  CONNECTION 'host=postgres-primary port=5432 dbname=postgres user=replicator password=p@ssword'
  PUBLICATION my_publication;