/* Requisito 2: catalogos y secciones como tablas de referencia (copia completa en cada nodo) */
SELECT create_reference_table('departamento');
SELECT create_reference_table('carrera');
SELECT create_reference_table('asignatura');
SELECT create_reference_table('periodo');
SELECT create_reference_table('seccion');

/* Requisito 2: tablas transaccionales distribuidas y co-ubicadas por cuenta_estudiante */
SELECT create_distributed_table('estudiante', 'cuenta_estudiante');
SELECT create_distributed_table('matricula', 'cuenta_estudiante', colocate_with => 'estudiante');
SELECT create_distributed_table('pago', 'cuenta_estudiante', colocate_with => 'estudiante');
SELECT create_distributed_table('calificacion', 'cuenta_estudiante', colocate_with => 'estudiante');

/* Requisito 1: llaves foraneas, creadas despues de distribuir porque Citus lo exige */
ALTER TABLE carrera ADD CONSTRAINT fk_carrera_departamento FOREIGN KEY (cod_departamento) REFERENCES departamento;
ALTER TABLE asignatura ADD CONSTRAINT fk_asignatura_departamento FOREIGN KEY (cod_departamento) REFERENCES departamento;
ALTER TABLE seccion ADD CONSTRAINT fk_seccion_periodo FOREIGN KEY (cod_periodo) REFERENCES periodo;
ALTER TABLE seccion ADD CONSTRAINT fk_seccion_asignatura FOREIGN KEY (cod_asignatura) REFERENCES asignatura;
ALTER TABLE estudiante ADD CONSTRAINT fk_estudiante_carrera FOREIGN KEY (cod_carrera) REFERENCES carrera;
ALTER TABLE matricula ADD CONSTRAINT fk_matricula_seccion FOREIGN KEY (id_seccion) REFERENCES seccion;
ALTER TABLE pago ADD CONSTRAINT fk_pago_periodo FOREIGN KEY (cod_periodo) REFERENCES periodo;
ALTER TABLE matricula ADD CONSTRAINT fk_matricula_estudiante FOREIGN KEY (cuenta_estudiante) REFERENCES estudiante (cuenta_estudiante);
ALTER TABLE pago ADD CONSTRAINT fk_pago_estudiante FOREIGN KEY (cuenta_estudiante) REFERENCES estudiante (cuenta_estudiante);
ALTER TABLE calificacion ADD CONSTRAINT fk_calificacion_matricula FOREIGN KEY (cuenta_estudiante, id_matricula) REFERENCES matricula (cuenta_estudiante, id_matricula);

/* Requisito 2: verificacion del tipo de cada tabla */
SELECT table_name, citus_table_type, distribution_column, shard_count FROM citus_tables ORDER BY citus_table_type, table_name;
