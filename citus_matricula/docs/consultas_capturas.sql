/* Captura 9: workers activos del cluster */
SELECT * FROM citus_get_active_worker_nodes();

/* Captura 10: shards de las tablas distribuidas repartidos en los 2 workers */
SELECT a.nodename, a.table_name, COUNT(*) AS shards, pg_size_pretty(SUM(a.shard_size)) AS tamanio FROM citus_shards a WHERE a.citus_table_type = 'distributed' GROUP BY a.nodename, a.table_name ORDER BY a.table_name, a.nodename;

/* Captura 10: tipo de cada tabla */
SELECT table_name, citus_table_type, distribution_column, shard_count FROM citus_tables ORDER BY citus_table_type, table_name;

/* Captura 7: conteo de filas por tabla */
SELECT 'departamento' AS tabla, COUNT(*) FROM departamento UNION ALL SELECT 'carrera', COUNT(*) FROM carrera UNION ALL SELECT 'asignatura', COUNT(*) FROM asignatura UNION ALL SELECT 'periodo', COUNT(*) FROM periodo UNION ALL SELECT 'seccion', COUNT(*) FROM seccion UNION ALL SELECT 'estudiante', COUNT(*) FROM estudiante UNION ALL SELECT 'matricula', COUNT(*) FROM matricula UNION ALL SELECT 'pago', COUNT(*) FROM pago UNION ALL SELECT 'calificacion', COUNT(*) FROM calificacion;
