/* Requisito 8: vistas que leen los ETL 9 a 15 por LNK_MATRICULA. Los JOIN los resuelve Citus y las fechas se exponen tambien como numero AAAAMMDD para filtrar los incrementales sin pasar fechas por ODBC */
DROP VIEW IF EXISTS v_dwh_departamento;
DROP VIEW IF EXISTS v_dwh_carrera;
DROP VIEW IF EXISTS v_dwh_asignatura;
DROP VIEW IF EXISTS v_dwh_estudiante;
DROP VIEW IF EXISTS v_dwh_matricula;
DROP VIEW IF EXISTS v_dwh_pago;
DROP VIEW IF EXISTS v_dwh_calificacion;
DROP VIEW IF EXISTS v_dwh_agg_matricula;

CREATE VIEW v_dwh_carrera AS SELECT a.cod_carrera, a.nombre, a.cod_departamento, b.nombre AS departamento, b.facultad, a.duracion_anios FROM carrera a JOIN departamento b ON b.cod_departamento = a.cod_departamento;

CREATE VIEW v_dwh_asignatura AS SELECT a.cod_asignatura, a.nombre, a.cod_departamento, b.nombre AS departamento, b.facultad, a.unidades_valorativas FROM asignatura a JOIN departamento b ON b.cod_departamento = a.cod_departamento;

CREATE VIEW v_dwh_estudiante AS SELECT a.cuenta_estudiante, a.nombres, a.apellidos, a.sexo, a.fecha_nacimiento, a.cod_carrera, b.nombre AS carrera, a.anio_ingreso, a.estado FROM estudiante a JOIN carrera b ON b.cod_carrera = a.cod_carrera;

CREATE VIEW v_dwh_matricula AS SELECT a.id_matricula::NUMERIC(18) AS id_matricula, a.cuenta_estudiante, b.cod_carrera, a.id_seccion, c.cod_asignatura, c.num_empleado, c.cod_periodo, d.unidades_valorativas, date_trunc('second', a.fecha_matricula) AS fecha_matricula, to_char(a.fecha_matricula, 'YYYYMMDD')::NUMERIC(8) AS dia, a.estado FROM matricula a JOIN estudiante b ON b.cuenta_estudiante = a.cuenta_estudiante JOIN seccion c ON c.id_seccion = a.id_seccion JOIN asignatura d ON d.cod_asignatura = c.cod_asignatura;

CREATE VIEW v_dwh_pago AS SELECT a.id_pago::NUMERIC(18) AS id_pago, a.cuenta_estudiante, b.cod_carrera, a.cod_periodo, a.concepto, a.metodo, a.estado, a.monto, date_trunc('second', a.fecha_pago) AS fecha_pago, to_char(a.fecha_pago, 'YYYYMMDD')::NUMERIC(8) AS dia FROM pago a JOIN estudiante b ON b.cuenta_estudiante = a.cuenta_estudiante;

CREATE VIEW v_dwh_calificacion AS SELECT a.id_matricula::NUMERIC(18) AS id_matricula, a.cuenta_estudiante, c.cod_carrera, d.cod_asignatura, d.num_empleado, d.cod_periodo, a.nota, a.resultado, date_trunc('second', a.fecha_registro) AS fecha_registro, to_char(a.fecha_registro, 'YYYYMMDD')::NUMERIC(8) AS dia FROM calificacion a JOIN matricula b ON b.cuenta_estudiante = a.cuenta_estudiante AND b.id_matricula = a.id_matricula JOIN estudiante c ON c.cuenta_estudiante = a.cuenta_estudiante JOIN seccion d ON d.id_seccion = b.id_seccion;

CREATE VIEW v_dwh_agg_matricula AS SELECT x.cod_periodo, x.cod_carrera, x.carrera, x.estudiantes, x.matriculas, x.retiros, x.uv, y.ingresos FROM (SELECT c.cod_periodo, b.cod_carrera, e.nombre AS carrera, COUNT(DISTINCT a.cuenta_estudiante)::NUMERIC(18) AS estudiantes, COUNT(*)::NUMERIC(18) AS matriculas, SUM(CASE WHEN a.estado = 'RETIRADO' THEN 1 ELSE 0 END)::NUMERIC(18) AS retiros, SUM(d.unidades_valorativas)::NUMERIC(18) AS uv FROM matricula a JOIN estudiante b ON b.cuenta_estudiante = a.cuenta_estudiante JOIN seccion c ON c.id_seccion = a.id_seccion JOIN asignatura d ON d.cod_asignatura = c.cod_asignatura JOIN carrera e ON e.cod_carrera = b.cod_carrera GROUP BY c.cod_periodo, b.cod_carrera, e.nombre) x LEFT JOIN (SELECT a.cod_periodo, b.cod_carrera, SUM(a.monto)::NUMERIC(14,2) AS ingresos FROM pago a JOIN estudiante b ON b.cuenta_estudiante = a.cuenta_estudiante WHERE a.estado = 'PAGADO' GROUP BY a.cod_periodo, b.cod_carrera) y ON y.cod_periodo = x.cod_periodo AND y.cod_carrera = x.cod_carrera;
