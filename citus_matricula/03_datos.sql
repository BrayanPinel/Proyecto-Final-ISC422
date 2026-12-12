/* Requisito 4: catalogos. Departamentos y docentes vienen de los CSV de la BD de planilla (Persona A) */
TRUNCATE calificacion, pago, matricula, estudiante, seccion, periodo, asignatura, carrera, departamento CASCADE;
SELECT setval('seq_seccion', 10001, false);
SELECT setval('matricula_id_matricula_seq', 1, false);
SELECT setval('pago_id_pago_seq', 1, false);

\copy departamento (cod_departamento, nombre, facultad) FROM '/tmp/datos/departamentos.csv' WITH (FORMAT csv, HEADER true)

INSERT INTO carrera VALUES ('ISI', 'Ingenieria en Sistemas', 'IS', 5), ('ICV', 'Ingenieria Civil', 'IC', 5), ('IIN', 'Ingenieria Industrial', 'II', 5), ('IEL', 'Ingenieria Electrica', 'IE', 5), ('MAT', 'Licenciatura en Matematica', 'MM', 4), ('FIS', 'Licenciatura en Fisica', 'FS', 4), ('ADE', 'Administracion de Empresas', 'AE', 4), ('LET', 'Licenciatura en Letras', 'LT', 4);

INSERT INTO asignatura VALUES ('MM-110', 'Matematica I', 'MM', 5), ('MM-111', 'Geometria y Trigonometria', 'MM', 5), ('MM-201', 'Calculo I', 'MM', 5), ('MM-202', 'Calculo II', 'MM', 5), ('MM-211', 'Vectores y Matrices', 'MM', 3), ('MM-401', 'Estadistica I', 'MM', 4), ('FS-101', 'Fisica Introductoria', 'FS', 3), ('FS-200', 'Fisica General I', 'FS', 4), ('FS-201', 'Fisica General II', 'FS', 4), ('FS-321', 'Termodinamica', 'FS', 4), ('FS-331', 'Optica', 'FS', 4), ('FS-415', 'Electromagnetismo', 'FS', 4), ('QQ-100', 'Quimica General I', 'QQ', 4), ('QQ-103', 'Quimica General II', 'QQ', 4), ('QQ-110', 'Laboratorio de Quimica', 'QQ', 2), ('QQ-210', 'Quimica Organica', 'QQ', 4), ('QQ-311', 'Quimica Analitica', 'QQ', 4), ('QQ-415', 'Fisicoquimica', 'QQ', 4), ('BI-101', 'Biologia General', 'BI', 4), ('BI-110', 'Laboratorio de Biologia', 'BI', 2), ('BI-211', 'Ecologia', 'BI', 3), ('BI-305', 'Genetica', 'BI', 4), ('BI-320', 'Microbiologia', 'BI', 4), ('BI-410', 'Biologia Celular', 'BI', 4), ('IS-110', 'Introduccion a la Ingenieria en Sistemas', 'IS', 3), ('IS-210', 'Programacion I', 'IS', 4), ('IS-310', 'Algoritmos y Estructuras de Datos', 'IS', 4), ('IS-501', 'Base de Datos I', 'IS', 4), ('IS-601', 'Base de Datos II', 'IS', 4), ('IS-711', 'Administracion de Bases de Datos', 'IS', 4), ('IC-110', 'Dibujo de Ingenieria', 'IC', 3), ('IC-201', 'Topografia I', 'IC', 4), ('IC-301', 'Mecanica de Materiales', 'IC', 4), ('IC-401', 'Hidraulica', 'IC', 4), ('IC-501', 'Estructuras I', 'IC', 4), ('IC-601', 'Concreto Reforzado', 'IC', 4), ('II-110', 'Introduccion a la Ingenieria Industrial', 'II', 3), ('II-211', 'Ingenieria Economica', 'II', 4), ('II-311', 'Investigacion de Operaciones I', 'II', 4), ('II-411', 'Control de Calidad', 'II', 4), ('II-511', 'Logistica', 'II', 4), ('II-611', 'Gestion de la Produccion', 'II', 4), ('IE-110', 'Introduccion a la Ingenieria Electrica', 'IE', 3), ('IE-210', 'Circuitos Electricos I', 'IE', 4), ('IE-310', 'Circuitos Electricos II', 'IE', 4), ('IE-410', 'Electronica I', 'IE', 4), ('IE-510', 'Maquinas Electricas', 'IE', 4), ('IE-610', 'Sistemas de Potencia', 'IE', 4), ('AE-101', 'Administracion I', 'AE', 4), ('AE-201', 'Contabilidad I', 'AE', 4), ('AE-301', 'Finanzas I', 'AE', 4), ('AE-401', 'Mercadotecnia', 'AE', 4), ('AE-501', 'Recursos Humanos', 'AE', 4), ('AE-601', 'Administracion Estrategica', 'AE', 4), ('LT-101', 'Espanol General', 'LT', 4), ('LT-102', 'Redaccion General', 'LT', 3), ('LT-201', 'Literatura Hispanoamericana', 'LT', 4), ('LT-210', 'Linguistica General', 'LT', 4), ('LT-301', 'Teoria Literaria', 'LT', 4), ('LT-401', 'Literatura Hondurena', 'LT', 4);

INSERT INTO periodo SELECT a.anio || '-' || b.numero, a.anio, b.numero, make_date(a.anio, (b.numero - 1) * 4 + 1, 1), (make_date(a.anio, (b.numero - 1) * 4 + 1, 1) + INTERVAL '4 months' - INTERVAL '1 day')::DATE FROM generate_series(2024, 2026) a(anio), generate_series(1, 3) b(numero);

/* Requisito 4: tablas de apoyo para la generacion (temporales, no quedan en la BD). El OFFSET 0 obliga a Citus a leer primero la tabla distribuida o de referencia y luego cruzarla con la temporal en el coordinador */
CREATE TEMP TABLE tmp_docente_csv (num_empleado INTEGER, nombres VARCHAR(60), apellidos VARCHAR(60), cod_departamento VARCHAR(2));
\copy tmp_docente_csv FROM '/tmp/datos/docentes.csv' WITH (FORMAT csv, HEADER true)
CREATE TEMP TABLE tmp_docente (n SERIAL, num_empleado INTEGER, cod_departamento VARCHAR(2));
INSERT INTO tmp_docente (num_empleado, cod_departamento) SELECT a.num_empleado, a.cod_departamento FROM tmp_docente_csv a ORDER BY a.cod_departamento, a.num_empleado;
CREATE TEMP TABLE tmp_rango_docente AS SELECT a.cod_departamento, MIN(a.n) AS primero, COUNT(*) AS total FROM tmp_docente a GROUP BY a.cod_departamento;

CREATE TEMP TABLE tmp_depto (n SERIAL, cod_departamento VARCHAR(2));
INSERT INTO tmp_depto (cod_departamento) VALUES ('MM'), ('FS'), ('QQ'), ('BI'), ('IS'), ('IC'), ('II'), ('IE'), ('AE'), ('LT');

CREATE TEMP TABLE tmp_asig (n SERIAL, cod_asignatura VARCHAR(7), cod_departamento VARCHAR(2));
INSERT INTO tmp_asig (cod_asignatura, cod_departamento) SELECT a.cod_asignatura, a.cod_departamento FROM (SELECT cod_asignatura, cod_departamento FROM asignatura OFFSET 0) a JOIN tmp_depto b ON b.cod_departamento = a.cod_departamento ORDER BY b.n, a.cod_asignatura;

CREATE TEMP TABLE tmp_per AS SELECT a.cod_periodo, a.anio, a.fecha_inicio, a.fecha_fin, (a.anio - 2024) * 3 + a.numero - 1 AS pi FROM (SELECT cod_periodo, anio, numero, fecha_inicio, fecha_fin FROM periodo) a;

/* Requisito 4: 13,500 secciones (9 periodos x 60 asignaturas x 25), cada una con un docente real del departamento de la asignatura */
CREATE TEMP TABLE tmp_seccion AS SELECT 10001 + a.pi * 1500 + (b.n - 1) * 25 + c.s AS id_seccion, a.cod_periodo, b.cod_asignatura, d.primero + FLOOR(random() * d.total)::INTEGER AS pos_docente FROM tmp_per a CROSS JOIN tmp_asig b CROSS JOIN generate_series(0, 24) c(s) JOIN tmp_rango_docente d ON d.cod_departamento = b.cod_departamento;

INSERT INTO seccion (id_seccion, cod_periodo, cod_asignatura, num_empleado, codigo_seccion, dias, aula, cupo, estado) SELECT a.id_seccion, a.cod_periodo, a.cod_asignatura, b.num_empleado, (ARRAY['0700','0800','0900','1000','1100','1200','1300','1400','1500','1600','1700','1800','1900'])[1 + FLOOR(random() * 13)::INTEGER], (ARRAY['LuMi','MaJu','LuMaMi','LuJu','Vi','Sa'])[1 + FLOOR(random() * 6)::INTEGER], 'B' || (1 + FLOOR(random() * 4)::INTEGER) || '-' || (101 + FLOOR(random() * 310)::INTEGER), 25 + FLOOR(random() * 21)::INTEGER, CASE WHEN a.cod_periodo = '2026-3' THEN 'ABIERTA' ELSE 'CERRADA' END FROM tmp_seccion a JOIN tmp_docente b ON b.n = a.pos_docente;

SELECT setval('seq_seccion', (SELECT MAX(id_seccion) FROM seccion));

/* Requisito 4: 20,000 estudiantes, unos 2,222 por año de ingreso (2018 a 2026) */
CREATE TEMP TABLE tmp_est AS SELECT a.anio || '100' || lpad(a.correl::TEXT, 4, '0') AS cuenta, a.anio, a.sexo, make_date(a.anio - 18, 1, 1) - FLOOR(random() * 1460)::INTEGER AS fnac FROM (SELECT 2018 + n % 9 AS anio, n / 9 AS correl, CASE WHEN random() < 0.5 THEN 'M' ELSE 'F' END AS sexo FROM generate_series(0, 19999) n) a;

INSERT INTO estudiante (cuenta_estudiante, identidad, nombres, apellidos, sexo, fecha_nacimiento, correo, telefono, cod_carrera, anio_ingreso, estado, fecha_registro) SELECT a.cuenta, (ARRAY['0801','0501','0101','1503','0301','0703','1601','0601'])[1 + FLOOR(random() * 8)::INTEGER] || to_char(a.fnac, 'YYYY') || lpad(FLOOR(random() * 100000)::INTEGER::TEXT, 5, '0'), CASE WHEN a.sexo = 'M' THEN b.hm[1 + FLOOR(random() * 30)::INTEGER] || ' ' || b.hm[1 + FLOOR(random() * 30)::INTEGER] ELSE b.mj[1 + FLOOR(random() * 30)::INTEGER] || ' ' || b.mj[1 + FLOOR(random() * 30)::INTEGER] END, b.ap[1 + FLOOR(random() * 40)::INTEGER] || ' ' || b.ap[1 + FLOOR(random() * 40)::INTEGER], a.sexo, a.fnac, a.cuenta || '@unah.hn', (ARRAY['3','8','9'])[1 + FLOOR(random() * 3)::INTEGER] || lpad(FLOOR(random() * 1000)::INTEGER::TEXT, 3, '0') || '-' || lpad(FLOOR(random() * 10000)::INTEGER::TEXT, 4, '0'), (ARRAY['ISI','ICV','IIN','IEL','MAT','FIS','ADE','LET'])[1 + FLOOR(random() * 8)::INTEGER], a.anio, CASE WHEN a.anio <= 2019 AND random() < 0.7 THEN 'EGRESADO' WHEN random() < 0.03 THEN 'INACTIVO' ELSE 'ACTIVO' END, (make_date(a.anio - 1, 12, 1) + FLOOR(random() * 15)::INTEGER) + TIME '08:00' + random() * INTERVAL '9 hours' FROM tmp_est a CROSS JOIN (SELECT ARRAY['Carlos','Jose','Luis','Juan','Mario','Jorge','Daniel','David','Kevin','Josue','Andres','Fernando','Ricardo','Oscar','Roberto','Miguel','Hector','Erick','Javier','Gerson','Elvin','Marvin','Allan','Cristian','Diego','Alejandro','Samuel','Wilmer','Nelson','Francisco'] AS hm, ARRAY['Maria','Ana','Karla','Sofia','Andrea','Gabriela','Daniela','Paola','Fernanda','Alejandra','Lourdes','Carmen','Rosa','Diana','Melissa','Nicole','Valeria','Lesly','Nancy','Iris','Cindy','Mariela','Sandra','Claudia','Gloria','Jessica','Wendy','Ingrid','Patricia','Linda'] AS mj, ARRAY['Hernandez','Lopez','Martinez','Rodriguez','Garcia','Mejia','Flores','Reyes','Cruz','Ramirez','Perez','Sanchez','Gomez','Castillo','Ortiz','Zelaya','Banegas','Paz','Funes','Turcios','Aguilar','Velasquez','Ordonez','Mendoza','Castro','Romero','Rivera','Matute','Andino','Maradiaga','Bonilla','Avila','Caceres','Lagos','Membreno','Osorio','Pineda','Sierra','Valladares','Zuniga'] AS ap) b;

/* Requisito 4: matriculas. Cada estudiante con hasta 6 años desde su ingreso matricula el 40% de los periodos, de 2 a 4 clases, 60% de su departamento */
CREATE TEMP TABLE tmp_est_carrera AS SELECT a.cuenta_estudiante, a.anio_ingreso, b.n - 1 AS di FROM (SELECT e.cuenta_estudiante, e.anio_ingreso, c.cod_departamento FROM estudiante e JOIN carrera c ON c.cod_carrera = e.cod_carrera OFFSET 0) a JOIN tmp_depto b ON b.cod_departamento = a.cod_departamento;

CREATE TEMP TABLE tmp_matricula_base AS SELECT a.cuenta_estudiante, a.di, b.pi, b.fecha_inicio, 2 + FLOOR(random() * 3)::INTEGER AS n_cursos FROM tmp_est_carrera a JOIN tmp_per b ON a.anio_ingreso BETWEEN b.anio - 5 AND b.anio WHERE random() < 0.40;

INSERT INTO matricula (cuenta_estudiante, id_seccion, fecha_matricula, estado) SELECT x.cuenta_estudiante, x.id_seccion, x.fecha_matricula, x.estado FROM (SELECT a.cuenta_estudiante, 10001 + a.pi * 1500 + ((CASE WHEN random() < 0.6 THEN a.di ELSE (ARRAY[0,1,2,3,9])[1 + FLOOR(random() * 5)::INTEGER] END) * 6 + FLOOR(random() * 6)::INTEGER) * 25 + FLOOR(random() * 25)::INTEGER AS id_seccion, (a.fecha_inicio - (1 + FLOOR(random() * 10)::INTEGER)) + TIME '07:00' + random() * INTERVAL '13 hours' AS fecha_matricula, CASE WHEN random() < 0.04 THEN 'RETIRADO' ELSE 'MATRICULADO' END AS estado FROM tmp_matricula_base a CROSS JOIN LATERAL generate_series(1, a.n_cursos) k) x ORDER BY x.fecha_matricula ON CONFLICT DO NOTHING;

/* Requisito 4: si una seccion quedo con mas matriculados que su cupo, se amplia el cupo */
CREATE TEMP TABLE tmp_ocupacion AS SELECT a.id_seccion, COUNT(*)::INTEGER AS n FROM matricula a WHERE a.estado = 'MATRICULADO' GROUP BY a.id_seccion;
DO $$
DECLARE
    v_fila RECORD;
BEGIN
    FOR v_fila IN SELECT a.id_seccion, a.n FROM tmp_ocupacion a JOIN (SELECT id_seccion, cupo FROM seccion OFFSET 0) b ON b.id_seccion = a.id_seccion WHERE a.n > b.cupo LOOP
        UPDATE seccion SET cupo = v_fila.n WHERE id_seccion = v_fila.id_seccion;
    END LOOP;
END $$;

/* Requisito 4: un pago por estudiante y periodo, L 270 mas L 25 por unidad valorativa */
CREATE TEMP TABLE tmp_pago AS SELECT a.cuenta_estudiante, b.cod_periodo, SUM(c.unidades_valorativas) AS uv, MIN(a.fecha_matricula) AS primera FROM matricula a JOIN seccion b ON b.id_seccion = a.id_seccion JOIN asignatura c ON c.cod_asignatura = b.cod_asignatura GROUP BY a.cuenta_estudiante, b.cod_periodo;

INSERT INTO pago (cuenta_estudiante, cod_periodo, concepto, monto, metodo, estado, fecha_pago) SELECT a.cuenta_estudiante, a.cod_periodo, 'MATRICULA', 270 + 25 * a.uv, (ARRAY['EFECTIVO','TARJETA','TRANSFERENCIA'])[1 + FLOOR(random() * 3)::INTEGER], CASE WHEN a.cod_periodo = '2026-3' AND random() < 0.05 THEN 'PENDIENTE' WHEN random() < 0.01 THEN 'ANULADO' ELSE 'PAGADO' END, a.primera + random() * INTERVAL '3 days' FROM tmp_pago a ORDER BY a.primera;

/* Requisito 4: pagos de reposicion repartidos en cada periodo hasta ayer, para que los incrementales siempre tengan datos recientes */
INSERT INTO pago (cuenta_estudiante, cod_periodo, concepto, monto, metodo, estado, fecha_pago) SELECT x.cuenta_estudiante, x.cod_periodo, 'REPOSICION', 100, (ARRAY['EFECTIVO','TARJETA','TRANSFERENCIA'])[1 + FLOOR(random() * 3)::INTEGER], 'PAGADO', x.fecha FROM (SELECT a.cuenta_estudiante, a.cod_periodo, b.fecha_inicio + FLOOR(random() * (LEAST(b.fecha_fin, CURRENT_DATE - 1) - b.fecha_inicio + 1))::INTEGER + TIME '07:00' + random() * INTERVAL '12 hours' AS fecha FROM tmp_pago a JOIN tmp_per b ON b.cod_periodo = a.cod_periodo WHERE b.fecha_inicio < CURRENT_DATE AND random() < 0.30) x ORDER BY x.fecha;

/* Requisito 4: calificaciones de los periodos cerrados, nota con distribucion normal (72, 15), 6% NSP, aprueba con 65. El periodo 2026-3 queda sin notas */
CREATE TEMP TABLE tmp_cal AS SELECT a.cuenta_estudiante, a.id_matricula, c.fecha_fin, CASE WHEN random() < 0.06 THEN NULL ELSE LEAST(100, GREATEST(0, ROUND((72 + 15 * sqrt(-2 * ln(1 - random())) * cos(2 * pi() * random()))::NUMERIC, 0))) END AS nota FROM matricula a JOIN seccion b ON b.id_seccion = a.id_seccion JOIN periodo c ON c.cod_periodo = b.cod_periodo WHERE a.estado = 'MATRICULADO' AND b.cod_periodo <> '2026-3';

INSERT INTO calificacion (cuenta_estudiante, id_matricula, nota, resultado, fecha_registro) SELECT a.cuenta_estudiante, a.id_matricula, a.nota, CASE WHEN a.nota IS NULL THEN 'NSP' WHEN a.nota >= 65 THEN 'APR' ELSE 'RPB' END, (a.fecha_fin - FLOOR(random() * 10)::INTEGER) + TIME '08:00' + random() * INTERVAL '10 hours' FROM tmp_cal a ORDER BY 5;

ANALYZE;

/* Requisito 4: conteo de registros por tabla */
SELECT 'departamento' AS tabla, COUNT(*) FROM departamento UNION ALL SELECT 'carrera', COUNT(*) FROM carrera UNION ALL SELECT 'asignatura', COUNT(*) FROM asignatura UNION ALL SELECT 'periodo', COUNT(*) FROM periodo UNION ALL SELECT 'seccion', COUNT(*) FROM seccion UNION ALL SELECT 'estudiante', COUNT(*) FROM estudiante UNION ALL SELECT 'matricula', COUNT(*) FROM matricula UNION ALL SELECT 'pago', COUNT(*) FROM pago UNION ALL SELECT 'calificacion', COUNT(*) FROM calificacion;
