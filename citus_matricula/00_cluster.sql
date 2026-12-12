/* Requisito 2: registro del coordinador y los 2 workers del cluster Citus */
CREATE EXTENSION IF NOT EXISTS citus;
SELECT citus_set_coordinator_host('citus-coordinator', 5432);
SELECT citus_add_node('citus-worker1', 5432);
SELECT citus_add_node('citus-worker2', 5432);
SELECT * FROM citus_get_active_worker_nodes();
