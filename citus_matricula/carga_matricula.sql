\set n random(0, 19999)
\set k random(0, 1499)
SELECT a.id_seccion, a.cod_asignatura, a.cupo FROM seccion a WHERE a.cod_periodo = '2026-3' AND a.cod_asignatura = (SELECT b.cod_asignatura FROM seccion b WHERE b.id_seccion = 22001 + :k) LIMIT 10;
INSERT INTO matricula (cuenta_estudiante, id_seccion, fecha_matricula, estado) VALUES ((2018 + :n % 9)::TEXT || '100' || lpad((:n / 9)::TEXT, 4, '0'), 22001 + :k, localtimestamp, 'MATRICULADO') ON CONFLICT DO NOTHING;
SELECT a.id_seccion, a.fecha_matricula, a.estado FROM matricula a WHERE a.cuenta_estudiante = (2018 + :n % 9)::TEXT || '100' || lpad((:n / 9)::TEXT, 4, '0') ORDER BY a.fecha_matricula DESC LIMIT 20;
