-- create subscription
CREATE SUBSCRIPTION my_subscription
  CONNECTION 'host=postgres-primary port=5432 dbname=postgres user=replicator password=p@ssword'
  PUBLICATION my_publication;